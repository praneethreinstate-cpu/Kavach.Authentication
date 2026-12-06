-- ============================================================================
-- Kavach Authentication - Complete Database Script
-- SQL Server
-- ============================================================================
-- This script contains the complete database setup including schema,
-- indexes, relationships, and seed data in a single file.
-- Execute this entire script to set up the database from scratch.
-- ============================================================================

PRINT '========================================';
PRINT 'Kavach Authentication Database Setup';
PRINT '========================================';
PRINT '';

-- ============================================================================
-- DROP EXISTING TABLES (Optional - uncomment to clear existing database)
-- ============================================================================
-- Uncomment the following section if you want to drop existing tables first:
/*
IF OBJECT_ID('dbo.RefreshTokens', 'U') IS NOT NULL DROP TABLE [RefreshTokens];
IF OBJECT_ID('dbo.RolePermissions', 'U') IS NOT NULL DROP TABLE [RolePermissions];
IF OBJECT_ID('dbo.UserRoles', 'U') IS NOT NULL DROP TABLE [UserRoles];
IF OBJECT_ID('dbo.Permissions', 'U') IS NOT NULL DROP TABLE [Permissions];
IF OBJECT_ID('dbo.Roles', 'U') IS NOT NULL DROP TABLE [Roles];
IF OBJECT_ID('dbo.Users', 'U') IS NOT NULL DROP TABLE [Users];
PRINT 'Existing tables dropped.';
PRINT '';
*/

-- ============================================================================
-- CREATE TABLES
-- ============================================================================
PRINT 'Creating tables...';
PRINT '';

-- Create Users Table
IF OBJECT_ID('dbo.Users', 'U') IS NULL
BEGIN
	CREATE TABLE [Users] (
		[Id] INT PRIMARY KEY IDENTITY(1,1),
		[Username] NVARCHAR(255) NOT NULL UNIQUE,
		[Email] NVARCHAR(255) NOT NULL UNIQUE,
		[PasswordHash] NVARCHAR(MAX) NOT NULL,
		[FirstName] NVARCHAR(255) NOT NULL,
		[LastName] NVARCHAR(255) NOT NULL,
		[IsActive] BIT NOT NULL DEFAULT 1,
		[CreatedAt] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
		[UpdatedAt] DATETIME2 NULL,
		[LastLoginAt] DATETIME2 NULL
	);

	CREATE INDEX [IX_Users_Username] ON [Users]([Username]);
	CREATE INDEX [IX_Users_Email] ON [Users]([Email]);
	CREATE INDEX [IX_Users_IsActive] ON [Users]([IsActive]);

	PRINT '  ✓ Users table created';
END

-- Create Roles Table
IF OBJECT_ID('dbo.Roles', 'U') IS NULL
BEGIN
	CREATE TABLE [Roles] (
		[Id] INT PRIMARY KEY IDENTITY(1,1),
		[Name] NVARCHAR(255) NOT NULL UNIQUE,
		[Description] NVARCHAR(MAX) NULL,
		[IsActive] BIT NOT NULL DEFAULT 1,
		[CreatedAt] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
		[UpdatedAt] DATETIME2 NULL
	);

	CREATE INDEX [IX_Roles_Name] ON [Roles]([Name]);
	CREATE INDEX [IX_Roles_IsActive] ON [Roles]([IsActive]);

	PRINT '  ✓ Roles table created';
END

-- Create Permissions Table
IF OBJECT_ID('dbo.Permissions', 'U') IS NULL
BEGIN
	CREATE TABLE [Permissions] (
		[Id] INT PRIMARY KEY IDENTITY(1,1),
		[Name] NVARCHAR(255) NOT NULL UNIQUE,
		[Description] NVARCHAR(MAX) NULL,
		[IsActive] BIT NOT NULL DEFAULT 1,
		[CreatedAt] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
		[UpdatedAt] DATETIME2 NULL
	);

	CREATE INDEX [IX_Permissions_Name] ON [Permissions]([Name]);
	CREATE INDEX [IX_Permissions_IsActive] ON [Permissions]([IsActive]);

	PRINT '  ✓ Permissions table created';
END

