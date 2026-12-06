# Testing Guide - Kavach Authentication API

## Quick Start Testing

### 1. Run with Mock Environment (No Database Required)
```powershell
# Terminal in project root
cd Kavach.Authentication
dotnet run --launch-profile mock
```

Application will start at:
- HTTP: http://localhost:5140
- HTTPS: https://localhost:7220

### 2. Import to Postman

Create a new Postman Collection with the following requests:

#### LOGIN - Get Access Token
```
POST https://localhost:7220/api/auth/login
Content-Type: application/json

{
  "username": "admin",
  "password": "password"
}
```

**Response:**
```json
{
  "success": true,
  "message": "Login successful",
  "data": {
	"userId": 1,
	"username": "admin",
	"email": "admin@kavach.com",
	"firstName": "Admin",
	"lastName": "User",
	"accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
	"refreshToken": "bXkgcmVmcmVzaF90b2tlbg==",
	"accessTokenExpiresAt": "2024-01-20T15:30:00Z",
	"roles": ["Admin"]
  }
}
```

**Save the `accessToken` for use in protected endpoints.**

---

## Test Cases by Endpoint

### Authentication Endpoints (No Auth Required)

#### TEST 1: Register New User
```
POST https://localhost:7220/api/auth/register
Content-Type: application/json

{
  "username": "testuser",
  "email": "testuser@example.com",
  "password": "TestPassword123!",
  "firstName": "Test",
  "lastName": "User"
}
```

**Expected:** 200 OK with new user details

---

#### TEST 2: Login with Valid Credentials
```
POST https://localhost:7220/api/auth/login
Content-Type: application/json

{
  "username": "admin",
  "password": "password"
}
```

**Expected:** 200 OK with access and refresh tokens

---

#### TEST 3: Login with Invalid Credentials
```
POST https://localhost:7220/api/auth/login
Content-Type: application/json

{
  "username": "admin",
  "password": "wrongpassword"
}
```

**Expected:** 401 Unauthorized - "Invalid username or password"

---

#### TEST 4: Refresh Token
```
POST https://localhost:7220/api/auth/refresh
Content-Type: application/json

{
  "refreshToken": "{refreshToken_from_login}"
}
```

**Expected:** 200 OK with new tokens

---

#### TEST 5: Validate Token
```
POST https://localhost:7220/api/auth/validate
Content-Type: application/json

{
  "token": "{accessToken_from_login}"
}
```

**Expected:** 200 OK with token validation details

---

#### TEST 6: Revoke Token
```
POST https://localhost:7220/api/auth/revoke
Content-Type: application/json

{
  "refreshToken": "{refreshToken_from_login}"
}
```

**Expected:** 200 OK - "Token revoked successfully"

---

### User Endpoints (Requires Authentication)

#### TEST 7: Get User Profile
```
GET https://localhost:7220/api/user/profile
Authorization: Bearer {accessToken}
```

**Expected:** 200 OK with user profile

---

#### TEST 8: Update User Profile
```
PUT https://localhost:7220/api/user/profile
Authorization: Bearer {accessToken}
Content-Type: application/json

{
  "firstName": "UpdatedFirstName",
  "lastName": "UpdatedLastName",
  "email": "updated@example.com"
}
```

**Expected:** 200 OK with updated profile

---

#### TEST 9: Get Profile Without Auth
```
GET https://localhost:7220/api/user/profile
```

**Expected:** 401 Unauthorized

---

### Role Endpoints (Requires Authentication)

#### TEST 10: Get All Roles
```
GET https://localhost:7220/api/role
Authorization: Bearer {accessToken}
```

**Expected:** 200 OK with list of roles

---

#### TEST 11: Get Role by ID
```
GET https://localhost:7220/api/role/1
Authorization: Bearer {accessToken}
```

**Expected:** 200 OK with role details

---

#### TEST 12: Get Non-Existent Role
```
GET https://localhost:7220/api/role/999
Authorization: Bearer {accessToken}
```

**Expected:** 404 Not Found

---

#### TEST 13: Create New Role
```
POST https://localhost:7220/api/role
Authorization: Bearer {accessToken}
Content-Type: application/json

{
  "name": "Editor",
  "description": "Editor role with limited permissions",
  "permissionIds": [1, 2, 3]
}
```

**Expected:** 201 Created with new role details

---

#### TEST 14: Create Duplicate Role
```
POST https://localhost:7220/api/role
Authorization: Bearer {accessToken}
Content-Type: application/json

{
  "name": "Admin",
  "description": "Duplicate admin role",
  "permissionIds": []
}
```

**Expected:** 400 Bad Request - "Role already exists"

---

#### TEST 15: Update Role
```
PUT https://localhost:7220/api/role/2
Authorization: Bearer {accessToken}
Content-Type: application/json

{
  "name": "UpdatedUser",
  "description": "Updated user role",
  "permissionIds": [1, 2]
}
```

**Expected:** 200 OK with updated role

---

#### TEST 16: Delete Role
```
DELETE https://localhost:7220/api/role/2
Authorization: Bearer {accessToken}
```

**Expected:** 200 OK - "Role deleted successfully"

