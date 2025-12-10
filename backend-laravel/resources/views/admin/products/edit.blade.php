@extends('admin.layout')

@section('title', 'Edit Product')

@section('content')
<div style="margin-bottom: 2rem;">
    <a href="{{ route('admin.products.index') }}" class="btn btn-primary btn-sm">← Back to Products</a>
</div>

<div class="card" style="max-width: 600px;">
    <div class="card-header">Edit Product</div>

    <form method="POST" action="{{ route('admin.products.update', $product->id) }}">
        @csrf
        @method('PUT')

        <div class="form-group">
            <label class="form-label" for="name">Product Name *</label>
            <input 
                type="text" 
                name="name" 
                id="name" 
                class="form-control"
                value="{{ old('name', $product->name) }}"
                required
            >
        </div>

        <div class="form-group">
            <label class="form-label" for="type">Type *</label>
            <select name="type" id="type" class="form-control" required>
                <option value="ebook" {{ old('type', $product->type) == 'ebook' ? 'selected' : '' }}>Ebook</option>
                <option value="video" {{ old('type', $product->type) == 'video' ? 'selected' : '' }}>Video</option>
            </select>
        </div>

        <div class="form-group">
            <label class="form-label" for="description">Description</label>
            <textarea 
                name="description" 
                id="description" 
                class="form-control"
                rows="4"
            >{{ old('description', $product->description) }}</textarea>
        </div>

        <div class="flex gap-2">
            <button type="submit" class="btn btn-success">Update Product</button>
            <a href="{{ route('admin.products.index') }}" class="btn btn-warning">Cancel</a>
        </div>
    </form>
</div>
@endsection