-- Create UserRoles Table
IF OBJECT_ID('dbo.UserRoles', 'U') IS NULL
BEGIN
	CREATE TABLE [UserRoles] (
		[UserId] INT NOT NULL,
		[RoleId] INT NOT NULL,
		[AssignedAt] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
		PRIMARY KEY ([UserId], [RoleId]),
		FOREIGN KEY ([UserId]) REFERENCES [Users]([Id]) ON DELETE CASCADE,
		FOREIGN KEY ([RoleId]) REFERENCES [Roles]([Id]) ON DELETE CASCADE
	);

	CREATE INDEX [IX_UserRoles_UserId] ON [UserRoles]([UserId]);
	CREATE INDEX [IX_UserRoles_RoleId] ON [UserRoles]([RoleId]);

	PRINT '  ✓ UserRoles table created';
END

-- Create RolePermissions Table
IF OBJECT_ID('dbo.RolePermissions', 'U') IS NULL
BEGIN
	CREATE TABLE [RolePermissions] (
		[RoleId] INT NOT NULL,
		[PermissionId] INT NOT NULL,
		[AssignedAt] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
		PRIMARY KEY ([RoleId], [PermissionId]),
		FOREIGN KEY ([RoleId]) REFERENCES [Roles]([Id]) ON DELETE CASCADE,
		FOREIGN KEY ([PermissionId]) REFERENCES [Permissions]([Id]) ON DELETE CASCADE
	);

	CREATE INDEX [IX_RolePermissions_RoleId] ON [RolePermissions]([RoleId]);
	CREATE INDEX [IX_RolePermissions_PermissionId] ON [RolePermissions]([PermissionId]);

	PRINT '  ✓ RolePermissions table created';
END

-- Create RefreshTokens Table
IF OBJECT_ID('dbo.RefreshTokens', 'U') IS NULL
BEGIN
	CREATE TABLE [RefreshTokens] (
		[Id] INT PRIMARY KEY IDENTITY(1,1),
		[UserId] INT NOT NULL,
		[Token] NVARCHAR(450) NOT NULL UNIQUE,
		[ExpiryDate] DATETIME2 NOT NULL,
		[IsRevoked] BIT NOT NULL DEFAULT 0,
		[CreatedAt] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
		[RevokedAt] DATETIME2 NULL,
		FOREIGN KEY ([UserId]) REFERENCES [Users]([Id]) ON DELETE CASCADE
	);

	CREATE INDEX [IX_RefreshTokens_UserId] ON [RefreshTokens]([UserId]);
	CREATE INDEX [IX_RefreshTokens_Token] ON [RefreshTokens]([Token]);
	CREATE INDEX [IX_RefreshTokens_IsRevoked] ON [RefreshTokens]([IsRevoked]);
	CREATE INDEX [IX_RefreshTokens_ExpiryDate] ON [RefreshTokens]([ExpiryDate]);

	PRINT '  ✓ RefreshTokens table created';
END

PRINT '';
PRINT '========================================';
PRINT 'Inserting seed data...';
PRINT '';

-- ============================================================================
-- INSERT SEED DATA
-- ============================================================================

-- Check if data already exists to avoid duplicates
IF NOT EXISTS (SELECT 1 FROM [Permissions] WHERE [Name] = 'read')
BEGIN
	INSERT INTO [Permissions] ([Name], [Description], [IsActive], [CreatedAt])
	VALUES 
		('read', 'Permission to read resources', 1, GETUTCDATE()),
		('write', 'Permission to write/create resources', 1, GETUTCDATE()),
		('update', 'Permission to update resources', 1, GETUTCDATE()),
		('delete', 'Permission to delete resources', 1, GETUTCDATE()),
		('admin', 'Permission to administer system', 1, GETUTCDATE());

	PRINT '  ✓ Permissions inserted: 5 rows';
END
ELSE
BEGIN
	PRINT '  ⓘ Permissions already exist - skipping insertion';
END

IF NOT EXISTS (SELECT 1 FROM [Roles] WHERE [Name] = 'Admin')
BEGIN
	INSERT INTO [Roles] ([Name], [Description], [IsActive], [CreatedAt])
	VALUES 
		('Admin', 'Administrator role with full system access', 1, GETUTCDATE()),
		('User', 'Regular user role with limited permissions', 1, GETUTCDATE()),
		('Developer', 'Developer role with development permissions', 1, GETUTCDATE());

	PRINT '  ✓ Roles inserted: 3 rows';
END
ELSE
BEGIN
	PRINT '  ⓘ Roles already exist - skipping insertion';
END

