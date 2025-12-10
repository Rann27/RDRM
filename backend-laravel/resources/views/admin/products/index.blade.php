@extends('admin.layout')

@section('title', 'Products')

@section('content')
<div class="flex justify-between align-center" style="margin-bottom: 2rem;">
    <h1 style="color: #2c3e50;">Product Management</h1>
    <a href="{{ route('admin.products.create') }}" class="btn btn-primary">+ Create New Product</a>
</div>

<div class="card">
    @if($products->count() > 0)
        <table class="table">
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Name</th>
                    <th>Type</th>
                    <th>Description</th>
                    <th>Created</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
                @foreach($products as $product)
                <tr>
                    <td><strong>{{ $product->id }}</strong></td>
                    <td>{{ $product->name }}</td>
                    <td>
                        <span class="badge {{ $product->type == 'ebook' ? 'badge-primary' : 'badge-warning' }}">
                            {{ ucfirst($product->type) }}
                        </span>
                    </td>
                    <td>{{ $product->description ?: '-' }}</td>
                    <td>{{ $product->created_at->format('M d, Y') }}</td>
                    <td>
                        <div class="flex gap-2">
                            <a href="{{ route('admin.products.edit', $product->id) }}" class="btn btn-primary btn-sm">
                                Edit
                            </a>
                            <form method="POST" action="{{ route('admin.products.destroy', $product->id) }}" style="display: inline;">
                                @csrf
                                @method('DELETE')
                                <button type="submit" class="btn btn-danger btn-sm" onclick="return confirm('Delete this product?')">
                                    Delete
                                </button>
                            </form>
                        </div>
                    </td>
                </tr>
                @endforeach
            </tbody>
        </table>

        <div style="margin-top: 1rem;">
            {{ $products->links() }}
        </div>
    @else
        <p class="text-muted text-center" style="padding: 2rem;">No products yet.</p>
    @endif
</div>
@endsection
