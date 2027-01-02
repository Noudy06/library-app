<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Controller;
use App\Http\Requests\LoginRequest;
use App\Http\Requests\RegisterRequest;
use App\Http\Requests\ResendCodeRequest;
use App\Http\Requests\VerifyEmailRequest;
use App\Mail\VerificationCodeMail;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Mail;

class AuthController extends Controller
{
    public function register(RegisterRequest $request): JsonResponse
    {
        $validatedData = $request->validated();
        $user = User::create([
            'name' => $validatedData ['name'],
            'phone' => $validatedData ['phone'],
            'email' => $validatedData['email'],
            'password' => Hash::make($validatedData ['password']),
            'role' => 'borrower', 
            'locale' => $validatedData['locale'] ?? 'ar',
        ]);

        $this->sendVerificationCode($user);

        return response()->json([
            'status' => true,
            'message' => __('messages.account_created'),
            'data' => [
                'user' => $user,
            ],
        ], 201);
    }

    public function verifyEmail(VerifyEmailRequest $request): JsonResponse
    {
        $validatedData = $request->validated();
        $user = User::where('email', $validatedData['email'])->first();

        if ($user->email_verified_at) {
            return response()->json([
                'status' => false,
                'message' => __('messages.email_already_verified'),
            ], 422);
        }

        if (!$user->email_code || $user->email_code_attempts >= 5) {
            return response()->json([
                'status' => false,
                'message' => __('messages.code_no_attempts'),
            ], 429);
        }

        if (now()->greaterThan($user->email_code_expires_at)) {
            return response()->json([
                'status' => false,
                'message' => __('messages.code_expired'),
            ], 422);
        }

        if (!Hash::check($validatedData['code'], $user->email_code)) {
            $user->email_code_attempts = $user->email_code_attempts + 1;
            $user->save();

            return response()->json([
                'status' => false,
                'message' => __('messages.code_wrong'),
                'data' => [
                    'attempts_left' => 5 - $user->email_code_attempts,
                ],
            ], 422);
        }

        $user->email_verified_at = now();
        $user->email_code = null;
        $user->email_code_expires_at = null;
        $user->email_code_attempts = 0;
        $user->save();

        $token = $user->createToken('mobile_app_token')->plainTextToken;

        return response()->json([
            'status' => true,
            'message' => __('messages.email_verified'),
            'data' => [
                'user' => $user,
                'token' => $token,
            ],
        ]);
    }

    public function resendCode(ResendCodeRequest $request): JsonResponse
    {
        $user = User::where('email', $request->validated()['email'])->first();

        if ($user->email_verified_at) {
            return response()->json([
                'status' => false,
                'message' => __('messages.email_already_verified'),
            ], 422);
        }

        $this->sendVerificationCode($user);

        return response()->json([
            'status' => true,
            'message' => __('messages.code_sent'),
        ]);
    }

    private function sendVerificationCode(User $user): void
    {
        $code = (string) random_int(100000, 999999);

        $user->email_code = Hash::make($code);
        $user->email_code_expires_at = now()->addMinutes(10);
        $user->email_code_attempts = 0;
        $user->save();

        Mail::to($user->email)->send(new VerificationCodeMail($code));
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
                'message' => __('messages.login_wrong'),
            ], 401);
        }

        if (!$user->email_verified_at) {
            return response()->json([
                'status' => false,
                'message' => __('messages.email_not_verified'),
                'data' => [
                    'email' => $user->email,
                ],
            ], 403);
        }

        $token = $user->createToken('mobile_app_token')->plainTextToken;

        return response()->json([
            'status' => true,
            'message' => __('messages.login_done'),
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
            'message' => __('messages.logout_done'),
        ]);
    }

    public function showProfile(Request $request): JsonResponse
    {
        return response()->json([
            'status' => true,
            'message' => __('messages.profile'),
            'data' => [
                'user' => $request->user(),
            ],
        ]);
    }
}
