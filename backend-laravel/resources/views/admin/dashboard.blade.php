@extends('admin.layout')

@section('title', 'Dashboard')

@section('content')
<h1 style="margin-bottom: 2rem; color: #2c3e50;">Dashboard</h1>

<div class="stats-grid">
    <div class="stat-card">
        <div class="stat-label">Total Users</div>
        <div class="stat-value">{{ $stats['total_users'] }}</div>
    </div>
    
    <div class="stat-card" style="border-left-color: #27ae60;">
        <div class="stat-label">Active Users</div>
        <div class="stat-value">{{ $stats['active_users'] }}</div>
    </div>
    
    <div class="stat-card" style="border-left-color: #f39c12;">
        <div class="stat-label">Total Products</div>
        <div class="stat-value">{{ $stats['total_products'] }}</div>
    </div>
    
    <div class="stat-card" style="border-left-color: #e74c3c;">
        <div class="stat-label">Total Grants</div>
        <div class="stat-value">{{ $stats['total_grants'] }}</div>
    </div>
</div>

<div class="card">
    <div class="card-header">Recent Users</div>
    
    @if($recentUsers->count() > 0)
        <table class="table">
            <thead>
                <tr>
                    <th>Name</th>
                    <th>Email</th>
                    <th>Status</th>
                    <th>Joined</th>
                </tr>
            </thead>
            <tbody>
                @foreach($recentUsers as $user)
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
                </tr>
                @endforeach
            </tbody>
        </table>
    @else
        <p class="text-muted">No users yet.</p>
    @endif
</div>
@endsection
