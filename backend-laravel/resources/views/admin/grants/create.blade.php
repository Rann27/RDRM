@extends('admin.layout')

@section('title', 'Create Grant')

@section('content')
<div style="margin-bottom: 2rem;">
    <a href="{{ route('admin.grants.index') }}" class="btn btn-primary btn-sm">← Back to Grants</a>
</div>

<div class="card" style="max-width: 600px;">
    <div class="card-header">Create New Grant</div>

    <form method="POST" action="{{ route('admin.grants.store') }}">
        @csrf

        <div class="form-group">
            <label class="form-label" for="user_id">User *</label>
            <select name="user_id" id="user_id" class="form-control" required>
                <option value="">Select a user...</option>
                @foreach($users as $user)
                    <option value="{{ $user->id }}" {{ old('user_id') == $user->id ? 'selected' : '' }}>
                        {{ $user->name }} ({{ $user->email }})
                    </option>
                @endforeach
            </select>
        </div>

        <div class="form-group">
            <label class="form-label" for="product_id">Product *</label>
            <select name="product_id" id="product_id" class="form-control" required>
                <option value="">Select a product...</option>
                @foreach($products as $product)
                    <option value="{{ $product->id }}" {{ old('product_id') == $product->id ? 'selected' : '' }}>
                        {{ $product->title }} ({{ ucfirst($product->product_type) }})
                    </option>
                @endforeach
            </select>
        </div>

        <div class="form-group">
            <label class="form-label" for="expires_at">Expiration Date (Optional)</label>
            <input 
                type="date" 
                name="expires_at" 
                id="expires_at" 
                class="form-control"
                value="{{ old('expires_at') }}"
                min="{{ date('Y-m-d', strtotime('+1 day')) }}"
            >
            <small class="text-muted">Leave empty for permanent access</small>
        </div>

        <div class="flex gap-2">
            <button type="submit" class="btn btn-success">Create Grant</button>
            <a href="{{ route('admin.grants.index') }}" class="btn btn-warning">Cancel</a>
        </div>
    </form>
</div>
@endsection
