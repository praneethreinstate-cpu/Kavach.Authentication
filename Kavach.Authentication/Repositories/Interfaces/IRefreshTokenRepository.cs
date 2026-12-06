using Kavach.Authentication.Entities;

namespace Kavach.Authentication.Repositories.Interfaces;

public interface IRefreshTokenRepository
{
    Task<RefreshToken?> GetByTokenAsync(string token);
    Task<RefreshToken?> GetByIdAsync(int id);
    Task<List<RefreshToken>> GetUserTokensAsync(int userId);
    Task<RefreshToken> CreateAsync(RefreshToken refreshToken);
    Task<RefreshToken> UpdateAsync(RefreshToken refreshToken);
    Task<bool> DeleteAsync(int id);
    Task<bool> RevokeAsync(string token);
}
