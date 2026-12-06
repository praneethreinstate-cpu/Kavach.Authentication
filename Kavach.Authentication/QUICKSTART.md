# Quick Start Guide - Kavach Authentication

## ⚡ 5-Minute Setup

### Step 1: Run with Mock Environment (Recommended for Testing)
```powershell
# Navigate to project
cd Kavach.Authentication

# Run with mock profile (no database needed!)
dotnet run --launch-profile mock
```

**Output:**
```
info: Microsoft.AspNetCore.Hosting.Diagnostics[1]
	  Request starting HTTP/1.1 POST https://localhost:7220/api/auth/login
```

### Step 2: Get Access Token
Open Postman or terminal and run:

```bash
curl -X POST https://localhost:7220/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"password"}'
```

**Response:**
```json
{
  "success": true,
  "data": {
	"accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
	"refreshToken": "bXkgcmVmcmVzaF90b2tlbg==",
	...
  }
}
```

### Step 3: Use Token to Access Protected Endpoints
```bash
curl -X GET https://localhost:7220/api/user/profile \
  -H "Authorization: Bearer {YOUR_ACCESS_TOKEN}"
```

**Done!** ✅

---

## 🔐 Available Mock Users

```
Username: admin     | Password: password | Role: Admin
Username: user      | Password: password | Role: User  
Username: developer | Password: password | Role: Developer
```

---

## 📋 Key Endpoints

### No Authentication Required
- `POST /api/auth/login` - Login
- `POST /api/auth/register` - Register new user
- `POST /api/auth/refresh` - Refresh token
- `POST /api/auth/validate` - Validate token
- `POST /api/auth/revoke` - Revoke token

### Requires Authentication (Bearer Token)
- `GET /api/user/profile` - Get your profile
- `PUT /api/user/profile` - Update your profile
- `GET /api/role` - List all roles
- `POST /api/role` - Create role
- `GET /api/permission` - List permissions
- `POST /api/permission` - Create permission

---

## 🚀 Environment Options

### Mock (Recommended for Testing)
```powershell
dotnet run --launch-profile mock
# Port: https://localhost:7220
# Data: JSON files (no database)
```

### Development
```powershell
dotnet run --launch-profile https
# Port: https://localhost:7219
# Data: Local SQL Server database
# Note: Requires database setup
```

### QA
```powershell
$env:ASPNETCORE_ENVIRONMENT="QA"
dotnet run
# Uses QA server configuration
```

### Production
```powershell
$env:ASPNETCORE_ENVIRONMENT="Production"
dotnet run
# Uses production configuration
```

---

## 🔧 Common Tasks

### Login and Get Token
```powershell
# PowerShell
$response = Invoke-RestMethod -Uri "https://localhost:7220/api/auth/login" `
  -Method POST `
  -Headers @{"Content-Type"="application/json"} `
  -Body (@{"username"="admin"; "password"="password"} | ConvertTo-Json) `
  -SkipCertificateCheck

$token = $response.data.accessToken
Write-Host "Token: $token"
```

### Call Protected Endpoint
```powershell
Invoke-RestMethod -Uri "https://localhost:7220/api/user/profile" `
  -Method GET `
  -Headers @{"Authorization"="Bearer $token"} `
  -SkipCertificateCheck | ConvertTo-Json
```

### Create New Role
```powershell
$role = @{
	name = "Editor"
	description = "Editor role"
	permissionIds = @(1, 2)
} | ConvertTo-Json

Invoke-RestMethod -Uri "https://localhost:7220/api/role" `
  -Method POST `
  -Headers @{
	"Authorization"="Bearer $token"
	"Content-Type"="application/json"
  } `
  -Body $role `
  -SkipCertificateCheck | ConvertTo-Json
```

---

## 📚 Architecture Overview

```
Kavach.Authentication
├── Controllers/           ← HTTP endpoints
├── Services/              ← Business logic (IAuthenticationService)
├── Repositories/          ← Data access layer
│   ├── Interfaces/
│   └── Implementations/
│       └── Mock/          ← JSON-based for testing
├── Entities/              ← Domain models
├── DTOs/                  ← Request/Response contracts
├── Data/                  ← Database context (EF Core)
└── Configuration/         ← Settings
```

**Key Pattern:** Repository + Service Pattern with Dependency Injection

---

## 🗄️ Database Setup (For Development Environment)

### Create Database
```powershell
# Using EF Core CLI
dotnet ef database update --context AuthenticationDbContext
```

**Connection String** (appsettings.Development.json):
```json
{
  "ConnectionStrings": {
	"DefaultConnection": "Server=(local);Database=KavachAuthenticationDev;Trusted_Connection=true;TrustServerCertificate=true;"
  }
}
```

---

## 🛡️ Security Features

✅ **JWT Authentication**
- HS256 signing
- Issuer & Audience validation
- 15-minute access token expiration

✅ **Password Security**
- SHA256 hashing
- Never stored in plaintext

✅ **Token Management**
- Refresh token rotation
- Token revocation support
- 7-day refresh token expiration

✅ **Role-Based Access Control**
- Role assignment to users
- Permission assignment to roles
- Hierarchical permission system

---

## 🐛 Troubleshooting

### "HTTPS certificate error"
**Solution:** Use `-SkipCertificateCheck` in PowerShell or disable HTTPS verification in Postman

### "Invalid token or expired"
**Solution:** Tokens expire after 15 minutes. Use refresh endpoint to get new token

### "User not found"
**Solution:** In Mock environment, only pre-defined users exist:
- Register new user via `/api/auth/register`
- Or use existing: admin, user, developer

### "Database connection failed"
**Solution:** Ensure you're not using Mock environment for database features
- Use `dotnet run --launch-profile https` for Development with SQL Server

---

## 📖 Full Documentation

For complete documentation, see:
- **README.md** - Full API documentation & architecture
- **TESTING_GUIDE.md** - Comprehensive testing scenarios
- **API_ENDPOINTS.bat** - Quick endpoint reference

---

## 🎯 Next Steps

1. ✅ Run `dotnet run --launch-profile mock`
2. ✅ Login with username: `admin`, password: `password`
3. ✅ Save the access token
4. ✅ Test protected endpoints
5. ✅ Create new roles and permissions
6. ✅ Check TESTING_GUIDE.md for more scenarios

---

**Happy testing!** 🚀
