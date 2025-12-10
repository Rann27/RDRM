@extends('admin.layout')

@section('title', 'Users')

@section('content')
<div class="flex justify-between align-center" style="margin-bottom: 2rem;">
    <h1 style="color: #2c3e50;">User Management</h1>
</div>

<div class="card">
    <form method="GET" action="{{ route('admin.users.index') }}" class="flex gap-2" style="margin-bottom: 1.5rem;">
        <input 
            type="text" 
            name="search" 
            class="form-control" 
            placeholder="Search by name or email..."
            value="{{ request('search') }}"
            style="flex: 1;"
        >
        <button type="submit" class="btn btn-primary">Search</button>
        @if(request('search'))
            <a href="{{ route('admin.users.index') }}" class="btn btn-warning">Clear</a>
        @endif
    </form>

    @if($users->count() > 0)
        <table class="table">
            <thead>
                <tr>
                    <th>Name</th>
                    <th>Email</th>
                    <th>Status</th>
                    <th>Joined</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
                @foreach($users as $user)
                <tr>
                    <td>{{ $user->name }}</td>
                    <td>{{ $user->email }}</td>
                    <td>
                        @if($user->is_active)
                            <span class="badge badge-success">Active</span>
                        @else
                            <span class="badge badge-danger">Inactive</span>
                        @endif
                    </td>
                    <td>{{ $user->created_at->format('M d, Y') }}</td>
                    <td>
                        <div class="flex gap-2">
                            <a href="{{ route('admin.users.show', $user->id) }}" class="btn btn-primary btn-sm">
                                View
                            </a>
                            <form method="POST" action="{{ route('admin.users.toggle', $user->id) }}" style="display: inline;">
                                @csrf
                                <button type="submit" class="btn {{ $user->is_active ? 'btn-warning' : 'btn-success' }} btn-sm">
                                    {{ $user->is_active ? 'Deactivate' : 'Activate' }}
                                </button>
                            </form>
                        </div>
                    </td>
                </tr>
                @endforeach
            </tbody>
        </table>

        <div style="margin-top: 1rem;">
            {{ $users->links() }}
        </div>
    @else
        <p class="text-muted text-center" style="padding: 2rem;">No users found.</p>
    @endif
</div>
@endsection
