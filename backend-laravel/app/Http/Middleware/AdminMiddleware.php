<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;

class AdminMiddleware
{
    public function handle(Request $request, Closure $next)
    {
        if (!auth('api')->check()) {
            return response()->json(['error' => 'Unauthorized'], 401);
        }

        if (auth('api')->user()->role !== 'admin') {
            return response()->json(['error' => 'Forbidden - Admin access required'], 403);
        }

        return $next($request);
    }
}
