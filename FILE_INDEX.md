# 📚 DRM System - File Index

Panduan cepat untuk menemukan file yang Anda butuhkan.

## 📖 Documentation Files

| File | Description | Location |
|------|-------------|----------|
| `README.md` | Main documentation & setup guide | Root |
| `COMPLETED.md` | Project completion summary | Root |
| `PROJECT_STRUCTURE.md` | Architecture & structure details | Root |
| `API DRM.md` | Original API specifications | Root |
| `DRM Software Instruction.md` | Original DRM software specs | Root |
| `Reader Software Instruction.md` | Original reader specs | Root |

## 🔧 Setup & Scripts

| File | Purpose | Location |
|------|---------|----------|
| `setup.ps1` | Automated setup script (Windows) | Root |

## 🗄️ Backend API (Laravel)

### Configuration
| File | Purpose |
|------|---------|
| `.env.example` | Environment template |
| `composer.json` | PHP dependencies |
| `config/auth.php` | Authentication config |
| `config/jwt.php` | JWT settings |

### Database
| File | Purpose |
|------|---------|
| `database/migrations/create_users_table.php` | Users schema |
| `database/migrations/create_products_table.php` | Products schema |
| `database/migrations/create_user_product_access_table.php` | Access control |
| `database/migrations/create_access_logs_table.php` | Activity logging |
| `database/seeders/DatabaseSeeder.php` | Sample data |

### Models
| File | Purpose |
|------|---------|
| `app/Models/User.php` | User model with JWT |
| `app/Models/Product.php` | Product model |
| `app/Models/AccessLog.php` | Logging model |

### Controllers
| File | Purpose |
|------|---------|
| `app/Http/Controllers/Api/AuthController.php` | Authentication |
| `app/Http/Controllers/Api/DRMController.php` | DRM operations |
| `app/Http/Controllers/Api/Admin/ProductController.php` | Product CRUD |
| `app/Http/Controllers/Api/Admin/UserAccessController.php` | Access management |

### Middleware
| File | Purpose |
|------|---------|
| `app/Http/Middleware/AdminMiddleware.php` | Admin protection |

### Routes
| File | Purpose |
|------|---------|
| `routes/api.php` | All API endpoints |

## 🔐 DRM Software (Flutter)

### Main App
| File | Purpose |
|------|---------|
| `lib/main.dart` | App entry point |
| `pubspec.yaml` | Flutter dependencies |

### Services
| File | Purpose |
|------|---------|
| `lib/services/crypto_service.dart` | Low-level crypto (AES, Twofish, RSA) |
| `lib/services/drm_service.dart` | High-level DRM operations |

### Providers
| File | Purpose |
|------|---------|
| `lib/providers/encryption_provider.dart` | State management |

### Screens
| File | Purpose |
|------|---------|
| `lib/screens/home_screen.dart` | Main encryption UI |

### Widgets
| File | Purpose |
|------|---------|
| `lib/widgets/file_selector.dart` | File selection widget |
| `lib/widgets/algorithm_selector.dart` | Algorithm choice widget |
| `lib/widgets/encryption_button.dart` | Encrypt button |
| `lib/widgets/result_card.dart` | Success result display |

## 📱 Reader Software (Flutter)

### Main App
| File | Purpose |
|------|---------|
| `lib/main.dart` | App entry point |
| `pubspec.yaml` | Flutter dependencies |

### Services
| File | Purpose |
|------|---------|
| `lib/services/api_service.dart` | Backend API integration |
| `lib/services/reader_drm_service.dart` | Decryption service |

### Providers
| File | Purpose |
|------|---------|
| `lib/providers/auth_provider.dart` | Authentication state |
| `lib/providers/library_provider.dart` | Library management |

### Screens
| File | Purpose |
|------|---------|
| `lib/screens/login_screen.dart` | Login/Register UI |
| `lib/screens/home_screen.dart` | Library home |
| `lib/screens/ebook_reader_screen.dart` | PDF reader |
| `lib/screens/video_player_screen.dart` | Video player |

### Widgets
| File | Purpose |
|------|---------|
| `lib/widgets/library_grid.dart` | Library grid layout |

## 🔍 Quick Navigation

### Want to understand crypto implementation?
→ `drm-software-flutter/lib/services/crypto_service.dart`
→ `reader-software-flutter/lib/services/reader_drm_service.dart`

### Want to see API endpoints?
→ `backend-laravel/routes/api.php`

### Want to modify database schema?
→ `backend-laravel/database/migrations/`

### Want to customize UI?
→ DRM: `drm-software-flutter/lib/screens/home_screen.dart`
→ Reader: `reader-software-flutter/lib/screens/`

### Want to add new features?
→ Backend: Add controller in `app/Http/Controllers/Api/`
→ DRM: Add service/widget in respective folders
→ Reader: Add screen/widget in respective folders

## 📊 File Statistics

**Backend (Laravel)**:
- 4 Migrations
- 3 Models
- 4 Controllers
- 1 Middleware
- 1 Seeder
- ~15 files total

**DRM Software (Flutter)**:
- 2 Services (crypto)
- 1 Provider
- 1 Screen
- 4 Widgets
- ~9 files total

**Reader Software (Flutter)**:
- 2 Services
- 2 Providers
- 4 Screens
- 1 Widget
- ~10 files total

**Documentation**:
- 6 Markdown files
- 1 PowerShell script

**Grand Total**: ~50+ source files

## 🎯 Development Workflow

1. **Setup**: Read `README.md` → Run `setup.ps1`
2. **Backend**: Work in `backend-laravel/`
3. **DRM Software**: Work in `drm-software-flutter/`
4. **Reader**: Work in `reader-software-flutter/`
5. **Testing**: Follow `README.md` testing section
6. **Docs**: Update relevant .md files

## 🚀 Common Tasks

### Add New Algorithm
1. Edit `drm-software-flutter/lib/services/crypto_service.dart`
2. Update algorithm enum
3. Add encrypt/decrypt methods
4. Update UI in `algorithm_selector.dart`

### Add New API Endpoint
1. Create method in controller
2. Add route in `routes/api.php`
3. Update `reader-software-flutter/lib/services/api_service.dart`

### Modify UI
1. DRM Software: Edit files in `drm-software-flutter/lib/screens/` or `widgets/`
2. Reader Software: Edit files in `reader-software-flutter/lib/screens/` or `widgets/`

### Change Database
1. Create new migration
2. Update model
3. Run `php artisan migrate`

## 📞 Need Help?

- **Setup Issues**: Check `README.md` troubleshooting section
- **API Questions**: See `backend-laravel/README.md`
- **DRM Software**: See `drm-software-flutter/README.md`
- **Reader Software**: See `reader-software-flutter/README.md`
- **Architecture**: See `PROJECT_STRUCTURE.md`
- **Completion Status**: See `COMPLETED.md`
