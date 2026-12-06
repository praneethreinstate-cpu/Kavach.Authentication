# 🎓 SQL Server Database Setup - Visual Guide

## 🌟 Getting Started (3 Simple Steps)

```
┌─────────────────────────────────────────────────┐
│  STEP 1: CREATE DATABASE IN SQL SERVER          │
├─────────────────────────────────────────────────┤
│                                                 │
│  Open SQL Server Management Studio (SSMS)      │
│  Connect to your SQL Server instance            │
│  Right-click "Databases" → New Database         │
│  Name: KavachAuthenticationDev                  │
│  Click OK                                        │
│                                                 │
└─────────────────────────────────────────────────┘
						   ↓
┌─────────────────────────────────────────────────┐
│  STEP 2: RUN COMPLETE SETUP SCRIPT              │
├─────────────────────────────────────────────────┤
│                                                 │
│  Open: 00_CompleteSetup.sql                     │
│  Select All (Ctrl+A)                            │
│  Copy (Ctrl+C)                                  │
│  New Query in SSMS (Ctrl+N)                     │
│  Paste (Ctrl+V)                                 │
│  Execute (F5)                                   │
│  Wait for completion (30 seconds)               │
│                                                 │
└─────────────────────────────────────────────────┘
						   ↓
┌─────────────────────────────────────────────────┐
│  STEP 3: VERIFY SETUP                           │
├─────────────────────────────────────────────────┤
│                                                 │
│  Open: 04_VerifyData.sql                        │
│  Select All (Ctrl+A)                            │
│  Copy (Ctrl+C)                                  │
│  New Query in SSMS (Ctrl+N)                     │
│  Paste (Ctrl+V)                                 │
│  Execute (F5)                                   │
│  View Results → Should see users, roles, perms  │
│                                                 │
└─────────────────────────────────────────────────┘
						   ↓
						✅ DONE!
```

---

## 📂 Database Folder Structure

```
Kavach.Authentication/Database/
│
├── 🎯 START HERE (Choose One):
│   ├── QUICK_REFERENCE.md              ← 2-minute quick start
│   ├── DATABASE_SCRIPTS_SUMMARY.md     ← Full overview
│   └── DATABASE_SETUP_GUIDE.md         ← Detailed guide
│
├── 🗄️ MAIN SCRIPTS:
│   ├── 00_CompleteSetup.sql            ← RECOMMENDED
│   ├── 01_CreateSchema.sql
│   ├── 02_SeedData.sql
│   └── 03_CleanupDatabase.sql
│
├── 🔧 UTILITY SCRIPTS:
│   ├── 04_VerifyData.sql               ← Verify setup
│   ├── 05_Statistics.sql               ← DB stats
│   └── README_SETUP.sql                ← Instructions
│
└── 📑 REFERENCE:
	└── INDEX.md                        ← This folder index
```

---

## 🎯 Choose Your Setup Path

### **Option A: Fastest Setup (Recommended)**
⏱️ **Time: 5 minutes**

```
Create Database
	   ↓
Execute: 00_CompleteSetup.sql
	   ↓
Execute: 04_VerifyData.sql
	   ↓
✅ Done!
```

**Best for:** Most users, development environments

---

### **Option B: Step-by-Step Setup**
⏱️ **Time: 10 minutes**

```
Create Database
	   ↓
Execute: 01_CreateSchema.sql
	   ↓
Execute: 02_SeedData.sql
	   ↓
Execute: 04_VerifyData.sql
	   ↓
✅ Done!
```

**Best for:** Learning, understanding each step

---

### **Option C: Reset & Recreate**
⏱️ **Time: 5 minutes**

```
Execute: 03_CleanupDatabase.sql
	   ↓
Execute: 00_CompleteSetup.sql
	   ↓
Execute: 04_VerifyData.sql
	   ↓
✅ Done!
```

**Best for:** Fixing broken setup, starting fresh

---

## 🗄️ Database Schema Diagram

