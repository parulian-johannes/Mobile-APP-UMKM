# Warung Ajib - UMKM Mobile & Web App

Aplikasi lengkap untuk UMKM dengan Mobile App (Flutter) untuk user dan Web Admin (PHP) untuk pengelolaan.

## 📱 Fitur Mobile App (Flutter)

### Authentication
- ✅ Splash Screen dengan animasi modern
- ✅ Login & Register dengan validasi
- ✅ Social Login (Google & Facebook) - Coming Soon
- ✅ Modern Material 3 Design

### Produk & Belanja
- ✅ Katalog produk dengan grid layout modern
- ✅ Detail produk dengan deskripsi lengkap
- ✅ Keranjang belanja dengan quantity control
- ✅ Checkout dengan form alamat pengiriman
- ✅ Upload bukti pembayaran
- ✅ History belanja dengan status pesanan

### Profile & Menu
- ✅ Update profile (nama, no HP, alamat)
- ✅ Call Center (Coming Soon)
- ✅ SMS Center (Coming Soon)
- ✅ Lokasi/Maps (Coming Soon)
- ✅ Logout

## 💻 Fitur Web Admin (PHP)

### Dashboard
- ✅ Statistik total produk, pesanan, pendapatan, pelanggan
- ✅ Pesanan terbaru
- ✅ UI Modern dengan Bootstrap 5

### Kelola Produk (CRUD)
- ✅ Tambah, edit, hapus produk
- ✅ Kelola stok dan harga
- ✅ Kategori produk (Makanan/Minuman)

### Kelola Pesanan
- ✅ List semua pesanan
- ✅ Update status pesanan
- ✅ Verifikasi pembayaran
- ✅ Detail pesanan lengkap

### Kelola Konsumen
- ✅ List semua pelanggan
- ✅ Detail informasi pelanggan

### Laporan Penjualan
- ✅ Laporan penjualan periodik
- ✅ Export ke Excel
- ✅ Export ke PDF

## 🗄️ Database Schema

### Tables:
- `users` - Data user dan admin
- `products` - Data produk
- `orders` - Data pesanan
- `order_details` - Detail item pesanan
- `payments` - Data pembayaran
- `settings` - Pengaturan aplikasi

## 🚀 Cara Install

### 1. Setup Backend API (PHP)

```bash
# Copy semua file dari folder backend_api ke server (XAMPP/WAMP)
# Path: C:/xampp/htdocs/warung_ajib/backend_api

# Import database
- Buka phpMyAdmin
- Buat database: warung_ajib
- Import file: backend_api/database/schema.sql

# Konfigurasi database (sudah ter-configure untuk localhost)
# Edit jika perlu: backend_api/config/database.php
```

**Default Admin Login:**
- Username: `admin`
- Password: `password`

### 2. Setup Web Admin

```bash
# Copy folder web_admin ke:
C:/xampp/htdocs/warung_ajib/web_admin

# Akses melalui browser:
http://localhost/warung_ajib/web_admin
```

### 3. Setup Mobile App (Flutter)

```bash
# Masuk ke folder mobile_app
cd mobile_app

# Install dependencies
flutter pub get

# Konfigurasi API URL
# Edit file: lib/utils/api_config.dart
# Ganti 'localhost' dengan IP server Anda

# Run aplikasi
flutter run
```

## 📐 Struktur Folder

```
Mobile App UMKM/
├── backend_api/
│   ├── api/
│   │   ├── auth/          # Login, register, social login
│   │   ├── products/      # CRUD produk
│   │   ├── orders/        # CRUD pesanan
│   │   ├── settings/      # Settings
│   │   └── users/         # Update profile
│   ├── config/
│   │   └── database.php   # Koneksi database
│   ├── database/
│   │   └── schema.sql     # Database schema
│   └── uploads/           # Upload files
│
├── mobile_app/
│   ├── lib/
│   │   ├── models/        # Data models
│   │   ├── providers/     # State management
│   │   ├── screens/       # UI screens
│   │   ├── utils/         # Utilities
│   │   ├── widgets/       # Reusable widgets
│   │   └── main.dart      # Entry point
│   └── pubspec.yaml       # Dependencies
│
└── web_admin/
    ├── assets/            # CSS, JS, images
    ├── includes/          # Header, footer
    ├── process/           # Backend processes
    ├── dashboard.php      # Dashboard
    ├── products.php       # Kelola produk
    ├── orders.php         # Kelola pesanan
    ├── customers.php      # Kelola konsumen
    ├── reports.php        # Laporan
    └── index.php          # Login page
```

## 🎨 UI/UX Features

### Mobile App
- ✨ Material 3 Design
- 🎨 Modern gradient colors
- 🌈 Smooth animations
- 📱 Responsive design
- 🎯 User-friendly navigation

### Web Admin
- 🎨 Bootstrap 5 modern design
- 📊 Interactive dashboard
- 📈 Real-time statistics
- 🔄 AJAX data loading
- 📱 Fully responsive

## 🔧 Tech Stack

### Mobile App
- Flutter 3.0+
- Provider (State Management)
- GetX (Navigation)
- HTTP/Dio (Networking)
- Shared Preferences (Local Storage)
- Google Fonts
- Image Picker

### Backend
- PHP 7.4+
- MySQL/MariaDB
- PDO (Database)
- REST API architecture

### Web Admin
- PHP 7.4+
- Bootstrap 5
- jQuery
- DataTables
- Chart.js (for reports)

## 📝 API Endpoints

### Authentication
- `POST /api/auth/login.php` - Login user/admin
- `POST /api/auth/register.php` - Register user
- `POST /api/auth/social_login.php` - Social login

### Products
- `GET /api/products/get_all.php` - Get all products
- `GET /api/products/get_detail.php?id={id}` - Get product detail

### Orders
- `POST /api/orders/create.php` - Create order
- `GET /api/orders/get_user_orders.php?user_id={id}` - Get user orders
- `POST /api/orders/upload_payment.php` - Upload payment proof

### Settings
- `GET /api/settings/get_all.php` - Get all settings

### Users
- `POST /api/users/update_profile.php` - Update user profile

## 🔐 Security Features

- Password hashing with bcrypt
- PDO prepared statements (SQL injection prevention)
- Session management for admin
- Input validation
- CORS headers configured

## 📱 Tested On

- ✅ Android (API 21+)
- ✅ iOS (Coming Soon)
- ✅ Chrome, Firefox, Safari (Web Admin)

## 🎯 Future Enhancements

- [ ] Push notifications
- [ ] Real-time order tracking
- [ ] Multiple payment gateways
- [ ] Rating & review system
- [ ] Loyalty points
- [ ] Promo & discount codes
- [ ] Multi-language support

## 👨‍💻 Developer

Dibuat dengan ❤️ oleh GitHub Copilot

## 📄 License

MIT License - Free to use and modify

## 📞 Support

Untuk bantuan dan support, silakan hubungi:
- Email: contact@warungajib.com
- WhatsApp: 081234567890

---

**Selamat menggunakan Warung Ajib! 🎉**
