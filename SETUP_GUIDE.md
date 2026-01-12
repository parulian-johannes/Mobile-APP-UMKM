# 🚀 Panduan Setup Lengkap - Warung Ajib

## 📋 Prerequisites

Pastikan sudah terinstall:
- ✅ XAMPP (PHP 7.4+, MySQL)
- ✅ Flutter SDK (3.0+)
- ✅ Android Studio / VS Code
- ✅ Chrome (untuk testing web admin)

## 🔧 Langkah 1: Setup Backend & Database

### A. Start XAMPP
1. Buka XAMPP Control Panel
2. Start **Apache** dan **MySQL**

### B. Buat Database
1. Buka browser: `http://localhost/phpmyadmin`
2. Klik "**New**" untuk buat database baru
3. Nama database: `warung_ajib`
4. Collation: `utf8mb4_general_ci`
5. Klik "**Create**"

### C. Import Schema Database
1. Pilih database `warung_ajib` di sidebar
2. Klik tab "**Import**"
3. Klik "**Choose File**"
4. Pilih file: `backend_api/database/schema.sql`
5. Scroll ke bawah, klik "**Go**"
6. Tunggu hingga muncul pesan sukses

### D. Copy Files ke Server
```bash
# Copy folder backend_api
Source: D:\Mobile App UMKM\backend_api
Target: C:\xampp\htdocs\warung_ajib\backend_api

# Copy folder web_admin
Source: D:\Mobile App UMKM\web_admin
Target: C:\xampp\htdocs\warung_ajib\web_admin
```

### E. Test Backend API
Buka browser dan test endpoint:
```
http://localhost/warung_ajib/backend_api/api/products/get_all.php
```
Jika berhasil, akan muncul data produk dalam format JSON.

---

## 💻 Langkah 2: Test Web Admin

### A. Akses Web Admin
1. Buka browser: `http://localhost/warung_ajib/web_admin`
2. Halaman login akan muncul

### B. Login Admin
- **Username**: `admin`
- **Password**: `password`

### C. Test Fitur Web Admin
1. ✅ Dashboard - lihat statistik
2. ✅ Kelola Produk - tambah/edit/hapus produk
3. ✅ Kelola Pesanan - lihat dan update status pesanan
4. ✅ Kelola Konsumen - lihat data pelanggan
5. ✅ Laporan - export data

---

## 📱 Langkah 3: Setup Flutter Mobile App

### A. Cek IP Address Komputer
Untuk testing di device real, perlu tahu IP komputer:

**Windows:**
```cmd
ipconfig
```
Cari "IPv4 Address", contoh: `192.168.1.10`

**Note**: Jika test di emulator, pakai `10.0.2.2` (untuk Android Emulator)

### B. Update API Config
Edit file: `mobile_app\lib\utils\api_config.dart`

**Untuk Android Emulator:**
```dart
static const String baseUrl = 'http://10.0.2.2/warung_ajib/backend_api';
```

**Untuk Device Real (ganti dengan IP Anda):**
```dart
static const String baseUrl = 'http://192.168.1.10/warung_ajib/backend_api';
```

### C. Install Dependencies
```bash
cd "D:\Mobile App UMKM\mobile_app"
flutter pub get
```

### D. Run Aplikasi

**Di Emulator:**
```bash
flutter run
```

**Di Device Specific:**
```bash
# Lihat device yang tersedia
flutter devices

# Run di device tertentu
flutter run -d <device-id>
```

---

## 🧪 Langkah 4: Testing Aplikasi Mobile

### A. Test Flow User

1. **Splash Screen** ✨
   - App akan menampilkan splash screen 3 detik
   - Otomatis redirect ke login (jika belum login)

2. **Register Akun Baru** 📝
   - Klik "Daftar Sekarang"
   - Isi form:
     - Nama Lengkap: `Test User`
     - Username: `testuser`
     - Email: `test@example.com`
     - Password: `password123`
   - Klik "Daftar"

3. **Login** 🔐
   - Username/Email: `testuser` atau `test@example.com`
   - Password: `password123`
   - Klik "Login"

4. **Browse Produk** 🛍️
   - Lihat grid produk di home
   - Filter berdasarkan kategori
   - Tap produk untuk lihat detail

