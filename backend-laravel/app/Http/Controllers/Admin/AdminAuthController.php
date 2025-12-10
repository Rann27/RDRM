<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Log;

class AdminAuthController extends Controller
{
    public function showLogin()
    {
        // Guest middleware will handle redirect if already authenticated
        return view('admin.login');
    }

    public function login(Request $request)
    {
        try {
            Log::info('Admin login attempt', [
                'email' => $request->email,
                'ip' => $request->ip()
            ]);
            
            $credentials = $request->validate([
                'email' => 'required|email',
                'password' => 'required',
            ]);

            Log::info('Attempting authentication', ['email' => $credentials['email']]);

            if (Auth::guard('web')->attempt($credentials, $request->filled('remember'))) {
                $user = Auth::guard('web')->user();
                
                Log::info('Authentication successful', [
                    'user_id' => $user->id,
                    'role' => $user->role
                ]);
                
                if ($user->role === 'admin') {
                    $request->session()->regenerate();
                    
                    Log::info('Admin login successful', [
                        'user_id' => $user->id,
                        'email' => $user->email
                    ]);
                    
                    return redirect()->intended(route('admin.dashboard'));
                } else {
                    Auth::guard('web')->logout();
                    
                    Log::warning('Non-admin user attempted admin login', [
                        'user_id' => $user->id,
                        'role' => $user->role
                    ]);
                    
                    return back()->withErrors([
                        'email' => 'Only admin users can access this panel.',
                    ])->withInput($request->only('email'));
                }
            }

            Log::warning('Authentication failed', ['email' => $credentials['email']]);
            
            return back()->withErrors([
                'email' => 'The provided credentials do not match our records.',
            ])->withInput($request->only('email'));
            
        } catch (\Illuminate\Validation\ValidationException $e) {
            Log::error('Validation error during login', [
                'errors' => $e->errors()
            ]);
            throw $e;
        } catch (\Exception $e) {
            Log::error('Login exception', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine()
            ]);
            
            return back()->with('error', 'Login error: ' . $e->getMessage())->withInput($request->only('email'));
        }
    }

    public function logout(Request $request)
    {
        $userId = Auth::guard('web')->id();
        
        Auth::guard('web')->logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();
        
        Log::info('Admin logged out', ['user_id' => $userId]);
        
        return redirect()->route('admin.login')->with('success', 'You have been logged out successfully.');
    }
}
