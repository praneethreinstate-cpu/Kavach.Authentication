-- ============================================================================
-- Kavach Authentication - Database Schema Creation Script
-- SQL Server
-- ============================================================================
-- This script creates all necessary tables for the Kavach Authentication 
-- microservice with proper constraints, indexes, and relationships.
-- ============================================================================

-- Create Users Table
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

-- Create Indexes on Users table
CREATE INDEX [IX_Users_Username] ON [Users]([Username]);
CREATE INDEX [IX_Users_Email] ON [Users]([Email]);
CREATE INDEX [IX_Users_IsActive] ON [Users]([IsActive]);

-- Create Roles Table
CREATE TABLE [Roles] (
	[Id] INT PRIMARY KEY IDENTITY(1,1),
	[Name] NVARCHAR(255) NOT NULL UNIQUE,
	[Description] NVARCHAR(MAX) NULL,
	[IsActive] BIT NOT NULL DEFAULT 1,
	[CreatedAt] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
	[UpdatedAt] DATETIME2 NULL
);

-- Create Indexes on Roles table
CREATE INDEX [IX_Roles_Name] ON [Roles]([Name]);
CREATE INDEX [IX_Roles_IsActive] ON [Roles]([IsActive]);

-- Create Permissions Table
CREATE TABLE [Permissions] (
	[Id] INT PRIMARY KEY IDENTITY(1,1),
	[Name] NVARCHAR(255) NOT NULL UNIQUE,
	[Description] NVARCHAR(MAX) NULL,
	[IsActive] BIT NOT NULL DEFAULT 1,
	[CreatedAt] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
	[UpdatedAt] DATETIME2 NULL
);

-- Create Indexes on Permissions table
CREATE INDEX [IX_Permissions_Name] ON [Permissions]([Name]);
CREATE INDEX [IX_Permissions_IsActive] ON [Permissions]([IsActive]);

-- Create UserRoles Table (Many-to-Many)
CREATE TABLE [UserRoles] (
	[UserId] INT NOT NULL,
	[RoleId] INT NOT NULL,
	[AssignedAt] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
	PRIMARY KEY ([UserId], [RoleId]),
	FOREIGN KEY ([UserId]) REFERENCES [Users]([Id]) ON DELETE CASCADE,
	FOREIGN KEY ([RoleId]) REFERENCES [Roles]([Id]) ON DELETE CASCADE
);

-- Create Indexes on UserRoles table
CREATE INDEX [IX_UserRoles_UserId] ON [UserRoles]([UserId]);
CREATE INDEX [IX_UserRoles_RoleId] ON [UserRoles]([RoleId]);

-- Create RolePermissions Table (Many-to-Many)
CREATE TABLE [RolePermissions] (
	[RoleId] INT NOT NULL,
	[PermissionId] INT NOT NULL,
	[AssignedAt] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
	PRIMARY KEY ([RoleId], [PermissionId]),
	FOREIGN KEY ([RoleId]) REFERENCES [Roles]([Id]) ON DELETE CASCADE,
	FOREIGN KEY ([PermissionId]) REFERENCES [Permissions]([Id]) ON DELETE CASCADE
);

-- Create Indexes on RolePermissions table
CREATE INDEX [IX_RolePermissions_RoleId] ON [RolePermissions]([RoleId]);
CREATE INDEX [IX_RolePermissions_PermissionId] ON [RolePermissions]([PermissionId]);

-- Create RefreshTokens Table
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

-- Create Indexes on RefreshTokens table
CREATE INDEX [IX_RefreshTokens_UserId] ON [RefreshTokens]([UserId]);
CREATE INDEX [IX_RefreshTokens_Token] ON [RefreshTokens]([Token]);
CREATE INDEX [IX_RefreshTokens_IsRevoked] ON [RefreshTokens]([IsRevoked]);
CREATE INDEX [IX_RefreshTokens_ExpiryDate] ON [RefreshTokens]([ExpiryDate]);

-- ============================================================================
-- Display table information
-- ============================================================================
PRINT '========================================';
PRINT 'Database Schema Created Successfully!';
PRINT '========================================';
PRINT '';
PRINT 'Tables Created:';
PRINT '  1. Users';
PRINT '  2. Roles';
PRINT '  3. Permissions';
PRINT '  4. UserRoles';
PRINT '  5. RolePermissions';
PRINT '  6. RefreshTokens';
PRINT '';
PRINT 'Relationships:';
PRINT '  - Users (1) -> (N) UserRoles';
PRINT '  - Roles (1) -> (N) UserRoles';
PRINT '  - Roles (1) -> (N) RolePermissions';
PRINT '  - Permissions (1) -> (N) RolePermissions';
PRINT '  - Users (1) -> (N) RefreshTokens';
PRINT '';
PRINT 'All tables are ready for data insertion.';
PRINT '========================================';
