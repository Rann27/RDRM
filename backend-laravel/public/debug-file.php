<?php
require __DIR__ . '/../vendor/autoload.php';

$app = require_once __DIR__ . '/../bootstrap/app.php';
$app->make('Illuminate\Contracts\Console\Kernel')->bootstrap();

echo "<h2>Debug DRM File Product ID</h2>";

// Fungsi untuk parse DRM header
function parseDRMHeader($filePath) {
    if (!file_exists($filePath)) {
        return ['error' => 'File not found'];
    }
    
    $data = file_get_contents($filePath);
    
    // Read header length (first 4 bytes)
    $headerLength = unpack('N', substr($data, 0, 4))[1];
    
    // Read header JSON
    $headerJson = substr($data, 4, $headerLength);
    $header = json_decode($headerJson, true);
    
    return $header;
}

echo "<h3>Paste path file .rbook atau .rvid yang ingin di-check:</h3>";
echo "<form method='GET'>";
echo "<input type='text' name='file_path' style='width: 500px' value='" . ($_GET['file_path'] ?? '') . "' placeholder='C:\\path\\to\\file.rbook'>";
echo "<button type='submit'>Check</button>";
echo "</form>";

if (isset($_GET['file_path']) && !empty($_GET['file_path'])) {
    $filePath = $_GET['file_path'];
    
    echo "<h3>File: " . htmlspecialchars($filePath) . "</h3>";
    
    $header = parseDRMHeader($filePath);
    
    if (isset($header['error'])) {
        echo "<p style='color: red;'>" . $header['error'] . "</p>";
    } else {
        echo "<table border='1' cellpadding='5'>";
        echo "<tr><th>Field</th><th>Value</th></tr>";
        foreach ($header as $key => $value) {
            echo "<tr>";
            echo "<td><strong>" . htmlspecialchars($key) . "</strong></td>";
            echo "<td>" . htmlspecialchars(is_array($value) ? json_encode($value) : $value) . "</td>";
            echo "</tr>";
        }
        echo "</table>";
        
        $productId = $header['product_id'] ?? null;
        
        if ($productId !== null) {
            echo "<h3>Checking Database for Product ID: {$productId}</h3>";
            
            $product = DB::table('products')->find($productId);
            
            if ($product) {
                echo "<p style='color: green;'>✓ Product found in database!</p>";
                echo "<table border='1' cellpadding='5'>";
                echo "<tr><th>ID</th><th>Title</th><th>Type</th></tr>";
                echo "<tr>";
                echo "<td>{$product->id}</td>";
                echo "<td>{$product->title}</td>";
                echo "<td>{$product->product_type}</td>";
                echo "</tr>";
                echo "</table>";
                
                // Check grants for this product
                echo "<h3>Grants for this Product:</h3>";
                $grants = DB::table('user_product_access')
                    ->join('users', 'user_product_access.user_id', '=', 'users.id')
                    ->where('user_product_access.product_id', $productId)
                    ->select('users.id', 'users.name', 'users.email', 'user_product_access.expires_at', 'user_product_access.revoked_at')
                    ->get();
                
                if ($grants->isEmpty()) {
                    echo "<p style='color: red;'>NO GRANTS for this product!</p>";
                } else {
                    echo "<table border='1' cellpadding='5'>";
                    echo "<tr><th>User ID</th><th>Name</th><th>Email</th><th>Expires</th><th>Revoked</th></tr>";
                    foreach ($grants as $grant) {
                        echo "<tr>";
                        echo "<td>{$grant->id}</td>";
                        echo "<td>{$grant->name}</td>";
                        echo "<td>{$grant->email}</td>";
                        echo "<td>" . ($grant->expires_at ?? 'Never') . "</td>";
                        echo "<td>" . ($grant->revoked_at ?? 'No') . "</td>";
                        echo "</tr>";
                    }
                    echo "</table>";
                }
            } else {
                echo "<p style='color: red;'>✗ Product NOT found in database!</p>";
                echo "<p>This product_id does not exist in the database. The file may have been encrypted before the product was created.</p>";
            }
        }
    }
}
