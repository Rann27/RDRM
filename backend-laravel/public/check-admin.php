<?php
require __DIR__ . '/../vendor/autoload.php';

$app = require_once __DIR__ . '/../bootstrap/app.php';
$app->make('Illuminate\Contracts\Console\Kernel')->bootstrap();

try {
    $admins = DB::table('users')->where('role', 'admin')->get(['id', 'name', 'email', 'role', 'is_active']);
    
    echo "<h2>Admin Users in Database:</h2>";
    echo "<pre>";
    foreach ($admins as $admin) {
        echo "ID: {$admin->id}\n";
        echo "Name: {$admin->name}\n";
        echo "Email: {$admin->email}\n";
        echo "Role: {$admin->role}\n";
        echo "Active: " . ($admin->is_active ? 'Yes' : 'No') . "\n";
        echo "---\n";
    }
    echo "</pre>";
    
    echo "<h2>Session Configuration:</h2>";
    echo "<pre>";
    echo "SESSION_DRIVER: " . config('session.driver') . "\n";
    echo "SESSION_LIFETIME: " . config('session.lifetime') . "\n";
    echo "SESSION_ENCRYPT: " . (config('session.encrypt') ? 'Yes' : 'No') . "\n";
    echo "SESSION_PATH: " . config('session.path') . "\n";
    echo "SESSION_DOMAIN: " . config('session.domain') . "\n";
    echo "</pre>";
    
    echo "<h2>Auth Configuration:</h2>";
    echo "<pre>";
    echo "Default Guard: " . config('auth.defaults.guard') . "\n";
    echo "Web Guard Driver: " . config('auth.guards.web.driver') . "\n";
    echo "Web Guard Provider: " . config('auth.guards.web.provider') . "\n";
    echo "</pre>";
    
} catch (Exception $e) {
    echo "Error: " . $e->getMessage();
    echo "<br>File: " . $e->getFile();
    echo "<br>Line: " . $e->getLine();
}
