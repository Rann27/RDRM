<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;
use Tymon\JWTAuth\Contracts\JWTSubject;

class User extends Authenticatable implements JWTSubject
{
    use HasApiTokens, HasFactory, Notifiable;

    protected $fillable = [
        'name',
        'email',
        'password',
        'role',
        'is_active',
    ];

    protected $hidden = [
        'password',
        'remember_token',
    ];

    protected $casts = [
        'email_verified_at' => 'datetime',
        'is_active' => 'boolean',
    ];

    public function getJWTIdentifier()
    {
        return $this->getKey();
    }

    public function getJWTCustomClaims()
    {
        return [];
    }

    public function products()
    {
        return $this->belongsToMany(Product::class, 'user_product_access')
            ->withPivot('granted_at', 'expires_at', 'revoked_at')
            ->withTimestamps();
    }

    public function accessLogs()
    {
        return $this->hasMany(AccessLog::class);
    }

    public function hasAccessToProduct($productId)
    {
        return $this->products()
            ->where('product_id', $productId)
            ->whereNull('user_product_access.revoked_at')
            ->where(function ($query) {
                $query->whereNull('user_product_access.expires_at')
                      ->orWhere('user_product_access.expires_at', '>', now());
            })
            ->exists();
    }
}
