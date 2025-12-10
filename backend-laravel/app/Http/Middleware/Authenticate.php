<?php

namespace App\Http\Middleware;

use Illuminate\Auth\Middleware\Authenticate as Middleware;
use Illuminate\Http\Request;

class Authenticate extends Middleware
{
    /**
     * Get the path the user should be redirected to when they are not authenticated.
     */
    protected function redirectTo(Request $request): ?string
    {
        // API routes should return JSON error, not redirect
        if ($request->is('api/*') || $request->expectsJson()) {
            return null;
        }
        
        // Admin panel routes redirect to login
        if ($request->is('admin') || $request->is('admin/*')) {
            return route('admin.login');
        }
        
        return null;
    }
}
