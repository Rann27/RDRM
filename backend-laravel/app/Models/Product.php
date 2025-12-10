<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Product extends Model
{
    use HasFactory;

    protected $fillable = [
        'product_type',
        'title',
        'version',
        'description',
        'drm_key',
        'algorithm',
        'original_filename',
        'encrypted_filename',
        'file_size',
        'file_hash',
        'is_active',
    ];

    protected $casts = [
        'is_active' => 'boolean',
        'file_size' => 'integer',
    ];

    public function users()
    {
        return $this->belongsToMany(User::class, 'user_product_access')
            ->withPivot('granted_at', 'revoked_at')
            ->withTimestamps();
    }

    public function accessLogs()
    {
        return $this->hasMany(AccessLog::class);
    }

    public function getFileExtensionAttribute()
    {
        return $this->product_type === 'ebook' ? 'rbook' : 'rvid';
    }
}
