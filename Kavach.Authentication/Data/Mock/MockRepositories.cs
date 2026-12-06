using Kavach.Authentication.Entities;
using Kavach.Authentication.Repositories.Interfaces;

namespace Kavach.Authentication.Data.Mock;

public class MockUserRepository : IUserRepository
{
    private readonly IMockDataProvider _mockDataProvider;
    private List<User>? _users;

    public MockUserRepository(IMockDataProvider mockDataProvider)
    {
        _mockDataProvider = mockDataProvider;
    }

    private async Task<List<User>> LoadUsersAsync()
    {
        _users ??= await _mockDataProvider.GetMockUsersAsync();
        return _users;
    }

    public async Task<User?> GetByIdAsync(int id)
    {
        var users = await LoadUsersAsync();
        return users.FirstOrDefault(u => u.Id == id);
    }

    public async Task<User?> GetByUsernameAsync(string username)
    {
        var users = await LoadUsersAsync();
        return users.FirstOrDefault(u => u.Username == username);
    }

    public async Task<User?> GetByEmailAsync(string email)
    {
        var users = await LoadUsersAsync();
        return users.FirstOrDefault(u => u.Email == email);
    }

    public async Task<List<User>> GetAllAsync()
    {
        return await LoadUsersAsync();
    }

    public async Task<User> CreateAsync(User user)
    {
        var users = await LoadUsersAsync();
        user.Id = users.Count > 0 ? users.Max(u => u.Id) + 1 : 1;
        user.CreatedAt = DateTime.UtcNow;
        users.Add(user);
        return user;
    }

    public async Task<User> UpdateAsync(User user)
    {
        var users = await LoadUsersAsync();
        var existingUser = users.FirstOrDefault(u => u.Id == user.Id);
        if (existingUser != null)
        {
            user.UpdatedAt = DateTime.UtcNow;
            var index = users.IndexOf(existingUser);
            users[index] = user;
        }
        return user;
    }

    public async Task<bool> DeleteAsync(int id)
    {
        var users = await LoadUsersAsync();
        var user = users.FirstOrDefault(u => u.Id == id);
        if (user != null)
        {
            users.Remove(user);
            return true;
        }
        return false;
    }

    public async Task<bool> ExistsAsync(int id)
    {
        var users = await LoadUsersAsync();
        return users.Any(u => u.Id == id);
    }

    public async Task AssignRoleAsync(int userId, int roleId)
    {
        var users = await LoadUsersAsync();

        var user = users.FirstOrDefault(u => u.Id == userId);

        if (user == null)
            throw new InvalidOperationException("User not found.");

        var alreadyAssigned = user.UserRoles
            .Any(ur => ur.RoleId == roleId);

        if (alreadyAssigned)
            return;

        user.UserRoles.Add(new UserRole
        {
            UserId = userId,
            RoleId = roleId,
            AssignedAt = DateTime.UtcNow,
            User = user
        });
    }
}

public class MockRoleRepository : IRoleRepository
{
    private readonly IMockDataProvider _mockDataProvider;
    private List<Role>? _roles;

    public MockRoleRepository(IMockDataProvider mockDataProvider)
    {
        _mockDataProvider = mockDataProvider;
    }

    private async Task<List<Role>> LoadRolesAsync()
    {
        _roles ??= await _mockDataProvider.GetMockRolesAsync();
        return _roles;
    }

    public async Task<Role?> GetByIdAsync(int id)
    {
        var roles = await LoadRolesAsync();
        return roles.FirstOrDefault(r => r.Id == id);
    }

    public async Task<Role?> GetByNameAsync(string name)
    {
        var roles = await LoadRolesAsync();
        return roles.FirstOrDefault(r => r.Name == name);
    }

    public async Task<List<Role>> GetAllAsync()
    {
        return await LoadRolesAsync();
    }

    public async Task<Role> CreateAsync(Role role)
    {
        var roles = await LoadRolesAsync();
        role.Id = roles.Count > 0 ? roles.Max(r => r.Id) + 1 : 1;
        role.CreatedAt = DateTime.UtcNow;
        roles.Add(role);
        return role;
    }

    public async Task<Role> UpdateAsync(Role role)
    {
        var roles = await LoadRolesAsync();
        var existingRole = roles.FirstOrDefault(r => r.Id == role.Id);
        if (existingRole != null)
        {
            role.UpdatedAt = DateTime.UtcNow;
            var index = roles.IndexOf(existingRole);
            roles[index] = role;
        }
        return role;
    }

    public async Task<bool> DeleteAsync(int id)
    {
        var roles = await LoadRolesAsync();
        var role = roles.FirstOrDefault(r => r.Id == id);
        if (role != null)
        {
            roles.Remove(role);
            return true;
        }
        return false;
    }

