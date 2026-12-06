-- ============================================================================
-- Kavach Authentication - View All Data Script
-- SQL Server
-- ============================================================================
-- This script displays all data in a formatted way for verification.
-- Use this to verify the database setup is correct.
-- ============================================================================

PRINT '========================================';
PRINT 'Kavach Authentication - Data Verification';
PRINT '========================================';
PRINT '';

-- ============================================================================
-- Display Users
-- ============================================================================
PRINT 'USERS TABLE:';
PRINT '========================================';
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'Users')
BEGIN
	SELECT 
		[Id] as 'ID',
		[Username] as 'Username',
		[Email] as 'Email',
		[FirstName] as 'First Name',
		[LastName] as 'Last Name',
		CASE WHEN [IsActive] = 1 THEN 'Active' ELSE 'Inactive' END as 'Status',
		CAST([CreatedAt] as NVARCHAR(19)) as 'Created At'
	FROM [Users]
	ORDER BY [Id];

	PRINT '';
	PRINT 'Total Users: ' + CAST(COUNT(*) as NVARCHAR(10)) + ' rows';

	SELECT @Count = COUNT(*) FROM [Users];
	PRINT 'Total Users: ' + CAST(@Count as NVARCHAR(10)) + ' rows';
END
ELSE
BEGIN
	PRINT 'ERROR: Users table does not exist!';
END

PRINT '';

-- ============================================================================
-- Display Roles
-- ============================================================================
PRINT 'ROLES TABLE:';
PRINT '========================================';
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'Roles')
BEGIN
	SELECT 
		[Id] as 'ID',
		[Name] as 'Role Name',
		[Description] as 'Description',
		CASE WHEN [IsActive] = 1 THEN 'Active' ELSE 'Inactive' END as 'Status'
	FROM [Roles]
	ORDER BY [Id];

	DECLARE @RoleCount INT;
	SELECT @RoleCount = COUNT(*) FROM [Roles];
	PRINT '';
	PRINT 'Total Roles: ' + CAST(@RoleCount as NVARCHAR(10)) + ' rows';
END
ELSE
BEGIN
	PRINT 'ERROR: Roles table does not exist!';
END

PRINT '';

-- ============================================================================
-- Display Permissions
-- ============================================================================
PRINT 'PERMISSIONS TABLE:';
PRINT '========================================';
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'Permissions')
BEGIN
	SELECT 
		[Id] as 'ID',
		[Name] as 'Permission Name',
		[Description] as 'Description',
		CASE WHEN [IsActive] = 1 THEN 'Active' ELSE 'Inactive' END as 'Status'
	FROM [Permissions]
	ORDER BY [Id];

	DECLARE @PermCount INT;
	SELECT @PermCount = COUNT(*) FROM [Permissions];
	PRINT '';
	PRINT 'Total Permissions: ' + CAST(@PermCount as NVARCHAR(10)) + ' rows';
END
ELSE
BEGIN
	PRINT 'ERROR: Permissions table does not exist!';
END

PRINT '';

-- ============================================================================
-- Display User Roles
-- ============================================================================
PRINT 'USER ROLES MAPPING:';
PRINT '========================================';
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'UserRoles')
BEGIN
	SELECT 
		u.[Username] as 'User',
		r.[Name] as 'Role',
		CAST(ur.[AssignedAt] as NVARCHAR(19)) as 'Assigned At'
	FROM [UserRoles] ur
	INNER JOIN [Users] u ON ur.[UserId] = u.[Id]
	INNER JOIN [Roles] r ON ur.[RoleId] = r.[Id]
	ORDER BY u.[Username], r.[Name];

	DECLARE @URCount INT;
	SELECT @URCount = COUNT(*) FROM [UserRoles];
	PRINT '';
	PRINT 'Total User-Role Assignments: ' + CAST(@URCount as NVARCHAR(10)) + ' rows';