```
┌──────────────────────────────────────────────────────────────┐
│                        DATABASE SCHEMA                        │
└──────────────────────────────────────────────────────────────┘

							Users
					  ┌─────────────┐
					  │ Id (PK)     │
					  │ Username    │◄──┐
					  │ Email       │   │ Unique
					  │ FirstName   │   │ Indexes
					  │ LastName    │   │
					  │ IsActive    │   │
					  │ CreatedAt   │   │
					  │ UpdatedAt   │◄──┘
					  │ LastLoginAt │
					  └─────────────┘
							│
					┌───────┴───────┐
					│               │
			  1:N   │          1:N  │
					│               │
			┌───────▼────────┐  ┌──▼──────────────┐
			│  UserRoles     │  │ RefreshTokens   │
			├────────────────┤  ├─────────────────┤
			│ UserId (FK)    │  │ Id (PK)         │
			│ RoleId (FK)    │  │ UserId (FK)     │
			│ AssignedAt     │  │ Token (Unique)  │
			└────────┬───────┘  │ ExpiryDate      │
					 │          │ IsRevoked       │
					 │          │ CreatedAt       │
				1:N  │          │ RevokedAt       │
					 │          └─────────────────┘
			┌────────▼────────┐
			│     Roles       │
			├────────────────┤
			│ Id (PK)        │
			│ Name (Unique)  │
			│ Description    │
			│ IsActive       │
			│ CreatedAt      │
			│ UpdatedAt      │
			└────────┬───────┘
					 │
				 1:N │
					 │
			┌────────▼──────────────┐
			│ RolePermissions       │
			├──────────────────────┤
			│ RoleId (FK)          │
			│ PermissionId (FK)    │
			│ AssignedAt           │
			└────────┬─────────────┘
					 │
				 1:N │
					 │
			┌────────▼──────────────┐
			│   Permissions        │
			├──────────────────────┤
			│ Id (PK)              │
			│ Name (Unique)        │
			│ Description          │
			│ IsActive             │
			│ CreatedAt            │
			│ UpdatedAt            │
			└──────────────────────┘

Legend:
  PK = Primary Key
  FK = Foreign Key
  1:N = One-to-Many Relationship
```

---

## 📊 Data Structure

```
┌───────────────────────────────────────────────────────────┐
│                      Test Data Created                      │
└───────────────────────────────────────────────────────────┘

USERS (3 records)
├─ admin     → Email: admin@kavach.com
├─ user      → Email: user@kavach.com
└─ developer → Email: developer@kavach.com

ROLES (3 records)
├─ Admin
├─ User
└─ Developer

PERMISSIONS (5 records)
├─ read   → Read resources
├─ write  → Write/create resources
├─ update → Update resources
├─ delete → Delete resources
└─ admin  → Administer system

USER-ROLE ASSIGNMENTS (3 records)
├─ admin     → Admin role
├─ user      → User role
└─ developer → Developer role

ROLE-PERMISSION ASSIGNMENTS (10 records)
├─ Admin role gets:
│  ├─ read, write, update, delete, admin
│
├─ User role gets:
│  ├─ read, update
│
└─ Developer role gets:
   ├─ read, write, update
```

---

## 🔐 Test Credentials

```
┌────────────────────────────────────────────────────────────┐
│          LOGIN WITH THESE TEST CREDENTIALS                 │
├────────────────────────────────────────────────────────────┤
│                                                             │
│  Admin User:                                                │
│    Username: admin                                          │
│    Password: password                                       │
│    Role:     Admin (All permissions)                        │
│                                                             │
│  Regular User:                                              │
│    Username: user                                           │
│    Password: password                                       │
│    Role:     User (read, update)                            │
│                                                             │
│  Developer:                                                 │
│    Username: developer                                      │
│    Password: password                                       │
│    Role:     Developer (read, write, update)                │
│                                                             │
├────────────────────────────────────────────────────────────┤
│  ⚠️ WARNING: These are TEST credentials only!               │
│  NEVER use in production!                                   │
└────────────────────────────────────────────────────────────┘
```

---

## 🌐 Connection Strings

### **Development (Windows Auth)**
```
Server=(local);Database=KavachAuthenticationDev;Trusted_Connection=true;TrustServerCertificate=true;
```

### **Development (SQL Auth)**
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

## 🔧 Application Configuration

### **appsettings.Development.json**
```json
{
  "ConnectionStrings": {
	"DefaultConnection": "Server=(local);Database=KavachAuthenticationDev;Trusted_Connection=true;TrustServerCertificate=true;"
  },
  "Jwt": {
	"Issuer": "kavach-auth",
	"Audience": "kavach-users",
	"SecretKey": "your-super-secret-key-min-32-chars-long!!!",
	"AccessTokenExpiryMinutes": 15,
	"RefreshTokenExpiryDays": 7
  },
  "Logging": {
	"LogLevel": {
	  "Default": "Information"
	}
  },
  "AllowedHosts": "*"
}
```

### **Program.cs**
The application will automatically:
1. Create database if it doesn't exist (in Dev/QA)
2. Apply pending migrations
3. Load configuration from appsettings.json
4. Register repositories and services
5. Configure JWT authentication

---

## ✅ Verification Steps

### **After Setup, Run These Checks:**