    public async Task<bool> ExistsAsync(int id)
    {
        var roles = await LoadRolesAsync();
        return roles.Any(r => r.Id == id);
    }

    public async Task<List<Role>> GetUserRolesAsync(int userId)
    {
        // For mock, we'll return a default set of roles
        var roles = await LoadRolesAsync();
        return roles.Where(r => r.Id <= 2).ToList(); // Return first 2 roles for demo
    }
}

public class MockPermissionRepository : IPermissionRepository
{
    private readonly IMockDataProvider _mockDataProvider;
    private List<Permission>? _permissions;

    public MockPermissionRepository(IMockDataProvider mockDataProvider)
    {
        _mockDataProvider = mockDataProvider;
    }

    private async Task<List<Permission>> LoadPermissionsAsync()
    {
        _permissions ??= await _mockDataProvider.GetMockPermissionsAsync();
        return _permissions;
    }

    public async Task<Permission?> GetByIdAsync(int id)
    {
        var permissions = await LoadPermissionsAsync();
        return permissions.FirstOrDefault(p => p.Id == id);
    }

    public async Task<Permission?> GetByNameAsync(string name)
    {
        var permissions = await LoadPermissionsAsync();
        return permissions.FirstOrDefault(p => p.Name == name);
    }

    public async Task<List<Permission>> GetAllAsync()
    {
        return await LoadPermissionsAsync();
    }

    public async Task<Permission> CreateAsync(Permission permission)
    {
        var permissions = await LoadPermissionsAsync();
        permission.Id = permissions.Count > 0 ? permissions.Max(p => p.Id) + 1 : 1;
        permission.CreatedAt = DateTime.UtcNow;
        permissions.Add(permission);
        return permission;
    }

    public async Task<Permission> UpdateAsync(Permission permission)
    {
        var permissions = await LoadPermissionsAsync();
        var existingPermission = permissions.FirstOrDefault(p => p.Id == permission.Id);
        if (existingPermission != null)
        {
            permission.UpdatedAt = DateTime.UtcNow;
            var index = permissions.IndexOf(existingPermission);
            permissions[index] = permission;
        }
        return permission;
    }

    public async Task<bool> DeleteAsync(int id)
    {
        var permissions = await LoadPermissionsAsync();
        var permission = permissions.FirstOrDefault(p => p.Id == id);
        if (permission != null)
        {
            permissions.Remove(permission);
            return true;
        }
        return false;
    }

    public async Task<bool> ExistsAsync(int id)
    {
        var permissions = await LoadPermissionsAsync();
        return permissions.Any(p => p.Id == id);
    }

    public async Task<List<Permission>> GetRolePermissionsAsync(int roleId)
    {
        // For mock, return first N permissions for demo
        var permissions = await LoadPermissionsAsync();
        return permissions.Take(3).ToList();
    }
}

public class MockRefreshTokenRepository : IRefreshTokenRepository
{
    private readonly List<RefreshToken> _tokens = new();

    public Task<RefreshToken?> GetByTokenAsync(string token)
    {
        return Task.FromResult(_tokens.FirstOrDefault(t => t.Token == token));
    }

    public Task<RefreshToken?> GetByIdAsync(int id)
    {
        return Task.FromResult(_tokens.FirstOrDefault(t => t.Id == id));
    }

    public Task<List<RefreshToken>> GetUserTokensAsync(int userId)
    {
        return Task.FromResult(_tokens.Where(t => t.UserId == userId && !t.IsRevoked).ToList());
    }

    public Task<RefreshToken> CreateAsync(RefreshToken refreshToken)
    {
        refreshToken.Id = _tokens.Count > 0 ? _tokens.Max(t => t.Id) + 1 : 1;
        refreshToken.CreatedAt = DateTime.UtcNow;
        _tokens.Add(refreshToken);
        return Task.FromResult(refreshToken);
    }

    public Task<RefreshToken> UpdateAsync(RefreshToken refreshToken)
    {
        var existing = _tokens.FirstOrDefault(t => t.Id == refreshToken.Id);
        if (existing != null)
        {
            var index = _tokens.IndexOf(existing);
            _tokens[index] = refreshToken;
        }
        return Task.FromResult(refreshToken);
    }

    public Task<bool> DeleteAsync(int id)
    {
        var token = _tokens.FirstOrDefault(t => t.Id == id);
        if (token != null)
        {
            _tokens.Remove(token);
            return Task.FromResult(true);
        }
        return Task.FromResult(false);
    }

    public Task<bool> RevokeAsync(string token)
    {
        var refreshToken = _tokens.FirstOrDefault(t => t.Token == token);
        if (refreshToken != null)
        {
            refreshToken.IsRevoked = true;
            refreshToken.RevokedAt = DateTime.UtcNow;
            return Task.FromResult(true);
        }
        return Task.FromResult(false);
    }
}
