using Kavach.Authentication.DTOs.Auth;
using Kavach.Authentication.Entities;
using Kavach.Authentication.Exceptions;
using Kavach.Authentication.Repositories.Interfaces;
using Kavach.Authentication.Utilities;

namespace Kavach.Authentication.Services;

public interface IAuthenticationService
{
    Task<LoginResponse> LoginAsync(LoginRequest request);
    Task<RegisterResponse> RegisterAsync(RegisterRequest request);
    Task<RefreshTokenResponse> RefreshTokenAsync(RefreshTokenRequest request);
    Task<ValidateTokenResponse> ValidateTokenAsync(ValidateTokenRequest request);
    Task<RevokeTokenResponse> RevokeTokenAsync(RevokeTokenRequest request);
}

public class AuthenticationService : IAuthenticationService
{
    private readonly IUserRepository _userRepository;
    private readonly IRoleRepository _roleRepository;
    private readonly IPermissionRepository _permissionRepository;
    private readonly IRefreshTokenRepository _refreshTokenRepository;
    private readonly ITokenService _tokenService;
    private readonly ILogger<AuthenticationService> _logger;

    public AuthenticationService(
        IUserRepository userRepository,
        IRoleRepository roleRepository,
        IPermissionRepository permissionRepository,
        IRefreshTokenRepository refreshTokenRepository,
        ITokenService tokenService,
        ILogger<AuthenticationService> logger)
    {
        _userRepository = userRepository;
        _roleRepository = roleRepository;
        _permissionRepository = permissionRepository;
        _refreshTokenRepository = refreshTokenRepository;
        _tokenService = tokenService;
        _logger = logger;
    }

