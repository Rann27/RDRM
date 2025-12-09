# DRM Encryption Software

Software Flutter desktop untuk mengenkripsi ebook (EPUB, PDF) dan video (MP4, MKV, AVI) dengan algoritma **AES-256** atau **Twofish**, dikombinasi dengan **RSA-2048** untuk enkripsi key.

## Features

- ✅ Enkripsi file dengan AES-256 atau Twofish
- ✅ RSA-2048 hybrid encryption untuk key protection
- ✅ Custom file extension (.rbook untuk ebook, .rvid untuk video)
- ✅ DRM header dengan metadata (product_id, algorithm, timestamp)
- ✅ Progress indicator real-time
- ✅ Modern & beautiful UI dengan animasi
- ✅ Recent files history

## Installation

1. Install Flutter SDK (https://flutter.dev)

2. Install dependencies:
```bash
cd drm-software-flutter
flutter pub get
```

3. Run app:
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

1. **Select File**: Click area untuk pilih file (EPUB, PDF, MP4, MKV, AVI, MOV)
2. **Choose Algorithm**: Pilih AES-256 atau Twofish
3. **Enter Product ID**: Masukkan ID produk unik
4. **Encrypt**: Klik tombol "Encrypt File"
5. **Done**: File terenkripsi akan disimpan dengan ekstensi .rbook atau .rvid

## File Structure

```
drm-software-flutter/
├── lib/
│   ├── main.dart
│   ├── providers/
│   │   └── encryption_provider.dart
│   ├── screens/
│   │   └── home_screen.dart
│   ├── services/
│   │   ├── crypto_service.dart
│   │   └── drm_service.dart
│   └── widgets/
│       ├── file_selector.dart
│       ├── algorithm_selector.dart
│       ├── encryption_button.dart
│       └── result_card.dart
└── pubspec.yaml
```

## Encryption Details

### DRM File Format

```
[4 bytes: header length]
[header JSON: product_id, encrypted_key, algorithm, file_type, version, timestamp]
[encrypted file content with IV prepended]
```

### Encryption Process

1. Generate random 256-bit symmetric key (AES/Twofish)
2. Encrypt file content with symmetric key
3. Encrypt symmetric key with RSA-2048 public key
4. Create DRM header with metadata
5. Combine header + encrypted content

## Security

- **AES-256-CBC**: Industry standard, FIPS approved
- **Twofish-256-CBC**: High-security alternative to AES
- **RSA-2048-OAEP**: Asymmetric encryption for key protection
- **Random IV**: Unique initialization vector per file
- **PKCS7 Padding**: Standard padding for block ciphers
