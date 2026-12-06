using Microsoft.EntityFrameworkCore;
using Kavach.Authentication.Data;
using Kavach.Authentication.Entities;
using Kavach.Authentication.Repositories.Interfaces;

namespace Kavach.Authentication.Repositories.Implementations;

public class UserRepository : IUserRepository
{
    private readonly AuthenticationDbContext _context;

    public UserRepository(AuthenticationDbContext context)
    {
        _context = context;
    }

    public async Task<User?> GetByIdAsync(int id)
    {
        return await _context.Users
            .Include(u => u.UserRoles)
            .ThenInclude(ur => ur.Role)
            .FirstOrDefaultAsync(u => u.Id == id);
    }

    public async Task<User?> GetByUsernameAsync(string username)
    {
        return await _context.Users
            .Include(u => u.UserRoles)
            .ThenInclude(ur => ur.Role)
            .FirstOrDefaultAsync(u => u.Username == username);
    }

    public async Task<User?> GetByEmailAsync(string email)
    {
        return await _context.Users
            .Include(u => u.UserRoles)
            .ThenInclude(ur => ur.Role)
            .FirstOrDefaultAsync(u => u.Email == email);
    }

    public async Task<List<User>> GetAllAsync()
    {
        return await _context.Users
            .Include(u => u.UserRoles)
            .ThenInclude(ur => ur.Role)
            .ToListAsync();
    }

    public async Task<User> CreateAsync(User user)
    {
        user.CreatedAt = DateTime.UtcNow;
        _context.Users.Add(user);
        await _context.SaveChangesAsync();
        return user;
    }

    public async Task<User> UpdateAsync(User user)
    {
        user.UpdatedAt = DateTime.UtcNow;
        _context.Users.Update(user);
        await _context.SaveChangesAsync();
        return user;
    }

    public async Task<bool> DeleteAsync(int id)
    {
        var user = await _context.Users.FindAsync(id);
        if (user == null)
            return false;

        _context.Users.Remove(user);
        await _context.SaveChangesAsync();
        return true;
    }

    public async Task<bool> ExistsAsync(int id)
    {
        return await _context.Users.AnyAsync(u => u.Id == id);
    }

    public async Task AssignRoleAsync(int userId, int roleId)
    {
        var userExists = await _context.Users
            .AnyAsync(u => u.Id == userId);

        if (!userExists)
            throw new InvalidOperationException("User not found.");

        var roleExists = await _context.Roles
            .AnyAsync(r => r.Id == roleId);

        if (!roleExists)
            throw new InvalidOperationException("Role not found.");

        // Prevent duplicate role assignment
        var alreadyAssigned = await _context.UserRoles
            .AnyAsync(ur =>
                ur.UserId == userId &&
                ur.RoleId == roleId);

        if (alreadyAssigned)
            return;

        var userRole = new UserRole
        {
            UserId = userId,
            RoleId = roleId,
            AssignedAt = DateTime.UtcNow
        };

        _context.UserRoles.Add(userRole);

        await _context.SaveChangesAsync();
    }
}
