
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi;

using System.Text;

using Kavach.Authentication.Configuration;
using Kavach.Authentication.Data;
using Kavach.Authentication.Data.Mock;
using Kavach.Authentication.Repositories.Interfaces;
using Kavach.Authentication.Repositories.Implementations;
using Kavach.Authentication.Services;
using Kavach.Authentication.Middleware;

var builder = WebApplication.CreateBuilder(args);

// --------------------------------------------------
// Logging
// --------------------------------------------------

builder.Logging.ClearProviders();
builder.Logging.AddConsole();
builder.Logging.AddDebug();

var environment = builder.Environment.EnvironmentName;

// --------------------------------------------------
// JWT Settings
// --------------------------------------------------

var jwtSection = builder.Configuration.GetSection("JwtSettings");
var jwtSettings = jwtSection.Get<JwtSettings>() ?? new JwtSettings();

if (string.IsNullOrWhiteSpace(jwtSettings.SecretKey))
{
    throw new InvalidOperationException(
        "JWT SecretKey is missing from configuration.");
}

builder.Services.AddSingleton(jwtSettings);

// --------------------------------------------------
// Controllers
// --------------------------------------------------

builder.Services.AddControllers();

// --------------------------------------------------
// Swagger Configuration
// --------------------------------------------------

builder.Services.AddEndpointsApiExplorer();

builder.Services.AddSwaggerGen(options =>
{
    options.SwaggerDoc("v1", new OpenApiInfo
    {
        Title = "Kavach Authentication API",
        Version = "v1",
        Description = "Authentication, User, Role and Permission Management API"
    });

    // Prevent duplicate schema IDs across namespaces
    options.CustomSchemaIds(type => type.FullName);

    // JWT Bearer Authentication
    options.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme
    {
        Name = "Authorization",
        Type = SecuritySchemeType.Http,
        Scheme = "bearer",
        BearerFormat = "JWT",
        In = ParameterLocation.Header,
        Description = "Enter your JWT token."
    });

    // JWT Security Requirement - OpenAPI 2.x syntax
    options.AddSecurityRequirement(document =>
        new OpenApiSecurityRequirement
        {
            [new OpenApiSecuritySchemeReference("Bearer", document)] =
                new List<string>()
        });
});

// --------------------------------------------------
// CORS
// --------------------------------------------------

builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowAll", policy =>
    {
        policy.AllowAnyOrigin()
              .AllowAnyMethod()
              .AllowAnyHeader();
    });
});

// --------------------------------------------------
// Environment-Specific Repository Registration
// --------------------------------------------------

if (builder.Environment.IsEnvironment("Mock"))
{
    // Mock environment - JSON file based
    builder.Services.AddSingleton<IMockDataProvider, JsonMockDataProvider>();

    builder.Services.AddScoped<IUserRepository, MockUserRepository>();
    builder.Services.AddScoped<IRoleRepository, MockRoleRepository>();
    builder.Services.AddScoped<IPermissionRepository, MockPermissionRepository>();
    builder.Services.AddScoped<IRefreshTokenRepository, MockRefreshTokenRepository>();
}
else
{
    // Real environments - Database based
    var connectionString =
        builder.Configuration.GetConnectionString("DefaultConnection");

    if (string.IsNullOrWhiteSpace(connectionString))
    {
        throw new InvalidOperationException(
            "DefaultConnection is missing from configuration.");
    }

    builder.Services.AddDbContext<AuthenticationDbContext>(options =>
    {
        options.UseSqlServer(connectionString, sqlOptions =>
        {
            sqlOptions.MigrationsAssembly(
                typeof(Program).Assembly.FullName);

            sqlOptions.EnableRetryOnFailure();
        });
    });

    builder.Services.AddScoped<IUserRepository, UserRepository>();
    builder.Services.AddScoped<IRoleRepository, RoleRepository>();
    builder.Services.AddScoped<IPermissionRepository, PermissionRepository>();
    builder.Services.AddScoped<IRefreshTokenRepository, RefreshTokenRepository>();
}

// --------------------------------------------------
// Application Services
// --------------------------------------------------

builder.Services.AddScoped<ITokenService, JwtTokenService>();
builder.Services.AddScoped<IAuthenticationService, AuthenticationService>();

// --------------------------------------------------
// JWT Authentication
// --------------------------------------------------

var key = Encoding.UTF8.GetBytes(jwtSettings.SecretKey);

builder.Services
    .AddAuthentication(options =>
    {
        options.DefaultAuthenticateScheme =
            JwtBearerDefaults.AuthenticationScheme;

        options.DefaultChallengeScheme =
            JwtBearerDefaults.AuthenticationScheme;
    })
    .AddJwtBearer(options =>
    {
        options.RequireHttpsMetadata =
            !builder.Environment.IsDevelopment();

        options.SaveToken = true;

        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuerSigningKey = true,
            IssuerSigningKey = new SymmetricSecurityKey(key),

            ValidateIssuer = true,
            ValidIssuer = jwtSettings.Issuer,

            ValidateAudience = true,
            ValidAudience = jwtSettings.Audience,

            ValidateLifetime = true,
            ClockSkew = TimeSpan.Zero
        };
    });

// --------------------------------------------------
// Authorization
// --------------------------------------------------

builder.Services.AddAuthorization();

// --------------------------------------------------
// Build Application
// --------------------------------------------------

var app = builder.Build();

// --------------------------------------------------
// Database Migration
// --------------------------------------------------

if (!app.Environment.IsEnvironment("Mock") &&
    !app.Environment.IsProduction())
{
    using var scope = app.Services.CreateScope();

    var dbContext =
        scope.ServiceProvider.GetRequiredService<AuthenticationDbContext>();

    dbContext.Database.Migrate();
}

// --------------------------------------------------
// HTTP Request Pipeline
// --------------------------------------------------

// Global Exception Handler
app.UseMiddleware<GlobalExceptionHandlerMiddleware>();

// --------------------------------------------------
// Swagger
// --------------------------------------------------

if (app.Environment.IsDevelopment() ||
    app.Environment.IsEnvironment("Mock"))
{
    app.UseSwagger();

    app.UseSwaggerUI(options =>
    {
        options.SwaggerEndpoint(
            "/swagger/v1/swagger.json",
            "Kavach Authentication API v1");

        options.RoutePrefix = "swagger";
    });
}

// --------------------------------------------------
// HTTPS Redirection
// --------------------------------------------------

app.UseHttpsRedirection();

// --------------------------------------------------
// CORS
// --------------------------------------------------

app.UseCors("AllowAll");

// --------------------------------------------------
// Authentication & Authorization
// --------------------------------------------------

app.UseAuthentication();
app.UseAuthorization();

// --------------------------------------------------
// Controllers
// --------------------------------------------------

app.MapControllers();

app.Run();
