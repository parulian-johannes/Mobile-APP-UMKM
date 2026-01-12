# 🚀 LANGKAH CEPAT - Setup Google & Facebook Login

## STATUS SAAT INI
✅ App sudah berjalan di Samsung Galaxy A55
✅ Tombol Google dan Facebook sudah muncul dan bisa diklik
✅ Backend API social_login.php sudah siap
⚠️ Menggunakan credentials DUMMY - perlu diganti dengan yang asli

## 📋 YANG PERLU DILAKUKAN

### 1️⃣ UPDATE DATABASE (5 menit)
1. Buka **phpMyAdmin**: http://localhost/phpmyadmin
2. Pilih database: `warung_ajib`
3. Tab **SQL**
4. Copy-paste isi file: `backend_api/database/add_social_login_columns.sql`
5. Klik **Go/Execute**

### 2️⃣ SETUP GOOGLE SIGN-IN (15 menit)

#### A. Buat Firebase Project
1. Buka: https://console.firebase.google.com/
2. **Add project** → Nama: `Warung Ajib Mobile`
3. Disable Google Analytics (tidak wajib)
4. Create Project

#### B. Tambah Android App
1. Click icon **Android** di Firebase
2. Package name: `com.warungajib.mobile_app`
3. **SHA-1 Certificate**: Dapatkan dengan:
   ```powershell
   cd "D:\Mobile App UMKM\mobile_app\android"
   .\gradlew signingReport
   ```
   Copy bagian `SHA1:` dari output (contoh: `AA:BB:CC:DD:...`)
   
4. Register app
5. **Download `google-services.json`**
6. **PENTING**: Copy file ke:
   ```
   D:\Mobile App UMKM\mobile_app\android\app\google-services.json
   ```
   GANTI file yang sudah ada!

#### C. Enable Authentication
1. Firebase Console → **Authentication**
2. Tab **Sign-in method**
3. Enable **Google**
4. Support email: (email Anda)
5. Save

### 3️⃣ SETUP FACEBOOK LOGIN (15 menit)

#### A. Buat Facebook App
1. Buka: https://developers.facebook.com/
2. **My Apps** → **Create App**
3. Type: **Consumer**
4. App name: `Warung Ajib Mobile`
5. Contact email: (email Anda)
6. Create App

#### B. Setup Facebook Login
1. Dashboard → **Add Product** → **Facebook Login** → Setup
2. Platform: **Android**
3. Package name: `com.warungajib.mobile_app`
4. Class name: `com.warungajib.mobile_app.MainActivity`
5. **Key Hash**: Dapatkan dengan:
   ```powershell
   keytool -exportcert -alias androiddebugkey -keystore "%USERPROFILE%\.android\debug.keystore" | openssl sha1 -binary | openssl base64
   ```
   Password: `android`
   Paste output ke Key Hashes

6. Save Changes

#### C. Dapatkan App ID & Client Token
1. Sidebar: **Settings** → **Basic**
2. Copy **App ID** (contoh: `123456789012345`)
3. Show dan copy **App Secret**
4. Sidebar: **Settings** → **Advanced** → Tab **Security**
5. Copy **Client Token**

#### D. Update strings.xml
Buka file: `D:\Mobile App UMKM\mobile_app\android\app\src\main\res\values\strings.xml`

Ganti bagian ini:
```xml
<string name="facebook_app_id">123456789012345</string>  <!-- Paste App ID -->
<string name="facebook_client_token">abc123def456</string>  <!-- Paste Client Token -->
<string name="fb_login_protocol_scheme">fb123456789012345</string>  <!-- fb + App ID -->
```

### 4️⃣ REBUILD APP (2 menit)
```powershell
cd "D:\Mobile App UMKM\mobile_app"
flutter clean
flutter run -d RRCX500MF5V
```

## ✅ TESTING

### Test Google Login:
1. Klik tombol **Google**
2. Pilih akun Google
3. Seharusnya masuk ke HomeScreen

### Test Facebook Login:
1. Klik tombol **Facebook**
2. Login dengan Facebook
3. Seharusnya masuk ke HomeScreen

## 🔧 TROUBLESHOOTING

### Google: "Developer Error"
❌ **Masalah**: SHA-1 salah atau belum ditambah
✅ **Solusi**: 
- Generate ulang SHA-1: `.\gradlew signingReport`
- Add ke Firebase: Settings → Your apps → Add fingerprint

### Google: "Sign in failed (10)"
❌ **Masalah**: google-services.json belum diganti
✅ **Solusi**: 
- Download ulang dari Firebase
- Copy ke `android/app/google-services.json`
- Rebuild: `flutter clean; flutter run`

### Facebook: "Invalid Key Hash"  
❌ **Masalah**: Key Hash salah
✅ **Solusi**:
- Generate ulang dengan keytool
- Pastikan password: `android`
- Add ke Facebook Settings → Android Key Hashes

### Facebook: "App Not Setup"
❌ **Masalah**: App masih Development mode
✅ **Solusi**:
- Add diri Anda sebagai Test User atau Admin
- Atau: Pindahkan app ke Live mode (perlu Privacy Policy URL)

## 📁 FILE PENTING

| File | Lokasi | Action |
|------|--------|--------|
| google-services.json | `android/app/` | ⚠️ WAJIB GANTI |
| strings.xml | `android/app/src/main/res/values/` | ⚠️ WAJIB UPDATE |
| add_social_login_columns.sql | `backend_api/database/` | ✅ Run di phpMyAdmin |

## 🎯 SETELAH SETUP

Setelah semua selesai:
- ✅ Login dengan Username/Password (existing)
- ✅ Login dengan Google (new)
- ✅ Login dengan Facebook (new)
- ✅ Logout berfungsi untuk semua metode
- ✅ User data tersimpan di database

---

📖 **Panduan Lengkap**: Lihat file `SETUP_SOCIAL_LOGIN.md` untuk detail lebih lanjut.

💡 **Butuh Bantuan?**: Screenshot error messagenya dan tanya saya!
