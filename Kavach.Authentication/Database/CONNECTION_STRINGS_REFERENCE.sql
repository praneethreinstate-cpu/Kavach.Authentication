-- ============================================================================
-- Kavach Authentication - Recommended Connection Strings
-- Copy and paste these into your appsettings.json files
-- ============================================================================

-- ============================================================================
-- DEVELOPMENT ENVIRONMENT (appsettings.Development.json)
-- ============================================================================

-- Option 1: Windows Authentication (Recommended for Dev)
{
  "ConnectionStrings": {
	"DefaultConnection": "Server=(local);Database=KavachAuthenticationDev;Trusted_Connection=true;TrustServerCertificate=true;"
  }
}

-- Option 2: SQL Server Authentication
{
  "ConnectionStrings": {
	"DefaultConnection": "Server=(local);Database=KavachAuthenticationDev;User Id=sa;Password=YourPassword;TrustServerCertificate=true;"
  }
}

-- Option 3: Remote SQL Server
{
  "ConnectionStrings": {
	"DefaultConnection": "Server=development-db.company.com;Database=KavachAuthenticationDev;User Id=dev_user;Password=dev_password;TrustServerCertificate=true;"
  }
}

-- ============================================================================
-- QA ENVIRONMENT (appsettings.QA.json)
-- ============================================================================

-- Option 1: SQL Server Authentication (Recommended for QA)
{
  "ConnectionStrings": {
	"DefaultConnection": "Server=qa-db.company.com;Database=KavachAuthenticationQA;User Id=qa_user;Password=QA_SecurePassword_123!;TrustServerCertificate=true;"
  }
}

-- Option 2: With Encryption
{
  "ConnectionStrings": {
	"DefaultConnection": "Server=qa-db.company.com;Database=KavachAuthenticationQA;User Id=qa_user;Password=QA_SecurePassword_123!;Encrypt=true;TrustServerCertificate=false;"
  }
}

-- Option 3: With Connection Pooling (Production-like)
{
  "ConnectionStrings": {
	"DefaultConnection": "Server=qa-db.company.com;Database=KavachAuthenticationQA;User Id=qa_user;Password=QA_SecurePassword_123!;Min Pool Size=5;Max Pool Size=100;Encrypt=true;TrustServerCertificate=false;"
  }
}

-- ============================================================================
-- PRODUCTION ENVIRONMENT (appsettings.Production.json)
-- ============================================================================

-- Option 1: Recommended Production Setup (Encrypted + Pooling)
{
  "ConnectionStrings": {
	"DefaultConnection": "Server=prod-db.company.com;Database=KavachAuthenticationProd;User Id=AuthServiceUser;Password=PROD_SuperSecurePassword_123!ABC;Encrypt=true;TrustServerCertificate=false;Connection Timeout=30;Min Pool Size=10;Max Pool Size=100;"
  }
}

-- Option 2: Azure SQL Database
{
  "ConnectionStrings": {
	"DefaultConnection": "Server=kavach-prod.database.windows.net;Database=KavachAuthenticationProd;User Id=authservice@kavach-prod;Password=PROD_SecurePassword_123!ABC;Encrypt=true;Connection Timeout=30;MultipleActiveResultSets=true;"
  }
}

-- Option 3: With Failover Partner (High Availability)
{
  "ConnectionStrings": {
	"DefaultConnection": "Server=prod-db.company.com;Failover Partner=prod-db-failover.company.com;Database=KavachAuthenticationProd;User Id=AuthServiceUser;Password=PROD_SecurePassword_123!ABC;Encrypt=true;Connection Timeout=30;"
  }
}

-- ============================================================================
-- CONNECTION STRING COMPONENTS EXPLAINED
-- ============================================================================

/*
Server=localhost
  → SQL Server instance name or IP address
  → Use (local), ., or localhost for local server
  → Use FQDN or IP for remote servers

Database=KavachAuthenticationDev
  → Database name must match created database
  → Use different names for each environment

User Id=sa
  → SQL Server login username
  → Required for SQL Authentication
  → Recommended: Create specific user per environment

Password=YourPassword
  → SQL Server login password
  → Required for SQL Authentication
  → NEVER commit to source control
  → Use environment variables or secrets vault

Trusted_Connection=true
  → Uses Windows/NTLM authentication
  → No password needed
  → Recommended for development
  → Set to 'false' or omit for SQL authentication

TrustServerCertificate=true|false
  → true: Accepts self-signed certificates (Dev/Test)
  → false: Requires valid certificate (Production)
  → Recommended: true for Dev, false for Prod

Encrypt=true|false
  → true: Encrypts connection (Recommended for Prod)
  → false: No encryption (Development only)
  → Optional for local connections

Connection Timeout=30
  → Timeout in seconds for connection attempt
  → Default: 15 seconds
  → Increase for slow networks

Min Pool Size=5
  → Minimum connections to maintain in pool
  → Recommended: 5-10 for most applications

Max Pool Size=100
  → Maximum connections in pool
  → Recommended: 100-500 depending on load
  → Set based on app usage patterns

MultipleActiveResultSets=true
  → Allows multiple concurrent queries
  → Recommended: true for most scenarios
  → Required for some ORM operations

Failover Partner=prod-db-failover
  → Secondary SQL Server for failover
  → Only for High Availability setups
  → Requires database mirroring configured
*/

-- ============================================================================
-- ENVIRONMENT VARIABLES APPROACH (Recommended for Production)
-- ============================================================================

