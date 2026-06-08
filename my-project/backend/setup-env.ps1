# ============================================
# Apartment Management - Setup Environment
# ============================================
# This script sets up environment variables for the application
# Run this BEFORE deploying to Tomcat or running via NetBeans
#
# Usage: .\setup-env.ps1
# ============================================

Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║  🏢 Apartment Management - Environment Setup              ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# Check if running as administrator
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")

if (-not $isAdmin) {
    Write-Host "⚠️  This script should ideally run as Administrator for permanent environment variables" -ForegroundColor Yellow
    Write-Host "    Or you can manually set them in System Properties → Environment Variables" -ForegroundColor Yellow
    Write-Host ""
}

Write-Host "📝 Setting up environment variables..." -ForegroundColor Green
Write-Host ""

# Database Configuration
$dbServer = "localhost"
$dbPort = "1433"
$dbName = "ApartmentManagement"
$dbUser = "apartment"
$dbPassword = "Apartment@123!"

# Build JDBC URL
$jdbcUrl = "jdbc:sqlserver://${dbServer}:${dbPort};databaseName=${dbName};encrypt=true;trustServerCertificate=true"

# Set environment variables (for current session)
$env:DB_JDBC_URL = $jdbcUrl
$env:DB_USER = $dbUser
$env:DB_PASSWORD = $dbPassword

Write-Host "✅ Session Environment Variables Set:" -ForegroundColor Green
Write-Host "   DB_JDBC_URL: $($jdbcUrl.Substring(0, 50))..." -ForegroundColor White
Write-Host "   DB_USER: $dbUser" -ForegroundColor White
Write-Host "   DB_PASSWORD: $(('*' * $dbPassword.Length))" -ForegroundColor White
Write-Host ""

# Test connection
Write-Host "🧪 Testing database connection..." -ForegroundColor Cyan
try {
    $result = sqlcmd -S $dbServer -U $dbUser -P $dbPassword -Q "SELECT @@VERSION" -ErrorAction Stop 2>&1
    if ($result -like "*SQL Server*") {
        Write-Host "✅ Database connection successful!" -ForegroundColor Green
        Write-Host "   Server version: $(($result | Select-Object -First 1))" -ForegroundColor White
    } else {
        Write-Host "❌ Connection test failed" -ForegroundColor Red
    }
} catch {
    Write-Host "❌ Connection test failed: $_" -ForegroundColor Red
    Write-Host "   Make sure SQL Server is running and credentials are correct" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "📋 Database Information:" -ForegroundColor Cyan
Write-Host "   Server: $dbServer`:$dbPort" -ForegroundColor White
Write-Host "   Database: $dbName" -ForegroundColor White
Write-Host "   User: $dbUser" -ForegroundColor White
Write-Host ""

Write-Host "🚀 Next Steps:" -ForegroundColor Green
Write-Host "   1. If using NetBeans:" -ForegroundColor White
Write-Host "      - Right-click project → Run (F6)" -ForegroundColor White
Write-Host ""
Write-Host "   2. If using Tomcat:" -ForegroundColor White
Write-Host "      - Copy target/apartment-web.war to Tomcat/webapps/" -ForegroundColor White
Write-Host "      - Run: $env:CATALINA_HOME\bin\startup.bat" -ForegroundColor White
Write-Host "      - Visit: http://localhost:8080/apartment-web/" -ForegroundColor White
Write-Host ""
Write-Host "   3. Test Login:" -ForegroundColor White
Write-Host "      - Email: admin@apartment.com" -ForegroundColor White
Write-Host "      - Password: Admin@123" -ForegroundColor White
Write-Host ""

Write-Host "✨ Environment setup complete!" -ForegroundColor Green
Write-Host ""

# Optional: Save to permanent environment variables
if ($isAdmin) {
    Write-Host "💾 Save to Permanent Environment Variables?" -ForegroundColor Yellow
    $response = Read-Host "   Enter 'yes' to save (current session: no)"
    
    if ($response -eq "yes") {
        [Environment]::SetEnvironmentVariable("DB_JDBC_URL", $jdbcUrl, "User")
        [Environment]::SetEnvironmentVariable("DB_USER", $dbUser, "User")
        [Environment]::SetEnvironmentVariable("DB_PASSWORD", $dbPassword, "User")
        Write-Host "✅ Variables saved to permanent User environment" -ForegroundColor Green
        Write-Host "   Note: You may need to restart your application for changes to take effect" -ForegroundColor White
    }
}
