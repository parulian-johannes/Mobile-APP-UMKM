@echo off
echo ========================================
echo   RESET DATABASE - WARUNG AJIB
echo ========================================
echo.
echo Membersihkan semua data...
echo.

"C:\xampp\mysql\bin\mysql.exe" -u root -h localhost warung_ajib < "D:\Mobile App UMKM\backend_api\database\reset_all_data.sql"

echo.
echo ========================================
echo   DATABASE SUDAH BERSIH!
echo ========================================
echo.
echo Data yang tersisa:
echo - 1 Admin (username: admin, password: password)
echo - 6 Produk bawaan
echo - 0 Pesanan
echo - 0 Pelanggan
echo.
pause
