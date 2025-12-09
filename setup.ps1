# Quick Start Script - Windows PowerShell

Write-Host "🚀 DRM System - Quick Start Setup" -ForegroundColor Cyan
Write-Host "=================================" -ForegroundColor Cyan
Write-Host ""

# Check requirements
Write-Host "📋 Checking requirements..." -ForegroundColor Yellow

# Check PHP
if (Get-Command php -ErrorAction SilentlyContinue) {
    $phpVersion = php -v | Select-String "PHP (\d+\.\d+)" | ForEach-Object { $_.Matches.Groups[1].Value }
    Write-Host "✅ PHP $phpVersion found" -ForegroundColor Green
} else {
    Write-Host "❌ PHP not found. Please install PHP 8.1+" -ForegroundColor Red
    exit 1
}

# Check Composer
if (Get-Command composer -ErrorAction SilentlyContinue) {
    Write-Host "✅ Composer found" -ForegroundColor Green
} else {
    Write-Host "❌ Composer not found. Please install Composer" -ForegroundColor Red
    exit 1
}

# Check Flutter
if (Get-Command flutter -ErrorAction SilentlyContinue) {
    $flutterVersion = flutter --version | Select-String "Flutter (\d+\.\d+\.\d+)" | ForEach-Object { $_.Matches.Groups[1].Value }
    Write-Host "✅ Flutter $flutterVersion found" -ForegroundColor Green
} else {
    Write-Host "❌ Flutter not found. Please install Flutter" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "🔧 Setting up Backend (Laravel)..." -ForegroundColor Yellow
Write-Host ""

Set-Location backend-laravel

# Install dependencies
Write-Host "📦 Installing PHP dependencies..." -ForegroundColor Cyan
composer install --quiet

# Setup environment
if (-not (Test-Path .env)) {
    Write-Host "📝 Creating .env file..." -ForegroundColor Cyan
    Copy-Item .env.example .env
}

# Generate keys
Write-Host "🔑 Generating application key..." -ForegroundColor Cyan
php artisan key:generate --quiet

Write-Host "🔑 Generating JWT secret..." -ForegroundColor Cyan
php artisan jwt:secret --quiet

# Database setup
Write-Host "🗄️  Setting up database..." -ForegroundColor Cyan
$dbSetup = Read-Host "Have you configured database in .env? (y/n)"
if ($dbSetup -eq 'y') {
    php artisan migrate --seed
    Write-Host "✅ Database migrated and seeded" -ForegroundColor Green
} else {
    Write-Host "⚠️  Please configure database in .env and run: php artisan migrate --seed" -ForegroundColor Yellow
}

Set-Location ..

Write-Host ""
Write-Host "🔧 Setting up DRM Software (Flutter)..." -ForegroundColor Yellow
Write-Host ""

Set-Location drm-software-flutter

Write-Host "📦 Installing Flutter dependencies..." -ForegroundColor Cyan
flutter pub get

Set-Location ..

Write-Host ""
Write-Host "🔧 Setting up Reader Software (Flutter)..." -ForegroundColor Yellow
Write-Host ""

Set-Location reader-software-flutter

Write-Host "📦 Installing Flutter dependencies..." -ForegroundColor Cyan
flutter pub get

Set-Location ..

Write-Host ""
Write-Host "🎉 Setup Complete!" -ForegroundColor Green
Write-Host ""
Write-Host "📝 Next Steps:" -ForegroundColor Cyan
Write-Host "1. Start Backend API:" -ForegroundColor White
Write-Host "   cd backend-laravel" -ForegroundColor Gray
Write-Host "   php artisan serve" -ForegroundColor Gray
Write-Host ""
Write-Host "2. Run DRM Software:" -ForegroundColor White
Write-Host "   cd drm-software-flutter" -ForegroundColor Gray
Write-Host "   flutter run -d windows" -ForegroundColor Gray
Write-Host ""
Write-Host "3. Run Reader Software:" -ForegroundColor White
Write-Host "   cd reader-software-flutter" -ForegroundColor Gray
Write-Host "   flutter run -d windows" -ForegroundColor Gray
Write-Host ""
Write-Host "📚 Login Credentials (if seeded):" -ForegroundColor Cyan
Write-Host "   Admin: admin@drm.com / admin123" -ForegroundColor Gray
Write-Host "   User:  user@drm.com / user123" -ForegroundColor Gray
Write-Host ""
Write-Host "📖 Read README.md for detailed instructions" -ForegroundColor Yellow
