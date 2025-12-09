# DRM System - Complete Setup Guide

Sistem DRM lengkap dengan 3 komponen utama:
1. **Backend API (Laravel)** - Product management & access control
2. **DRM Software (Flutter)** - Enkripsi file ebook/video
3. **Reader Software (Flutter)** - Dekripsi & baca file ber-DRM

## 🎯 System Overview

```
┌─────────────────────┐
│   DRM Software      │  Encrypt files with AES/Twofish + RSA
│   (Flutter)         │  → Output: .rbook / .rvid files
└─────────────────────┘
           │
           ▼
┌─────────────────────┐
│   Backend API       │  Store product info & DRM keys
│   (Laravel)         │  User authentication & access control
└─────────────────────┘
           │
           ▼
┌─────────────────────┐
│   Reader Software   │  Login, import files, decrypt & read
│   (Flutter)         │  PDF/Video player with DRM protection
└─────────────────────┘
```

## 📋 Requirements

### Backend (Laravel)
- PHP >= 8.1
- Composer
- MySQL/MariaDB
- Laravel 10

### Frontend (Flutter)
- Flutter SDK >= 3.0.0
- Dart SDK
- Visual Studio (Windows) / Xcode (macOS) / Build essentials (Linux)

## 🚀 Installation Steps

### 1. Setup Backend API (Laravel)

```bash
# Navigate to backend directory
cd backend-laravel

# Install dependencies
composer install

# Copy environment file
cp .env.example .env

# Edit .env and configure database
# DB_DATABASE=drm_backend
# DB_USERNAME=root
# DB_PASSWORD=

# Generate application key
php artisan key:generate

# Generate JWT secret
php artisan jwt:secret

# Run migrations
php artisan migrate

# (Optional) Create admin user
php artisan tinker
>>> $user = new App\Models\User();
>>> $user->name = 'Admin';
>>> $user->email = 'admin@example.com';
>>> $user->password = bcrypt('password');
>>> $user->role = 'admin';
>>> $user->save();
>>> exit

# Start server
php artisan serve
```

Backend akan berjalan di `http://localhost:8000`

### 2. Setup DRM Software (Flutter)

```bash
# Navigate to DRM software directory
cd drm-software-flutter

# Get dependencies
flutter pub get

# Run app
flutter run -d windows  # or macos/linux

# Build release (optional)
flutter build windows --release
```

### 3. Setup Reader Software (Flutter)

```bash
# Navigate to reader software directory
cd reader-software-flutter

# Get dependencies
flutter pub get

# Update API endpoint if needed (lib/services/api_service.dart)
# static const String baseUrl = 'http://localhost:8000/api/v1';

# Run app
flutter run -d windows  # or macos/linux

# Build release (optional)
flutter build windows --release
```

## 📖 Usage Workflow

### Step 1: Register & Login (Reader Software)

1. Buka **Reader Software**
2. Klik "Sign Up" untuk register
3. Masukkan nama, email, password
4. Login dengan credentials

### Step 2: Create Product (Backend - Admin)

Gunakan API atau Laravel Tinker untuk create product:

```bash
php artisan tinker

# Generate symmetric key (256-bit)
>>> $key = base64_encode(random_bytes(32));

# Create product
>>> $product = new App\Models\Product();
>>> $product->product_type = 'ebook'; // or 'video'
>>> $product->title = 'My First Book';
>>> $product->drm_key = Crypt::encryptString($key);
>>> $product->algorithm = 'AES'; // or 'Twofish'
>>> $product->save();
>>> echo "Product ID: " . $product->id;
>>> echo "\nKey (save this): " . $key;
```

Atau gunakan API endpoint:

```bash
# Login as admin first to get token
curl -X POST http://localhost:8000/api/v1/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@example.com","password":"password"}'

# Create product
curl -X POST http://localhost:8000/api/v1/admin/products \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -d '{
    "product_type": "ebook",
    "title": "My Book",
    "drm_key": "base64_encoded_key_here",
    "algorithm": "AES"
  }'
```

### Step 3: Grant Access (Backend - Admin)

```bash
php artisan tinker

# Grant access to user
>>> DB::table('user_product_access')->insert([
    'user_id' => 1,  // user ID
    'product_id' => 1,  // product ID
    'granted_at' => now(),
    'created_at' => now(),
    'updated_at' => now(),
]);
```

Atau via API:

```bash
curl -X POST http://localhost:8000/api/v1/admin/access/grant \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer ADMIN_TOKEN" \
  -d '{
    "user_id": 1,
    "product_id": 1
  }'
```

### Step 4: Encrypt File (DRM Software)

1. Buka **DRM Software**
2. Klik area "Select File"
3. Pilih file (EPUB, PDF, MP4, MKV, etc)
4. Pilih algoritma (AES-256 atau Twofish)
5. Masukkan Product ID yang sama dengan backend
6. Klik "Encrypt File"
7. File terenkripsi (.rbook atau .rvid) akan disimpan

