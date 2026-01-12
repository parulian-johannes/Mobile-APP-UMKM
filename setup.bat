@echo off
echo ========================================
echo   WARUNG AJIB - Setup Script
echo ========================================
echo.

echo Checking Flutter installation...
flutter --version
if %errorlevel% neq 0 (
    echo ERROR: Flutter not found! Please install Flutter SDK first.
    pause
    exit /b 1
)

echo.
echo ========================================
echo Installing Flutter dependencies...
echo ========================================
cd mobile_app
flutter clean
flutter pub get

echo.
echo ========================================
echo Checking for connected devices...
echo ========================================
flutter devices

echo.
echo ========================================
echo Setup completed successfully!
echo ========================================
echo.
echo Next steps:
echo 1. Make sure XAMPP is running (Apache + MySQL)
echo 2. Import database: backend_api/database/schema.sql
echo 3. Copy backend_api to C:\xampp\htdocs\warung_ajib\
echo 4. Copy web_admin to C:\xampp\htdocs\warung_ajib\
echo 5. Update API URL in mobile_app/lib/utils/api_config.dart
echo 6. Run: flutter run
echo.
echo For detailed guide, see: SETUP_GUIDE.md
echo.
pause
