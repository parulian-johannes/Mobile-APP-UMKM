# Quick Start - Warung Ajib

## 🚀 Super Cepat (5 Menit Setup!)

### 1. Database (2 menit)
```bash
1. Start XAMPP → Start Apache & MySQL
2. Buka http://localhost/phpmyadmin
3. New Database: warung_ajib
4. Import: backend_api/database/schema.sql
```

### 2. Backend (1 menit)
```bash
Copy folder:
- backend_api → C:\xampp\htdocs\warung_ajib\
- web_admin → C:\xampp\htdocs\warung_ajib\

Test: http://localhost/warung_ajib/web_admin
Login: admin / password
```

### 3. Mobile App (2 menit)
```bash
# Untuk Android Emulator, edit api_config.dart:
baseUrl = 'http://10.0.2.2/warung_ajib/backend_api'

# Run:
cd mobile_app
flutter pub get
flutter run
```

---

## 📝 Test Flow

1. **Register** → testuser / password123
2. **Browse** → Pilih produk
3. **Cart** → Tambah ke keranjang
4. **Checkout** → Isi alamat
5. **Payment** → Upload bukti

---

## 🐛 Quick Fix

**Error Connection?**
- Cek XAMPP running
- Test: http://localhost/warung_ajib/backend_api/api/products/get_all.php
- Emulator? Pakai IP: 10.0.2.2
- Device real? Pakai IP komputer (ipconfig)

**Error Database?**
- Cek database sudah di-import
- Username: root, Password: (kosong)

---

## 📱 Sample Login

**User:**
- Daftar dulu di mobile app

**Admin Web:**
- http://localhost/warung_ajib/web_admin
- Username: admin
- Password: password

---

## ✨ Done!

Lihat **SETUP_GUIDE.md** untuk panduan lengkap.
