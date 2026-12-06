# 📊 Kavach Authentication - Database Setup Guide

## 🎯 Quick Start

You have **5 SQL scripts** ready to use in the `Database/` folder:

| Script | Purpose | Usage |
|--------|---------|-------|
| **00_CompleteSetup.sql** | Complete database setup (Recommended) | Run once to set up everything |
| **01_CreateSchema.sql** | Create tables and indexes only | Use if you only need schema |
| **02_SeedData.sql** | Insert test data | Use after creating schema |
| **03_CleanupDatabase.sql** | Drop all tables and reset | Use to clean up database |
| **04_VerifyData.sql** | Display all data | Use to verify setup |
| **05_Statistics.sql** | Database statistics | Use for maintenance |

---

## ✅ Setup Options

### **OPTION 1: Complete Setup (Recommended - 1 Minute)**

1. **Open SQL Server Management Studio**

2. **Create a new database** (if not exists)
   ```sql
   CREATE DATABASE [KavachAuthenticationDev];
   ```

3. **Connect to the database**
   - In Object Explorer, right-click on your database
   - Select "New Query"

4. **Copy and execute the script**
   - Open: `Kavach.Authentication/Database/00_CompleteSetup.sql`
   - Copy all content
   - Paste into query window
   - Press `F5` to execute

5. **Verify success**
   - You should see: "Database Setup Completed Successfully!"

---

### **OPTION 2: Step-by-Step Setup**

#### Step 1: Create Schema
```sql
-- File: Database/01_CreateSchema.sql
-- Execute to create all tables and indexes
```

#### Step 2: Insert Test Data
```sql
-- File: Database/02_SeedData.sql
-- Execute to populate with test data
```

---

### **OPTION 3: Using Entity Framework Migrations**

If you prefer EF Core to manage the database:

```powershell
# Apply migrations
dotnet ef database update --context AuthenticationDbContext

# This will automatically create the schema
```

---

## 🗄️ Database Schema

### **Tables Created**

```
┌─────────────────────────┐
│       Users             │
├─────────────────────────┤
│ Id (PK, Identity)       │
│ Username (Unique)       │
│ Email (Unique)          │
│ PasswordHash            │
│ FirstName               │
│ LastName                │
│ IsActive                │
│ CreatedAt               │
│ UpdatedAt               │
│ LastLoginAt             │
└─────────────────────────┘
		 │ (1:N)
		 ▼
┌─────────────────────────┐
│    UserRoles (Join)     │
├─────────────────────────┤
│ UserId (FK, PK)         │
│ RoleId (FK, PK)         │
│ AssignedAt              │
└─────────────────────────┘
		 │ (N:1)
		 ▼
┌─────────────────────────┐
│       Roles             │
├─────────────────────────┤
│ Id (PK, Identity)       │
│ Name (Unique)           │
│ Description             │
│ IsActive                │
│ CreatedAt               │
│ UpdatedAt               │
└─────────────────────────┘
		 │ (1:N)
		 ▼
┌─────────────────────────┐
│ RolePermissions (Join)  │
├─────────────────────────┤
│ RoleId (FK, PK)         │
│ PermissionId (FK, PK)   │
│ AssignedAt              │
└─────────────────────────┘
		 │ (N:1)
		 ▼
┌─────────────────────────┐
│    Permissions          │
├─────────────────────────┤
│ Id (PK, Identity)       │
│ Name (Unique)           │
│ Description             │
│ IsActive                │
│ CreatedAt               │
│ UpdatedAt               │
└─────────────────────────┘

┌─────────────────────────┐
│   RefreshTokens         │
├─────────────────────────┤
│ Id (PK, Identity)       │
│ UserId (FK)             │
│ Token (Unique)          │
│ ExpiryDate              │
│ IsRevoked               │
│ CreatedAt               │
│ RevokedAt               │
└─────────────────────────┘
	  (N:1 to Users)
```

---

## 👥 Test Users (Post-Setup)

After setup, the database contains **3 test users**:

| Username | Password | Email | Role | Permissions |
|----------|----------|-------|------|-------------|
| **admin** | password | admin@kavach.com | Admin | read, write, update, delete, admin |
| **user** | password | user@kavach.com | User | read, update |
| **developer** | password | developer@kavach.com | Developer | read, write, update |

---

## 🔧 Connection Strings

