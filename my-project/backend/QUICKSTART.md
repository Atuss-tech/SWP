# 🎯 QUICK REFERENCE - Login Setup

## ⚡ Quick Start (3 Steps)

### 1️⃣ Set Environment Variables
```powershell
# PowerShell
$env:DB_JDBC_URL = "jdbc:sqlserver://localhost:1433;databaseName=ApartmentManagement;encrypt=true;trustServerCertificate=true"
$env:DB_USER = "apartment"
$env:DB_PASSWORD = "Apartment@123!"

# OR run the script
.\setup-env.ps1
```

### 2️⃣ Deploy & Start Application

**Option A - NetBeans (Easiest)**
```
Right-click project → Run (F6)
```

**Option B - Tomcat**
```
1. Copy: backend\target\apartment-web.war → C:\apache-tomcat-10.1\webapps\
2. Run: C:\apache-tomcat-10.1\bin\startup.bat
3. Open: http://localhost:8080/apartment-web/
```

### 3️⃣ Login Test
```
Email:    admin@apartment.com
Password: Admin@123
```

---

## 🔐 Account Status
```
✅ admin@apartment.com       - ADMIN role (active)
✅ resident@apartment.com    - RESIDENT role (active)  
✅ manager@example.com       - MANAGEMENT role (active)
```

---

## 🗄️ Database
```
Server:   localhost:1433
Database: ApartmentManagement
User:     apartment
Password: Apartment@123!
```

---

## 📁 Key Files
```
backend/target/apartment-web.war           ← Deploy this
backend/src/main/java/.../LoginServlet.java
backend/src/main/java/.../LoginService.java
backend/src/main/java/.../UserDAO.java
backend/src/main/webapp/login.jsp
```

---

## 🧪 Test Connection
```powershell
sqlcmd -S localhost -U apartment -P Apartment@123!
```

---

## 📞 Common Issues

| Issue | Solution |
|-------|----------|
| Login failed | Check env vars, verify SQL Server running |
| 404 error | Deploy WAR to Tomcat/webapps, check context path |
| Connection refused | SQL Server not running: `net start MSSQLSERVER` |
| Password mismatch | Use exact credentials: `Admin@123` (uppercase A) |

---

**Last Updated:** June 4, 2026
