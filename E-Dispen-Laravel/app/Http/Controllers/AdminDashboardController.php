<?php

namespace App\Http\Controllers;

use App\Models\Dispensation;
use App\Models\User;
use App\Services\DatabaseFileStorage;
use App\Services\EDispenDataService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\View\View;
use Symfony\Component\HttpFoundation\StreamedResponse;

class AdminDashboardController extends Controller
{
    public function __construct(private readonly EDispenDataService $dataService)
    {
    }

    public function index(Request $request): View
    {
        if (User::query()->where('role', User::ROLE_ADMIN)->doesntExist()) {
            User::ensureDefaultAdmin();
        }

        $user = $request->user();
        $isAdmin = $user && $user->role === User::ROLE_ADMIN;

        return view('admin.dashboard', [
            'isAdmin' => $isAdmin,
            'adminUser' => $isAdmin ? $this->dataService->serializeUser($user) : null,
            'currentUser' => (! $isAdmin && $user) ? $this->dataService->serializeUser($user) : null,
            'overview' => $isAdmin ? $this->dataService->buildAdminOverviewPayload() : null,
        ]);
    }

    public function login(Request $request): JsonResponse
    {
        if (User::query()->where('role', User::ROLE_ADMIN)->doesntExist()) {
            User::ensureDefaultAdmin();
        }

        $validated = $request->validate([
            'identifier' => ['required', 'string', 'max:255'],
            'password' => ['required', 'string'],
        ], [
            'identifier.required' => 'Masukkan Email atau NIP Admin terlebih dahulu.',
            'password.required' => 'Masukkan Kata Sandi terlebih dahulu.',
        ]);

        $raw = trim($validated['identifier']);
        $normalized = mb_strtolower($raw);

        $user = User::query()
            ->where('role', User::ROLE_ADMIN)
            ->where(function ($query) use ($raw, $normalized): void {
                $query->whereRaw('LOWER(email) = ?', [$normalized])
                    ->orWhereRaw('LOWER(username) = ?', [$normalized])
                    ->orWhere('identity_number', $raw);
            })
            ->first();

        if (! $user) {
            return response()->json([
                'message' => 'Akun Admin tidak ditemukan. Gunakan email admin@sekolah.sch.id.',
            ], 422);
        }

        if (! Auth::attempt(['email' => $user->email, 'password' => $validated['password']], true)) {
            return response()->json([
                'message' => 'Kata sandi Admin tidak sesuai.',
            ], 422);
        }

        $request->session()->regenerate();
        $user->forceFill([
            'first_login_at' => $user->first_login_at ?? now(),
            'last_login_at' => now(),
        ])->save();

        return response()->json([
            'message' => "Selamat datang di Dashboard Admin, {$user->name}!",
            'adminUser' => $this->dataService->serializeUser($user->fresh()),
            'overview' => $this->dataService->buildAdminOverviewPayload(),
        ]);
    }

    public function logout(Request $request): JsonResponse
    {
        Auth::logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return response()->json([
            'message' => 'Anda telah keluar dari Dashboard Admin.',
        ]);
    }

    public function overview(Request $request): JsonResponse
    {
        $this->authorizeAdmin($request->user());

        return response()->json($this->dataService->buildAdminOverviewPayload());
    }

    public function approve(Request $request, Dispensation $dispensation): JsonResponse
    {
        $user = $this->authorizeAdmin($request->user());

        if ($dispensation->status !== Dispensation::STATUS_PENDING) {
            return response()->json([
                'message' => 'Pengajuan ini sudah diproses sebelumnya.',
            ], 422);
        }

        $validated = $request->validate([
            'decision_note' => ['nullable', 'string', 'max:250'],
        ]);

        $updated = $this->dataService->approveDispensation(
            $dispensation,
            $user,
            null,
            $validated['decision_note'] ?? null,
        );

        return response()->json([
            'message' => "Pengajuan {$updated->student?->name} disetujui Admin & QR ({$updated->qr_token}) langsung aktif di aplikasi mobile.",
            'overview' => $this->dataService->buildAdminOverviewPayload(),
        ]);
    }

