<?php

namespace App\Http\Controllers;

use App\Models\User;
use App\Services\DatabaseFileStorage;
use App\Services\EDispenDataService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Hash;

class ProfileController extends Controller
{
    public function __construct(
        private readonly EDispenDataService $dataService,
        private readonly DatabaseFileStorage $fileStorage,
    ) {
    }

    public function showAvatar(User $user): Response
    {
        $resolved = $this->fileStorage->resolve($user->avatar_path, 'public');
        abort_unless($resolved !== null, 404);

        $allowedMimes = ['image/jpeg', 'image/png', 'image/webp'];
        $mime = in_array($resolved['mime'], $allowedMimes, true) ? $resolved['mime'] : 'image/png';

        return response($resolved['bytes'], 200, [
            'Content-Type' => $mime,
            'Content-Length' => (string) strlen($resolved['bytes']),
            'Cache-Control' => 'private, max-age=3600',
            'X-Content-Type-Options' => 'nosniff',
        ]);
    }

    public function updateAvatar(Request $request): JsonResponse
    {
        $request->validate([
            'avatar' => ['required', 'image', 'mimes:jpg,jpeg,png,webp', 'max:2048'],
        ], [
            'avatar.required' => 'Pilih gambar terlebih dahulu.',
            'avatar.image' => 'File harus berupa gambar JPG, PNG, atau WEBP.',
            'avatar.max' => 'Ukuran foto maksimal 2MB.',
        ]);

        $user = $request->user();
        $oldPath = $user->avatar_path;

        $path = $this->fileStorage->storeUploadedFile($request->file('avatar'), 'avatars', 'public');
        $user->update(['avatar_path' => $path]);

        if ($oldPath && $oldPath !== $path) {
            $this->fileStorage->delete($oldPath, 'public');
        }

        return response()->json([
            'message' => 'Foto profil berhasil diperbarui!',
            'bootstrap' => $this->dataService->buildBootstrapPayload($user->fresh()),
        ]);
    }

    public function deleteAvatar(Request $request): JsonResponse
    {
        $user = $request->user();
        if ($user->avatar_path) {
            $this->fileStorage->delete($user->avatar_path, 'public');
            $user->update(['avatar_path' => null]);
        }

        return response()->json([
            'message' => 'Foto profil dikembalikan ke avatar bawaan.',
            'bootstrap' => $this->dataService->buildBootstrapPayload($user->fresh()),
        ]);
    }

    public function updatePassword(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'current_password' => ['required', 'string'],
            'password' => ['required', 'string', 'min:6', 'confirmed'],
        ], [
            'current_password.required' => 'Masukkan password saat ini terlebih dahulu.',
            'password.min' => 'Password baru minimal 6 karakter.',
            'password.confirmed' => 'Konfirmasi password baru tidak cocok.',
        ]);

        $user = $request->user();
        if (! Hash::check($validated['current_password'], $user->password)) {
            return response()->json([
                'message' => 'Password saat ini tidak sesuai.',
            ], 422);
        }

        $user->update(['password' => $validated['password']]);

        return response()->json([
            'message' => 'Password berhasil diperbarui!',
        ]);
    }
}
