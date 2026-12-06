using System.Net;
using Kavach.Authentication.DTOs.Common;
using Kavach.Authentication.Exceptions;

namespace Kavach.Authentication.Middleware;

public class GlobalExceptionHandlerMiddleware
{
    private readonly RequestDelegate _next;
    private readonly ILogger<GlobalExceptionHandlerMiddleware> _logger;

    public GlobalExceptionHandlerMiddleware(RequestDelegate next, ILogger<GlobalExceptionHandlerMiddleware> logger)
    {
        _next = next;
        _logger = logger;
    }

    public async Task InvokeAsync(HttpContext context)
    {
        try
        {
            await _next(context);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Unhandled exception occurred");
            await HandleExceptionAsync(context, ex);
        }
    }

    private static Task HandleExceptionAsync(HttpContext context, Exception exception)
    {
        context.Response.ContentType = "application/json";

        var response = exception switch
        {
            AuthenticationException => new { status = StatusCodes.Status401Unauthorized, message = exception.Message },
            UnauthorizedException => new { status = StatusCodes.Status401Unauthorized, message = exception.Message },
            NotFoundException => new { status = StatusCodes.Status404NotFound, message = exception.Message },
            ValidationException => new { status = StatusCodes.Status400BadRequest, message = exception.Message },
            _ => new { status = StatusCodes.Status500InternalServerError, message = "An unexpected error occurred" }
        };

        context.Response.StatusCode = (int)response.status;

        return context.Response.WriteAsJsonAsync(response);
    }
}
