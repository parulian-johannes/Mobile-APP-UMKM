# Panduan Setup Google Sign-In & Facebook Login

## 🔵 GOOGLE SIGN-IN SETUP

### Langkah 1: Buat Firebase Project
1. Buka [Firebase Console](https://console.firebase.google.com/)
2. Klik "Add project" atau "Tambahkan project"
3. Nama project: **Warung Ajib Mobile**
4. Ikuti wizard setup (bisa disable Google Analytics kalau tidak perlu)

### Langkah 2: Tambahkan Android App ke Firebase
1. Di Firebase Console, klik icon Android (⚙️ > Project Settings)
2. Scroll ke bawah, klik "Add app" pilih Android
3. **Android package name**: `com.warungajib.mobile_app`
4. **App nickname**: Warung Ajib (opsional)
5. **Debug signing certificate SHA-1**: Dapatkan dengan command:
   ```
   cd android
   .\gradlew signingReport
   ```
   Copy SHA-1 dari output "Task :app:signingReport" bagian "Variant: debug"

6. Klik "Register app"
7. **Download file `google-services.json`**
8. Copy file tersebut ke: `mobile_app/android/app/google-services.json`
   (GANTI file dummy yang sudah ada)

### Langkah 3: Enable Google Sign-In
1. Di Firebase Console, masuk ke **Authentication** > **Sign-in method**
2. Klik **Google** > Enable
3. Pilih support email (email Anda)
4. Save

### Langkah 4: Dapatkan OAuth Client ID
1. Buka [Google Cloud Console](https://console.cloud.google.com/)
2. Pilih project Firebase yang baru dibuat (Warung Ajib Mobile)
3. Menu: **APIs & Services** > **Credentials**
4. Anda akan lihat 2 OAuth Client IDs otomatis:
   - **Web client** (auto-created by Google Service)
   - **Android client**
5. **PENTING**: Copy **Web client ID** (yang typenya "Web application")
   Format: `xxxxx-xxxxx.apps.googleusercontent.com`

### Langkah 5: Update File google-services.json
File yang di-download dari Firebase sudah berisi semua konfigurasi yang diperlukan.
Pastikan file tersebut ada di: `mobile_app/android/app/google-services.json`

---

## 🔴 FACEBOOK LOGIN SETUP

### Langkah 1: Buat Facebook App
1. Buka [Facebook Developers](https://developers.facebook.com/)
2. Login dengan akun Facebook Anda
3. Klik "My Apps" > "Create App"
4. Pilih type: **Consumer** atau **Business** (pilih Consumer untuk app umum)
5. **App name**: Warung Ajib Mobile
6. **App contact email**: email Anda
7. Klik "Create App"

### Langkah 2: Setup Facebook Login
1. Di Dashboard app, cari produk **Facebook Login**
2. Klik "Set Up" atau "Configure"
3. Pilih platform: **Android**
4. Ikuti wizard:
   - **Package Name**: `com.warungajib.mobile_app`
   - **Default Activity Class Name**: `com.warungajib.mobile_app.MainActivity`
   - **Key Hashes**: Dapatkan dengan command:
     ```powershell
     keytool -exportcert -alias androiddebugkey -keystore "%USERPROFILE%\.android\debug.keystore" | openssl sha1 -binary | openssl base64
     ```
     Password: `android`
     
     Copy output dan paste ke Key Hashes (contoh: `AbCdEfGhIjKlMnOpQrStUvWxYz=`)

5. Enable **Single Sign On**: Yes
6. Save Changes

### Langkah 3: Dapatkan App ID dan Client Token
1. Di Facebook App Dashboard, sidebar kiri pilih **Settings** > **Basic**
2. Copy **App ID** (contoh: `1234567890123456`)
3. Copy **App Secret** (klik "Show", masukkan password Facebook)
4. Untuk **Client Token**:
   - Scroll ke bawah ke bagian "Advanced"
   - Tab "Security"
   - Copy **Client Token**

### Langkah 4: Update File strings.xml
Buka file: `mobile_app/android/app/src/main/res/values/strings.xml`

Ganti nilai berikut dengan yang asli:
```xml
<string name="facebook_app_id">1234567890123456</string>  <!-- Ganti dengan App ID Anda -->
<string name="facebook_client_token">abc123def456ghi789</string>  <!-- Ganti dengan Client Token -->
<string name="fb_login_protocol_scheme">fb1234567890123456</string>  <!-- fb + App ID -->
```

### Langkah 5: Tambahkan Test Users (Development)
1. Di Facebook App Dashboard, sidebar kiri: **Roles** > **Test Users**
2. Add test users untuk testing
3. Atau tambahkan email Anda sendiri di **Roles** > **Administrators**

### Langkah 6: Pindahkan App ke Live Mode (Produksi)
**PENTING**: App baru dibuat dalam mode Development, hanya test users yang bisa login.

Untuk mode produksi:
1. Pastikan sudah isi **Privacy Policy URL** dan **Terms of Service URL**
2. Lengkapi **Data Deletion Instructions**
3. Sidebar: **App Review** > **Permissions and Features**
4. Request permission: `public_profile` dan `email` (biasanya otomatis approved)
5. Toggle switch di header: Development → **Live**

---

## ✅ TESTING

### Test Google Sign-In:
1. Buka app di device
2. Klik tombol "Google"
3. Pilih akun Google
4. Login berhasil → masuk ke HomeScreen

### Test Facebook Login:
1. Buka app di device
2. Klik tombol "Facebook"  
3. Login dengan akun Facebook (atau test user)
4. Allow permissions
5. Login berhasil → masuk ke HomeScreen

---

## 🔧 TROUBLESHOOTING

### Google Sign-In Error: "Developer Error"
- **Solusi**: SHA-1 certificate salah atau belum ditambahkan
- Dapatkan ulang SHA-1: `.\gradlew signingReport`
- Tambahkan di Firebase Console > Project Settings > Your apps > SHA certificate fingerprints

### Google Sign-In Error: "sign_in_failed"
- **Solusi**: Pastikan google-services.json sudah diganti dengan yang asli dari Firebase
- Rebuild app: `flutter clean` lalu `flutter run`

### Facebook Error: "Invalid Key Hash"
- **Solusi**: Key Hash salah
- Generate ulang dengan keytool command di atas
- Tambahkan di Facebook App Settings > Android Key Hashes

### Facebook Error: "App Not Setup"
- **Solusi**: Facebook App masih Development mode dan Anda bukan test user
- Tambahkan diri Anda sebagai Administrator atau Test User
- Atau pindahkan app ke Live mode (ikuti Langkah 6 di atas)

---

## 📝 FILE YANG PERLU DIGANTI

1. **`mobile_app/android/app/google-services.json`**
   - Download dari Firebase Console
   - Ganti file dummy yang ada

2. **`mobile_app/android/app/src/main/res/values/strings.xml`**
   - Update `facebook_app_id`
   - Update `facebook_client_token`
   - Update `fb_login_protocol_scheme`

3. Setelah update, rebuild app:
   ```bash
   cd mobile_app
   flutter clean
   flutter run -d RRCX500MF5V
   ```

---

## 🎯 BACKEND API (OPSIONAL)

Jika backend Anda (`backend_api/api/auth/social_login.php`) belum ada, buat file tersebut:

```php
<?php
require_once '../../config/database.php';

header('Access-Control-Allow-Origin: *');
header('Content-Type: application/json');
header('Access-Control-Allow-Methods: POST');
header('Access-Control-Allow-Headers: Content-Type');

$database = new Database();
$db = $database->getConnection();

$data = json_decode(file_get_contents("php://input"));

if (isset($data->provider) && isset($data->provider_id) && isset($data->email)) {
    
    // Check if user exists
    $query = "SELECT * FROM users WHERE email = :email OR 
              (provider = :provider AND provider_id = :provider_id) LIMIT 1";
    $stmt = $db->prepare($query);
    $stmt->bindParam(':email', $data->email);
    $stmt->bindParam(':provider', $data->provider);
    $stmt->bindParam(':provider_id', $data->provider_id);
    $stmt->execute();
    
    if ($stmt->rowCount() > 0) {
        // User exists, login
        $user = $stmt->fetch(PDO::FETCH_ASSOC);
        
        // Update provider info if needed
        if (empty($user['provider'])) {
            $update = "UPDATE users SET provider = :provider, provider_id = :provider_id 
                      WHERE user_id = :user_id";
            $stmt_update = $db->prepare($update);
            $stmt_update->bindParam(':provider', $data->provider);
            $stmt_update->bindParam(':provider_id', $data->provider_id);
            $stmt_update->bindParam(':user_id', $user['user_id']);
            $stmt_update->execute();
        }
        
        echo json_encode([
            'success' => true,
            'message' => 'Login successful',
            'data' => [
                'user_id' => $user['user_id'],
                'username' => $user['username'],
                'email' => $user['email'],
                'nama_lengkap' => $user['nama_lengkap'],
                'no_telepon' => $user['no_telepon'],
                'role' => $user['role']
            ]
        ]);
    } else {
        // Create new user
        $username = explode('@', $data->email)[0];
        $role = 'customer';
        
        $insert = "INSERT INTO users (username, email, nama_lengkap, provider, provider_id, role, created_at) 
                  VALUES (:username, :email, :nama_lengkap, :provider, :provider_id, :role, NOW())";
        $stmt_insert = $db->prepare($insert);
        $stmt_insert->bindParam(':username', $username);
        $stmt_insert->bindParam(':email', $data->email);
        $stmt_insert->bindParam(':nama_lengkap', $data->nama_lengkap);
        $stmt_insert->bindParam(':provider', $data->provider);
        $stmt_insert->bindParam(':provider_id', $data->provider_id);
        $stmt_insert->bindParam(':role', $role);
        
        if ($stmt_insert->execute()) {
            $user_id = $db->lastInsertId();
            
            echo json_encode([
                'success' => true,
                'message' => 'User created and logged in',
                'data' => [
                    'user_id' => $user_id,
                    'username' => $username,
                    'email' => $data->email,
                    'nama_lengkap' => $data->nama_lengkap,
                    'role' => $role
                ]
            ]);
        } else {
            echo json_encode([
                'success' => false,
                'message' => 'Failed to create user'
            ]);
        }
    }
} else {
    echo json_encode([
        'success' => false,
        'message' => 'Missing required parameters'
    ]);
}
?>
```

Jangan lupa update database schema untuk kolom `provider` dan `provider_id`:
```sql
ALTER TABLE users 
ADD COLUMN provider VARCHAR(20) NULL AFTER password,
ADD COLUMN provider_id VARCHAR(255) NULL AFTER provider;
```

---

## 📱 HASIL AKHIR

Setelah setup selesai:
- ✅ Login dengan username/password (existing)
- ✅ Login dengan Google (new)
- ✅ Login dengan Facebook (new)
- ✅ Logout berfungsi untuk semua metode login
- ✅ User data tersimpan di database dengan info provider

---

Jika ada masalah atau error, screenshot error messagenya dan saya bisa bantu troubleshoot!
