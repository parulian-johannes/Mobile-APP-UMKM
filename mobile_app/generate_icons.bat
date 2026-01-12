@echo off
echo ========================================
echo   GENERATE APP ICONS
echo ========================================
echo.

echo PENTING: Pastikan file logo.png sudah ada di folder assets\images\
echo.
pause

echo.
echo Generating app icons...
cd "%~dp0"
flutter pub get
flutter pub run flutter_launcher_icons

echo.
echo ========================================
echo   SELESAI!
echo ========================================
echo.
echo App icons berhasil di-generate!
echo Rebuild app untuk melihat hasilnya.
echo.
pause
