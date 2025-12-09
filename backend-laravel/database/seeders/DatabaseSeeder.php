<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\User;
use App\Models\Product;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Crypt;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        // Create admin user
        $admin = User::create([
            'name' => 'Admin User',
            'email' => 'admin@drm.com',
            'password' => Hash::make('admin123'),
            'role' => 'admin',
            'is_active' => true,
        ]);

        echo "✅ Admin created: admin@drm.com / admin123\n";

        // Create regular user
        $user = User::create([
            'name' => 'Test User',
            'email' => 'user@drm.com',
            'password' => Hash::make('user123'),
            'role' => 'user',
            'is_active' => true,
        ]);

        echo "✅ User created: user@drm.com / user123\n";

        // Create sample products
        $sampleKey1 = base64_encode(random_bytes(32));
        $product1 = Product::create([
            'product_type' => 'ebook',
            'title' => 'Sample Ebook - Cryptography Basics',
            'version' => '1.0',
            'description' => 'An introduction to cryptography and DRM systems',
            'drm_key' => Crypt::encryptString($sampleKey1),
            'algorithm' => 'AES',
            'is_active' => true,
        ]);

        echo "✅ Product created: {$product1->title} (ID: {$product1->id})\n";
        echo "   Raw Key: {$sampleKey1}\n";

        $sampleKey2 = base64_encode(random_bytes(32));
        $product2 = Product::create([
            'product_type' => 'video',
            'title' => 'Sample Video - DRM Tutorial',
            'version' => '1.0',
            'description' => 'Video tutorial about DRM implementation',
            'drm_key' => Crypt::encryptString($sampleKey2),
            'algorithm' => 'Twofish',
            'is_active' => true,
        ]);

        echo "✅ Product created: {$product2->title} (ID: {$product2->id})\n";
        echo "   Raw Key: {$sampleKey2}\n";

        // Grant access to user
        $user->products()->attach($product1->id, ['granted_at' => now()]);
        $user->products()->attach($product2->id, ['granted_at' => now()]);

        echo "✅ Access granted to user for both products\n";

        echo "\n🎉 Database seeded successfully!\n";
        echo "\n📝 Quick Start:\n";
        echo "   1. Login as user: user@drm.com / user123\n";
        echo "   2. Use Product ID {$product1->id} for encrypting ebook\n";
        echo "   3. Use Product ID {$product2->id} for encrypting video\n";
    }
}