/*
Instead of hardcoding in appsettings, use environment variables:

Program.cs:
  var connectionString = configuration.GetConnectionString("DefaultConnection");

Or with environment variables:
  var connectionString = 
	Environment.GetEnvironmentVariable("KAVACH_CONNECTION_STRING") ?? 
	configuration.GetConnectionString("DefaultConnection");

Environment Variables:
  KAVACH_CONNECTION_STRING=Server=prod-db.company.com;...

Benefits:
  - No secrets in source code
  - Easy to change per environment
  - Compatible with Docker/Kubernetes
  - Secure for production
  - CI/CD friendly
*/

-- ============================================================================
-- USER SECRETS APPROACH (Recommended for Local Development)
-- ============================================================================

/*
Initialize user secrets (Windows):
  dotnet user-secrets init

Set connection string:
  dotnet user-secrets set "ConnectionStrings:DefaultConnection" \
	"Server=(local);Database=KavachAuthenticationDev;Trusted_Connection=true;TrustServerCertificate=true;"

Access in Program.cs:
  var connectionString = configuration.GetConnectionString("DefaultConnection");

Benefits:
  - Stored locally only
  - Not in source control
  - Easy to manage per developer
  - Survives project cleans
  - Specific per machine
*/

-- ============================================================================
-- AZURE KEY VAULT APPROACH (Enterprise Production)
-- ============================================================================

/*
Setup:
  1. Create Azure Key Vault
  2. Store connection string as secret
  3. Configure app to access Key Vault

Usage:
  var azureKeyVaultUrl = "https://your-vault.vault.azure.net/";
  var credential = new DefaultAzureCredential();
  var client = new SecretClient(new Uri(azureKeyVaultUrl), credential);
  var connectionString = client.GetSecret("KavachConnectionString").Value.Value;

Benefits:
  - Enterprise-grade security
  - Centralized secret management
  - Audit trails
  - Automatic rotation support
  - Encryption at rest
*/

-- ============================================================================
-- TESTING CONNECTION STRINGS
-- ============================================================================

-- Check connection (SQL Query):
SELECT 'Connection Successful!' as Status;

-- Get database info:
SELECT 
  DB_NAME() as DatabaseName,
  SERVERPROPERTY('ServerName') as ServerName,
  SERVERPROPERTY('Edition') as Edition,
  SERVERPROPERTY('ProductVersion') as Version;

-- Verify authentication:
SELECT CURRENT_USER as CurrentUser;

-- Check tables:
SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = 'dbo';

-- ============================================================================
-- TROUBLESHOOTING CONNECTION STRINGS
-- ============================================================================

/*
Error: "Connection timeout expired"
  → Increase Connection Timeout value
  → Check SQL Server is running
  → Verify firewall allows connection
  → Check network connectivity

Error: "Invalid connection string"
  → Verify syntax (use = not :)
  → Check semicolon separator
  → Remove extra spaces
  → Validate quotes

Error: "Login failed for user"
  → Verify username/password correct
  → Check SQL authentication enabled (not Windows-only)
  → Verify user exists on server
  → Check password hasn't expired

Error: "Cannot connect to server"
  → Verify server name/IP correct
  → Check SQL Server is running
  → Verify SQL Server network protocols enabled
  → Check firewall rules

Error: "Database does not exist"
  → Verify database name correct (case-sensitive)
  → Check database created
  → Verify user has access to database
*/

-- ============================================================================
-- CONNECTION STRING FORMATS QUICK REFERENCE
-- ============================================================================

-- Local SQL Server (Windows Auth):
Server=(local);Database=KavachAuthenticationDev;Trusted_Connection=true;TrustServerCertificate=true;

-- Local SQL Server (SQL Auth):
Server=(local);Database=KavachAuthenticationDev;User Id=sa;Password=password;TrustServerCertificate=true;

-- Named Instance:
Server=COMPUTERNAME\SQLEXPRESS;Database=KavachAuthenticationDev;Trusted_Connection=true;

-- Remote SQL Server:
Server=192.168.1.100;Database=KavachAuthenticationProd;User Id=sa;Password=password;

-- Azure SQL Database:
Server=servername.database.windows.net;Database=databasename;User Id=username;Password=password;

-- SQL Server on Docker:
Server=localhost,1433;Database=KavachAuthenticationDev;User Id=sa;Password=YourPassword123!;TrustServerCertificate=true;

-- ============================================================================
-- BEST PRACTICES
-- ============================================================================

/*
✅ DO:
  - Use environment-specific connection strings
  - Store secrets in environment variables or Key Vault
  - Use strong passwords for production
  - Implement connection pooling
  - Use encrypted connections for production
  - Create specific users per service
  - Use least-privilege security model
  - Test connections before deployment
  - Monitor connection pool usage

❌ DON'T:
  - Commit passwords to source control
  - Use 'sa' account in production
  - Use weak passwords
  - Disable encryption in production
  - Hardcode connection strings
  - Use same credentials across environments
  - Disable TrustServerCertificate in production
  - Use Windows authentication for services
  - Share database logins across applications
*/

-- ============================================================================
-- FINAL NOTES
-- ============================================================================

-- Database name used: KavachAuthenticationDev (default)
-- Test users: admin, user, developer
-- All use password: "password" (change for production!)
-- JWT tokens expire: 15 minutes (access), 7 days (refresh)
-- Production: Always use encrypted connections and secure passwords
-- Always backup before schema changes

-- Last Updated: 2024
-- Version: 1.0
-- Status: Ready for Production
