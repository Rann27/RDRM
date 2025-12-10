<?php

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

echo json_encode([
    'status' => 'success',
    'message' => 'RDRM API Server',
    'version' => '1.0.0',
    'timestamp' => date('Y-m-d H:i:s'),
    'endpoints' => [
        'auth' => '/api/v1/auth',
        'drm' => '/api/v1/drm',
        'products' => '/api/v1/products',
        'access' => '/api/v1/access',
    ]
], JSON_PRETTY_PRINT);
