# Kavach Authentication Microservice

A comprehensive authentication microservice built with ASP.NET Core 10.0, featuring JWT-based authentication, role-based access control (RBAC), and permission management.

## 🏗️ Architecture

This project follows a **Repository + Service Pattern** architecture with clean separation of concerns:

```
Kavach.Authentication/
├── Entities/              # Domain models
├── DTOs/                  # Data Transfer Objects
├── Repositories/          # Data access layer
│   ├── Interfaces/
│   └── Implementations/
├── Services/              # Business logic
├── Controllers/           # API endpoints
├── Data/                  # Database context & migrations
│   └── Mock/              # Mock data for testing
├── Configuration/         # App settings & configuration
├── Middleware/            # Custom middleware
├── Exceptions/            # Custom exceptions
└── Utilities/             # Helper methods
```

## 🌍 Environments

The application supports four distinct environments:

### 1. **Mock Environment**
- Uses JSON files for data storage (no database required)
- Perfect for testing and development without database setup
- Pre-loaded with sample users, roles, and permissions
- **Launch with**: `dotnet run --launch-profile mock`

### 2. **Development Environment**
- Uses local SQL Server database
- Full debug logging
- Database: `KavachAuthenticationDev`
- **Launch with**: `dotnet run --launch-profile https`

### 3. **QA Environment**
- Uses QA server database
- Production-like configuration
- Database: `KavachAuthenticationQA`
- **Launch with**: Set `ASPNETCORE_ENVIRONMENT=QA` before running

### 4. **Production Environment**
- Uses production database
- Minimal logging
- Requires secure secret keys
- Database: `KavachAuthenticationProd`
- **Launch with**: Set `ASPNETCORE_ENVIRONMENT=Production` before running

## 🔐 Authentication & Authorization

### JWT Token Flow
1. User logs in → receives `accessToken` and `refreshToken`
2. Use `accessToken` in Authorization header for protected endpoints
3. When token expires, use `refreshToken` to get new tokens
4. `accessToken` valid for 15 minutes
5. `refreshToken` valid for 7 days

### Authorization
- Role-based access control (RBAC)
- Permissions assigned to roles
- Users assigned to roles
- API validates token claims including roles and permissions

## 📋 Core Entities

### User
- Username, Email, Password (hashed)
- First Name, Last Name
- Active/Inactive status
- Last login timestamp
- Associated Roles

### Role
- Name, Description
- Associated Permissions
- Active/Inactive status

### Permission
- Name, Description
- Active/Inactive status

### RefreshToken
- Token value
- Expiry date
- Revocation status
- Associated User

## 🛣️ API Endpoints

### Authentication Endpoints

#### 1. Login
```http
POST /api/auth/login
Content-Type: application/json

{
  "username": "admin",
  "password": "password"
}

Response (200 OK):
{
  "success": true,
  "message": "Login successful",
  "data": {
	"userId": 1,
	"username": "admin",
	"email": "admin@kavach.com",
	"firstName": "Admin",
	"lastName": "User",
	"accessToken": "eyJhbGc...",
	"refreshToken": "bXkgcmVmcmVzaF90...",
	"accessTokenExpiresAt": "2024-01-20T15:30:00Z",
	"roles": ["Admin"]
  }
}
```

#### 2. Register
```http
POST /api/auth/register
Content-Type: application/json

{
  "username": "newuser",
  "email": "newuser@example.com",
  "password": "password123",
  "firstName": "John",
  "lastName": "Doe"
}

Response (200 OK):
{
  "success": true,
  "message": "Registration successful",
  "data": {
	"userId": 4,
	"username": "newuser",
	"email": "newuser@example.com",
	"message": "Registration successful"
  }
}
```

#### 3. Refresh Token
```http
POST /api/auth/refresh
Content-Type: application/json

{
  "refreshToken": "bXkgcmVmcmVzaF90b2tlbg=="
}

Response (200 OK):
{
  "success": true,
  "message": "Token refreshed successfully",
  "data": {
	"accessToken": "eyJhbGc...",
	"refreshToken": "bXkgbmV3IHJlZnJlc2h...",
	"accessTokenExpiresAt": "2024-01-20T15:45:00Z"
  }
}
```

#### 4. Validate Token
```http
POST /api/auth/validate
Content-Type: application/json

{
  "token": "eyJhbGc..."
}

Response (200 OK):
{
  "success": true,
  "message": "Token is valid",
  "data": {
	"isValid": true,
	"userId": 1,
	"username": "admin",
	"roles": ["Admin"],
	"permissions": ["read", "write", "update", "delete", "admin"]
  }
}
```

