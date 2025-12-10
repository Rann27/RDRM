<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\Product;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class AdminGrantController extends Controller
{
    public function index(Request $request)
    {
        $query = DB::table('user_product_access')
            ->join('users', 'user_product_access.user_id', '=', 'users.id')
            ->join('products', 'user_product_access.product_id', '=', 'products.id')
            ->select(
                'user_product_access.id',
                'user_product_access.user_id',
                'user_product_access.product_id',
                'user_product_access.granted_at',
                'user_product_access.expires_at',
                'user_product_access.created_at',
                'user_product_access.updated_at',
                'users.name as user_name',
                'users.email as user_email',
                'products.title as product_name',
                'products.product_type as product_type'
            )
            ->orderBy('user_product_access.created_at', 'desc');

        // Filter by user if provided
        if ($request->filled('user_id')) {
            $query->where('user_product_access.user_id', $request->user_id);
        }

        // Filter by product if provided
        if ($request->filled('product_id')) {
            $query->where('user_product_access.product_id', $request->product_id);
        }

        $grants = $query->paginate(20);
        $users = User::where('role', 'user')->orderBy('name')->get();
        $products = Product::orderBy('title')->get();

        return view('admin.grants.index', compact('grants', 'users', 'products'));
    }

    public function create()
    {
        $users = User::where('role', 'user')->where('is_active', true)->orderBy('name')->get();
        $products = Product::orderBy('title')->get();

        return view('admin.grants.create', compact('users', 'products'));
    }

    public function store(Request $request)
    {
        $request->validate([
            'user_id' => 'required|exists:users,id',
            'product_id' => 'required|exists:products,id',
            'expires_at' => 'nullable|date|after:today',
        ]);

        // Check if grant already exists
        $exists = DB::table('user_product_access')
            ->where('user_id', $request->user_id)
            ->where('product_id', $request->product_id)
            ->exists();

        if ($exists) {
            return back()->withErrors(['error' => 'Grant already exists for this user and product.']);
        }

        DB::table('user_product_access')->insert([
            'user_id' => $request->user_id,
            'product_id' => $request->product_id,
            'expires_at' => $request->expires_at,
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        return redirect()->route('admin.grants.index')->with('success', 'Grant created successfully!');
    }

    public function destroy($id)
    {
        DB::table('user_product_access')->where('id', $id)->delete();

        return redirect()->route('admin.grants.index')->with('success', 'Grant revoked successfully!');
    }
}
