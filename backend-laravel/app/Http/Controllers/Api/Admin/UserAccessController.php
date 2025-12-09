<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Models\Product;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class UserAccessController extends Controller
{
    public function __construct()
    {
        $this->middleware('auth:api');
        $this->middleware('admin');
    }

    /**
     * Grant access to a user for a product
     */
    public function grantAccess(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'user_id' => 'required|exists:users,id',
            'product_id' => 'required|exists:products,id',
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        $user = User::find($request->user_id);
        $product = Product::find($request->product_id);

        // Check if access already exists
        $existingAccess = DB::table('user_product_access')
            ->where('user_id', $user->id)
            ->where('product_id', $product->id)
            ->first();

        if ($existingAccess) {
            // If access was revoked, restore it
            DB::table('user_product_access')
                ->where('user_id', $user->id)
                ->where('product_id', $product->id)
                ->update(['revoked_at' => null]);

            return response()->json([
                'message' => 'Access restored successfully'
            ]);
        }

        // Grant new access
        $user->products()->attach($product->id, [
            'granted_at' => now(),
        ]);

        return response()->json([
            'message' => 'Access granted successfully'
        ], 201);
    }

    /**
     * Revoke access from a user for a product
     */
    public function revokeAccess(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'user_id' => 'required|exists:users,id',
            'product_id' => 'required|exists:products,id',
        ]);

        if ($validator->fails()) {
            return response()->json($validator->errors(), 422);
        }

        DB::table('user_product_access')
            ->where('user_id', $request->user_id)
            ->where('product_id', $request->product_id)
            ->update(['revoked_at' => now()]);

        return response()->json([
            'message' => 'Access revoked successfully'
        ]);
    }

    /**
     * Get all users with access to a product
     */
    public function productUsers($productId)
    {
        $product = Product::with(['users' => function ($query) {
            $query->withPivot('granted_at', 'revoked_at');
        }])->findOrFail($productId);

        return response()->json([
            'product' => $product->title,
            'users' => $product->users
        ]);
    }

    /**
     * Get all products accessible by a user
     */
    public function userProducts($userId)
    {
        $user = User::with(['products' => function ($query) {
            $query->withPivot('granted_at', 'revoked_at');
        }])->findOrFail($userId);

        return response()->json([
            'user' => $user->name,
            'products' => $user->products
        ]);
    }
}
