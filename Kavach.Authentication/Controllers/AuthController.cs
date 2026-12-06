using Microsoft.AspNetCore.Mvc;
using Kavach.Authentication.DTOs.Auth;
using Kavach.Authentication.DTOs.Common;
using Kavach.Authentication.Services;
using Kavach.Authentication.Exceptions;

namespace Kavach.Authentication.Controllers;

[ApiController]
[Route("api/[controller]")]
public class AuthController : ControllerBase
{
    private readonly IAuthenticationService _authenticationService;
    private readonly ILogger<AuthController> _logger;

    public AuthController(IAuthenticationService authenticationService, ILogger<AuthController> logger)
    {
        _authenticationService = authenticationService;
        _logger = logger;
    }

    /// <summary>
    /// User login endpoint
    /// </summary>
    [HttpPost("login")]
    public async Task<ActionResult<ApiResponse<LoginResponse>>> Login([FromBody] LoginRequest request)
    {
        try
        {
            var result = await _authenticationService.LoginAsync(request);           
            return Ok(ApiResponse<LoginResponse>.SuccessResponse(result, "Login successful"));
        }
        catch (AuthenticationException ex)
        {
            _logger.LogWarning(ex, "Authentication failed");
            return Unauthorized(ApiResponse<LoginResponse>.ErrorResponse(ex.Message));
        }
        catch (ValidationException ex)
        {
            _logger.LogWarning(ex, "Validation error");
            return BadRequest(ApiResponse<LoginResponse>.ErrorResponse(ex.Message, ex.Errors));
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Login error");
            return StatusCode(500, ApiResponse<LoginResponse>.ErrorResponse("An error occurred during login"));
        }
    }

    /// <summary>
    /// User registration endpoint
    /// </summary>
    [HttpPost("register")]
    public async Task<ActionResult<ApiResponse<RegisterResponse>>> Register([FromBody] RegisterRequest request)
    {
        try
        {
            var result = await _authenticationService.RegisterAsync(request);
            return Ok(ApiResponse<RegisterResponse>.SuccessResponse(result, "Registration successful"));
        }
        catch (ValidationException ex)
        {
            _logger.LogWarning(ex, "Validation error");
            return BadRequest(ApiResponse<RegisterResponse>.ErrorResponse(ex.Message, ex.Errors));
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Registration error");
            return StatusCode(500, ApiResponse<RegisterResponse>.ErrorResponse("An error occurred during registration"));
        }
    }

    /// <summary>
    /// Refresh access token endpoint
    /// </summary>
    [HttpPost("refresh")]
    public async Task<ActionResult<ApiResponse<RefreshTokenResponse>>> RefreshToken([FromBody] RefreshTokenRequest request)
    {
        try
        {
            var result = await _authenticationService.RefreshTokenAsync(request);
            return Ok(ApiResponse<RefreshTokenResponse>.SuccessResponse(result, "Token refreshed successfully"));
        }
        catch (UnauthorizedException ex)
        {
            _logger.LogWarning(ex, "Unauthorized");
            return Unauthorized(ApiResponse<RefreshTokenResponse>.ErrorResponse(ex.Message));
        }
        catch (ValidationException ex)
        {
            _logger.LogWarning(ex, "Validation error");
            return BadRequest(ApiResponse<RefreshTokenResponse>.ErrorResponse(ex.Message, ex.Errors));
        }
        catch (NotFoundException ex)
        {
            _logger.LogWarning(ex, "Not found");
            return NotFound(ApiResponse<RefreshTokenResponse>.ErrorResponse(ex.Message));
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Token refresh error");
            return StatusCode(500, ApiResponse<RefreshTokenResponse>.ErrorResponse("An error occurred while refreshing token"));
        }
    }

    /// <summary>
    /// Validate token endpoint
    /// </summary>
    [HttpPost("validate")]
    public async Task<ActionResult<ApiResponse<ValidateTokenResponse>>> ValidateToken([FromBody] ValidateTokenRequest request)
    {
        try
        {
            var result = await _authenticationService.ValidateTokenAsync(request);
            if (result.IsValid)
                return Ok(ApiResponse<ValidateTokenResponse>.SuccessResponse(result, "Token is valid"));
            else
                return Unauthorized(ApiResponse<ValidateTokenResponse>.ErrorResponse(result.Message ?? "Invalid token"));
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Token validation error");
            return StatusCode(500, ApiResponse<ValidateTokenResponse>.ErrorResponse("An error occurred during token validation"));
        }
    }

    /// <summary>
    /// Revoke refresh token endpoint
    /// </summary>
    [HttpPost("revoke")]
    public async Task<ActionResult<ApiResponse<RevokeTokenResponse>>> RevokeToken([FromBody] RevokeTokenRequest request)
    {
        try
        {
            var result = await _authenticationService.RevokeTokenAsync(request);
            if (result.Success)
                return Ok(ApiResponse<RevokeTokenResponse>.SuccessResponse(result, result.Message));
            else
                return BadRequest(ApiResponse<RevokeTokenResponse>.ErrorResponse(result.Message));
        }
        catch (ValidationException ex)
        {
            _logger.LogWarning(ex, "Validation error");
            return BadRequest(ApiResponse<RevokeTokenResponse>.ErrorResponse(ex.Message, ex.Errors));
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Token revocation error");
            return StatusCode(500, ApiResponse<RevokeTokenResponse>.ErrorResponse("An error occurred during token revocation"));
        }
    }
}
