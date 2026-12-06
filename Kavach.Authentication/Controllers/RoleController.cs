using Microsoft.AspNetCore.Mvc;
using Kavach.Authentication.DTOs.Role;
using Kavach.Authentication.DTOs.Common;
using Kavach.Authentication.Repositories.Interfaces;
using Kavach.Authentication.Exceptions;

namespace Kavach.Authentication.Controllers;

[ApiController]
[Route("api/[controller]")]
public class RoleController : ControllerBase
{
    private readonly IRoleRepository _roleRepository;
    private readonly IPermissionRepository _permissionRepository;
    private readonly ILogger<RoleController> _logger;

    public RoleController(
        IRoleRepository roleRepository,
        IPermissionRepository permissionRepository,
        ILogger<RoleController> logger)
    {
        _roleRepository = roleRepository;
        _permissionRepository = permissionRepository;
        _logger = logger;
    }

    /// <summary>
    /// Get all roles
    /// </summary>
    [HttpGet]
    public async Task<ActionResult<ApiResponse<List<RoleDto>>>> GetAllRoles()
    {
        try
        {
            var roles = await _roleRepository.GetAllAsync();
            var roleDtos = roles.Select(r => new RoleDto
            {
                Id = r.Id,
                Name = r.Name,
                Description = r.Description,
                IsActive = r.IsActive,
                Permissions = r.RolePermissions.Select(rp => rp.Permission.Name).ToList()
            }).ToList();

            return Ok(ApiResponse<List<RoleDto>>.SuccessResponse(roleDtos, "Roles retrieved successfully"));
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error retrieving roles");
            return StatusCode(500, ApiResponse<List<RoleDto>>.ErrorResponse("An error occurred"));
        }
    }

    /// <summary>
    /// Get role by id
    /// </summary>
    [HttpGet("{id}")]
    public async Task<ActionResult<ApiResponse<RoleDto>>> GetRoleById(int id)
    {
        try
        {
            var role = await _roleRepository.GetByIdAsync(id);
            if (role == null)
                return NotFound(ApiResponse<RoleDto>.ErrorResponse("Role not found"));

            var roleDto = new RoleDto
            {
                Id = role.Id,
                Name = role.Name,
                Description = role.Description,
                IsActive = role.IsActive,
                Permissions = role.RolePermissions.Select(rp => rp.Permission.Name).ToList()
            };

            return Ok(ApiResponse<RoleDto>.SuccessResponse(roleDto, "Role retrieved successfully"));
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error retrieving role");
            return StatusCode(500, ApiResponse<RoleDto>.ErrorResponse("An error occurred"));
        }
    }

    /// <summary>
    /// Create new role
    /// </summary>
    [HttpPost]
    public async Task<ActionResult<ApiResponse<RoleDto>>> CreateRole([FromBody] CreateRoleRequest request)
    {
        try
        {
            if (string.IsNullOrWhiteSpace(request.Name))
                return BadRequest(ApiResponse<RoleDto>.ErrorResponse("Role name is required"));

            var existingRole = await _roleRepository.GetByNameAsync(request.Name);
            if (existingRole != null)
                return BadRequest(ApiResponse<RoleDto>.ErrorResponse("Role already exists"));

            var role = new Entities.Role
            {
                Name = request.Name,
                Description = request.Description,
                IsActive = true,
                CreatedAt = DateTime.UtcNow
            };

            var createdRole = await _roleRepository.CreateAsync(role);

            var roleDto = new RoleDto
            {
                Id = createdRole.Id,
                Name = createdRole.Name,
                Description = createdRole.Description,
                IsActive = createdRole.IsActive,
                Permissions = new List<string>()
            };

            var response = new RoleResponse
            {
                Success = true,
                Message = "Role created successfully",
                Role = roleDto
            };

            return CreatedAtAction(nameof(GetRoleById), new { id = createdRole.Id }, 
                ApiResponse<RoleDto>.SuccessResponse(roleDto, "Role created successfully"));
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error creating role");
            return StatusCode(500, ApiResponse<RoleDto>.ErrorResponse("An error occurred"));
        }
    }

    /// <summary>
    /// Update role
    /// </summary>
    [HttpPut("{id}")]
    public async Task<ActionResult<ApiResponse<RoleDto>>> UpdateRole(int id, [FromBody] UpdateRoleRequest request)
    {
        try
        {
            var role = await _roleRepository.GetByIdAsync(id);
            if (role == null)
                return NotFound(ApiResponse<RoleDto>.ErrorResponse("Role not found"));

            role.Name = request.Name;
            role.Description = request.Description;

            await _roleRepository.UpdateAsync(role);

            var roleDto = new RoleDto
            {
                Id = role.Id,
                Name = role.Name,
                Description = role.Description,
                IsActive = role.IsActive,
                Permissions = role.RolePermissions.Select(rp => rp.Permission.Name).ToList()
            };

            return Ok(ApiResponse<RoleDto>.SuccessResponse(roleDto, "Role updated successfully"));
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error updating role");
            return StatusCode(500, ApiResponse<RoleDto>.ErrorResponse("An error occurred"));
        }
    }

    /// <summary>
    /// Delete role
    /// </summary>
    [HttpDelete("{id}")]
    public async Task<ActionResult<ApiResponse<string>>> DeleteRole(int id)
    {
        try
        {
            var success = await _roleRepository.DeleteAsync(id);
            if (!success)
                return NotFound(ApiResponse<string>.ErrorResponse("Role not found"));

            return Ok(ApiResponse<string>.SuccessResponse("", "Role deleted successfully"));
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error deleting role");
            return StatusCode(500, ApiResponse<string>.ErrorResponse("An error occurred"));
        }
    }
}
