<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class RoleMiddleware
{
    public function handle(Request $request, Closure $next, string $role): Response
    {
        $user = $request->user();

        if (! $user) {
            return response()->json([
                'status'  => false,
                'message' => 'غير مصادق عليه',
            ], 401);
        }

        if ($user->role !== $role) {
            return response()->json([
                'status'  => false,
                'message' => 'غير مصرح لك بالوصول إلى هذا المورد',
            ], 403);
        }

        return $next($request);
    }
}