---

### Permission Endpoints (Requires Authentication)

#### TEST 17: Get All Permissions
```
GET https://localhost:7220/api/permission
Authorization: Bearer {accessToken}
```

**Expected:** 200 OK with list of permissions

---

#### TEST 18: Get Permission by ID
```
GET https://localhost:7220/api/permission/1
Authorization: Bearer {accessToken}
```

**Expected:** 200 OK with permission details

---

#### TEST 19: Create New Permission
```
POST https://localhost:7220/api/permission
Authorization: Bearer {accessToken}
Content-Type: application/json

{
  "name": "export",
  "description": "Permission to export data"
}
```

**Expected:** 201 Created with new permission details

---

#### TEST 20: Update Permission
```
PUT https://localhost:7220/api/permission/1
Authorization: Bearer {accessToken}
Content-Type: application/json

{
  "name": "read_updated",
  "description": "Updated read permission"
}
```

**Expected:** 200 OK with updated permission

---

#### TEST 21: Delete Permission
```
DELETE https://localhost:7220/api/permission/1
Authorization: Bearer {accessToken}
```

**Expected:** 200 OK - "Permission deleted successfully"

---

## Mock Environment Test Users

| Username  | Password | Role      | Permissions               |
|-----------|----------|-----------|---------------------------|
| admin     | password | Admin     | All (read, write, update, delete, admin) |
| user      | password | User      | read, update              |
| developer | password | Developer | read, write, update       |

**Password Note:** All mock users have password: `password`

---

## Common Test Scenarios

### Scenario 1: Complete Authentication Flow
1. Register new user
2. Login with new credentials
3. Get user profile (use token)
4. Update user profile
5. Refresh token
6. Validate token
7. Revoke token
8. Try accessing protected endpoint (should fail)

### Scenario 2: Role Management
1. Get all roles
2. Create new role
3. Assign permissions to role
4. Update role
5. Get updated role
6. Delete role

### Scenario 3: Error Handling
1. Login with invalid credentials
2. Use invalid token
3. Try accessing protected resource without token
4. Create duplicate role
5. Update non-existent resource

---

## Environment-Specific Testing

### Testing in Different Environments

#### Mock Environment
```powershell
dotnet run --launch-profile mock
# Uses JSON files, no database needed
```

#### Development Environment
```powershell
dotnet run --launch-profile https
# Uses local SQL Server database
# Update connection string if needed
```

#### QA Environment
```powershell
$env:ASPNETCORE_ENVIRONMENT="QA"
dotnet run
```

#### Production Environment
```powershell
$env:ASPNETCORE_ENVIRONMENT="Production"
dotnet run
```

---

## Debugging Tips

### 1. Enable Detailed Logging
In `appsettings.json`:
```json
{
  "Logging": {
	"LogLevel": {
	  "Default": "Debug",
	  "Microsoft.AspNetCore": "Debug"
	}
  }
}
```

### 2. Check Token Claims
Use https://jwt.io to decode the JWT token and verify claims

### 3. Common Issues

**Issue:** "Invalid token" despite successful login
- **Solution:** Ensure token hasn't expired (15 min expiration)
- **Solution:** Check token format in Authorization header: `Bearer {token}`

**Issue:** "User not found" after login
- **Solution:** In Mock environment, users are from JSON files only
- **Solution:** Create user via register endpoint first

**Issue:** Database connection errors
- **Solution:** Ensure SQL Server is running (if not Mock environment)
- **Solution:** Verify connection string in appsettings

### 4. Verify Database (Development Environment)

```powershell
# Apply migrations
dotnet ef database update --context AuthenticationDbContext

# View database
# Open SQL Server Management Studio > Connect to (local) > KavachAuthenticationDev
```

---

## Postman Collection Example

```json
{
  "info": {
	"name": "Kavach Authentication API",
	"schema": "https://schema.getpostman.com/json/collection/v2.1.0/collection.json"
  },
  "item": [
	{
	  "name": "Auth",
	  "item": [
		{
		  "name": "Login",
		  "request": {
			"method": "POST",
			"url": "https://localhost:7220/api/auth/login",
			"body": {
			  "raw": "{\n  \"username\": \"admin\",\n  \"password\": \"password\"\n}"
			}
		  }
		}
	  ]
	},
	{
	  "name": "User",
	  "item": [
		{
		  "name": "Get Profile",
		  "request": {
			"method": "GET",
			"url": "https://localhost:7220/api/user/profile",
			"header": [
			  {
				"key": "Authorization",
				"value": "Bearer {{accessToken}}"
			  }
			]
		  }
		}
	  ]
	}
  ]
}
```

---

## Next Steps

1. ✅ Start application with `dotnet run --launch-profile mock`
2. ✅ Test Login endpoint to get tokens
3. ✅ Use token for protected endpoints
4. ✅ Create new roles and permissions
5. ✅ Test full workflow
6. ✅ Check logs for any issues

---

## Support

For issues or additional testing requirements, refer to:
- README.md - Full API documentation
- API_ENDPOINTS.bat - Quick endpoint reference
- Application logs - Debug information
