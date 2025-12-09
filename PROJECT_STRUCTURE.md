# DRM System - Project Structure

```
BigProject/
│
├── backend-laravel/                 # Laravel Backend API
│   ├── app/
│   │   ├── Http/
│   │   │   ├── Controllers/
│   │   │   │   └── Api/
│   │   │   │       ├── AuthController.php
│   │   │   │       ├── DRMController.php
│   │   │   │       └── Admin/
│   │   │   │           ├── ProductController.php
│   │   │   │           └── UserAccessController.php
│   │   │   └── Middleware/
│   │   │       └── AdminMiddleware.php
│   │   └── Models/
│   │       ├── User.php
│   │       ├── Product.php
│   │       └── AccessLog.php
│   ├── database/
│   │   ├── migrations/
│   │   │   ├── create_users_table.php
│   │   │   ├── create_products_table.php
│   │   │   ├── create_user_product_access_table.php
│   │   │   └── create_access_logs_table.php
│   │   └── seeders/
│   │       └── DatabaseSeeder.php
│   ├── routes/
│   │   └── api.php
│   ├── config/
│   │   ├── auth.php
│   │   └── jwt.php
│   ├── .env.example
│   ├── composer.json
│   └── README.md
│
├── drm-software-flutter/            # Flutter DRM Encryption Software
│   ├── lib/
│   │   ├── main.dart
│   │   ├── providers/
│   │   │   └── encryption_provider.dart
│   │   ├── screens/
│   │   │   └── home_screen.dart
│   │   ├── services/
│   │   │   ├── crypto_service.dart
│   │   │   └── drm_service.dart
│   │   └── widgets/
│   │       ├── file_selector.dart
│   │       ├── algorithm_selector.dart
│   │       ├── encryption_button.dart
│   │       └── result_card.dart
│   ├── pubspec.yaml
│   └── README.md
│
├── reader-software-flutter/         # Flutter DRM Reader Software
│   ├── lib/
│   │   ├── main.dart
│   │   ├── providers/
│   │   │   ├── auth_provider.dart
│   │   │   └── library_provider.dart
│   │   ├── screens/
│   │   │   ├── login_screen.dart
│   │   │   ├── home_screen.dart
│   │   │   ├── ebook_reader_screen.dart
│   │   │   └── video_player_screen.dart
│   │   ├── services/
│   │   │   ├── api_service.dart
│   │   │   └── reader_drm_service.dart
│   │   └── widgets/
│   │       └── library_grid.dart
│   ├── pubspec.yaml
│   └── README.md
│
├── README.md                        # Main documentation
├── setup.ps1                        # Quick setup script
├── API DRM.md                       # API specs
├── DRM Software Instruction.md      # DRM software specs
└── Reader Software Instruction.md   # Reader software specs
```

## Component Descriptions

### 1. Backend Laravel (`backend-laravel/`)
**Purpose**: REST API untuk authentication, product management, dan DRM key distribution

**Key Files**:
- `AuthController.php` - JWT authentication (login, register, logout, refresh)
- `DRMController.php` - DRM operations (check access, get key, logging)
- `ProductController.php` - CRUD products (admin only)
- `UserAccessController.php` - Grant/revoke access (admin only)
- Migrations - Database schema
- Seeders - Sample data untuk testing

**Tech Stack**:
- Laravel 10
- JWT Auth (tymon/jwt-auth)
- MySQL
- PHP 8.1+

### 2. DRM Software (`drm-software-flutter/`)
**Purpose**: Desktop app untuk encrypt ebook/video dengan DRM protection

**Key Files**:
- `crypto_service.dart` - Low-level crypto (AES, Twofish, RSA)
- `drm_service.dart` - High-level DRM operations
- `encryption_provider.dart` - State management
- `home_screen.dart` - Main UI
- Widgets - UI components (file selector, algorithm selector, etc)

**Features**:
- File selection (EPUB, PDF, MP4, MKV, AVI, MOV)
- Algorithm choice (AES-256 / Twofish)
- RSA-2048 hybrid encryption
- Progress tracking
- Output: .rbook / .rvid files

**Tech Stack**:
- Flutter 3.0+
- encrypt package
- pointycastle (crypto)
- file_picker

