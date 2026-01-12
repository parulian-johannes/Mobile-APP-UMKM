# Setup Facebook Login - Panduan Lengkap

## MASALAH SEKARANG
Facebook login error: "Invalid app ID: The provided app ID does not look like a valid app ID"

## PENYEBAB
App ID yang dipakai sekarang (`1234567890123456`) adalah dummy/placeholder. Facebook memerlukan App ID REAL dari Facebook Developers Console.

## SOLUSI - LANGKAH DEMI LANGKAH

### STEP 1: Buat Facebook App
1. Buka browser dan pergi ke: https://developers.facebook.com/
2. Login dengan akun Facebook kamu
3. Klik **"My Apps"** di kanan atas
4. Klik **"Create App"**
5. Pilih tipe app: **"Consumer"** (untuk login pengguna biasa)
6. Klik **"Next"**
7. Isi form:
   - **App Name**: `Warung Ajib` (atau nama lain yang kamu mau)
   - **App Contact Email**: Email kamu
   - **Business Account**: Boleh dikosongkan (optional)
8. Klik **"Create App"**
9. Verifikasi keamanan jika diminta

### STEP 2: Dapatkan App ID dan Client Token
Setelah app dibuat:

1. Di halaman Dashboard app, lihat bagian **Settings > Basic**
2. Copy nilai berikut:
   - **App ID**: Contoh `987654321098765`
   - **App Secret**: JANGAN SHARE KE SIAPAPUN!
3. Scroll ke bawah, cari **"Client Token"**
   - Jika belum ada, klik **"Show"** atau **"Generate"**
   - Copy **Client Token**: Contoh `abc123def456ghi789jkl012mno345pq`

### STEP 3: Setup Facebook Login Product
1. Di sidebar kiri, klik **"Add Product"**
2. Cari **"Facebook Login"**, klik **"Set Up"**
3. Pilih platform: **"Android"**
4. Ikuti wizard setup:
   - **Package Name**: `com.warungajib.mobile_app`
   - **Default Activity Class Name**: `com.warungajib.mobile_app.MainActivity`

### STEP 4: Generate dan Tambahkan Key Hash
Jalankan command ini di PowerShell (dari folder project):

```powershell
cd "D:\Mobile App UMKM\mobile_app"
keytool -exportcert -alias androiddebugkey -keystore "$env:USERPROFILE\.android\debug.keystore" -storepass android | "C:\Program Files\Git\usr\bin\openssl.exe" base64
```

**JIKA ERROR "openssl not found"**, gunakan cara alternatif:
```powershell
keytool -exportcert -alias androiddebugkey -keystore "$env:USERPROFILE\.android\debug.keystore" -storepass android -file debug.txt
certutil -encode debug.txt debug_base64.txt
Get-Content debug_base64.txt | Select-Object -Skip 1 | Select-Object -SkipLast 1 | Out-String
```

Copy hasil output (Key Hash), contoh: `AbCdEfGhIjKlMnOpQrStUvWxYz0123=`

Paste Key Hash ini ke Facebook Developers Console:
- Di halaman **Facebook Login > Settings**
- Bagian **"Key Hashes"**
- Klik **"Save Changes"**

### STEP 5: Update strings.xml dengan App ID Real

Setelah dapat App ID dan Client Token dari Facebook:

**File**: `android/app/src/main/res/values/strings.xml`

Ganti nilai dummy dengan nilai REAL:
```xml
<string name="facebook_app_id">987654321098765</string>
<string name="facebook_client_token">abc123def456ghi789jkl012mno345pq</string>
<string name="fb_login_protocol_scheme">fb987654321098765</string>
```

Ganti angka contoh di atas dengan App ID dan Client Token REAL kamu!

### STEP 6: Test Mode untuk Development

Karena app Facebook baru statusnya **"Development Mode"**, hanya kamu (creator) yang bisa login.

Untuk tambah tester lain:
1. Di Facebook Developers Console
2. Klik **"Roles" > "Test Users"**
3. Klik **"Add Test Users"** atau **"Add Testers"**
4. Masukkan Facebook email teman/akun lain yang mau test

### STEP 7: Rebuild dan Test

Setelah update strings.xml dengan App ID real:

```powershell
cd "D:\Mobile App UMKM\mobile_app"
flutter clean
flutter run -d RRCX500MF5V
```

Test login dengan Facebook, HARUS BERHASIL!

### STEP 8: Go Live (Optional - Setelah Testing OK)

Untuk production (agar semua orang bisa login):
1. Di Facebook Developers Console
2. Klik **"App Mode"** toggle di atas
3. Switch dari **"Development"** ke **"Live"**
4. Facebook akan minta review app (jika perlu)

## TROUBLESHOOTING

### Error: "App Not Set Up"
- Pastikan Facebook Login product sudah di-setup
- Pastikan Key Hash sudah ditambahkan dengan benar

### Error: "Invalid Key Hash"
- Key Hash salah atau belum di-save
- Generate ulang Key Hash dan pastikan copy paste dengan benar

### Error: "App ID Mismatch"
- App ID di strings.xml tidak match dengan Facebook App
- Double check App ID di Facebook Developers Console

### Login Berhasil tapi "Data tidak lengkap"
- Ini error dari backend PHP, bukan Facebook
- Sudah diperbaiki dengan perubahan terakhir (login_type & social_id)

## CHECKLIST FINAL

- [ ] Facebook App sudah dibuat di developers.facebook.com
- [ ] App ID dan Client Token sudah dicopy
- [ ] Facebook Login product sudah di-setup
- [ ] Key Hash sudah digenerate dan ditambahkan
- [ ] strings.xml sudah diupdate dengan App ID real
- [ ] App sudah di-rebuild (flutter clean + run)
- [ ] Test login berhasil

## SUPPORT

Jika masih ada masalah:
1. Screenshot error yang muncul
2. Check log terminal untuk detail error
3. Pastikan semua step sudah diikuti dengan benar

Good luck! 🚀
