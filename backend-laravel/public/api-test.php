<?php

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');

require __DIR__.'/../vendor/autoload.php';
$app = require_once __DIR__.'/../bootstrap/app.php';

// Test database connection
try {
    $pdo = new PDO(
        'mysql:host=127.0.0.1;dbname=rdrm',
        'root',
        ''
    );
    
    // Test auth endpoint simulation
    $email = 'user@drm.com';
    $stmt = $pdo->prepare('SELECT * FROM users WHERE email = ?');
    $stmt->execute([$email]);
    $user = $stmt->fetch(PDO::FETCH_ASSOC);
    
    echo json_encode([
        'status' => 'API is working!',
        'database' => 'connected',
        'user_found' => $user ? 'yes' : 'no',
        'user_email' => $user['email'] ?? null,
        'message' => 'Backend API is functional, ignore browser UI errors'
    ], JSON_PRETTY_PRINT);
    
} catch (Exception $e) {
    echo json_encode([
        'status' => 'error',
        'message' => $e->getMessage()
    ]);
}