### **Development (Windows Authentication)**
```
Server=(local);Database=KavachAuthenticationDev;Trusted_Connection=true;TrustServerCertificate=true;
```

### **Development (SQL Server Authentication)**
```
Server=(local);Database=KavachAuthenticationDev;User Id=sa;Password=YourPassword;TrustServerCertificate=true;
```

### **QA Environment**
```
Server=qa-server;Database=KavachAuthenticationQA;User Id=qa_user;Password=qa_password;TrustServerCertificate=true;
```

### **Production**
```
Server=prod-server.domain.com;Database=KavachAuthenticationProd;User Id=AuthServiceUser;Password=StrongPassword;Encrypt=true;
```

---

## ✨ What Gets Created

### **Tables (6 total)**
- ✅ Users (10 columns)
- ✅ Roles (5 columns)
- ✅ Permissions (5 columns)
- ✅ UserRoles (3 columns - Many-to-Many)
- ✅ RolePermissions (3 columns - Many-to-Many)
- ✅ RefreshTokens (7 columns)

### **Indexes (20 total)**
- ✅ Clustered Primary Key on each table
- ✅ Unique indexes on Username, Email, Role Name, Permission Name
- ✅ Foreign key indexes for performance
- ✅ Query optimization indexes

### **Relationships**
- ✅ Users (1) → (N) UserRoles
- ✅ Roles (1) → (N) UserRoles
- ✅ Roles (1) → (N) RolePermissions
- ✅ Permissions (1) → (N) RolePermissions
- ✅ Users (1) → (N) RefreshTokens
- ✅ CASCADE DELETE for referential integrity

### **Seed Data (11 total records)**
- ✅ 3 Users
- ✅ 3 Roles
- ✅ 5 Permissions
- ✅ 3 User-Role assignments
- ✅ 10 Role-Permission assignments

---

## 📋 Step-by-Step Execution (SQL Server Management Studio)

### **Step 1: Create Database**
```sql
-- Connect to your SQL Server instance
-- Right-click on "Databases" in Object Explorer
-- Select "New Database"
-- Enter name: KavachAuthenticationDev
-- Click OK
```

### **Step 2: Run Setup Script**
```sql
-- Right-click on KavachAuthenticationDev database
-- Select "New Query"
-- Copy content from 00_CompleteSetup.sql
-- Paste into query window
-- Press F5 to execute
```

### **Step 3: Verify Database**
```sql
-- After successful execution, run:
-- Copy content from 04_VerifyData.sql
-- Paste and execute to verify all data
```

---

## 🔍 Verification Steps

### **Check 1: Verify All Tables Exist**
```sql
SELECT TABLE_NAME 
FROM INFORMATION_SCHEMA.TABLES 
WHERE TABLE_SCHEMA = 'dbo';
```
**Expected Result:** 6 rows (Users, Roles, Permissions, UserRoles, RolePermissions, RefreshTokens)

### **Check 2: Verify Test Data**
```sql
SELECT COUNT(*) FROM Users;        -- Should be 3
SELECT COUNT(*) FROM Roles;        -- Should be 3
SELECT COUNT(*) FROM Permissions;  -- Should be 5
```

### **Check 3: Verify Relationships**
```sql
SELECT u.Username, r.Name as Role
FROM UserRoles ur
INNER JOIN Users u ON ur.UserId = u.Id
INNER JOIN Roles r ON ur.RoleId = r.Id;
-- Should show 3 results
```

### **Check 4: Verify Indexes**
```sql
SELECT TABLE_NAME, INDEX_NAME 
FROM INFORMATION_SCHEMA.STATISTICS 
WHERE TABLE_SCHEMA = 'dbo';
```

---

## 🛠️ Common Tasks

### **Reset Database**
```sql
-- File: 03_CleanupDatabase.sql
-- Drop all tables and start fresh
```

### **View All Users**
```sql
SELECT * FROM Users ORDER BY Id;
```

### **View User with Roles**
```sql
SELECT 
	u.Username, 
	u.Email,
	STRING_AGG(r.Name, ', ') as Roles
FROM Users u
LEFT JOIN UserRoles ur ON u.Id = ur.UserId
LEFT JOIN Roles r ON ur.RoleId = r.Id
GROUP BY u.Id, u.Username, u.Email;
```

