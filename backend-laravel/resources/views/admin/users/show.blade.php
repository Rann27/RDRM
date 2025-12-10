@extends('admin.layout')

@section('title', 'User Details')

@section('content')
<div style="margin-bottom: 2rem;">
    <a href="{{ route('admin.users.index') }}" class="btn btn-primary btn-sm">← Back to Users</a>
</div>

<div class="card">
    <div class="card-header">User Information</div>
    
    <table class="table">
        <tr>
            <th style="width: 200px;">Name</th>
            <td>{{ $user->name }}</td>
        </tr>
        <tr>
            <th>Email</th>
            <td>{{ $user->email }}</td>
        </tr>
        <tr>
            <th>Role</th>
            <td>
                <span class="badge badge-primary">{{ ucfirst($user->role) }}</span>
            </td>
        </tr>
        <tr>
            <th>Status</th>
            <td>
                @if($user->is_active)
                    <span class="badge badge-success">Active</span>
                @else
                    <span class="badge badge-danger">Inactive</span>
                @endif
            </td>
        </tr>
        <tr>
            <th>Joined</th>
            <td>{{ $user->created_at->format('F d, Y H:i') }}</td>
        </tr>
        <tr>
            <th>Last Updated</th>
            <td>{{ $user->updated_at->format('F d, Y H:i') }}</td>
        </tr>
    </table>
</div>

<div class="card">
    <div class="flex justify-between align-center" style="margin-bottom: 1rem;">
        <div class="card-header" style="margin: 0;">Product Access</div>
        <a href="{{ route('admin.grants.create') }}?user_id={{ $user->id }}" class="btn btn-success btn-sm">
            + Grant Access
        </a>
    </div>

    @if($grants->count() > 0)
        <table class="table">
            <thead>
                <tr>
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
                    <td>{{ $grant->name }}</td>
                    <td>
                        <span class="badge {{ $grant->type == 'ebook' ? 'badge-primary' : 'badge-warning' }}">
                            {{ ucfirst($grant->type) }}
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
    @else
        <p class="text-muted text-center" style="padding: 2rem;">No product access granted yet.</p>
    @endif
</div>
@endsection
