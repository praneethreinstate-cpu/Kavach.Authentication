using Microsoft.AspNetCore.Mvc;
using Kavach.Authentication.DTOs.User;
using Kavach.Authentication.DTOs.Common;
using Kavach.Authentication.Repositories.Interfaces;
using Kavach.Authentication.Exceptions;
using System.Security.Claims;

namespace Kavach.Authentication.Controllers;

[ApiController]
[Route("api/[controller]")]
public class UserController : ControllerBase
{
    private readonly IUserRepository _userRepository;
    private readonly IRoleRepository _roleRepository;
    private readonly ILogger<UserController> _logger;

    public UserController(
        IUserRepository userRepository,
        IRoleRepository roleRepository,
        ILogger<UserController> logger)
    {
        _userRepository = userRepository;
        _roleRepository = roleRepository;
        _logger = logger;
    }

    /// <summary>
    /// Get current user profile
    /// </summary>
    [HttpGet("profile")]
    public async Task<ActionResult<ApiResponse<UserProfileResponse>>> GetProfile()
    {
        try
        {
            var userIdClaim = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
            if (!int.TryParse(userIdClaim, out var userId))
                return Unauthorized(ApiResponse<UserProfileResponse>.ErrorResponse("Invalid token"));

            var user = await _userRepository.GetByIdAsync(userId);
            if (user == null)
                return NotFound(ApiResponse<UserProfileResponse>.ErrorResponse("User not found"));

            var roles = await _roleRepository.GetUserRolesAsync(userId);
            var roleNames = roles.Select(r => r.Name).ToList();

            var response = new UserProfileResponse
            {
                UserId = user.Id,
                Username = user.Username,
                Email = user.Email,
                FirstName = user.FirstName,
                LastName = user.LastName,
                IsActive = user.IsActive,
                CreatedAt = user.CreatedAt,
                UpdatedAt = user.UpdatedAt,
                LastLoginAt = user.LastLoginAt,
                Roles = roleNames
            };

            return Ok(ApiResponse<UserProfileResponse>.SuccessResponse(response, "Profile retrieved successfully"));
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error retrieving user profile");
            return StatusCode(500, ApiResponse<UserProfileResponse>.ErrorResponse("An error occurred"));
        }
    }

    /// <summary>
    /// Update user profile
    /// </summary>
    [HttpPut("profile")]
    public async Task<ActionResult<ApiResponse<UpdateProfileResponse>>> UpdateProfile([FromBody] UpdateProfileRequest request)
    {
        try
        {
            var userIdClaim = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
            if (!int.TryParse(userIdClaim, out var userId))
                return Unauthorized(ApiResponse<UpdateProfileResponse>.ErrorResponse("Invalid token"));

            var user = await _userRepository.GetByIdAsync(userId);
            if (user == null)
                return NotFound(ApiResponse<UpdateProfileResponse>.ErrorResponse("User not found"));

            user.FirstName = request.FirstName;
            user.LastName = request.LastName;
            user.Email = request.Email;

            await _userRepository.UpdateAsync(user);

            var roles = await _roleRepository.GetUserRolesAsync(userId);
            var roleNames = roles.Select(r => r.Name).ToList();

            var userProfile = new UserProfileResponse
            {
                UserId = user.Id,
                Username = user.Username,
                Email = user.Email,
                FirstName = user.FirstName,
                LastName = user.LastName,
                IsActive = user.IsActive,
                CreatedAt = user.CreatedAt,
                UpdatedAt = user.UpdatedAt,
                LastLoginAt = user.LastLoginAt,
                Roles = roleNames
            };

            var response = new UpdateProfileResponse
            {
                Success = true,
                Message = "Profile updated successfully",
                User = userProfile
            };

            return Ok(ApiResponse<UpdateProfileResponse>.SuccessResponse(response));
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error updating user profile");
            return StatusCode(500, ApiResponse<UpdateProfileResponse>.ErrorResponse("An error occurred"));
        }
    }
}
