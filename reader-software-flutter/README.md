# DRM Reader Software

Flutter desktop application untuk membaca ebook (EPUB, PDF) dan video yang dilindungi DRM dengan sistem authentication dan access control.

## Features

- ✅ **Authentication System**: Login/Register dengan JWT
- ✅ **File Management**: Import dan manage file .rbook dan .rvid
- ✅ **Auto-decrypt**: Otomatis decrypt file saat dibuka
- ✅ **PDF Reader**: Built-in PDF viewer
- ✅ **Video Player**: Full-featured video player dengan controls
- ✅ **Access Control**: Validasi akses ke server sebelum decrypt
- ✅ **Activity Logging**: Log semua aktivitas read/play
- ✅ **Modern UI**: Beautiful interface dengan animations
- ✅ **Library Management**: Terpisah antara Books dan Videos

## Installation

1. Install Flutter SDK (https://flutter.dev)

2. Install dependencies:
```bash
cd reader-software-flutter
flutter pub get
```

3. Configure API endpoint di `lib/services/api_service.dart`:
```dart
static const String baseUrl = 'http://localhost:8000/api/v1';
```

4. Run app:
```bash
flutter run -d windows  # For Windows
flutter run -d macos    # For macOS
flutter run -d linux    # For Linux
```

## Build Release

```bash
flutter build windows --release
flutter build macos --release
flutter build linux --release
```

## How to Use

### 1. Login/Register
- Buka aplikasi, masukkan email dan password
- Atau klik "Sign Up" untuk register akun baru

### 2. Import Files
- Klik tombol "Import File" (floating action button)
- Pilih file .rbook atau .rvid dari storage
- File akan di-copy ke library aplikasi

### 3. Read/Play Content
- Klik pada item di library
- App akan:
  1. Check access ke server
  2. Download decryption key
  3. Decrypt file
  4. Open reader/player
  5. Log activity

### 4. Library Management
- Tab "Books": List semua ebook
- Tab "Videos": List semua video
- Refresh button: Reload library

## Architecture

```
reader-software-flutter/
├── lib/
│   ├── main.dart
│   ├── providers/
│   │   ├── auth_provider.dart
│   │   └── library_provider.dart
│   ├── screens/
│   │   ├── login_screen.dart
│   │   ├── home_screen.dart
│   │   ├── ebook_reader_screen.dart
│   │   └── video_player_screen.dart
│   ├── services/
│   │   ├── api_service.dart
│   │   └── reader_drm_service.dart
│   └── widgets/
│       └── library_grid.dart
└── pubspec.yaml
```

## API Integration

### Authentication Endpoints
- `POST /api/v1/login` - Login user
- `POST /api/v1/register` - Register new user
- `POST /api/v1/logout` - Logout user
- `POST /api/v1/refresh` - Refresh JWT token

### DRM Endpoints
- `POST /api/v1/drm/check-access` - Check user access
- `POST /api/v1/drm/decrypt-key` - Get decryption key
- `POST /api/v1/drm/log/read` - Log read activity
- `POST /api/v1/drm/log/play` - Log play activity
- `GET /api/v1/drm/my-products` - Get user's products

## Security Features

- **JWT Authentication**: Secure token-based auth
- **Automatic Token Refresh**: Seamless token renewal
- **Server-side Access Control**: Validate before decrypt
- **Encrypted Keys**: Keys encrypted on server
- **Activity Logging**: All access logged
- **Temporary Files**: Decrypted files auto-deleted

## Plugins Used

- **flutter_pdfview**: PDF rendering
- **vocsy_epub_viewer**: EPUB reading (basic)
- **video_player + chewie**: Video playback
- **dio**: HTTP client with interceptors
- **provider**: State management
- **shared_preferences**: Local storage
- **encrypt + pointycastle**: Cryptography

## Notes

- Decrypted files disimpan di temporary directory
- Files otomatis dihapus saat reader/player ditutup
- Membutuhkan koneksi internet untuk validasi access
- EPUB viewer basic implementation (bisa diperluas)
