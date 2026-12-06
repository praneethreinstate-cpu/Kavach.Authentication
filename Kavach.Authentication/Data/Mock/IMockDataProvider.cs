using System.Text.Json;
using Kavach.Authentication.Entities;

namespace Kavach.Authentication.Data.Mock;

public interface IMockDataProvider
{
    Task<List<User>> GetMockUsersAsync();
    Task<List<Role>> GetMockRolesAsync();
    Task<List<Permission>> GetMockPermissionsAsync();
}

public class JsonMockDataProvider : IMockDataProvider
{
    private readonly string _usersFilePath;
    private readonly string _rolesFilePath;
    private readonly string _permissionsFilePath;
    private readonly ILogger<JsonMockDataProvider> _logger;

    public JsonMockDataProvider(IConfiguration configuration, ILogger<JsonMockDataProvider> logger)
    {
        _logger = logger;
        var basePath = AppContext.BaseDirectory;

        _usersFilePath = Path.Combine(basePath, "Data", "Mock", "users.json");
        _rolesFilePath = Path.Combine(basePath, "Data", "Mock", "roles.json");
        _permissionsFilePath = Path.Combine(basePath, "Data", "Mock", "permissions.json");
    }

    public async Task<List<User>> GetMockUsersAsync()
    {
        try
        {
            if (!File.Exists(_usersFilePath))
            {
                _logger.LogWarning("Mock users file not found at {Path}", _usersFilePath);
                return new List<User>();
            }

            var json = await File.ReadAllTextAsync(_usersFilePath);
            return JsonSerializer.Deserialize<List<User>>(json) ?? new List<User>();
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error reading mock users from {Path}", _usersFilePath);
            return new List<User>();
        }
    }

    public async Task<List<Role>> GetMockRolesAsync()
    {
        try
        {
            if (!File.Exists(_rolesFilePath))
            {
                _logger.LogWarning("Mock roles file not found at {Path}", _rolesFilePath);
                return new List<Role>();
            }

            var json = await File.ReadAllTextAsync(_rolesFilePath);
            return JsonSerializer.Deserialize<List<Role>>(json) ?? new List<Role>();
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error reading mock roles from {Path}", _rolesFilePath);
            return new List<Role>();
        }
    }

    public async Task<List<Permission>> GetMockPermissionsAsync()
    {
        try
        {
            if (!File.Exists(_permissionsFilePath))
            {
                _logger.LogWarning("Mock permissions file not found at {Path}", _permissionsFilePath);
                return new List<Permission>();
            }

            var json = await File.ReadAllTextAsync(_permissionsFilePath);
            return JsonSerializer.Deserialize<List<Permission>>(json) ?? new List<Permission>();
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error reading mock permissions from {Path}", _permissionsFilePath);
            return new List<Permission>();
        }
    }
}