IF NOT EXISTS (SELECT 1 FROM [Users] WHERE [Username] = 'admin')
BEGIN
	INSERT INTO [Users] 
		([Username], [Email], [PasswordHash], [FirstName], [LastName], [IsActive], [CreatedAt])
	VALUES 
		('admin', 'admin@kavach.com', 'IC49C6I6E9X/+UdKI5nFVXsEgKfYzxV+vIYd+sLWEIA=', 'Admin', 'User', 1, '2024-01-01T10:00:00.0000000'),
		('user', 'user@kavach.com', 'IC49C6I6E9X/+UdKI5nFVXsEgKfYzxV+vIYd+sLWEIA=', 'John', 'Doe', 1, '2024-01-02T10:00:00.0000000'),
		('developer', 'developer@kavach.com', 'IC49C6I6E9X/+UdKI5nFVXsEgKfYzxV+vIYd+sLWEIA=', 'Jane', 'Smith', 1, '2024-01-03T10:00:00.0000000');

	UPDATE [Users] SET [LastLoginAt] = '2024-01-20T10:00:00.0000000' WHERE [Username] IN ('admin', 'user', 'developer');

	PRINT '  ✓ Users inserted: 3 rows';
END
ELSE
BEGIN
	PRINT '  ⓘ Users already exist - skipping insertion';
END

IF NOT EXISTS (SELECT 1 FROM [UserRoles])
BEGIN
	-- Admin user -> Admin role
	INSERT INTO [UserRoles] ([UserId], [RoleId], [AssignedAt])
	SELECT u.[Id], r.[Id], GETUTCDATE()
	FROM [Users] u, [Roles] r
	WHERE u.[Username] = 'admin' AND r.[Name] = 'Admin';

	-- User user -> User role
	INSERT INTO [UserRoles] ([UserId], [RoleId], [AssignedAt])
	SELECT u.[Id], r.[Id], GETUTCDATE()
	FROM [Users] u, [Roles] r
	WHERE u.[Username] = 'user' AND r.[Name] = 'User';

	-- Developer user -> Developer role
	INSERT INTO [UserRoles] ([UserId], [RoleId], [AssignedAt])
	SELECT u.[Id], r.[Id], GETUTCDATE()
	FROM [Users] u, [Roles] r
	WHERE u.[Username] = 'developer' AND r.[Name] = 'Developer';

	PRINT '  ✓ User roles assigned: 3 rows';
END
ELSE
BEGIN
	PRINT '  ⓘ User roles already exist - skipping assignment';
END

IF NOT EXISTS (SELECT 1 FROM [RolePermissions])
BEGIN
	-- Admin role gets all permissions
	INSERT INTO [RolePermissions] ([RoleId], [PermissionId], [AssignedAt])
	SELECT r.[Id], p.[Id], GETUTCDATE()
	FROM [Roles] r, [Permissions] p
	WHERE r.[Name] = 'Admin'
	ORDER BY p.[Id];

	-- User role gets read and update permissions
	INSERT INTO [RolePermissions] ([RoleId], [PermissionId], [AssignedAt])
	SELECT r.[Id], p.[Id], GETUTCDATE()
	FROM [Roles] r, [Permissions] p
	WHERE r.[Name] = 'User' AND p.[Name] IN ('read', 'update')
	ORDER BY p.[Id];

	-- Developer role gets read, write, and update permissions
	INSERT INTO [RolePermissions] ([RoleId], [PermissionId], [AssignedAt])
	SELECT r.[Id], p.[Id], GETUTCDATE()
	FROM [Roles] r, [Permissions] p
	WHERE r.[Name] = 'Developer' AND p.[Name] IN ('read', 'write', 'update')
	ORDER BY p.[Id];

	PRINT '  ✓ Role permissions assigned: 10 rows';
END
ELSE
BEGIN
	PRINT '  ⓘ Role permissions already exist - skipping assignment';
END

PRINT '';
PRINT '========================================';
PRINT 'Database Setup Completed Successfully!';
PRINT '========================================';
PRINT '';
PRINT 'Summary:';
PRINT '  Tables Created: 6';
PRINT '  - Users';
PRINT '  - Roles';
PRINT '  - Permissions';
PRINT '  - UserRoles';
PRINT '  - RolePermissions';
PRINT '  - RefreshTokens';
PRINT '';
PRINT 'Test Credentials:';
PRINT '  Username: admin     | Password: password | Role: Admin';
PRINT '  Username: user      | Password: password | Role: User';
PRINT '  Username: developer | Password: password | Role: Developer';
PRINT '';
PRINT 'Notes:';
PRINT '  - All passwords are hashed with SHA256';
PRINT '  - All timestamps are in UTC';
PRINT '  - Foreign key relationships with CASCADE delete are enabled';
PRINT '  - Proper indexes are created for performance';
PRINT '';
PRINT '========================================';
