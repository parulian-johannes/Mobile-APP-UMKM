@echo off
echo ========================================
echo GENERATE FACEBOOK KEY HASH
echo ========================================
echo.

echo Mencari debug.keystore...
if not exist "%USERPROFILE%\.android\debug.keystore" (
    echo ERROR: debug.keystore tidak ditemukan!
    echo Lokasi: %USERPROFILE%\.android\debug.keystore
    echo.
    echo Jalankan app Flutter dulu agar debug.keystore terbuat.
    pause
    exit /b 1
)

echo Debug keystore ditemukan!
echo.

echo Mencoba generate Key Hash...
echo.

REM Coba dengan OpenSSL dari Git
if exist "C:\Program Files\Git\usr\bin\openssl.exe" (
    echo Menggunakan OpenSSL dari Git...
    keytool -exportcert -alias androiddebugkey -keystore "%USERPROFILE%\.android\debug.keystore" -storepass android | "C:\Program Files\Git\usr\bin\openssl.exe" base64
    echo.
    echo COPY KEY HASH DI ATAS ^(termasuk tanda '=' di akhir^)!
    echo.
    goto :success
)

REM Alternatif: Export ke file
echo OpenSSL tidak ditemukan, menggunakan cara alternatif...
echo.

keytool -exportcert -alias androiddebugkey -keystore "%USERPROFILE%\.android\debug.keystore" -storepass android -file "%TEMP%\fb_debug.txt"
certutil -encode "%TEMP%\fb_debug.txt" "%TEMP%\fb_debug_base64.txt" >nul 2>&1

echo KEY HASH (COPY INI):
echo ========================================
powershell -Command "Get-Content '%TEMP%\fb_debug_base64.txt' | Select-Object -Skip 1 | Select-Object -SkipLast 1 | ForEach-Object { $_.Trim() } | Out-String"
echo ========================================
echo.

del "%TEMP%\fb_debug.txt" >nul 2>&1
del "%TEMP%\fb_debug_base64.txt" >nul 2>&1

:success
echo.
echo LANGKAH SELANJUTNYA:
echo 1. Copy Key Hash di atas
echo 2. Buka https://developers.facebook.com/
echo 3. Pilih app "Warung Ajib"
echo 4. Masuk ke Settings -^> Basic
echo 5. Scroll ke bawah ke bagian "Key Hashes"
echo 6. Paste Key Hash yang sudah di-copy
echo 7. Save Changes
echo.
pause