    public function reject(Request $request, Dispensation $dispensation): JsonResponse
    {
        $user = $this->authorizeAdmin($request->user());

        if ($dispensation->status !== Dispensation::STATUS_PENDING) {
            return response()->json([
                'message' => 'Pengajuan ini sudah diproses sebelumnya.',
            ], 422);
        }

        $validated = $request->validate([
            'reject_reason' => ['required', 'string', 'min:5', 'max:250'],
        ], [
            'reject_reason.required' => 'Tuliskan alasan penolakan terlebih dahulu.',
            'reject_reason.min' => 'Alasan penolakan minimal 5 karakter.',
        ]);

        $updated = $this->dataService->rejectDispensation($dispensation, $user, $validated['reject_reason']);

        return response()->json([
            'message' => "Pengajuan {$updated->student?->name} ditolak dan notifikasi dikirim ke aplikasi mobile.",
            'overview' => $this->dataService->buildAdminOverviewPayload(),
        ]);
    }

    public function destroy(
        Request $request,
        Dispensation $dispensation,
        DatabaseFileStorage $fileStorage,
    ): JsonResponse {
        $this->authorizeAdmin($request->user());

        $dispensation->loadMissing('student');
        $studentName = $dispensation->student?->name ?: 'Siswa';

        $this->dataService->deleteDispensation($dispensation, $fileStorage);

        return response()->json([
            'message' => "Data dispensasi {$studentName} berhasil dihapus permanen.",
            'overview' => $this->dataService->buildAdminOverviewPayload(),
        ]);
    }

    public function exportCsv(Request $request): StreamedResponse
    {
        $this->authorizeAdmin($request->user());

        $items = Dispensation::query()
            ->with(['student', 'schoolClass', 'decider', 'scans.teacher'])
            ->orderByDesc('dispensation_date')
            ->orderByDesc('id')
            ->get();

        $filename = 'rekap-admin-edispen-' . now()->format('Ymd-His') . '.csv';

        return response()->streamDownload(function () use ($items): void {
            $out = fopen('php://output', 'w');
            fwrite($out, "\xEF\xBB\xBF");
            fputcsv($out, [
                'ID',
                'Kode QR',
                'NIS',
                'Nama Siswa',
                'Kelas',
                'Kategori',
                'Tanggal',
                'Jam',
                'Alasan',
                'Status',
                'Diputuskan Oleh',
                'Waktu Keputusan',
                'Scan Guru Mapel',
            ]);

            foreach ($items as $item) {
                $scanInfo = $item->scans->map(fn ($s): string => ($s->teacher?->name ?? 'Guru') . ' (' . EDispenDataService::formatDateTime($s->scanned_at) . ')')->implode(' | ');
                fputcsv($out, [
                    $item->id,
                    $item->qr_token ?: '-',
                    $item->student?->identity_number ?: '-',
                    $item->student?->name ?: '-',
                    $item->schoolClass?->name ?: '-',
                    $item->categoryLabel(),
                    EDispenDataService::formatShortDate($item->dispensation_date),
                    $item->time_range ?: '-',
                    $item->reason,
                    $item->statusLabel(),
                    $item->decider?->name ?: '-',
                    EDispenDataService::formatDateTime($item->decided_at),
                    $scanInfo ?: 'Belum discan',
                ]);
            }

            fclose($out);
        }, $filename, [
            'Content-Type' => 'text/csv; charset=utf-8',
        ]);
    }

    private function authorizeAdmin(?User $user): User
    {
        abort_unless($user && $user->role === User::ROLE_ADMIN, 403, 'Hanya Admin Sekolah yang memiliki akses ke endpoint ini.');

        return $user;
    }
}
