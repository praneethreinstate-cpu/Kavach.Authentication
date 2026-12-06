-- ============================================================================
-- Kavach Authentication - Setup Instructions
-- SQL Server
-- ============================================================================
-- Instructions for creating the Kavach Authentication database
-- ============================================================================

/*

╔══════════════════════════════════════════════════════════════════════════════╗
║                 KAVACH AUTHENTICATION - DATABASE SETUP GUIDE                 ║
╚══════════════════════════════════════════════════════════════════════════════╝

OVERVIEW:
─────────────────────────────────────────────────────────────────────────────
This guide walks you through setting up the Kavach Authentication database in
SQL Server. The database supports authentication, authorization, role management,
and permission management features.

DATABASE STRUCTURE:
─────────────────────────────────────────────────────────────────────────────
  Tables:
	1. Users              - User accounts and authentication data
	2. Roles              - Role definitions
	3. Permissions        - Permission definitions
	4. UserRoles          - Many-to-many mapping (User ↔ Role)
	5. RolePermissions    - Many-to-many mapping (Role ↔ Permission)
	6. RefreshTokens      - Token management with revocation support

SETUP OPTIONS:
─────────────────────────────────────────────────────────────────────────────

OPTION 1: COMPLETE SETUP (Recommended - Single Script)
───────────────────────────────────────────────────────
  File: 00_CompleteSetup.sql
  Description: Complete database setup including schema, indexes, and seed data
  Steps:
	1. Open SQL Server Management Studio
	2. Connect to your SQL Server instance
	3. Create a new database: "KavachAuthenticationDev" (or your preferred name)
	4. Open 00_CompleteSetup.sql in a new query window
	5. Set the database context: USE [YourDatabaseName];
	6. Execute the entire script (Ctrl + A, then F5)
	7. Wait for completion message
  Time: 30 seconds
  Result: Fully functional database with test data

OPTION 2: STEP-BY-STEP SETUP
───────────────────────────────
  Step 1: Create Schema (01_CreateSchema.sql)
	- Opens the script in SQL Server Management Studio
	- Execute the script to create all tables and indexes
	- Expected output: "Database Schema Created Successfully!"

  Step 2: Seed Data (02_SeedData.sql)
	- Opens the script in SQL Server Management Studio
	- Execute the script to insert test data
	- Expected output: 3 test users, 3 roles, 5 permissions, with relationships

  Time: 1 minute
  Result: Same as Option 1

OPTION 3: MANUAL EXECUTION (Advanced)
──────────────────────────────────────
  1. Open SQL Server Management Studio
  2. Connect to your SQL Server instance
  3. Create database manually:

	 CREATE DATABASE [KavachAuthenticationDev];
	 USE [KavachAuthenticationDev];

  4. Copy the CREATE TABLE statements from 01_CreateSchema.sql
  5. Execute them in your query window
  6. Copy the INSERT statements from 02_SeedData.sql
  7. Execute them to populate the database

TEST CREDENTIALS (Post-Setup):
─────────────────────────────────────────────────────────────────────────────
After running any setup script, the following test accounts will be available:

  Username: admin
  Password: password
  Role: Admin (Full permissions: read, write, update, delete, admin)

  Username: user
  Password: password
  Role: User (Limited permissions: read, update)

  Username: developer
  Password: password
  Role: Developer (Development permissions: read, write, update)

REQUIRED SQL SERVER FEATURES:
─────────────────────────────────────────────────────────────────────────────
  - SQL Server 2016 or later
  - SQL Server Express (free) or higher editions
  - Sufficient disk space for database storage
  - Required authentication (SQL Server or Windows Authentication)

RECOMMENDED DATABASE SETTINGS:
─────────────────────────────────────────────────────────────────────────────
  Collation: SQL_Latin1_General_CP1_CI_AS (default)
  Compatibility Level: 130 or higher
  Recovery Model: Full (for production)
  Auto Shrink: Off
  Auto Update Statistics: On

CREATE DATABASE SCRIPT (If needed):
─────────────────────────────────────────────────────────────────────────────

CREATE DATABASE [KavachAuthenticationDev]
  CONTAINMENT = NONE
  ON PRIMARY 
  ( 
	NAME = N'KavachAuthenticationDev', 
	FILENAME = N'C:\Program Files\Microsoft SQL Server\MSSQL##.MSSQLSERVER\MSSQL\DATA\KavachAuthenticationDev.mdf' ,
	SIZE = 10MB ,
	MAXSIZE = UNLIMITED,
	FILEGROWTH = 10MB
  )
  LOG ON 
  (
	NAME = N'KavachAuthenticationDev_log',
	FILENAME = N'C:\Program Files\Microsoft SQL Server\MSSQL##.MSSQLSERVER\MSSQL\DATA\KavachAuthenticationDev_log.ldf' ,
	SIZE = 5MB ,
	MAXSIZE = 2048GB ,
	FILEGROWTH = 10MB
  );

USE [KavachAuthenticationDev];
ALTER DATABASE [KavachAuthenticationDev] SET RECOVERY FULL;

UTILITY SCRIPTS PROVIDED:
─────────────────────────────────────────────────────────────────────────────
  - 03_CleanupDatabase.sql: Drop all tables and reset database
  - 04_VerifyData.sql: Display all data for verification
  - 05_Statistics.sql: Database statistics and maintenance

VERIFY DATABASE SETUP:
─────────────────────────────────────────────────────────────────────────────
  1. After running setup scripts, execute 04_VerifyData.sql
  2. Verify that:
	 - Users table shows 3 rows (admin, user, developer)
	 - Roles table shows 3 rows (Admin, User, Developer)
	 - Permissions table shows 5 rows
	 - UserRoles shows 3 assignments
	 - RolePermissions shows 10 assignments

TROUBLESHOOTING:
─────────────────────────────────────────────────────────────────────────────
  Issue: "Database already exists" error
  Solution: Run 03_CleanupDatabase.sql first, or choose a different database name

  Issue: "Cannot connect to SQL Server"
  Solution: Verify SQL Server is running and credentials are correct

  Issue: "Permission denied" error
  Solution: Ensure your SQL login has permission to create databases and tables

  Issue: "Foreign key constraint failed"
  Solution: Ensure tables are created in correct order (run 01_CreateSchema.sql first)

  Issue: "Login failed for user"
  Solution: Check SQL Server credentials and authentication mode

CONNECTION STRINGS (For Application):
─────────────────────────────────────────────────────────────────────────────

Development (Windows Authentication):
  Server=(local);Database=KavachAuthenticationDev;Trusted_Connection=true;TrustServerCertificate=true;

Development (SQL Server Authentication):
  Server=(local);Database=KavachAuthenticationDev;User Id=sa;Password=YourPassword;TrustServerCertificate=true;

Production Example:
  Server=prod-server.domain.com;Database=KavachAuthenticationProd;User Id=AuthServiceUser;Password=StrongPassword;Encrypt=true;Connection Timeout=30;

NEXT STEPS:
─────────────────────────────────────────────────────────────────────────────
  1. ✓ Create database using one of the setup options above
  2. ✓ Verify database with 04_VerifyData.sql
  3. ✓ Update connection string in appsettings.Development.json
  4. ✓ Run the .NET application: dotnet run --launch-profile https
  5. ✓ Test API endpoints with provided test credentials

MAINTENANCE:
─────────────────────────────────────────────────────────────────────────────
  - Regular backups: Configure SQL Server backup jobs
  - Index maintenance: Schedule index rebuilds weekly
  - Statistics updates: Run 05_Statistics.sql monthly
  - Log cleanup: Monitor transaction log growth
  - Archival: Plan for old token data cleanup

SECURITY NOTES:
─────────────────────────────────────────────────────────────────────────────
  ⚠️ IMPORTANT: 
  - Test passwords in this database are NOT secure
  - Change test user passwords before production deployment
  - Use strong, complex passwords for production accounts
  - Implement proper backup and disaster recovery procedures
  - Restrict database access to authorized users only
  - Enable SQL Server encryption for sensitive data
  - Use Transparent Data Encryption (TDE) for production databases

ADDITIONAL RESOURCES:
─────────────────────────────────────────────────────────────────────────────
  - Microsoft SQL Server Documentation:
	https://learn.microsoft.com/en-us/sql/sql-server/

  - Entity Framework Core:
	https://learn.microsoft.com/en-us/ef/core/

  - Database Design Best Practices:
	https://learn.microsoft.com/en-us/sql/relational-databases/

SUPPORT:
─────────────────────────────────────────────────────────────────────────────
  For issues or questions:
  1. Check the SQL Server error logs
  2. Review the troubleshooting section above
  3. Verify database connection string format
  4. Consult SQL Server documentation

═══════════════════════════════════════════════════════════════════════════════
							END OF INSTRUCTIONS
═══════════════════════════════════════════════════════════════════════════════

*/

-- Display this message when executed
PRINT '========================================';
PRINT 'Kavach Authentication - Setup Guide';
PRINT '========================================';
PRINT '';
PRINT 'Please refer to the comments in this file for setup instructions.';
PRINT '';
PRINT 'Quick Start:';
PRINT '1. Use 00_CompleteSetup.sql for complete database setup';
PRINT '2. Or follow Option 2 for step-by-step setup';
PRINT '3. Run 04_VerifyData.sql to verify the database';
PRINT '';
PRINT '========================================';