#### 5. Revoke Token
```http
POST /api/auth/revoke
Content-Type: application/json

{
  "refreshToken": "bXkgcmVmcmVzaF90b2tlbg=="
}

Response (200 OK):
{
  "success": true,
  "message": "Token revoked successfully",
  "data": {
	"success": true,
	"message": "Token revoked successfully"
  }
}
```

### User Endpoints (Requires Authentication)

#### 1. Get User Profile
```http
GET /api/user/profile
Authorization: Bearer {accessToken}

Response (200 OK):
{
  "success": true,
  "message": "Profile retrieved successfully",
  "data": {
	"userId": 1,
	"username": "admin",
	"email": "admin@kavach.com",
	"firstName": "Admin",
	"lastName": "User",
	"isActive": true,
	"createdAt": "2024-01-01T10:00:00Z",
	"updatedAt": "2024-01-15T10:00:00Z",
	"lastLoginAt": "2024-01-20T10:00:00Z",
	"roles": ["Admin"]
  }
}
```

#### 2. Update User Profile
```http
PUT /api/user/profile
Authorization: Bearer {accessToken}
Content-Type: application/json

{
  "firstName": "UpdatedName",
  "lastName": "UpdatedLast",
  "email": "newemail@example.com"
}

Response (200 OK):
{
  "success": true,
  "data": {
	"success": true,
	"message": "Profile updated successfully",
	"user": { ... }
  }
}
```

### Role Endpoints (Requires Authentication)

#### 1. Get All Roles
```http
GET /api/role
Authorization: Bearer {accessToken}

Response (200 OK):
{
  "success": true,
  "message": "Roles retrieved successfully",
  "data": [
	{
	  "id": 1,
	  "name": "Admin",
	  "description": "Administrator role",
	  "isActive": true,
	  "permissions": ["read", "write", "update", "delete", "admin"]
	},
	...
  ]
}
```

#### 2. Get Role by ID
```http
GET /api/role/{id}
Authorization: Bearer {accessToken}

Response (200 OK):
{
  "success": true,
  "message": "Role retrieved successfully",
  "data": { ... }
}
```

#### 3. Create Role
```http
POST /api/role
Authorization: Bearer {accessToken}
Content-Type: application/json

{
  "name": "Editor",
  "description": "Editor role with limited permissions",
  "permissionIds": [1, 2, 3]
}

Response (201 Created):
{
  "success": true,
  "message": "Role created successfully",
  "data": { ... }
}
```

#### 4. Update Role
```http
PUT /api/role/{id}
Authorization: Bearer {accessToken}
Content-Type: application/json

{
  "name": "UpdatedRole",
  "description": "Updated description",
  "permissionIds": [1, 2]
}

Response (200 OK):
{
  "success": true,
  "message": "Role updated successfully",
  "data": { ... }
}
```

#### 5. Delete Role
```http
DELETE /api/role/{id}
Authorization: Bearer {accessToken}

Response (200 OK):
{
  "success": true,
  "message": "Role deleted successfully",
  "data": ""
}
```

### Permission Endpoints (Requires Authentication)

#### 1. Get All Permissions
```http
GET /api/permission
Authorization: Bearer {accessToken}

Response (200 OK):
{
  "success": true,
  "message": "Permissions retrieved successfully",
  "data": [
	{
	  "id": 1,
	  "name": "read",
	  "description": "Permission to read resources",
	  "isActive": true
	},
	...
  ]
}
```

#### 2. Get Permission by ID
```http
GET /api/permission/{id}
Authorization: Bearer {accessToken}

Response (200 OK):
{
  "success": true,
  "message": "Permission retrieved successfully",
  "data": { ... }
}
```

#### 3. Create Permission
```http
POST /api/permission
Authorization: Bearer {accessToken}
Content-Type: application/json

{
  "name": "execute",
  "description": "Permission to execute actions"
}

Response (201 Created):
{
  "success": true,
  "message": "Permission created successfully",
  "data": { ... }
}
```

#### 4. Update Permission
```http
PUT /api/permission/{id}
Authorization: Bearer {accessToken}
Content-Type: application/json

{
  "name": "UpdatedPermission",
  "description": "Updated description"
}

Response (200 OK):
{
  "success": true,
  "message": "Permission updated successfully",
  "data": { ... }
}
```

#### 5. Delete Permission
```http
DELETE /api/permission/{id}
Authorization: Bearer {accessToken}

Response (200 OK):
{
  "success": true,
  "message": "Permission deleted successfully",
  "data": ""
}
```

## 👥 Mock Data Credentials

Default credentials for mock environment:

| Username  | Password | Role      |
|-----------|----------|-----------|
| admin     | password | Admin     |
| user      | password | User      |
| developer | password | Developer |

