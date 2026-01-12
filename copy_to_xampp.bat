@echo off
echo ========================================
echo   WARUNG AJIB - Copy Files Script
echo ========================================
echo.

echo Creating target directory...
if not exist "C:\xampp\htdocs\warung_ajib" (
    mkdir "C:\xampp\htdocs\warung_ajib"
    echo Created: C:\xampp\htdocs\warung_ajib
) else (
    echo Directory already exists: C:\xampp\htdocs\warung_ajib
)

echo.
echo Copying backend_api folder...
xcopy "%~dp0backend_api" "C:\xampp\htdocs\warung_ajib\backend_api" /E /I /H /Y
if %errorlevel% equ 0 (
    echo [OK] backend_api copied successfully
) else (
    echo [ERROR] Failed to copy backend_api
    pause
    exit /b 1
)

echo.
echo Copying web_admin folder...
xcopy "%~dp0web_admin" "C:\xampp\htdocs\warung_ajib\web_admin" /E /I /H /Y
if %errorlevel% equ 0 (
    echo [OK] web_admin copied successfully
) else (
    echo [ERROR] Failed to copy web_admin
    pause
    exit /b 1
)

echo.
echo ========================================
echo   COPY COMPLETED SUCCESSFULLY!
echo ========================================
echo.
echo Files copied to: C:\xampp\htdocs\warung_ajib\
echo.
echo Next steps:
echo 1. Make sure XAMPP is running (Apache + MySQL)
echo 2. Import database: http://localhost/phpmyadmin
echo 3. Open web admin: http://localhost/warung_ajib/web_admin
echo.
pause
