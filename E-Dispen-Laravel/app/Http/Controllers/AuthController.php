<?php

namespace App\Http\Controllers;

use App\Models\SchoolClass;
use App\Models\User;
use App\Services\EDispenDataService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;

class AuthController extends Controller
{
    public function __construct(private readonly EDispenDataService $dataService)
    {
    }

    public function login(Request $request): JsonResponse
    {
        $rawIdentifier = trim((string) $request->input('identifier', $request->input('email', '')));
        $request->merge(['identifier' => $rawIdentifier]);

        $validated = $request->validate([
            'role' => ['required', Rule::in(array_keys(User::ROLES))],
            'identifier' => ['required', 'string', 'max:255'],
            'password' => ['required', 'string'],
            'remember' => ['nullable', 'boolean'],
        ], [
            'identifier.required' => $request->input('role') === User::ROLE_SISWA
                ? 'Harap isi NIS atau Email Sekolah terlebih dahulu.'
                : 'Harap isi Email Sekolah atau NIP terlebih dahulu.',
            'password.required' => 'Harap isi Kata Sandi terlebih dahulu.',
        ]);

        $loginValue = trim($validated['identifier']);
        $normalized = mb_strtolower($loginValue);

        $candidates = str_contains($loginValue, '@')
            ? User::query()->whereRaw('LOWER(email) = ?', [$normalized])->get()
            : User::query()
                ->where('identity_number', $loginValue)
                ->orWhereRaw('LOWER(username) = ?', [$normalized])
                ->orWhereRaw('LOWER(email) = ?', [$normalized])
                ->get();

        $user = $candidates->firstWhere('role', $validated['role']) ?? $candidates->first();

        if (! $user) {
            return response()->json([
                'message' => 'NIS atau Email belum terdaftar di sistem. Pastikan NIS sesuai daftar kelas atau buat akun terlebih dahulu.',
            ], 422);
        }

        if ($user->role !== $validated['role']) {
            return response()->json([
                'message' => "Akun ini terdaftar sebagai {$user->roleLabel()}. Silakan pilih role {$user->roleLabel()}.",
            ], 422);
        }

        if (! Auth::attempt(['email' => $user->email, 'password' => $validated['password']], (bool) ($validated['remember'] ?? false))) {
            return response()->json([
                'message' => 'Kata sandi tidak sesuai dengan akun ini.',
            ], 422);
        }

        $request->session()->regenerate();

        $user->forceFill([
            'first_login_at' => $user->first_login_at ?? now(),
            'last_login_at' => now(),
        ])->save();

        return response()->json([
            'message' => "Selamat datang kembali, {$user->name}!",
            'bootstrap' => $this->dataService->buildBootstrapPayload($user->fresh()),
        ]);
    }

    public function register(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'role' => ['required', Rule::in(array_keys(User::PUBLIC_ROLES))],
            'email' => ['required', 'email', 'max:255', 'unique:users,email'],
            'identity_number' => ['required', 'string', 'max:50', 'unique:users,identity_number'],
            'name' => ['required', 'string', 'max:120'],
            'password' => ['required', 'string', 'min:8'],
            'school_class_id' => ['nullable', 'integer', 'exists:school_classes,id'],
            'subject_name' => ['nullable', 'string', 'max:120'],
        ], [
            'email.unique' => 'Email sekolah ini sudah terdaftar. Silakan langsung login.',
            'email.email' => 'Format email sekolah belum valid.',
            'identity_number.unique' => 'NIS/NIP ini sudah terdaftar. Siswa XI PPLG 4 dapat langsung login memakai NIS tersebut (sandi default: password123).',
            'password.min' => 'Kata sandi harus memiliki minimal 8 karakter.',
            'identity_number.required' => 'NIS atau NIP wajib diisi.',
            'name.required' => 'Nama lengkap wajib diisi.',
        ]);

        $email = mb_strtolower(trim($validated['email']));
        $baseUsername = Str::slug(explode('@', $email)[0], '.');
        if ($baseUsername === '') {
            $baseUsername = 'user';
        }
        $username = $baseUsername;
        $counter = 1;
        while (User::where('username', $username)->exists()) {
            $username = "{$baseUsername}.{$counter}";
            $counter++;
        }

        $classId = $validated['school_class_id'] ?? null;
        if (! $classId && in_array($validated['role'], [User::ROLE_SISWA, User::ROLE_WALI_KELAS], true)) {
            $classId = SchoolClass::where('name', 'XI PPLG 4')->value('id')
                ?? SchoolClass::query()->orderBy('name')->value('id');
        }

        $user = User::create([
            'name' => trim($validated['name']),
            'email' => $email,
            'username' => $username,
            'role' => $validated['role'],
            'identity_number' => trim($validated['identity_number']),
            'school_class_id' => $classId,
            'subject_name' => $validated['role'] === User::ROLE_GURU_MAPEL
                ? ($validated['subject_name'] ? trim($validated['subject_name']) : 'Mata Pelajaran Umum')
                : null,
            'duty_schedule' => $validated['role'] === User::ROLE_GURU_PIKET ? 'Jadwal Piket Sekolah' : null,
            'password' => $validated['password'],
        ]);

        if ($validated['role'] === User::ROLE_WALI_KELAS && $classId) {
            SchoolClass::where('id', $classId)
                ->whereNull('homeroom_teacher_id')
                ->update(['homeroom_teacher_id' => $user->id]);
        }

        return response()->json([
            'message' => 'Akun berhasil dibuat. Silakan login untuk masuk.',
            'email' => $user->email,
            'role' => $user->role,
        ], 201);
    }

    public function logout(Request $request): JsonResponse
    {
        Auth::logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return response()->json([
            'message' => 'Anda telah keluar dari aplikasi.',
            'bootstrap' => $this->dataService->buildBootstrapPayload(null),
        ]);
    }
}