END
ELSE
BEGIN
	PRINT 'ERROR: UserRoles table does not exist!';
END

PRINT '';

-- ============================================================================
-- Display Role Permissions
-- ============================================================================
PRINT 'ROLE PERMISSIONS MAPPING:';
PRINT '========================================';
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'RolePermissions')
BEGIN
	SELECT 
		r.[Name] as 'Role',
		p.[Name] as 'Permission',
		CAST(rp.[AssignedAt] as NVARCHAR(19)) as 'Assigned At'
	FROM [RolePermissions] rp
	INNER JOIN [Roles] r ON rp.[RoleId] = r.[Id]
	INNER JOIN [Permissions] p ON rp.[PermissionId] = p.[Id]
	ORDER BY r.[Name], p.[Name];

	DECLARE @RPCount INT;
	SELECT @RPCount = COUNT(*) FROM [RolePermissions];
	PRINT '';
	PRINT 'Total Role-Permission Assignments: ' + CAST(@RPCount as NVARCHAR(10)) + ' rows';
END
ELSE
BEGIN
	PRINT 'ERROR: RolePermissions table does not exist!';
END

PRINT '';

-- ============================================================================
-- Display Refresh Tokens
-- ============================================================================
PRINT 'REFRESH TOKENS TABLE:';
PRINT '========================================';
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'RefreshTokens')
BEGIN
	SELECT 
		[Id] as 'ID',
		u.[Username] as 'User',
		LEFT([Token], 20) + '...' as 'Token (truncated)',
		CAST([ExpiryDate] as NVARCHAR(19)) as 'Expiry Date',
		CASE WHEN [IsRevoked] = 1 THEN 'Revoked' ELSE 'Active' END as 'Status'
	FROM [RefreshTokens] rt
	LEFT JOIN [Users] u ON rt.[UserId] = u.[Id]
	ORDER BY rt.[Id] DESC;

	DECLARE @RTCount INT;
	SELECT @RTCount = COUNT(*) FROM [RefreshTokens];
	PRINT '';
	PRINT 'Total Refresh Tokens: ' + CAST(@RTCount as NVARCHAR(10)) + ' rows';
END
ELSE
BEGIN
	PRINT 'ⓘ RefreshTokens table is empty (expected for new database)';
END

PRINT '';
PRINT '========================================';
PRINT 'Verification Summary:';
PRINT '========================================';

-- Display table counts
IF EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'Users')
BEGIN
	DECLARE @UserCnt INT, @RoleCnt INT, @PermCnt INT, @UserRoleCnt INT, @RolePermCnt INT, @TokenCnt INT;

	SELECT @UserCnt = COUNT(*) FROM [Users];
	SELECT @RoleCnt = COUNT(*) FROM [Roles];
	SELECT @PermCnt = COUNT(*) FROM [Permissions];
	SELECT @UserRoleCnt = COUNT(*) FROM [UserRoles];
	SELECT @RolePermCnt = COUNT(*) FROM [RolePermissions];
	SELECT @TokenCnt = COUNT(*) FROM [RefreshTokens];

	PRINT 'Users: ' + CAST(@UserCnt as NVARCHAR(10)) + ' rows';
	PRINT 'Roles: ' + CAST(@RoleCnt as NVARCHAR(10)) + ' rows';
	PRINT 'Permissions: ' + CAST(@PermCnt as NVARCHAR(10)) + ' rows';
	PRINT 'User-Role Assignments: ' + CAST(@UserRoleCnt as NVARCHAR(10)) + ' rows';
	PRINT 'Role-Permission Assignments: ' + CAST(@RolePermCnt as NVARCHAR(10)) + ' rows';
	PRINT 'Refresh Tokens: ' + CAST(@TokenCnt as NVARCHAR(10)) + ' rows';
END

PRINT '';
PRINT '========================================';
PRINT 'Verification Complete!';
PRINT '========================================';
