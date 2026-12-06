using Microsoft.AspNetCore.Mvc;
using Kavach.Authentication.DTOs.Permission;
using Kavach.Authentication.DTOs.Common;
using Kavach.Authentication.Repositories.Interfaces;
using Kavach.Authentication.Entities;

namespace Kavach.Authentication.Controllers;

[ApiController]
[Route("api/[controller]")]
public class PermissionController : ControllerBase
{
    private readonly IPermissionRepository _permissionRepository;
    private readonly ILogger<PermissionController> _logger;

    public PermissionController(
        IPermissionRepository permissionRepository,
        ILogger<PermissionController> logger)
    {
        _permissionRepository = permissionRepository;
        _logger = logger;
    }

    /// <summary>
    /// Get all permissions
    /// </summary>
    [HttpGet]
    public async Task<ActionResult<ApiResponse<List<PermissionDto>>>> GetAllPermissions()
    {
        try
        {
            var permissions = await _permissionRepository.GetAllAsync();
            var permissionDtos = permissions.Select(p => new PermissionDto
            {
                Id = p.Id,
                Name = p.Name,
                Description = p.Description,
                IsActive = p.IsActive
            }).ToList();

            return Ok(ApiResponse<List<PermissionDto>>.SuccessResponse(permissionDtos, "Permissions retrieved successfully"));
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error retrieving permissions");
            return StatusCode(500, ApiResponse<List<PermissionDto>>.ErrorResponse("An error occurred"));
        }
    }

    /// <summary>
    /// Get permission by id
    /// </summary>
    [HttpGet("{id}")]
    public async Task<ActionResult<ApiResponse<PermissionDto>>> GetPermissionById(int id)
    {
        try
        {
            var permission = await _permissionRepository.GetByIdAsync(id);
            if (permission == null)
                return NotFound(ApiResponse<PermissionDto>.ErrorResponse("Permission not found"));

            var permissionDto = new PermissionDto
            {
                Id = permission.Id,
                Name = permission.Name,
                Description = permission.Description,
                IsActive = permission.IsActive
            };

            return Ok(ApiResponse<PermissionDto>.SuccessResponse(permissionDto, "Permission retrieved successfully"));
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error retrieving permission");
            return StatusCode(500, ApiResponse<PermissionDto>.ErrorResponse("An error occurred"));
        }
    }

    /// <summary>
    /// Create new permission
    /// </summary>
    [HttpPost]
    public async Task<ActionResult<ApiResponse<PermissionDto>>> CreatePermission([FromBody] CreatePermissionRequest request)
    {
        try
        {
            if (string.IsNullOrWhiteSpace(request.Name))
                return BadRequest(ApiResponse<PermissionDto>.ErrorResponse("Permission name is required"));

            var existingPermission = await _permissionRepository.GetByNameAsync(request.Name);
            if (existingPermission != null)
                return BadRequest(ApiResponse<PermissionDto>.ErrorResponse("Permission already exists"));

            var permission = new Permission
            {
                Name = request.Name,
                Description = request.Description,
                IsActive = true,
                CreatedAt = DateTime.UtcNow
            };

            var createdPermission = await _permissionRepository.CreateAsync(permission);

            var permissionDto = new PermissionDto
            {
                Id = createdPermission.Id,
                Name = createdPermission.Name,
                Description = createdPermission.Description,
                IsActive = createdPermission.IsActive
            };

            return CreatedAtAction(nameof(GetPermissionById), new { id = createdPermission.Id },
                ApiResponse<PermissionDto>.SuccessResponse(permissionDto, "Permission created successfully"));
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error creating permission");
            return StatusCode(500, ApiResponse<PermissionDto>.ErrorResponse("An error occurred"));
        }
    }

    /// <summary>
    /// Update permission
    /// </summary>
    [HttpPut("{id}")]
    public async Task<ActionResult<ApiResponse<PermissionDto>>> UpdatePermission(int id, [FromBody] UpdatePermissionRequest request)
    {
        try
        {
            var permission = await _permissionRepository.GetByIdAsync(id);
            if (permission == null)
                return NotFound(ApiResponse<PermissionDto>.ErrorResponse("Permission not found"));

            permission.Name = request.Name;
            permission.Description = request.Description;

            await _permissionRepository.UpdateAsync(permission);

            var permissionDto = new PermissionDto
            {
                Id = permission.Id,
                Name = permission.Name,
                Description = permission.Description,
                IsActive = permission.IsActive
            };

            return Ok(ApiResponse<PermissionDto>.SuccessResponse(permissionDto, "Permission updated successfully"));
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error updating permission");
            return StatusCode(500, ApiResponse<PermissionDto>.ErrorResponse("An error occurred"));
        }
    }

    /// <summary>
    /// Delete permission
    /// </summary>
    [HttpDelete("{id}")]
    public async Task<ActionResult<ApiResponse<string>>> DeletePermission(int id)
    {
        try
        {
            var success = await _permissionRepository.DeleteAsync(id);
            if (!success)
                return NotFound(ApiResponse<string>.ErrorResponse("Permission not found"));

            return Ok(ApiResponse<string>.SuccessResponse("", "Permission deleted successfully"));
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error deleting permission");
            return StatusCode(500, ApiResponse<string>.ErrorResponse("An error occurred"));
        }
    }
}