### **View Role with Permissions**
```sql
SELECT 
	r.Name as Role,
	STRING_AGG(p.Name, ', ') as Permissions
FROM Roles r
LEFT JOIN RolePermissions rp ON r.Id = rp.RoleId
LEFT JOIN Permissions p ON rp.PermissionId = p.Id
GROUP BY r.Id, r.Name;
```

### **Change User Password**
```sql
-- Hash the password first using C# PasswordHasher
-- Then update:
UPDATE Users 
SET PasswordHash = '[NEW_HASH]' 
WHERE Username = 'admin';
```

### **Add New User**
```sql
INSERT INTO Users (Username, Email, PasswordHash, FirstName, LastName, IsActive, CreatedAt)
VALUES ('newuser', 'newuser@example.com', '[PASSWORD_HASH]', 'John', 'Doe', 1, GETUTCDATE());
```

### **Assign Role to User**
```sql
-- Get IDs first:
DECLARE @UserId INT = (SELECT Id FROM Users WHERE Username = 'newuser');
DECLARE @RoleId INT = (SELECT Id FROM Roles WHERE Name = 'Developer');

-- Then insert:
INSERT INTO UserRoles (UserId, RoleId, AssignedAt)
VALUES (@UserId, @RoleId, GETUTCDATE());
```

---

## ⚠️ Important Notes

### **Security**
- ⚠️ Test passwords are for development only
- ⚠️ Change all passwords before production deployment
- ⚠️ Use strong, complex passwords for real users
- ⚠️ Enable SQL Server encryption for sensitive data
- ⚠️ Restrict database access to authorized users

### **Performance**
- ✅ All necessary indexes are created
- ✅ Foreign key relationships are optimized
- ✅ Proper data types for each column
- ✅ CASCADE DELETE configured

### **Data Integrity**
- ✅ Primary keys on all tables
- ✅ Unique constraints on natural keys
- ✅ Foreign key relationships enforced
- ✅ Proper NULL/NOT NULL constraints

---

## 🐛 Troubleshooting

### **Issue: "Database already exists"**
**Solution:** Choose a different database name or drop existing database first

### **Issue: "Permission denied when creating database"**
**Solution:** Ensure your SQL login has CREATE DATABASE permission

### **Issue: "Cannot connect to SQL Server"**
**Solution:** Verify SQL Server is running and check connection settings

### **Issue: "Foreign key constraint failed"**
**Solution:** Ensure tables are created in correct order (run complete script)

### **Issue: "Duplicate key value" error**
**Solution:** Database might already contain test data. Run 03_CleanupDatabase.sql first

### **Issue: "Login failed for user"**
**Solution:** Check SQL Server credentials and authentication mode in connection string

---

## 📞 Connection Issues?

### **SQL Server Not Running**
```powershell
# Windows: Check Services
# Start SQL Server from services management console

# Or use SQL Configuration Manager
# Look for "SQL Server (MSSQLSERVER)"
```

### **Authentication Failed**
```
Check if you're using:
- Windows Authentication: Need valid Windows login
- SQL Server Authentication: Need sa or other SQL login
```

### **Network/Remote Connection**
```
Ensure:
- SQL Server is configured to accept remote connections
- TCP/IP protocol is enabled
- Firewall allows port 1433 (default)
- Server name is correct (SERVERNAME or IP)
```

---

## 📚 Additional Resources

- [SQL Server Documentation](https://learn.microsoft.com/en-us/sql/sql-server/)
- [Entity Framework Core](https://learn.microsoft.com/en-us/ef/core/)
- [Database Design Best Practices](https://learn.microsoft.com/en-us/sql/relational-databases/)

---

## ✅ Verification Checklist

After running setup:
- ✅ All 6 tables created
- ✅ All 20 indexes created
- ✅ All 6 foreign key relationships created
- ✅ 3 test users inserted
- ✅ 3 roles created
- ✅ 5 permissions created
- ✅ User-role assignments complete
- ✅ Role-permission assignments complete
- ✅ No errors in execution

---

## 🎉 You're Ready!

Your database is set up and ready to use with the .NET application.

**Next Steps:**
1. ✅ Verify database with 04_VerifyData.sql
2. ✅ Update connection string in appsettings.Development.json
3. ✅ Run the application: `dotnet run --launch-profile https`
4. ✅ Test with provided credentials

---

**Happy Database Management!** 🚀
