<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Setting;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;
use Illuminate\Validation\ValidationException;

class AuthApiController extends Controller
{
    /** How long a pending registration (and its code) stays valid. */
    private const REGISTRATION_TTL_HOURS = 24;

    /** Wrong-code attempts allowed before the pending registration is discarded. */
    private const REGISTRATION_MAX_ATTEMPTS = 5;

    /**
     * GET /api/app-config
     * Public settings the app needs before the user has an account.
     */
    public function appConfig()
    {
        return response()->json([
            'success' => true,
            'config'  => [
                'registration_enabled' => $this->registrationEnabled(),
            ],
        ]);
    }

    /**
     * POST /api/register
     *
     * Validates the signup, parks it in the cache and emails a 6-digit code.
     * The User row is deliberately NOT created here — it is created by
     * verifyRegistration() once the address is proven, which is exactly where
     * the web flow creates it too (at the end of the emailed link). Holding it
     * back means a typo'd or never-verified address does not squat on the
     * unique index over `users.email`.
     */
    public function register(Request $request)
    {
        if (! $this->registrationEnabled()) {
            return response()->json([
                'success' => false,
                'message' => 'Registration is currently disabled. Please contact the academy.',
            ], 403);
        }

        $request->validate([
            'name'     => 'required|string|max:255',
            'email'    => 'required|email|unique:users,email',
            'password' => 'required|string|min:8|confirmed',
            'phone'    => 'nullable|string|max:20',
            'country'  => 'nullable|string|max:100',
        ]);

        $this->putPendingRegistration($request->email, [
            'name'     => $request->name,
            'email'    => $request->email,
            // Stored already-hashed: User's `password => 'hashed'` cast passes a
            // valid bcrypt hash straight through, so it is not hashed twice.
            'password' => Hash::make($request->password),
            'phone'    => $request->phone,
            'country'  => $request->country,
            'code'     => $this->newCode(),
            'attempts' => 0,
        ]);

        $pending = Cache::get($this->pendingRegistrationKey($request->email));

        try {
            $this->sendVerificationCode($request->email, $request->name, $pending['code']);
        } catch (\Throwable $e) {
            Cache::forget($this->pendingRegistrationKey($request->email));
            Log::error("Registration verification email failed for {$request->email}: {$e->getMessage()}");

            return response()->json([
                'success' => false,
                'message' => 'We could not send the verification email right now. Please try again shortly.',
            ], 500);
        }

        return response()->json([
            'success' => true,
            'message' => "We sent a 6-digit verification code to {$request->email}. Enter it to finish creating your account.",
            'email'   => $request->email,
        ], 201);
    }

    /**
     * POST /api/register/verify
     *
     * Confirms the emailed code, creates the account as `active` and signs the
     * student straight in — the same end state as the web flow, which also logs
     * the user in the moment their address is verified.
     */
    public function verifyRegistration(Request $request)
    {
        $request->validate([
            'email' => 'required|email',
            'code'  => 'required|string',
        ]);

        $key     = $this->pendingRegistrationKey($request->email);
        $pending = Cache::get($key);

        if (! $pending) {
            return response()->json([
                'success' => false,
                'message' => 'This verification request has expired. Please register again.',
            ], 410);
        }

        if (($pending['attempts'] ?? 0) >= self::REGISTRATION_MAX_ATTEMPTS) {
            Cache::forget($key);

            return response()->json([
                'success' => false,
                'message' => 'Too many incorrect codes. Please register again.',
            ], 429);
        }

        if (! hash_equals((string) $pending['code'], trim((string) $request->code))) {
            $pending['attempts'] = ($pending['attempts'] ?? 0) + 1;
            $this->putPendingRegistration($pending['email'], $pending);

            $remaining = self::REGISTRATION_MAX_ATTEMPTS - $pending['attempts'];

            return response()->json([
                'success' => false,
                'message' => $remaining > 0
                    ? "That code is not correct. {$remaining} attempt(s) left."
                    : 'Too many incorrect codes. Please register again.',
            ], 422);
        }

        // The address may have been registered through another channel meanwhile.
        if (User::where('email', $pending['email'])->exists()) {
            Cache::forget($key);

            return response()->json([
                'success' => false,
                'message' => 'This email is already registered. Please sign in instead.',
            ], 409);
        }

        $user = User::create([
            'name'              => $pending['name'],
            'email'             => $pending['email'],
            'password'          => $pending['password'],
            'phone'             => $pending['phone'] ?? null,
            'country'           => $pending['country'] ?? null,
            'role'              => 'student',
            'status'            => 'active', // Email proven — no admin approval step
            'email_verified_at' => now(),
            'is_active'         => true,
        ]);

        Cache::forget($key);

        $user->tokens()->delete();
        $token = $user->createToken('sanpya-mobile')->plainTextToken;
        $user->update(['last_login_at' => now()]);

        return response()->json([
            'success' => true,
            'message' => 'Your email is verified. Welcome to Sanpya Learning!',
            'token'   => $token,
            'user'    => $this->formatUser($user),
        ], 201);
    }

