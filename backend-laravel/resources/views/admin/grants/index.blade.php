@extends('admin.layout')

@section('title', 'Manage Grants')

@section('content')
<div class="flex justify-between align-center" style="margin-bottom: 2rem;">
    <h1 style="color: #2c3e50;">Grant Management</h1>
    <a href="{{ route('admin.grants.create') }}" class="btn btn-primary">+ Create New Grant</a>
</div>

<div class="card">
    <form method="GET" action="{{ route('admin.grants.index') }}" class="flex gap-2" style="margin-bottom: 1.5rem;">
        <div style="flex: 1;">
            <select name="user_id" class="form-control">
                <option value="">All Users</option>
                @foreach($users as $user)
                    <option value="{{ $user->id }}" {{ request('user_id') == $user->id ? 'selected' : '' }}>
                        {{ $user->name }} ({{ $user->email }})
                    </option>
                @endforeach
            </select>
        </div>
        <div style="flex: 1;">
            <select name="product_id" class="form-control">
                <option value="">All Products</option>
                @foreach($products as $product)
                    <option value="{{ $product->id }}" {{ request('product_id') == $product->id ? 'selected' : '' }}>
                        {{ $product->title }} ({{ ucfirst($product->product_type) }})
                    </option>
                @endforeach
            </select>
        </div>
        <button type="submit" class="btn btn-primary">Filter</button>
        @if(request('user_id') || request('product_id'))
            <a href="{{ route('admin.grants.index') }}" class="btn btn-warning">Clear</a>
        @endif
    </form>

    @if($grants->count() > 0)
        <table class="table">
            <thead>
                <tr>
                    <th>User</th>
                    <th>Product</th>
                    <th>Type</th>
                    <th>Granted On</th>
                    <th>Expires</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
                @foreach($grants as $grant)
                <tr>
                    <td>
                        <strong>{{ $grant->user_name }}</strong><br>
                        <small class="text-muted">{{ $grant->user_email }}</small>
                    </td>
                    <td>{{ $grant->product_name }}</td>
                    <td>
                        <span class="badge {{ $grant->product_type == 'ebook' ? 'badge-primary' : 'badge-warning' }}">
                            {{ ucfirst($grant->product_type) }}
                        </span>
                    </td>
                    <td>{{ \Carbon\Carbon::parse($grant->created_at)->format('M d, Y H:i') }}</td>
                    <td>
                        @if($grant->expires_at)
                            {{ \Carbon\Carbon::parse($grant->expires_at)->format('M d, Y') }}
                        @else
                            <span class="text-muted">Never</span>
                        @endif
                    </td>
                    <td>
                        <form method="POST" action="{{ route('admin.grants.destroy', $grant->id) }}" style="display: inline;">
                            @csrf
                            @method('DELETE')
                            <button type="submit" class="btn btn-danger btn-sm" onclick="return confirm('Revoke this grant?')">
                                Revoke
                            </button>
                        </form>
                    </td>
                </tr>
                @endforeach
            </tbody>
        </table>

        <div style="margin-top: 1rem;">
            {{ $grants->links() }}
        </div>
    @else
        <p class="text-muted text-center" style="padding: 2rem;">No grants found.</p>
    @endif
</div>
@endsection
