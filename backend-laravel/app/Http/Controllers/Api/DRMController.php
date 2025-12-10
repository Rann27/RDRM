<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\AccessLog;
use App\Models\Product;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Validator;

class DRMController extends Controller
{
    /**
     * Check if user has access to a product
     */
    public function checkAccess(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'product_id' => 'required|exists:products,id',
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        // Explicitly use web guard for session-based auth
        $user = Auth::guard('web')->user();

        if (!$user) {
            return response()->json(['error' => 'Unauthenticated'], 401);
        }

        $productId = $request->product_id;

        $hasAccess = $user->hasAccessToProduct($productId);

        if ($hasAccess) {
            $product = Product::find($productId);
            
            return response()->json([
                'has_access' => true,
                'product' => [
                    'id' => $product->id,
                    'title' => $product->title,
                    'type' => $product->product_type,
                    'algorithm' => $product->algorithm,
                ]
            ]);
        }

        return response()->json([
            'has_access' => false,
            'message' => 'Access denied to this product'
        ], 403);
    }

    /**
     * Get decryption key for a product
     */
    public function getDecryptionKey(Request $request)
    {
        // Check authentication using web guard
        $user = Auth::guard('web')->user();
        if (!$user) {
            return response()->json(['error' => 'Unauthenticated'], 401);
        }

        $validator = Validator::make($request->all(), [
            'product_id' => 'required|exists:products,id',
            'device_id' => 'nullable|string',
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        $productId = $request->product_id;

        if (!$user->hasAccessToProduct($productId)) {
            return response()->json([
                'error' => 'Access denied to this product'
            ], 403);
        }

        $product = Product::find($productId);

        // Log the access
        AccessLog::create([
            'user_id' => $user->id,
            'product_id' => $productId,
            'action' => 'decrypt',
            'device_id' => $request->device_id,
            'ip_address' => $request->ip(),
        ]);

        // Return the encrypted key (already base64 encoded)
        return response()->json([
            'product_id' => $product->id,
            'drm_key' => $product->drm_key,
            'algorithm' => $product->algorithm,
            'product_type' => $product->product_type,
        ]);
    }

    /**
     * Log read action
     */
    public function logRead(Request $request)
    {
        $user = Auth::guard('web')->user();
        if (!$user) {
            return response()->json(['error' => 'Unauthenticated'], 401);
        }

        $validator = Validator::make($request->all(), [
            'product_id' => 'required|exists:products,id',
            'device_id' => 'nullable|string',
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        if (!$user->hasAccessToProduct($request->product_id)) {
            return response()->json(['error' => 'Access denied'], 403);
        }

        AccessLog::create([
            'user_id' => $user->id,
            'product_id' => $request->product_id,
            'action' => 'read',
            'device_id' => $request->device_id,
            'ip_address' => $request->ip(),
        ]);

        return response()->json(['message' => 'Read action logged']);
    }

    /**
     * Log play action (for videos)
     */
    public function logPlay(Request $request)
    {
        $user = Auth::guard('web')->user();
        if (!$user) {
            return response()->json(['error' => 'Unauthenticated'], 401);
        }

        $validator = Validator::make($request->all(), [
            'product_id' => 'required|exists:products,id',
            'device_id' => 'nullable|string',
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        if (!$user->hasAccessToProduct($request->product_id)) {
            return response()->json(['error' => 'Access denied'], 403);
        }

        AccessLog::create([
            'user_id' => $user->id,
            'product_id' => $request->product_id,
            'action' => 'play',
            'device_id' => $request->device_id,
            'ip_address' => $request->ip(),
        ]);

        return response()->json(['message' => 'Play action logged']);
    }

    /**
     * Get user's accessible products
     */
    public function myProducts()
    {
        $user = Auth::guard('web')->user();
        if (!$user) {
            return response()->json(['error' => 'Unauthenticated'], 401);
        }

        $products = $user->products()
            ->whereNull('user_product_access.revoked_at')
            ->where('is_active', true)
            ->get();

        return response()->json([
            'products' => $products
        ]);
    }
}
