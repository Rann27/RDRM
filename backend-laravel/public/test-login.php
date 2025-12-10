<?php
require __DIR__ . '/../vendor/autoload.php';

$app = require_once __DIR__ . '/../bootstrap/app.php';
$kernel = $app->make('Illuminate\Contracts\Console\Kernel');
$kernel->bootstrap();

echo "<h2>Testing Admin Login Flow</h2>";

echo "<h3>1. Route Configuration</h3>";
echo "<pre>";
echo "Login GET route: " . route('admin.login') . "\n";
echo "Login POST route: " . route('admin.login.post') . "\n";
echo "Dashboard route: " . route('admin.dashboard') . "\n";
echo "</pre>";

echo "<h3>2. Session Test</h3>";
echo "<pre>";
session_start();
echo "Session ID: " . session_id() . "\n";
echo "Session save path: " . session_save_path() . "\n";
echo "Laravel session driver: " . config('session.driver') . "\n";
echo "</pre>";

echo "<h3>3. Admin User Test</h3>";
echo "<pre>";
try {
    $admin = \App\Models\User::where('email', 'admin@drm.com')->first();
    if ($admin) {
        echo "✓ Admin user found\n";
        echo "  ID: {$admin->id}\n";
        echo "  Email: {$admin->email}\n";
        echo "  Role: {$admin->role}\n";
        echo "  Active: " . ($admin->is_active ? 'Yes' : 'No') . "\n";
        
        // Test password
        if (Hash::check('admin123', $admin->password)) {
            echo "✓ Password hash is correct\n";
        } else {
            echo "✗ Password hash verification FAILED\n";
        }
    } else {
        echo "✗ Admin user NOT found\n";
    }
} catch (Exception $e) {
    echo "Error: " . $e->getMessage() . "\n";
}
echo "</pre>";

echo "<h3>4. Auth Configuration</h3>";
echo "<pre>";
echo "Default guard: " . config('auth.defaults.guard') . "\n";
echo "Web guard driver: " . config('auth.guards.web.driver') . "\n";
echo "Web guard provider: " . config('auth.guards.web.provider') . "\n";
echo "</pre>";

echo "<h3>5. Session Files</h3>";
echo "<pre>";
$sessionPath = storage_path('framework/sessions');
if (is_dir($sessionPath)) {
    echo "Session directory: {$sessionPath}\n";
    echo "Writable: " . (is_writable($sessionPath) ? 'Yes' : 'No') . "\n";
    $files = glob($sessionPath . '/*');
    echo "Session files count: " . count($files) . "\n";
} else {
    echo "Session directory does not exist!\n";
}
echo "</pre>";

echo "<h3>Quick Test</h3>";
echo '<form method="POST" action="' . route('admin.login.post') . '">';
echo csrf_field();
echo '<input type="email" name="email" value="admin@drm.com" placeholder="Email"><br><br>';
echo '<input type="password" name="password" value="admin123" placeholder="Password"><br><br>';
echo '<button type="submit">Test Login</button>';
echo '</form>';
