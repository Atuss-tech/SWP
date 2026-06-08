# 🔐 APARTMENT MANAGEMENT - LOGIN SETUP & DEPLOYMENT GUIDE

## 📋 QUICK START

### ✅ Status Check
- [x] Database: `ApartmentManagement` ✅
- [x] SQL Server User: `apartment` ✅  
- [x] Test Users: Created ✅
- [x] Backend: Compiled ✅
- [x] WAR File: Built ✅

---

## 🔑 TEST CREDENTIALS

| Role | Email | Password | Status |
|------|-------|----------|--------|
| 👤 Admin | `admin@apartment.com` | `Admin@123` | ✅ Active |
| 🏠 Resident | `resident@apartment.com` | `Admin@123` | ✅ Active |
| 👨‍💼 Manager | `manager@example.com` | (Check DB) | ✅ Active |

---

## 🚀 DEPLOYMENT OPTIONS

### **OPTION 1: Deploy on Apache Tomcat 10** (Recommended)

#### Step 1: Download & Install Tomcat
```
1. Download: https://tomcat.apache.org/download-10.cgi
2. Extract to: C:\apache-tomcat-10.1
3. Set environment variable CATALINA_HOME=C:\apache-tomcat-10.1
```

#### Step 2: Deploy WAR File
```
1. Copy WAR file:
   From: backend\target\apartment-web.war
   To:   C:\apache-tomcat-10.1\webapps\

2. Start Tomcat:
   C:\apache-tomcat-10.1\bin\startup.bat

3. Wait for server to start (look for "Server startup" in logs)
```

#### Step 3: Test Login
```
1. Open browser: http://localhost:8080/apartment-web/
2. Click "Login"
3. Enter credentials:
   - Email: admin@apartment.com
   - Password: Admin@123
4. Click "Login"
```

---

### **OPTION 2: Deploy using NetBeans IDE** (Development)

#### Step 1: Configure in NetBeans
```
1. Open Project Properties (Right-click project → Properties)
2. Go to: Run
3. Set:
   - Server: Apache Tomcat 10.x
   - Context Path: /apartment-web
```

#### Step 2: Build & Run
```
1. Right-click project → Run (F6)
2. NetBeans will:
   - Clean & build project
   - Deploy to embedded Tomcat
   - Open browser automatically
```

#### Step 3: Test
```
1. Login page should open
2. Enter: admin@apartment.com / Admin@123
```

---

### **OPTION 3: Deploy on Other Servers** (Advanced)

#### For GlassFish:
```
1. Deploy WAR: asadmin deploy target/apartment-web.war
2. Access: http://localhost:8080/apartment-web/
```

#### For JBoss/WildFly:
```
1. Copy WAR to: JBOSS_HOME/standalone/deployments/
2. Start server
3. Access: http://localhost:8080/apartment-web/
```

---

## 🔧 DATABASE CONFIGURATION

### Current Connection Settings
```
Server:   localhost:1433
Database: ApartmentManagement
User:     apartment
Password: Apartment@123!
```

### Change Connection (if needed)

#### For Development:
```batch
REM Windows Command Prompt
set DB_JDBC_URL=jdbc:sqlserver://your-server:1433;databaseName=ApartmentManagement;encrypt=true;trustServerCertificate=true
set DB_USER=your-username
set DB_PASSWORD=your-password
```

#### For Production:
```powershell
# PowerShell
$env:DB_JDBC_URL = "jdbc:sqlserver://prod-server:1433;databaseName=ApartmentManagement;encrypt=true;trustServerCertificate=true"
$env:DB_USER = "prod-user"
$env:DB_PASSWORD = "prod-password"
```

---

## 🔐 SECURITY CHECKLIST

### Current Status
- ✅ Passwords hashed with BCrypt (cost factor: 12)
- ✅ SQL injection protected (PreparedStatements)
- ✅ Connection string uses encryption
- ✅ Trust server certificate enabled
- ✅ Session timeout: 30 minutes

### Before Production
- [ ] Change default test user passwords
- [ ] Enable HTTPS (change web.xml to CONFIDENTIAL)
- [ ] Set trustServerCertificate=false (use proper certificates)
- [ ] Create strong passwords for DB user
- [ ] Enable 2FA for admin accounts
- [ ] Review SecurityFilter configurations
- [ ] Setup proper logging/monitoring
- [ ] Configure firewall rules

---

## 📊 LOGIN FLOW DIAGRAM

```
┌─────────────┐
│ Login Form  │ (login.jsp)
│ (Browser)   │
└──────┬──────┘
       │ POST /api/v1/auth/login
       │ { email: "...", password: "..." }
       ▼
┌──────────────────┐
│ LoginServlet     │ (Request Handler)
└──────┬───────────┘
       │ Calls authenticate()
       ▼
┌──────────────────┐
│ LoginService     │ (Business Logic)
│ ├─ Validate      │
│ ├─ Find User     │
│ ├─ Verify Password│ ← BCrypt
│ └─ Return Response│
└──────┬───────────┘
       │ Calls findByEmail() / findByPhone()
       ▼
┌──────────────────┐
│ UserDAO          │ (Database Access)
│ ├─ SQL Query     │
│ └─ Parse Results │
└──────┬───────────┘
       │ SELECT * FROM users WHERE email = ?
       ▼
  SQL Server
```

---

## 🐛 TROUBLESHOOTING

### Problem: "Login failed for user 'apartment'"
```
Solution:
1. Verify SQL Server is running: Get-Service MSSQLSERVER
2. Test connection: sqlcmd -S localhost -U apartment -P Apartment@123!
3. Check user exists: EXEC sp_helplogins 'apartment'
```

### Problem: "Database connection pool not initialized"
```
Solution:
1. Check environment variables are set
2. Verify JDBC driver is in classpath
3. Check ConnectionUtil logs for errors
4. Verify SQL Server is accessible
```

### Problem: "Invalid login credentials"
```
Solution:
1. Verify user exists: SELECT * FROM users WHERE email = 'admin@apartment.com'
2. Check password hash: SELECT password_hash FROM users
3. Verify BCrypt matching is working
4. Check server logs for details
```

### Problem: "404 - Page not found"
```
Solution:
1. Check WAR deployment: http://localhost:8080/apartment-web/
2. Verify context path in web.xml
3. Check Tomcat webapps folder has the WAR
4. Restart Tomcat server
```

---

## 📝 LOG LOCATIONS

### Tomcat Logs
```
Windows:  C:\apache-tomcat-10.1\logs\catalina.out
Linux:    /opt/tomcat/logs/catalina.out
```

### Application Logs
- Check Tomcat console for Java logging output
- LoginService logs authentication attempts
- ConnectionUtil logs pool initialization
- UserDAO logs SQL queries

---

## ✨ NEXT STEPS

After successful login:

1. **Admin Dashboard**: Navigate to `/admin/dashboard.jsp`
2. **Create New Users**: Use admin panel
3. **Add Buildings**: Start adding apartment buildings
4. **Manage Floors**: Add floors to buildings
5. **Create Rooms**: Add rooms to floors

---

## 📞 SUPPORT

For issues:
1. Check logs (Tomcat console)
2. Verify database connection
3. Review `.env.example` configuration
4. Test SQL connection: `sqlcmd -S localhost -U apartment -P Apartment@123!`

---

**Last Updated:** June 4, 2026  
**Status:** ✅ Ready for Deployment
