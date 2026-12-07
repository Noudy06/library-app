<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Controller;
use App\Http\Requests\LoginRequest;
use App\Http\Requests\RegisterRequest;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    public function register(RegisterRequest $request): JsonResponse
    {
        $validatedData = $request->validated();
        $user = User::create([
            'name' => $validatedData ['name'],
            'phone' => $validatedData ['phone'],
            'email' => $validatedData['email'] ?? null,
            'password' => Hash::make($validatedData ['password']),
            'role' => 'borrower', 
            'locale' => $validatedData['locale'] ?? 'ar',
        ]);

        $token = $user->createToken('mobile_app_token')->plainTextToken;
        return response()->json([
            'status' => true,
            'message' => 'تم إنشاء الحساب بنجاح',
            'data' => [
                'user' => $user,
                'token' => $token,
            ],
        ], 201);
    }

    public function login(LoginRequest $request): JsonResponse
    {
        $validatedData = $request->validated();
        
        $user = User::where('phone', $validatedData['login'])
            ->orWhere('email', $validatedData['login'])
            ->first();

        if (!$user || !Hash::check($validatedData['password'], $user->password)) {
            return response()->json([
                'status' => false,
                'message' => 'بيانات الدخول غير صحيحة',
            ], 401);
        }

        $token = $user->createToken('mobile_app_token')->plainTextToken;

        return response()->json([
            'status' => true,
            'message' => 'تم تسجيل الدخول بنجاح',
            'data' => [
                'user' => $user,
                'token' => $token,
            ],
        ]);
    }

    public function logout(Request $request): JsonResponse
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json([
            'status' => true,
            'message' => 'تم تسجيل الخروج بنجاح',
        ]);
    }

    public function showProfile(Request $request): JsonResponse
    {
        return response()->json([
            'status' => true,
            'message' => 'بيانات الملف الشخصي',
            'data' => [
                'user' => $request->user(),
            ],
        ]);
    }
}