```sql
-- 1. Check tables exist
SELECT name FROM sys.tables WHERE schema_id = SCHEMA_ID('dbo');
-- Should return: Permissions, RefreshTokens, RolePermissions, Roles, UserRoles, Users

-- 2. Check test users
SELECT Username, Email, IsActive FROM Users;
-- Should return: admin, user, developer

-- 3. Check roles
SELECT Name FROM Roles;
-- Should return: Admin, Developer, User

-- 4. Check permissions
SELECT Name FROM Permissions;
-- Should return: admin, delete, read, update, write

-- 5. Check user-role assignments
SELECT u.Username, r.Name FROM UserRoles ur
INNER JOIN Users u ON ur.UserId = u.Id
INNER JOIN Roles r ON ur.RoleId = r.Id;
-- Should return: 3 assignments

-- 6. Check role-permission assignments
SELECT r.Name, p.Name FROM RolePermissions rp
INNER JOIN Roles r ON rp.RoleId = r.Id
INNER JOIN Permissions p ON rp.PermissionId = p.Id;
-- Should return: 10 assignments
```

---

## 🚀 Next Steps After Database Setup

```
1. ✅ Database created and populated
		   ↓
2. Update appsettings.Development.json
   Update connection string if needed
		   ↓
3. Run the application
   dotnet run --launch-profile https
		   ↓
4. Test the API
   POST /api/auth/login
   {
	 "username": "admin",
	 "password": "password"
   }
		   ↓
5. Receive JWT token
   {
	 "accessToken": "eyJhbGciOiJIUzI1NiIs...",
	 "refreshToken": "..."
   }
		   ↓
6. Use token to call protected endpoints
   Header: Authorization: Bearer <token>
		   ↓
7. 🎉 Application ready!
```

---

## 📞 Troubleshooting

### **Problem: "Database already exists"**
```
Solution: Choose a different database name
		  or delete existing database first
```

### **Problem: "Login failed for user"**
```
Solution: Check SQL Server is running
		  Verify username and password
		  Confirm server name is correct
```

### **Problem: "Cannot connect to server"**
```
Solution: Ensure SQL Server service is running
		  Check SQL Server is configured for TCP/IP
		  Try: (local) or . instead of localhost
```

### **Problem: "Duplicate key" error**
```
Solution: Run 03_CleanupDatabase.sql first
		  Then run 00_CompleteSetup.sql
		  This resets the database
```

### **Problem: "Foreign key constraint" error**
```
Solution: Run 01_CreateSchema.sql first
		  Ensure tables exist before seeding data
```

---

## 📚 File Guide

| File | Purpose | Action |
|------|---------|--------|
| **QUICK_REFERENCE.md** | Fast setup guide | Read first (2 min) |
| **DATABASE_SCRIPTS_SUMMARY.md** | Complete overview | Read for details (10 min) |
| **DATABASE_SETUP_GUIDE.md** | Detailed instructions | Read for troubleshooting |
| **00_CompleteSetup.sql** | Complete setup | Execute (recommended) |
| **01_CreateSchema.sql** | Schema only | Execute (manual setup) |
| **02_SeedData.sql** | Data only | Execute (manual setup) |
| **03_CleanupDatabase.sql** | Delete all | Execute (reset only) |
| **04_VerifyData.sql** | Show all data | Execute (verify) |
| **05_Statistics.sql** | DB stats | Execute (maintenance) |
| **INDEX.md** | Folder contents | Read for navigation |

---

## 🎯 Success Checklist

- [ ] Database created in SQL Server
- [ ] 00_CompleteSetup.sql executed successfully
- [ ] 04_VerifyData.sql shows 3 users, 3 roles, 5 permissions
- [ ] Connection string updated in appsettings.Development.json
- [ ] Application runs without errors
- [ ] Can login with admin/password
- [ ] Receive JWT token on successful login
- [ ] Can access protected endpoints with token

---

## 🎉 You're Ready!

```
╔════════════════════════════════════════════════════╗
║                                                    ║
║  ✅ Database Setup Complete!                       ║
║                                                    ║
║  Your Kavach Authentication database is ready:     ║
║  - 6 tables created                                ║
║  - 20+ indexes optimized                           ║
║  - Test data populated                             ║
║  - Relationships configured                        ║
║                                                    ║
║  Next: Update connection string and run app!       ║
║                                                    ║
║  Happy coding! 🚀                                  ║
║                                                    ║
╚════════════════════════════════════════════════════╝
```

---

**Questions?** Check `DATABASE_SETUP_GUIDE.md` for detailed troubleshooting!