    public async Task<LoginResponse> LoginAsync(LoginRequest request)
    {
        try
        {
            if (string.IsNullOrWhiteSpace(request.Username) || string.IsNullOrWhiteSpace(request.Password))
                throw new ValidationException("Username and password are required");

            var user = await _userRepository.GetByUsernameAsync(request.Username);
            if (user == null)
                throw new AuthenticationException("Invalid username or password");

            if (!user.IsActive)
                throw new AuthenticationException("User account is inactive");

            if (!PasswordHasher.VerifyPassword(request.Password, user.PasswordHash))
                throw new AuthenticationException("Invalid username or password");

            // Get user roles
            var roles = await _roleRepository.GetUserRolesAsync(user.Id);
            var roleNames = roles.Select(r => r.Name).ToList();

            // Generate tokens
            var accessToken = _tokenService.GenerateAccessToken(user, roleNames);
            var refreshToken = new RefreshToken
            {
                UserId = user.Id,
                Token = TokenGenerator.GenerateRefreshToken(),
                ExpiryDate = DateTime.UtcNow.AddDays(7)
            };

            await _refreshTokenRepository.CreateAsync(refreshToken);

            // Update last login
            user.LastLoginAt = DateTime.UtcNow;
            await _userRepository.UpdateAsync(user);

            _logger.LogInformation("User {Username} logged in successfully", user.Username);

            return new LoginResponse
            {
                UserId = user.Id,
                Username = user.Username,
                Email = user.Email,
                FirstName = user.FirstName,
                LastName = user.LastName,
                AccessToken = accessToken,
                RefreshToken = refreshToken.Token,
                AccessTokenExpiresAt = DateTime.UtcNow.AddMinutes(15),
                Roles = roleNames
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Login error for user {Username}", request.Username);
            throw;
        }
    }

    public async Task<RegisterResponse> RegisterAsync(RegisterRequest request)
    {
        try
        {
            if (string.IsNullOrWhiteSpace(request.Username) || 
                string.IsNullOrWhiteSpace(request.Email) || 
                string.IsNullOrWhiteSpace(request.Password))
                throw new ValidationException("Username, email, and password are required");

            // Check if user already exists
            var existingUser = await _userRepository.GetByUsernameAsync(request.Username);
            if (existingUser != null)
                throw new ValidationException("Username already exists");

            var existingEmail = await _userRepository.GetByEmailAsync(request.Email);
            if (existingEmail != null)
                throw new ValidationException("Email already exists");

            // Create new user
            var user = new User
            {
                Username = request.Username,
                Email = request.Email,
                FirstName = request.FirstName,
                LastName = request.LastName,
                PasswordHash = PasswordHasher.HashPassword(request.Password),
                IsActive = true,
                CreatedAt = DateTime.UtcNow
            };

            var createdUser = await _userRepository.CreateAsync(user);

            _logger.LogInformation("User {Username} registered successfully", user.Username);

            // Get default User role
            const string defaultRoleName = "User";

            var defaultRole =
                await _roleRepository.GetByNameAsync(defaultRoleName);

            if (defaultRole == null)
            {
                throw new InvalidOperationException(
                    $"Default role '{defaultRoleName}' does not exist. " +
                    "Please configure the default role before registration.");
            }

            // Assign default role to newly registered user
            await _userRepository.AssignRoleAsync(
                createdUser.Id,
                defaultRole.Id);

            _logger.LogInformation(
                "User {Username} registered successfully with role {Role}",
                createdUser.Username,
                defaultRole.Name);


            return new RegisterResponse
            {
                UserId = createdUser.Id,
                Username = createdUser.Username,
                Email = createdUser.Email,
                Message = "Registration successful",
                RoleName = defaultRole.Name
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Registration error for user {Username}", request.Username);
            throw;
        }
    }

    public async Task<RefreshTokenResponse> RefreshTokenAsync(RefreshTokenRequest request)
    {
        try
        {
            if (string.IsNullOrWhiteSpace(request.RefreshToken))
                throw new ValidationException("Refresh token is required");

            var refreshToken = await _refreshTokenRepository.GetByTokenAsync(request.RefreshToken);
            if (refreshToken == null)
                throw new UnauthorizedException("Invalid refresh token");

            if (refreshToken.IsRevoked)
                throw new UnauthorizedException("Refresh token has been revoked");

            if (refreshToken.ExpiryDate < DateTime.UtcNow)
                throw new UnauthorizedException("Refresh token has expired");

            var user = await _userRepository.GetByIdAsync(refreshToken.UserId);
            if (user == null || !user.IsActive)
                throw new NotFoundException("User not found or is inactive");

            // Get user roles
            var roles = await _roleRepository.GetUserRolesAsync(user.Id);
            var roleNames = roles.Select(r => r.Name).ToList();

            // Generate new tokens
            var newAccessToken = _tokenService.GenerateAccessToken(user, roleNames);
            var newRefreshToken = new RefreshToken
            {
                UserId = user.Id,
                Token = TokenGenerator.GenerateRefreshToken(),
                ExpiryDate = DateTime.UtcNow.AddDays(7)
            };

            await _refreshTokenRepository.CreateAsync(newRefreshToken);

            _logger.LogInformation("Token refreshed for user {UserId}", user.Id);

            return new RefreshTokenResponse
            {
                AccessToken = newAccessToken,
                RefreshToken = newRefreshToken.Token,
                AccessTokenExpiresAt = DateTime.UtcNow.AddMinutes(15)
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Token refresh error");
            throw;
        }
    }

    public async Task<ValidateTokenResponse> ValidateTokenAsync(ValidateTokenRequest request)
    {
        try
        {
            if (string.IsNullOrWhiteSpace(request.Token))
                return new ValidateTokenResponse
                {
                    IsValid = false,
                    Message = "Token is required"
                };

            if (!_tokenService.ValidateToken(request.Token, out var principal))
                return new ValidateTokenResponse
                {
                    IsValid = false,
                    Message = "Invalid or expired token"
                };

            var userIdClaim = principal?.FindFirst(System.Security.Claims.ClaimTypes.NameIdentifier)?.Value;
            if (!int.TryParse(userIdClaim, out var userId))
                return new ValidateTokenResponse
                {
                    IsValid = false,
                    Message = "Invalid token claims"
                };

            var user = await _userRepository.GetByIdAsync(userId);
            if (user == null)
                return new ValidateTokenResponse
                {
                    IsValid = false,
                    Message = "User not found"
                };

            var roleClaims = principal?.FindAll(System.Security.Claims.ClaimTypes.Role).Select(c => c.Value).ToList() ?? new();

            // Get permissions from roles
            var permissions = new List<string>();
            foreach (var roleName in roleClaims)
            {
                var role = await _roleRepository.GetByNameAsync(roleName);
                if (role != null)
                {
                    var rolePermissions = await _permissionRepository.GetRolePermissionsAsync(role.Id);
                    permissions.AddRange(rolePermissions.Select(p => p.Name));
                }
            }

            return new ValidateTokenResponse
            {
                IsValid = true,
                UserId = user.Id,
                Username = user.Username,
                Roles = roleClaims,
                Permissions = permissions.Distinct().ToList()
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Token validation error");
            return new ValidateTokenResponse
            {
                IsValid = false,
                Message = "An error occurred during token validation"
            };
        }
    }

    public async Task<RevokeTokenResponse> RevokeTokenAsync(RevokeTokenRequest request)
    {
        try
        {
            if (string.IsNullOrWhiteSpace(request.RefreshToken))
                throw new ValidationException("Refresh token is required");

            var success = await _refreshTokenRepository.RevokeAsync(request.RefreshToken);

            if (!success)
                return new RevokeTokenResponse
                {
                    Success = false,
                    Message = "Token not found or already revoked"
                };

            _logger.LogInformation("Token revoked successfully");

            return new RevokeTokenResponse
            {
                Success = true,
                Message = "Token revoked successfully"
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Token revocation error");
            throw;
        }
    }
}