5. **Tambah ke Keranjang** 🛒
   - Di detail produk, pilih quantity
   - Klik "Tambah ke Keranjang"
   - Cek icon cart badge (jumlah item)

6. **Checkout** 💳
   - Tap icon cart di header
   - Review items di cart
   - Klik "Checkout"
   - Isi alamat pengiriman
   - Klik "Buat Pesanan"

7. **Upload Bukti Bayar** 📸
   - Setelah order dibuat, akan muncul halaman payment
   - Tap area upload untuk pilih gambar
   - Klik "Submit Pembayaran"

8. **Cek History** 📜
   - Buka menu > "History Belanja"
   - Lihat semua pesanan dengan status

9. **Update Profile** 👤
   - Buka menu > "Profile"
   - Edit nama, no HP, alamat
   - Klik "Update Profile"

---

## 🔧 Troubleshooting

### Problem: "Connection Refused" / "Failed to connect"

**Solusi:**
1. Pastikan XAMPP Apache & MySQL running
2. Test API di browser terlebih dahulu
3. Cek IP address sudah benar
4. Pastikan komputer & device di network yang sama
5. Disable firewall sementara (untuk testing)

### Problem: "404 Not Found"

**Solusi:**
1. Pastikan path folder benar: `C:\xampp\htdocs\warung_ajib\`
2. Cek URL di `api_config.dart` sudah benar
3. Test endpoint di browser dulu

### Problem: Database Error

**Solusi:**
1. Cek database sudah di-import
2. Cek username/password database di `backend_api/config/database.php`
3. Default: username=`root`, password=kosong

### Problem: Flutter Dependencies Error

**Solusi:**
```bash
flutter clean
flutter pub get
flutter pub upgrade
```

### Problem: Build Error di Android

**Solusi:**
Edit `android/app/build.gradle`, pastikan:
```gradle
minSdkVersion 21
targetSdkVersion 33
```

---

## 📊 Sample Data

Database sudah include sample data:

**Admin:**
- Username: `admin`
- Password: `password`

**Sample Products:**
- Es Teh Ajib - Rp 5,000
- Lumpia Semarang - Rp 15,000
- Jaipuran Spesial - Rp 10,000
- Kopi Susu Ajib - Rp 12,000
- Bakso Mercon - Rp 18,000
- Jus Alpukat - Rp 15,000

---

## 🎯 Langkah Selanjutnya (Optional)

### 1. Customize Branding
- Ganti logo/icon di `assets/images/`
- Update colors di `lib/utils/theme.dart`
- Ganti nama app di `pubspec.yaml`

### 2. Add Real Images
- Upload product images ke `backend_api/uploads/products/`
- Update database dengan nama file gambar

### 3. Configure Social Login
- Setup Firebase untuk Google Login
- Setup Facebook Developer App untuk FB Login
- Update credentials di mobile app

### 4. Setup Push Notifications
- Configure Firebase Cloud Messaging
- Implement di backend untuk send notif

### 5. Deploy to Production
- Upload backend ke hosting (Hostinger, Niagahoster, dll)
- Build APK: `flutter build apk --release`
- Upload ke Play Store

---

## 📞 Need Help?

Jika ada masalah:
1. ✅ Cek troubleshooting section di atas
2. ✅ Test endpoint API di browser
3. ✅ Lihat error message di console
4. ✅ Cek log XAMPP error

---

## ✨ Tips & Best Practices

1. **Development:**
   - Selalu test API endpoint di browser/Postman dulu
   - Gunakan hot reload Flutter untuk development cepat
   - Commit code secara berkala

2. **Testing:**
   - Test di multiple devices (various screen sizes)
   - Test dengan data real
   - Test edge cases (empty cart, no internet, dll)

3. **Production:**
   - Ganti password default admin
   - Enable SSL/HTTPS
   - Setup proper CORS policy
   - Implement rate limiting
   - Regular database backup

---

## 🎉 Selamat!

Aplikasi Warung Ajib siap digunakan! 

Fitur yang sudah tersedia:
- ✅ Authentication (Login/Register)
- ✅ Product Catalog
- ✅ Shopping Cart
- ✅ Checkout & Payment
- ✅ Order History
- ✅ Profile Management
- ✅ Admin Dashboard
- ✅ Product Management
- ✅ Order Management
- ✅ Customer Management
- ✅ Sales Report

**Happy coding! 🚀**
