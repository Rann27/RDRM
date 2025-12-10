<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('products', function (Blueprint $table) {
            $table->id();
            $table->enum('product_type', ['ebook', 'video']);
            $table->string('title');
            $table->string('version')->default('1.0');
            $table->text('description')->nullable();
            $table->text('drm_key'); // Encrypted symmetric key (base64)
            $table->enum('algorithm', ['AES', 'Twofish'])->default('AES');
            $table->string('original_filename')->nullable();
            $table->string('encrypted_filename')->nullable();
            $table->bigInteger('file_size')->nullable();
            $table->string('file_hash')->unique()->nullable(); // SHA256 hash of encrypted file
            $table->boolean('is_active')->default(true);
            $table->timestamps();
            
            $table->index('file_hash');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('products');
    }
};
