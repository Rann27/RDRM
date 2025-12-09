# DRM Backend API - Laravel

Backend API untuk sistem DRM dengan JWT authentication, product management, dan user access control.

## Requirements

- PHP >= 8.1
- Composer
- MySQL/MariaDB
- Laravel 10

## Installation

1. Install dependencies:
```bash
composer install
```

2. Copy environment file:
```bash
copy .env.example .env
```

3. Generate application key:
```bash
php artisan key:generate
```

4. Configure database di `.env`:
```
DB_DATABASE=drm_backend
DB_USERNAME=root
DB_PASSWORD=
```

5. Generate JWT secret:
```bash
php artisan jwt:secret
```

6. Run migrations:
```bash
php artisan migrate
```

7. (Optional) Seed database dengan admin user:
```bash
php artisan db:seed
```

8. Start server:
```bash
php artisan serve
```

API akan berjalan di `http://localhost:8000`

## API Endpoints

### Authentication
- `POST /api/v1/register` - Register user baru
- `POST /api/v1/login` - Login user
- `POST /api/v1/logout` - Logout user
- `POST /api/v1/refresh` - Refresh JWT token
- `GET /api/v1/me` - Get current user info

### DRM (Protected)
- `POST /api/v1/drm/check-access` - Check user access to product
- `POST /api/v1/drm/decrypt-key` - Get decryption key
- `POST /api/v1/drm/log/read` - Log read action
- `POST /api/v1/drm/log/play` - Log play action
- `GET /api/v1/drm/my-products` - Get user's products

### Admin (Protected, Admin Only)
- `GET /api/v1/admin/products` - List all products
- `POST /api/v1/admin/products` - Create product
- `GET /api/v1/admin/products/{id}` - Get product
- `PUT /api/v1/admin/products/{id}` - Update product
- `DELETE /api/v1/admin/products/{id}` - Delete product
- `POST /api/v1/admin/access/grant` - Grant access
- `POST /api/v1/admin/access/revoke` - Revoke access
- `GET /api/v1/admin/access/product/{id}/users` - Get product users
- `GET /api/v1/admin/access/user/{id}/products` - Get user products

## Database Schema

### Users
- id, name, email, password, role (admin/user), is_active

### Products
- id, product_type (ebook/video), title, version, description, drm_key, algorithm (AES/Twofish), original_filename, encrypted_filename, file_size, is_active

### User_Product_Access
- id, user_id, product_id, granted_at, revoked_at

### Access_Logs
- id, user_id, product_id, action (read/play/decrypt), device_id, ip_address

## Security

- JWT authentication dengan refresh token
- DRM keys encrypted menggunakan Laravel encryption
- Role-based access control (admin/user)
- Access logging untuk audit trail
