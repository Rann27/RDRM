<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Models\Product;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Crypt;
use Illuminate\Support\Facades\Validator;

class ProductController extends Controller
{
    public function __construct()
    {
        $this->middleware('auth:api');
        $this->middleware('admin');
    }

    public function index()
    {
        $products = Product::with('users')->paginate(20);
        return response()->json($products);
    }

    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'product_type' => 'required|in:ebook,video',
            'title' => 'required|string|max:255',
            'version' => 'nullable|string|max:50',
            'description' => 'nullable|string',
            'drm_key' => 'required|string',
            'algorithm' => 'required|in:AES,Twofish',
            'original_filename' => 'nullable|string',
            'encrypted_filename' => 'nullable|string',
            'file_size' => 'nullable|integer',
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        // Encrypt the DRM key before storing
        $encryptedKey = Crypt::encryptString($request->drm_key);

        $product = Product::create([
            'product_type' => $request->product_type,
            'title' => $request->title,
            'version' => $request->version ?? '1.0',
            'description' => $request->description,
            'drm_key' => $encryptedKey,
            'algorithm' => $request->algorithm,
            'original_filename' => $request->original_filename,
            'encrypted_filename' => $request->encrypted_filename,
            'file_size' => $request->file_size,
        ]);

        return response()->json([
            'message' => 'Product created successfully',
            'product' => $product
        ], 201);
    }

    public function show($id)
    {
        $product = Product::with('users')->findOrFail($id);
        return response()->json($product);
    }

    public function update(Request $request, $id)
    {
        $product = Product::findOrFail($id);

        $validator = Validator::make($request->all(), [
            'product_type' => 'sometimes|in:ebook,video',
            'title' => 'sometimes|string|max:255',
            'version' => 'nullable|string|max:50',
            'description' => 'nullable|string',
            'drm_key' => 'sometimes|string',
            'algorithm' => 'sometimes|in:AES,Twofish',
            'is_active' => 'sometimes|boolean',
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        $data = $request->all();
        
        // If drm_key is being updated, encrypt it
        if (isset($data['drm_key'])) {
            $data['drm_key'] = Crypt::encryptString($data['drm_key']);
        }

        $product->update($data);

        return response()->json([
            'message' => 'Product updated successfully',
            'product' => $product
        ]);
    }

    public function destroy($id)
    {
        $product = Product::findOrFail($id);
        $product->delete();

        return response()->json(['message' => 'Product deleted successfully']);
    }
}