    /**
     * POST /api/register/resend
     * Issues a fresh code for a still-pending registration.
     */
    public function resendRegistrationCode(Request $request)
    {
        $request->validate(['email' => 'required|email']);

        $key     = $this->pendingRegistrationKey($request->email);
        $pending = Cache::get($key);

        if (! $pending) {
            return response()->json([
                'success' => false,
                'message' => 'This verification request has expired. Please register again.',
            ], 410);
        }

        $pending['code']     = $this->newCode();
        $pending['attempts'] = 0;
        $this->putPendingRegistration($pending['email'], $pending);

        try {
            $this->sendVerificationCode($pending['email'], $pending['name'], $pending['code']);
        } catch (\Throwable $e) {
            Log::error("Resend verification email failed for {$pending['email']}: {$e->getMessage()}");

            return response()->json([
                'success' => false,
                'message' => 'We could not send the verification email right now. Please try again shortly.',
            ], 500);
        }

        return response()->json([
            'success' => true,
            'message' => "A new verification code has been sent to {$pending['email']}.",
            'email'   => $pending['email'],
        ]);
    }

    /**
     * POST /api/login
     * Returns a Sanctum token for the student.
     */
    public function login(Request $request)
    {
        $request->validate([
            'email'    => 'required|email',
            'password' => 'required|string',
        ]);

        $user = User::where('email', $request->email)->first();

        if (!$user || !Hash::check($request->password, $user->password)) {
            return response()->json([
                'success' => false,
                'message' => 'Email or password is incorrect.',
            ], 401);
        }

        // Only students can use the mobile app
        if ($user->role !== 'student') {
            return response()->json([
                'success' => false,
                'message' => 'This app is for students only. Please use the web portal.',
            ], 403);
        }

        if ($user->status === 'pending') {
            return response()->json([
                'success' => false,
                'message' => 'Your account is pending admin approval. Please wait.',
            ], 403);
        }

        if ($user->status === 'inactive') {
            return response()->json([
                'success' => false,
                'message' => 'Your account has been deactivated. Please contact support.',
            ], 403);
        }

        // Revoke old tokens and create fresh one
        $user->tokens()->delete();
        $token = $user->createToken('sanpya-mobile')->plainTextToken;

        // Update last login
        $user->update(['last_login_at' => now()]);

        return response()->json([
            'success' => true,
            'message' => 'Login successful.',
            'token'   => $token,
            'user'    => $this->formatUser($user),
        ]);
    }

    /**
     * POST /api/logout
     */
    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json([
            'success' => true,
            'message' => 'Logged out successfully.',
        ]);
    }

    /**
     * GET /api/me
     */
    public function me(Request $request)
    {
        return response()->json([
            'success' => true,
            'user'    => $this->formatUser($request->user()),
        ]);
    }

    /**
     * POST /api/profile/update
     */
    public function updateProfile(Request $request)
    {
        $user = $request->user();

        $validated = $request->validate([
            'name'    => 'sometimes|string|max:255',
            'bio'     => 'sometimes|nullable|string|max:1000',
            'phone'   => 'sometimes|nullable|string|max:20',
            'country' => 'sometimes|nullable|string|max:100',
            'avatar'  => 'sometimes|nullable|image|mimes:jpeg,png,jpg|max:2048',
        ]);

        if ($request->hasFile('avatar')) {
            // Delete old avatar
            if ($user->avatar && !str_starts_with($user->avatar, 'http')) {
                \Storage::disk('public')->delete($user->avatar);
            }
            $validated['avatar'] = $request->file('avatar')->store('avatars', 'public');
        }

        $user->update($validated);

        return response()->json([
            'success' => true,
            'message' => 'Profile updated successfully.',
            'user'    => $this->formatUser($user->fresh()),
        ]);
    }

    // ─────────────────────────────────────────────────────────
    //  REGISTRATION HELPERS
    // ─────────────────────────────────────────────────────────

    /** Mirrors the web's `registration_enabled` toggle (admin-editable Setting). */
    private function registrationEnabled(): bool
    {
        return Setting::get('registration_enabled', '1') === '1';
    }

    private function pendingRegistrationKey(string $email): string
    {
        return 'pending_registration:' . strtolower(trim($email));
    }

    private function putPendingRegistration(string $email, array $payload): void
    {
        Cache::put(
            $this->pendingRegistrationKey($email),
            $payload,
            now()->addHours(self::REGISTRATION_TTL_HOURS)
        );
    }

    /** Six digits, no leading zero — easier to retype from an email. */
    private function newCode(): string
    {
        return (string) random_int(100000, 999999);
    }

    private function sendVerificationCode(string $email, string $name, string $code): void
    {
        $appName = 'Sanpya Online Academy';
        $hours   = self::REGISTRATION_TTL_HOURS;

        $html = "
            <h2>Welcome to {$appName}!</h2>
            <p>Hello " . e($name) . ",</p>
            <p>Enter this code in the Sanpya Learning app to finish creating your account:</p>
            <p style='font-size: 32px; font-weight: bold; letter-spacing: 8px; margin: 24px 0;'>{$code}</p>
            <p>This code expires in {$hours} hours.</p>
            <p>If you did not create an account, no further action is required.</p>
        ";

        Mail::send([], [], function ($mail) use ($email, $appName, $html) {
            $mail->to($email)
                 ->subject("Your verification code - {$appName}")
                 ->html($html);
        });
    }

    private function formatUser(User $user): array
    {
        return [
            'id'         => $user->id,
            'name'       => $user->name,
            'email'      => $user->email,
            'role'       => $user->role,
            'status'     => $user->status,
            'bio'        => $user->bio,
            'phone'      => $user->phone,
            'country'    => $user->country,
            'avatar_url' => $user->avatar_url,
        ];
    }
}
