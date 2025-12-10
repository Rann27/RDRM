<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\DRMController;
use App\Http\Controllers\Api\DRMEncryptionController;
use App\Http\Controllers\Api\Admin\ProductController;
use App\Http\Controllers\Api\Admin\UserAccessController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
*/

Route::prefix('v1')->group(function () {
    
    // Public routes
    Route::post('/register', [AuthController::class, 'register']);
    Route::post('/login', [AuthController::class, 'login']);
    
    // Public endpoint for DRM Software to store encrypted products (no auth needed)
    Route::post('/drm/store-product', [DRMEncryptionController::class, 'storeEncryptedProduct']);

    // User routes - session-based (will check auth in controller)
    Route::group([], function () {
        
        // Auth endpoints
        Route::post('/logout', [AuthController::class, 'logout']);
        Route::get('/me', [AuthController::class, 'me']);

        // DRM endpoints for users
        Route::prefix('drm')->group(function () {
            Route::post('/check-access', [DRMController::class, 'checkAccess']);
            Route::post('/decrypt-key', [DRMEncryptionController::class, 'getDecryptionKey']);
            Route::post('/log/read', [DRMController::class, 'logRead']);
            Route::post('/log/play', [DRMController::class, 'logPlay']);
            Route::get('/my-products', [DRMController::class, 'myProducts']);
        });
    });

    // Admin routes - using JWT
    Route::middleware('auth:api')->group(function () {
        Route::post('/refresh', [AuthController::class, 'refresh']);
        
        Route::prefix('admin')->group(function () {
            
            // Product management
            Route::apiResource('products', ProductController::class);

            // User access management
            Route::prefix('access')->group(function () {
                Route::post('/grant', [UserAccessController::class, 'grantAccess']);
                Route::post('/revoke', [UserAccessController::class, 'revokeAccess']);
                Route::get('/product/{productId}/users', [UserAccessController::class, 'productUsers']);
                Route::get('/user/{userId}/products', [UserAccessController::class, 'userProducts']);
            });
        });
    });
});