**Note**: Password is "password" for all mock users.

## 🗄️ Database Schema

### Users Table
- Id (Primary Key)
- Username (Unique)
- Email (Unique)
- PasswordHash
- FirstName, LastName
- IsActive
- CreatedAt, UpdatedAt, LastLoginAt

### Roles Table
- Id (Primary Key)
- Name (Unique)
- Description
- IsActive
- CreatedAt, UpdatedAt

### Permissions Table
- Id (Primary Key)
- Name (Unique)
- Description
- IsActive
- CreatedAt, UpdatedAt

### UserRoles Table (Join Table)
- UserId (Foreign Key)
- RoleId (Foreign Key)
- AssignedAt

### RolePermissions Table (Join Table)
- RoleId (Foreign Key)
- PermissionId (Foreign Key)
- AssignedAt

### RefreshTokens Table
- Id (Primary Key)
- UserId (Foreign Key)
- Token (Unique)
- ExpiryDate
- IsRevoked
- CreatedAt, RevokedAt

## 🚀 Getting Started

### Prerequisites
- .NET 10.0 SDK
- SQL Server (for non-mock environments)
- Visual Studio 2026 or VS Code

### Setup & Run

#### 1. Run with Mock Environment (No Database Required)
```bash
dotnet run --launch-profile mock
```
This starts the application with JSON-based mock data.

#### 2. Run with Development Environment
```bash
# Update connection string in appsettings.Development.json if needed
dotnet run --launch-profile https
# Apply migrations
dotnet ef database update --context AuthenticationDbContext
```

#### 3. Run with QA Environment
```bash
set ASPNETCORE_ENVIRONMENT=QA
dotnet run
```

#### 4. Run with Production Environment
```bash
set ASPNETCORE_ENVIRONMENT=Production
dotnet run
```

## 📝 Configuration

### JWT Settings (appsettings.{Environment}.json)
```json
{
  "JwtSettings": {
	"SecretKey": "your-secret-key-at-least-32-chars",
	"Issuer": "Kavach.Authentication",
	"Audience": "Kavach",
	"AccessTokenExpirationMinutes": 15,
	"RefreshTokenExpirationDays": 7
  }
}
```

### Database Connection Strings
```json
{
  "ConnectionStrings": {
	"DefaultConnection": "Server=(local);Database=KavachAuthenticationDev;..."
  }
}
```

## 🔄 Dependency Injection

The application uses conditional DI based on environment:

- **Mock**: Uses in-memory/JSON-based repositories
- **Development/QA/Production**: Uses EF Core with SQL Server

This is configured in `Program.cs` based on `HostEnvironmentEnumExtensions`.

## 🛡️ Security Features

1. **Password Hashing**: SHA256 hashing
2. **JWT Tokens**: Signed with HS256
3. **Token Validation**: Issuer, Audience, Lifetime validation
4. **Refresh Token**: Secure random token generation
5. **Role-Based Access**: RBAC implementation
6. **Exception Handling**: Global exception middleware

## 📚 Project Structure

```
Kavach.Authentication/
├── Controllers/              # API Controllers
├── DTOs/                    # Data Transfer Objects
├── Entities/                # Domain Models
├── Repositories/            # Data Access Layer
│   ├── Interfaces/
│   ├── Implementations/
│   └── Mock/                # Mock implementations for testing
├── Services/                # Business Logic
├── Data/                    # Database Context
│   └── Mock/                # Mock data provider
├── Configuration/           # Settings & Configuration
├── Middleware/              # Custom Middleware
├── Exceptions/              # Custom Exceptions
├── Utilities/               # Helper Methods
├── Program.cs               # Application startup
├── appsettings.json         # Base configuration
├── appsettings.{Env}.json   # Environment-specific configs
└── Properties/
	└── launchSettings.json  # Launch profiles
```

## 🧪 Testing

### Manual Testing with cURL or Postman

1. **Login**
   ```bash
   curl -X POST https://localhost:7220/api/auth/login \
	 -H "Content-Type: application/json" \
	 -d '{"username":"admin","password":"password"}'
   ```

2. **Use Token for Protected Endpoint**
   ```bash
   curl -X GET https://localhost:7220/api/user/profile \
	 -H "Authorization: Bearer {accessToken}"
   ```

## 🤝 Contributing

Follow the established patterns:
- Use Repository pattern for data access
- Implement interfaces for all services
- Create custom exceptions for error handling
- Add logging to services
- Validate input in DTOs

## 📄 License

This project is part of Kavach Authentication Microservice.

## 🆘 Support

For issues or questions, please refer to the project documentation or contact the development team.