### Step 5: Import & Read (Reader Software)

1. Di **Reader Software**, klik "Import File"
2. Pilih file .rbook atau .rvid
3. File akan muncul di library
4. Klik file untuk membuka
5. App akan:
   - Check access ke server ✓
   - Download decryption key ✓
   - Decrypt file ✓
   - Open reader/player ✓

## 🔐 Security Architecture

### Encryption Flow

```
Original File
    │
    ▼
[Generate 256-bit Symmetric Key]
    │
    ├──► Encrypt File with AES/Twofish
    │
    └──► Encrypt Key with RSA-2048
         │
         ▼
    [Create DRM Header]
         │
         ├─ product_id
         ├─ encrypted_key
         ├─ algorithm
         ├─ file_type
         └─ timestamp
         │
         ▼
    [.rbook / .rvid File]
```

### Decryption Flow

```
DRM File (.rbook/.rvid)
    │
    ▼
[Parse DRM Header]
    │
    ├──► product_id
    │
    ▼
[Check Access on Server]
    │
    ├──► User authenticated? ✓
    ├──► Has access to product? ✓
    │
    ▼
[Get Decryption Key from Server]
    │
    ▼
[Decrypt File Content]
    │
    ▼
[Display in Reader/Player]
```

## 🛠️ API Endpoints

### Authentication
- `POST /api/v1/register` - Register user
- `POST /api/v1/login` - Login user
- `POST /api/v1/logout` - Logout
- `POST /api/v1/refresh` - Refresh token
- `GET /api/v1/me` - Get current user

### DRM (User)
- `POST /api/v1/drm/check-access` - Check access
- `POST /api/v1/drm/decrypt-key` - Get decryption key
- `POST /api/v1/drm/log/read` - Log read action
- `POST /api/v1/drm/log/play` - Log play action
- `GET /api/v1/drm/my-products` - Get my products

### Admin
- `GET /api/v1/admin/products` - List products
- `POST /api/v1/admin/products` - Create product
- `PUT /api/v1/admin/products/{id}` - Update product
- `DELETE /api/v1/admin/products/{id}` - Delete product
- `POST /api/v1/admin/access/grant` - Grant access
- `POST /api/v1/admin/access/revoke` - Revoke access

## 📊 Database Schema

```sql
users
- id, name, email, password, role (admin/user), is_active

products
- id, product_type (ebook/video), title, version, description
- drm_key (encrypted), algorithm (AES/Twofish)
- original_filename, encrypted_filename, file_size, is_active

user_product_access
- id, user_id, product_id, granted_at, revoked_at

access_logs
- id, user_id, product_id, action (read/play/decrypt)
- device_id, ip_address, timestamps
```

## 🧪 Testing

### Test Encryption & Decryption

1. Encrypt a test file (e.g., sample.pdf) dengan DRM Software
2. Note the Product ID used
3. Create product di backend dengan ID yang sama
4. Grant access ke user
5. Import file di Reader Software
6. Open file - should decrypt successfully

### Test Access Control

1. Encrypt file dengan Product ID = 999
2. Don't create product in backend
3. Try to open in Reader Software
4. Should show "Access denied" error ✓

### Test API

```bash
# Health check
curl http://localhost:8000/api/v1/me

# Login
curl -X POST http://localhost:8000/api/v1/login \
  -H "Content-Type: application/json" \
  -d '{"email":"user@example.com","password":"password"}'
```

## 🎨 UI Features

### DRM Software
- Modern gradient background
- Drag & drop file selection
- Algorithm cards with animations
- Real-time progress indicator
- Recent files history
- Result card with file info

### Reader Software
- Login/Register screens with validation
- Tabbed interface (Books/Videos)
- Grid layout for library
- PDF viewer with page counter
- Video player with full controls
- User profile menu

## 📝 Notes

- DRM keys di-encrypt dengan Laravel encryption sebelum disimpan
- RSA keys generated per-session di DRM Software
- Decrypted files disimpan di temporary directory
- Files auto-deleted setelah reader/player ditutup
- Semua access di-log untuk audit trail
- JWT tokens auto-refresh sebelum expire

## 🔧 Troubleshooting

### Backend tidak bisa connect ke database
- Check .env database credentials
- Pastikan MySQL running
- Test connection: `php artisan migrate:status`

### Flutter dependencies error
- Run `flutter clean`
- Run `flutter pub get`
- Update Flutter: `flutter upgrade`

### Cannot connect to API
- Pastikan backend running di `http://localhost:8000`
- Check API_URL di `lib/services/api_service.dart`
- Disable firewall untuk port 8000

### File tidak bisa decrypt
- Check Product ID match antara DRM file dan database
- Verify user punya access via `user_product_access` table
- Check backend logs: `tail -f storage/logs/laravel.log`

## 📞 Support

Untuk pertanyaan atau issues, silakan buka issue di repository atau kontak developer.

## 📄 License

MIT License - Free to use and modify.
