namespace Kavach.Authentication.DTOs.Auth;

public class RevokeTokenRequest
{
    public string RefreshToken { get; set; } = string.Empty;
}

public class RevokeTokenResponse
{
    public bool Success { get; set; }
    public string Message { get; set; } = string.Empty;
}
