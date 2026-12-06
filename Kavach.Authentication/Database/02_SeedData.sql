-- ============================================================================
-- Kavach Authentication - Seed Data Script
-- SQL Server
-- ============================================================================
-- This script populates the database with mock data for testing.
-- Execute this AFTER running 01_CreateSchema.sql
-- ============================================================================

-- ============================================================================
-- Insert Permissions
-- ============================================================================
INSERT INTO [Permissions] ([Name], [Description], [IsActive], [CreatedAt])
VALUES 
	('read', 'Permission to read resources', 1, GETUTCDATE()),
	('write', 'Permission to write/create resources', 1, GETUTCDATE()),
	('update', 'Permission to update resources', 1, GETUTCDATE()),
	('delete', 'Permission to delete resources', 1, GETUTCDATE()),
	('admin', 'Permission to administer system', 1, GETUTCDATE());

PRINT 'Permissions inserted: 5 rows';

-- ============================================================================
-- Insert Roles
-- ============================================================================
INSERT INTO [Roles] ([Name], [Description], [IsActive], [CreatedAt])
VALUES 
	('Admin', 'Administrator role with full system access', 1, GETUTCDATE()),
	('User', 'Regular user role with limited permissions', 1, GETUTCDATE()),
	('Developer', 'Developer role with development permissions', 1, GETUTCDATE());

PRINT 'Roles inserted: 3 rows';

-- ============================================================================
-- Insert Users
-- ============================================================================
-- Note: Password hash for all test users is SHA256('password')
-- Using: IC49C6I6E9X/+UdKI5nFVXsEgKfYzxV+vIYd+sLWEIA=
-- To generate your own: use PasswordHasher.HashPassword("password") in C#

INSERT INTO [Users] 
	([Username], [Email], [PasswordHash], [FirstName], [LastName], [IsActive], [CreatedAt])
VALUES 
	('admin', 'admin@kavach.com', 'IC49C6I6E9X/+UdKI5nFVXsEgKfYzxV+vIYd+sLWEIA=', 'Admin', 'User', 1, '2024-01-01T10:00:00.0000000'),
	('user', 'user@kavach.com', 'IC49C6I6E9X/+UdKI5nFVXsEgKfYzxV+vIYd+sLWEIA=', 'John', 'Doe', 1, '2024-01-02T10:00:00.0000000'),
	('developer', 'developer@kavach.com', 'IC49C6I6E9X/+UdKI5nFVXsEgKfYzxV+vIYd+sLWEIA=', 'Jane', 'Smith', 1, '2024-01-03T10:00:00.0000000');

PRINT 'Users inserted: 3 rows';
UPDATE [Users] SET [LastLoginAt] = '2024-01-20T10:00:00.0000000' WHERE [Username] IN ('admin', 'user', 'developer');
PRINT 'Last login updated for test users';

-- ============================================================================
-- Assign Roles to Users
-- ============================================================================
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

PRINT 'User roles assigned: 3 rows';

-- ============================================================================
-- Assign Permissions to Roles
-- ============================================================================
-- Admin role gets all permissions
INSERT INTO [RolePermissions] ([RoleId], [PermissionId], [AssignedAt])
SELECT r.[Id], p.[Id], GETUTCDATE()
FROM [Roles] r, [Permissions] p
WHERE r.[Name] = 'Admin'
ORDER BY p.[Id];

PRINT 'Admin role permissions assigned: 5 rows';

-- User role gets read and update permissions
INSERT INTO [RolePermissions] ([RoleId], [PermissionId], [AssignedAt])
SELECT r.[Id], p.[Id], GETUTCDATE()
FROM [Roles] r, [Permissions] p
WHERE r.[Name] = 'User' AND p.[Name] IN ('read', 'update')
ORDER BY p.[Id];

PRINT 'User role permissions assigned: 2 rows';

-- Developer role gets read, write, and update permissions
INSERT INTO [RolePermissions] ([RoleId], [PermissionId], [AssignedAt])
SELECT r.[Id], p.[Id], GETUTCDATE()
FROM [Roles] r, [Permissions] p
WHERE r.[Name] = 'Developer' AND p.[Name] IN ('read', 'write', 'update')
ORDER BY p.[Id];

PRINT 'Developer role permissions assigned: 3 rows';

-- ============================================================================
-- Display Summary
-- ============================================================================
PRINT '';
PRINT '========================================';
PRINT 'Seed Data Inserted Successfully!';
PRINT '========================================';
PRINT '';

-- Display Users
PRINT 'Users Created:';
SELECT '  - ' + [Username] + ' (' + [Email] + ')' as [Info]
FROM [Users]
ORDER BY [Id];

PRINT '';
PRINT 'Roles Created:';
SELECT '  - ' + [Name] as [Info]
FROM [Roles]
ORDER BY [Id];

PRINT '';
PRINT 'Permissions Created:';
SELECT '  - ' + [Name] as [Info]
FROM [Permissions]
ORDER BY [Id];

PRINT '';
PRINT 'User-Role Assignments:';
SELECT '  - User: ' + u.[Username] + ' -> Role: ' + r.[Name] as [Info]
FROM [UserRoles] ur
INNER JOIN [Users] u ON ur.[UserId] = u.[Id]
INNER JOIN [Roles] r ON ur.[RoleId] = r.[Id]
ORDER BY u.[Id];

PRINT '';
PRINT '========================================';
PRINT 'Test Credentials:';
PRINT '========================================';
PRINT 'Username: admin     | Password: password';
PRINT 'Username: user      | Password: password';
PRINT 'Username: developer | Password: password';
PRINT '========================================';
