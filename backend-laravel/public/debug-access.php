<?php
require __DIR__ . '/../vendor/autoload.php';

$app = require_once __DIR__ . '/../bootstrap/app.php';
$app->make('Illuminate\Contracts\Console\Kernel')->bootstrap();

echo "<h2>Debug User Access</h2>";

// Get user ID 2 (Test User)
$userId = 2;

echo "<h3>User Info:</h3>";
$user = DB::table('users')->find($userId);
echo "User ID: {$user->id}<br>";
echo "Name: {$user->name}<br>";
echo "Email: {$user->email}<br>";

echo "<h3>User Product Access:</h3>";
$grants = DB::table('user_product_access')
    ->where('user_id', $userId)
    ->get();

if ($grants->isEmpty()) {
    echo "<p style='color: red;'>NO GRANTS FOUND!</p>";
} else {
    echo "<table border='1' cellpadding='5'>";
    echo "<tr><th>ID</th><th>Product ID</th><th>Granted At</th><th>Expires At</th><th>Revoked At</th></tr>";
    foreach ($grants as $grant) {
        echo "<tr>";
        echo "<td>{$grant->id}</td>";
        echo "<td>{$grant->product_id}</td>";
        echo "<td>{$grant->granted_at}</td>";
        echo "<td>" . ($grant->expires_at ?? 'Never') . "</td>";
        echo "<td>" . ($grant->revoked_at ?? 'No') . "</td>";
        echo "</tr>";
    }
    echo "</table>";
}

echo "<h3>All Products:</h3>";
$products = DB::table('products')->get();
echo "<table border='1' cellpadding='5'>";
echo "<tr><th>ID</th><th>Title</th><th>Type</th></tr>";
foreach ($products as $product) {
    echo "<tr>";
    echo "<td>{$product->id}</td>";
    echo "<td>{$product->title}</td>";
    echo "<td>{$product->product_type}</td>";
    echo "</tr>";
}
echo "</table>";

// Test hasAccessToProduct method
echo "<h3>Testing hasAccessToProduct():</h3>";
$user = App\Models\User::find($userId);
foreach ($products as $product) {
    $hasAccess = $user->hasAccessToProduct($product->id);
    $status = $hasAccess ? '<span style="color: green;">✓ HAS ACCESS</span>' : '<span style="color: red;">✗ NO ACCESS</span>';
    echo "Product {$product->id} ({$product->title}): {$status}<br>";
}
