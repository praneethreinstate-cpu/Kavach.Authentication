-- ============================================================================
-- Kavach Authentication - Database Cleanup Script
-- SQL Server
-- ============================================================================
-- This script drops all tables and their relationships.
-- WARNING: This will DELETE ALL DATA from the database!
-- Use this only if you need to reset the database.
-- ============================================================================

-- Set NOCOUNT ON to suppress row count messages
SET NOCOUNT ON;

PRINT '========================================';
PRINT 'WARNING: Starting database cleanup!';
PRINT '========================================';
PRINT '';

-- Drop Foreign Key Constraints and Tables in Correct Order
-- (reverse order of creation to handle foreign keys)

IF OBJECT_ID('dbo.RefreshTokens', 'U') IS NOT NULL
BEGIN
	PRINT 'Dropping table: RefreshTokens';
	DROP TABLE [RefreshTokens];
END

IF OBJECT_ID('dbo.RolePermissions', 'U') IS NOT NULL
BEGIN
	PRINT 'Dropping table: RolePermissions';
	DROP TABLE [RolePermissions];
END

IF OBJECT_ID('dbo.UserRoles', 'U') IS NOT NULL
BEGIN
	PRINT 'Dropping table: UserRoles';
	DROP TABLE [UserRoles];
END

IF OBJECT_ID('dbo.Permissions', 'U') IS NOT NULL
BEGIN
	PRINT 'Dropping table: Permissions';
	DROP TABLE [Permissions];
END

IF OBJECT_ID('dbo.Roles', 'U') IS NOT NULL
BEGIN
	PRINT 'Dropping table: Roles';
	DROP TABLE [Roles];
END

IF OBJECT_ID('dbo.Users', 'U') IS NOT NULL
BEGIN
	PRINT 'Dropping table: Users';
	DROP TABLE [Users];
END

PRINT '';
PRINT '========================================';
PRINT 'Database cleanup completed!';
PRINT '========================================';
PRINT '';
PRINT 'All tables have been dropped.';
PRINT 'You can now run 01_CreateSchema.sql to recreate the database.';
PRINT '========================================';

SET NOCOUNT OFF;
