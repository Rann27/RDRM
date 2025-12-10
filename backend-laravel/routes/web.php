<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Admin\AdminAuthController;
use App\Http\Controllers\Admin\AdminDashboardController;
use App\Http\Controllers\Admin\AdminGrantController;
use App\Http\Controllers\Admin\AdminUserController;
use App\Http\Controllers\Admin\AdminProductController;

Route::get('/', function () {
    return response()->json([
        'message' => 'RDRM API Server',
        'version' => '1.0.0',
        'endpoints' => [
            'auth' => '/api/v1/auth',
            'drm' => '/api/v1/drm',
            'products' => '/api/v1/products',
            'access' => '/api/v1/access',
        ]
    ]);
});

// Alias for default Laravel auth (required by exception handler)
Route::get('/login', [AdminAuthController::class, 'showLogin'])->name('login');

// Admin Panel Routes
Route::prefix('admin')->name('admin.')->group(function () {
    // Login routes (guest only - redirect to dashboard if already authenticated)
    Route::middleware(['web', 'guest:web'])->group(function () {
        Route::get('/login', [AdminAuthController::class, 'showLogin']);
        Route::post('/login', [AdminAuthController::class, 'login'])->name('login.post');
    });

    // Protected admin routes
    Route::middleware(['web', 'auth:web', App\Http\Middleware\WebAdminMiddleware::class])->group(function () {
        Route::post('/logout', [AdminAuthController::class, 'logout'])->name('logout');
        Route::get('/dashboard', [AdminDashboardController::class, 'index'])->name('dashboard');
        
        // User management
        Route::get('/users', [AdminUserController::class, 'index'])->name('users.index');
        Route::get('/users/{id}', [AdminUserController::class, 'show'])->name('users.show');
        Route::post('/users/{id}/toggle', [AdminUserController::class, 'toggleStatus'])->name('users.toggle');
        
        // Grant management
        Route::get('/grants', [AdminGrantController::class, 'index'])->name('grants.index');
        Route::get('/grants/create', [AdminGrantController::class, 'create'])->name('grants.create');
        Route::post('/grants', [AdminGrantController::class, 'store'])->name('grants.store');
        Route::delete('/grants/{id}', [AdminGrantController::class, 'destroy'])->name('grants.destroy');
        
        // Product management
        Route::get('/products', [AdminProductController::class, 'index'])->name('products.index');
        Route::get('/products/create', [AdminProductController::class, 'create'])->name('products.create');
        Route::post('/products', [AdminProductController::class, 'store'])->name('products.store');
        Route::get('/products/{id}/edit', [AdminProductController::class, 'edit'])->name('products.edit');
        Route::put('/products/{id}', [AdminProductController::class, 'update'])->name('products.update');
        Route::delete('/products/{id}', [AdminProductController::class, 'destroy'])->name('products.destroy');
    });
});
