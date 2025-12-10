<?php

/**
 * Laravel - A PHP Framework For Web Artisans
 */

define('LARAVEL_START', microtime(true));

// Start output buffering to prevent "headers already sent" errors
ob_start();

/*
|--------------------------------------------------------------------------
| Register The Auto Loader
|--------------------------------------------------------------------------
*/

if (file_exists($autoload = __DIR__.'/../vendor/autoload.php')) {
    require $autoload;
} else {
    echo 'Please run: composer install';
    exit(1);
}

/*
|--------------------------------------------------------------------------
| Run The Application
|--------------------------------------------------------------------------
*/

$app = require_once __DIR__.'/../bootstrap/app.php';

$kernel = $app->make(Illuminate\Contracts\Http\Kernel::class);

$response = $kernel->handle(
    $request = Illuminate\Http\Request::capture()
);

// Clean output buffer before sending response
ob_end_clean();

$response->send();

$kernel->terminate($request, $response);
