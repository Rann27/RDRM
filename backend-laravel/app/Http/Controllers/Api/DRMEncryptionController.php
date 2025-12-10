<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Product;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Log;

class DRMEncryptionController extends Controller
{
    /**
     * Store or update product with encrypted file metadata
     * Called by DRM Software after encrypting a file
     */
    public function storeEncryptedProduct(Request $request)
    {
        try {
            $validated = $request->validate([
                'product_type' => 'required|in:ebook,video',
                'title' => 'required|string|max:255',
                'version' => 'nullable|string|max:50',
                'description' => 'nullable|string',
                'encrypted_key' => 'required|string', // Base64 encoded encrypted symmetric key
                'algorithm' => 'required|in:AES,Twofish',
                'original_filename' => 'required|string',
                'encrypted_filename' => 'required|string',
                'file_size' => 'required|integer',
                'file_hash' => 'required|string', // SHA256 hash for verification
            ]);

            Log::info('Storing encrypted product from DRM software', [
                'title' => $validated['title'],
                'algorithm' => $validated['algorithm'],
                'file_hash' => $validated['file_hash']
            ]);

            // Check if product already exists with same file hash
            $existingProduct = Product::where('file_hash', $validated['file_hash'])->first();

            if ($existingProduct) {
                Log::info('Product with same file hash already exists', [
                    'product_id' => $existingProduct->id
                ]);

                return response()->json([
                    'success' => true,
                    'message' => 'Product already exists with this file',
                    'product' => [
                        'id' => $existingProduct->id,
                        'title' => $existingProduct->title,
                        'encrypted_filename' => $existingProduct->encrypted_filename,
                    ]
                ], 200);
            }

            // Create new product
            $product = Product::create([
                'product_type' => $validated['product_type'],
                'title' => $validated['title'],
                'version' => $validated['version'] ?? '1.0',
                'description' => $validated['description'],
                'drm_key' => $validated['encrypted_key'], // Store the encrypted symmetric key
                'algorithm' => $validated['algorithm'],
                'original_filename' => $validated['original_filename'],
                'encrypted_filename' => $validated['encrypted_filename'],
                'file_size' => $validated['file_size'],
                'file_hash' => $validated['file_hash'],
                'is_active' => true,
            ]);

            Log::info('New product created successfully', [
                'product_id' => $product->id,
                'title' => $product->title
            ]);

            return response()->json([
                'success' => true,
                'message' => 'Product created successfully',
                'product' => [
                    'id' => $product->id,
                    'title' => $product->title,
                    'product_type' => $product->product_type,
                    'algorithm' => $product->algorithm,
                    'encrypted_filename' => $product->encrypted_filename,
                    'version' => $product->version,
                ]
            ], 201);

        } catch (\Illuminate\Validation\ValidationException $e) {
            Log::error('Validation error storing encrypted product', [
                'errors' => $e->errors()
            ]);
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors' => $e->errors()
            ], 422);

        } catch (\Exception $e) {
            Log::error('Error storing encrypted product', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine()
            ]);

            return response()->json([
                'success' => false,
                'message' => 'Failed to store product: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Get encrypted key for decryption (for reader software)
     */
    public function getDecryptionKey(Request $request)
    {
        try {
            $validated = $request->validate([
                'product_id' => 'required|exists:products,id',
            ]);

            $user = Auth::guard('web')->user();

            if (!$user) {
                return response()->json(['error' => 'Unauthenticated'], 401);
            }

            // Check if user has access to this product
            $hasAccess = $user->products()
                ->where('product_id', $validated['product_id'])
                ->where(function ($query) {
                    $query->whereNull('expires_at')
                        ->orWhere('expires_at', '>', now());
                })
                ->exists();

            if (!$hasAccess) {
                Log::warning('User attempted to access product without permission', [
                    'user_id' => $user->id,
                    'product_id' => $validated['product_id']
                ]);

                return response()->json([
                    'success' => false,
                    'message' => 'You do not have access to this product'
                ], 403);
            }

            // Get product with encrypted key
            $product = Product::findOrFail($validated['product_id']);

            Log::info('Decryption key retrieved', [
                'user_id' => $user->id,
                'product_id' => $product->id
            ]);

            return response()->json([
                'success' => true,
                'drm_key' => $product->drm_key,
                'algorithm' => $product->algorithm,
                'product_type' => $product->product_type,
            ]);

        } catch (\Exception $e) {
            Log::error('Error retrieving decryption key', [
                'message' => $e->getMessage()
            ]);

            return response()->json([
                'success' => false,
                'message' => 'Failed to retrieve decryption key'
            ], 500);
        }
    }
}