### 3. Reader Software (`reader-software-flutter/`)
**Purpose**: Desktop app untuk login, import, dan read DRM-protected files

**Key Files**:
- `api_service.dart` - Backend API integration
- `reader_drm_service.dart` - Decryption service
- `auth_provider.dart` - Authentication state
- `library_provider.dart` - File management state
- `login_screen.dart` - Login/Register UI
- `home_screen.dart` - Library management
- `ebook_reader_screen.dart` - PDF reader
- `video_player_screen.dart` - Video player

**Features**:
- JWT authentication
- Import .rbook/.rvid files
- Auto-decrypt with server validation
- PDF viewer (flutter_pdfview)
- Video player (video_player + chewie)
- Activity logging

**Tech Stack**:
- Flutter 3.0+
- dio (HTTP client)
- flutter_pdfview
- video_player + chewie
- provider (state management)

## Data Flow

```
┌──────────────────┐
│  DRM Software    │
│  (Encrypt)       │
└────────┬─────────┘
         │ 1. Select file
         │ 2. Choose algorithm
         │ 3. Enter Product ID
         │ 4. Generate random key
         │ 5. Encrypt file
         │ 6. Encrypt key with RSA
         │ 7. Create DRM header
         ▼
    .rbook/.rvid
         │
         ▼
┌──────────────────┐
│  Backend API     │
│  (Manage)        │
├──────────────────┤
│ • Store product  │
│ • Store DRM key  │
│ • Manage access  │
└────────┬─────────┘
         │
         ▼
┌──────────────────┐
│ Reader Software  │
│ (Decrypt & Read) │
└──────────────────┘
    1. Login
    2. Import file
    3. Check access → API
    4. Get key → API
    5. Decrypt file
    6. Display content
    7. Log activity → API
```

## Security Layers

1. **File Encryption**: AES-256/Twofish with unique keys
2. **Key Encryption**: RSA-2048 for symmetric keys
3. **Server Encryption**: Laravel encryption for stored keys
4. **Authentication**: JWT tokens with refresh
5. **Access Control**: Server-side validation
6. **Activity Logging**: All access tracked

## Development Workflow

1. **Setup**: Run `setup.ps1` untuk install dependencies
2. **Backend**: Start dengan `php artisan serve`
3. **Create Product**: Seed database atau via API
4. **Encrypt**: Gunakan DRM Software untuk encrypt files
5. **Grant Access**: Via API atau Tinker
6. **Test**: Import & open di Reader Software

## API Architecture

```
/api/v1/
├── register (POST)
├── login (POST)
├── logout (POST)
├── refresh (POST)
├── me (GET)
├── drm/
│   ├── check-access (POST)
│   ├── decrypt-key (POST)
│   ├── log/read (POST)
│   ├── log/play (POST)
│   └── my-products (GET)
└── admin/
    ├── products/ (CRUD)
    └── access/
        ├── grant (POST)
        ├── revoke (POST)
        ├── product/{id}/users (GET)
        └── user/{id}/products (GET)
```

## File Format

### DRM File Structure
```
[4 bytes] Header Length
[N bytes] Header JSON
    {
        "product_id": 1,
        "encrypted_key": "base64...",
        "algorithm": "AES",
        "file_type": "ebook",
        "version": "1.0",
        "timestamp": "2024-..."
    }
[M bytes] Encrypted Content
    [16 bytes] IV
    [Rest] Encrypted Data
```

## Testing Checklist

- [ ] Backend API running
- [ ] Database migrated & seeded
- [ ] Can login to Reader Software
- [ ] Can encrypt file with DRM Software
- [ ] Can import file to Reader Software
- [ ] File opens and decrypts successfully
- [ ] Access control works (denied without permission)
- [ ] Activity logs recorded
- [ ] Token refresh works
- [ ] Admin endpoints protected

## Future Enhancements

- [ ] Web admin panel
- [ ] Device binding
- [ ] Watermarking
- [ ] Offline mode (cached keys)
- [ ] EPUB viewer improvement
- [ ] Batch encryption
- [ ] File sharing between users
- [ ] Analytics dashboard
- [ ] Mobile apps (iOS/Android)
