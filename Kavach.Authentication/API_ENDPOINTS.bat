@echo off
echo =========================================
echo Kavach Authentication API Endpoints
echo =========================================

echo.
echo =====  AUTHENTICATION ENDPOINTS  =====
echo.

echo 1. LOGIN
echo POST /api/auth/login
echo Request Body:
echo {
echo   "username": "admin",
echo   "password": "password"
echo }
echo.

echo 2. REGISTER
echo POST /api/auth/register
echo Request Body:
echo {
echo   "username": "newuser",
echo   "email": "newuser@example.com",
echo   "password": "password123",
echo   "firstName": "John",
echo   "lastName": "Doe"
echo }
echo.

echo 3. REFRESH TOKEN
echo POST /api/auth/refresh
echo Request Body:
echo {
echo   "refreshToken": "token_value"
echo }
echo.

echo 4. VALIDATE TOKEN
echo POST /api/auth/validate
echo Request Body:
echo {
echo   "token": "access_token_value"
echo }
echo.

echo 5. REVOKE TOKEN
echo POST /api/auth/revoke
echo Request Body:
echo {
echo   "refreshToken": "token_value"
echo }
echo.

echo.
echo ====  USER ENDPOINTS (Requires Auth)  ====
echo.

echo 6. GET USER PROFILE
echo GET /api/user/profile
echo Header: Authorization: Bearer {access_token}
echo.

echo 7. UPDATE USER PROFILE
echo PUT /api/user/profile
echo Header: Authorization: Bearer {access_token}
echo Request Body:
echo {
echo   "firstName": "UpdatedName",
echo   "lastName": "UpdatedLast",
echo   "email": "newemail@example.com"
echo }
echo.

echo.
echo ====  ROLE ENDPOINTS (Requires Auth)  ====
echo.

echo 8. GET ALL ROLES
echo GET /api/role
echo.

echo 9. GET ROLE BY ID
echo GET /api/role/{id}
echo.

echo 10. CREATE ROLE
echo POST /api/role
echo Request Body:
echo {
echo   "name": "Editor",
echo   "description": "Editor role",
echo   "permissionIds": [1, 2]
echo }
echo.

echo 11. UPDATE ROLE
echo PUT /api/role/{id}
echo Request Body:
echo {
echo   "name": "UpdatedRole",
echo   "description": "Updated description",
echo   "permissionIds": [1, 2, 3]
echo }
echo.

echo 12. DELETE ROLE
echo DELETE /api/role/{id}
echo.

echo.
echo ==== PERMISSION ENDPOINTS (Requires Auth) ====
echo.

echo 13. GET ALL PERMISSIONS
echo GET /api/permission
echo.

echo 14. GET PERMISSION BY ID
echo GET /api/permission/{id}
echo.

echo 15. CREATE PERMISSION
echo POST /api/permission
echo Request Body:
echo {
echo   "name": "execute",
echo   "description": "Permission to execute actions"
echo }
echo.

echo 16. UPDATE PERMISSION
echo PUT /api/permission/{id}
echo Request Body:
echo {
echo   "name": "UpdatedPermission",
echo   "description": "Updated description"
echo }
echo.

echo 17. DELETE PERMISSION
echo DELETE /api/permission/{id}
echo.

echo.
echo =========================================
echo MOCK DATA CREDENTIALS
echo =========================================
echo.
echo Username: admin
echo Password: password
echo.
echo Username: user
echo Password: password
echo.
echo Username: developer
echo Password: password
echo.
