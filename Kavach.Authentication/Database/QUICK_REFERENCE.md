# 🚀 Quick Database Setup Reference

## 📂 Files Available

```
Database/
├── 00_CompleteSetup.sql          ← START HERE (Recommended)
├── 01_CreateSchema.sql
├── 02_SeedData.sql
├── 03_CleanupDatabase.sql
├── 04_VerifyData.sql
├── 05_Statistics.sql
├── DATABASE_SETUP_GUIDE.md
└── QUICK_REFERENCE.md            (This file)
```

---

## ⚡ 2-Minute Setup

### **Step 1: Create Database**
In SQL Server Management Studio:
```sql
CREATE DATABASE [KavachAuthenticationDev];
```

### **Step 2: Run Setup Script**
1. Open `00_CompleteSetup.sql`
2. Copy all content
3. Paste into new query in SSMS
4. Press `F5`
5. Done! ✅

---

## 🎯 Database Layout

**6 Tables:**
```
Users ──┬──→ UserRoles ──→ Roles ──┬──→ RolePermissions ──→ Permissions
		│                          │
		└──→ RefreshTokens ────────┘
```

---

## 👤 Test Users

| User | Password | Role |
|------|----------|------|
| admin | password | Admin |
| user | password | User |
| developer | password | Developer |

---

## 🛠️ Script Purposes

| Script | Does | When to Use |
|--------|------|------------|
| 00_CompleteSetup.sql | Everything | First time setup |
| 01_CreateSchema.sql | Create tables only | Manual step-by-step |
| 02_SeedData.sql | Insert test data | Manual step-by-step |
| 03_CleanupDatabase.sql | Delete all tables | Reset database |
| 04_VerifyData.sql | Show all data | Verify setup worked |
| 05_Statistics.sql | Show DB stats | Maintenance check |

---

## 📊 Data Inserted

After setup:
- **3 Users** (admin, user, developer)
- **3 Roles** (Admin, User, Developer)
- **5 Permissions** (read, write, update, delete, admin)
- **3 User-Role assignments**
- **10 Role-Permission assignments**

---

## 🔗 Connection Strings

**Development:**
```
Server=(local);Database=KavachAuthenticationDev;Trusted_Connection=true;TrustServerCertificate=true;
```

**Production:**
```
Server=your-server;Database=KavachAuthenticationProd;User Id=sa;Password=YourPassword;Encrypt=true;
```

---

## ✅ Verify Setup

```sql
-- Check tables exist
SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = 'dbo';

-- Check test data
SELECT COUNT(*) as UserCount FROM Users;
SELECT COUNT(*) as RoleCount FROM Roles;
SELECT COUNT(*) as PermissionCount FROM Permissions;
```

Expected results: 3 users, 3 roles, 5 permissions

---

## 🔧 Common Commands

**View Users:**
```sql
SELECT * FROM Users;
```

**View User Roles:**
```sql
SELECT u.Username, r.Name as Role
FROM UserRoles ur
INNER JOIN Users u ON ur.UserId = u.Id
INNER JOIN Roles r ON ur.RoleId = r.Id;
```

**View Role Permissions:**
```sql
SELECT r.Name as Role, p.Name as Permission
FROM RolePermissions rp
INNER JOIN Roles r ON rp.RoleId = r.Id
INNER JOIN Permissions p ON rp.PermissionId = p.Id;
```

**Reset Database:**
```sql
-- Run 03_CleanupDatabase.sql to drop all tables
-- Then run 00_CompleteSetup.sql to recreate
```

---

## ⚠️ Important!

- ⚠️ Test passwords are NOT secure - change before production
- ⚠️ Always backup before running cleanup scripts
- ⚠️ Foreign key relationships are enforced (CASCADE DELETE enabled)
- ⚠️ Unique constraints prevent duplicate usernames and emails

---

## 🎓 Next Steps

1. ✅ Execute `00_CompleteSetup.sql`
2. ✅ Run `04_VerifyData.sql` to verify
3. ✅ Update connection string in `appsettings.Development.json`
4. ✅ Run application: `dotnet run --launch-profile https`

---

## 📚 For More Details

See: `DATABASE_SETUP_GUIDE.md`

---

**Setup Complete!** 🎉
