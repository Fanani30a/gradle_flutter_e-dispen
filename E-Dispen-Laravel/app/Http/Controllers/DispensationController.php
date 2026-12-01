<?php

namespace App\Http\Controllers;

use App\Models\AppNotification;
use App\Models\Dispensation;
use App\Models\DispensationScan;
use App\Models\SchoolClass;
use App\Models\User;
use App\Services\DatabaseFileStorage;
use App\Services\EDispenDataService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\HttpFoundation\StreamedResponse;

class DispensationController extends Controller
{
    public function __construct(
        private readonly EDispenDataService $dataService,
        private readonly DatabaseFileStorage $fileStorage,
    ) {
    }

    public function store(Request $request): JsonResponse
    {
        $user = $request->user();
        abort_unless($user && $user->role === User::ROLE_SISWA, 403, 'Hanya akun Siswa yang dapat mengajukan dispensasi.');

        $validated = $request->validate([
            'category' => ['required', Rule::in(array_keys(Dispensation::CATEGORIES))],
            'dispensation_date' => ['required', 'date'],
            'time_range' => ['nullable', 'string', 'max:80'],
            'reason' => ['required', 'string', 'min:5', 'max:500'],
            'lampiran' => ['nullable', 'file', 'mimes:pdf,jpg,jpeg,png', 'max:5120'],
        ], [
            'category.required' => 'Pilih jenis dispensasi terlebih dahulu.',
            'dispensation_date.required' => 'Pilih tanggal dispensasi.',
            'reason.required' => 'Tuliskan alasan pengajuan dispensasi.',
            'reason.min' => 'Alasan pengajuan minimal 5 karakter.',
            'lampiran.mimes' => 'Lampiran harus berformat PDF, JPG, atau PNG.',
            'lampiran.max' => 'Ukuran lampiran maksimal 5MB.',
        ]);

        $classId = $user->school_class_id
            ?? SchoolClass::where('name', 'XI PPLG 4')->value('id')
            ?? SchoolClass::query()->orderBy('name')->value('id');
        abort_if(! $classId, 422, 'Data kelas siswa belum tersedia.');

        $attachmentPath = null;
        $attachmentName = null;
        $attachmentSize = null;
        if ($request->hasFile('lampiran')) {
            $file = $request->file('lampiran');
            $attachmentName = $file->getClientOriginalName();
            $attachmentSize = $file->getSize();
            $attachmentPath = $this->fileStorage->storeUploadedFile($file, 'attachments', 'local');
        }

        $reason = trim($validated['reason']);
        $firstLine = strtok($reason, "\r\n") ?: $reason;
        $title = Str::limit($firstLine, 70, '...');
        $timeRange = trim((string) ($validated['time_range'] ?? '')) ?: '09.00 – 11.30 WIB';

        $dispensation = DB::transaction(function () use ($user, $classId, $validated, $title, $reason, $timeRange, $attachmentPath, $attachmentName, $attachmentSize): Dispensation {
            $dispensation = Dispensation::create([
                'student_id' => $user->id,
                'school_class_id' => $classId,
                'category' => $validated['category'],
                'title' => $title,
                'reason' => $reason,
                'dispensation_date' => $validated['dispensation_date'],
                'time_range' => $timeRange,
                'attachment_path' => $attachmentPath,
                'attachment_name' => $attachmentName,
                'attachment_size' => $attachmentSize,
                'status' => Dispensation::STATUS_PENDING,
            ]);

            $className = $user->schoolClass?->name ?? 'Kelas';

            // Beri tahu seluruh Guru Piket (pemutus utama)
            $piketIds = User::where('role', User::ROLE_GURU_PIKET)->pluck('id');
            $this->notifyUsers(
                $piketIds,
                $dispensation->id,
                'Pengajuan Dispensasi Baru',
                "{$user->name} ({$className}) mengajukan: {$title}.",
                'submitted'
            );

            // Beri tahu Wali Kelas yang membina kelas siswa tersebut (pemantau)
            $waliIds = $this->findHomeroomTeacherIds($classId);
            $this->notifyUsers(
                $waliIds,
                $dispensation->id,
                "Pantauan Kelas {$className}",
                "{$user->name} mengajukan dispensasi (Menunggu verifikasi Guru Piket).",
                'submitted'
            );

            return $dispensation;
        });

        return response()->json([
            'message' => 'Pengajuan berhasil dikirim ke Guru Piket!',
            'dispensation' => $this->dataService->serializeDispensation($dispensation, $user),
            'bootstrap' => $this->dataService->buildBootstrapPayload($user->fresh()),
        ], 201);
    }

    public function cancel(Request $request, Dispensation $dispensation): JsonResponse
    {
        $user = $request->user();
        abort_unless(
            $user && $user->role === User::ROLE_SISWA && $dispensation->student_id === $user->id,
            403,
            'Anda tidak memiliki akses untuk membatalkan pengajuan ini.'
        );

        if ($dispensation->status !== Dispensation::STATUS_PENDING) {
            return response()->json([
                'message' => 'Hanya pengajuan berstatus Menunggu yang dapat dibatalkan.',
            ], 422);
        }

        $dispensation->update(['status' => Dispensation::STATUS_CANCELLED]);

        return response()->json([
            'message' => 'Pengajuan dispensasi berhasil dibatalkan.',
            'bootstrap' => $this->dataService->buildBootstrapPayload($user->fresh()),
        ]);
    }

    public function approve(Request $request, Dispensation $dispensation): JsonResponse
    {
        $user = $request->user();
        abort_unless($user && $user->role === User::ROLE_GURU_PIKET, 403, 'Hanya Guru Piket yang berwenang menyetujui dan menerbitkan QR.');

        if ($dispensation->status !== Dispensation::STATUS_PENDING) {
            return response()->json([
                'message' => 'Pengajuan ini sudah diproses sebelumnya.',
            ], 422);
        }

        $validated = $request->validate([
            'time_range' => ['nullable', 'string', 'max:80'],
            'decision_note' => ['nullable', 'string', 'max:250'],
        ]);

        $dispensation->loadMissing(['student', 'schoolClass']);

        $updated = DB::transaction(function () use ($dispensation, $user, $validated): Dispensation {
            $qrToken = Dispensation::generateUniqueQrToken();
            $note = trim((string) ($validated['decision_note'] ?? ''))
                ?: 'Izin dispensasi disetujui Guru Piket dan QR Code siap dipindai Guru Mapel.';

            $dispensation->update([
                'status' => Dispensation::STATUS_APPROVED,
                'time_range' => trim((string) ($validated['time_range'] ?? '')) ?: $dispensation->time_range,
                'qr_token' => $qrToken,
                'qr_issued_at' => now(),
                'decided_by' => $user->id,
                'decided_at' => now(),
                'reject_reason' => null,
                'decision_note' => $note,
            ]);

            $studentName = $dispensation->student?->name ?? 'Siswa';
            $className = $dispensation->schoolClass?->name ?? '-';

            // Notifikasi untuk Siswa
            $this->notifyUsers(
                [$dispensation->student_id],
                $dispensation->id,
                'QR Code Dispen Aktif',
                "Pengajuan \"{$dispensation->title}\" disetujui {$user->name}. Kode QR: {$qrToken}.",
                'approved'
            );

            // Notifikasi untuk Wali Kelas pemantau
            $this->notifyUsers(
                $this->findHomeroomTeacherIds($dispensation->school_class_id),
                $dispensation->id,
                "Dispensasi {$className} Disetujui",
                "{$studentName} disetujui Guru Piket ({$qrToken}).",
                'approved'
            );

            // Notifikasi untuk Guru Mapel agar siap memindai QR di kelas
            $mapelIds = User::where('role', User::ROLE_GURU_MAPEL)->pluck('id');
            $this->notifyUsers(
                $mapelIds,
                $dispensation->id,
                'Izin Siswa ACC Guru Piket',
                "{$studentName} ({$className}) siap dipindai QR: {$qrToken}.",
                'approved'
            );

            return $dispensation;
        });

        return response()->json([
            'message' => "Pengajuan {$dispensation->student?->name} disetujui & QR Code ({$updated->qr_token}) aktif!",
            'dispensation' => $this->dataService->serializeDispensation($updated->fresh(), $user),
            'bootstrap' => $this->dataService->buildBootstrapPayload($user->fresh()),
        ]);
    }

    public function reject(Request $request, Dispensation $dispensation): JsonResponse
    {
        $user = $request->user();
        abort_unless($user && $user->role === User::ROLE_GURU_PIKET, 403, 'Hanya Guru Piket yang berwenang menolak pengajuan.');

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

        $dispensation->loadMissing(['student', 'schoolClass']);
        $reason = trim($validated['reject_reason']);

        DB::transaction(function () use ($dispensation, $user, $reason): void {
            $dispensation->update([
                'status' => Dispensation::STATUS_REJECTED,
                'decided_by' => $user->id,
                'decided_at' => now(),
                'reject_reason' => $reason,
                'decision_note' => "Ditolak Guru Piket: {$reason}",
            ]);

            $studentName = $dispensation->student?->name ?? 'Siswa';
            $className = $dispensation->schoolClass?->name ?? '-';

            $this->notifyUsers(
                [$dispensation->student_id],
                $dispensation->id,
                'Pengajuan Ditolak Piket',
                "Pengajuan \"{$dispensation->title}\" ditolak: {$reason}",
                'rejected'
            );

            $this->notifyUsers(
                $this->findHomeroomTeacherIds($dispensation->school_class_id),
                $dispensation->id,
                "Dispensasi {$className} Ditolak",
                "Pengajuan {$studentName} ditolak Guru Piket: {$reason}",
                'rejected'
            );
        });

        return response()->json([
            'message' => "Pengajuan {$dispensation->student?->name} ditolak.",
            'bootstrap' => $this->dataService->buildBootstrapPayload($user->fresh()),
        ]);
    }

    public function lookupQr(Request $request): JsonResponse
    {
        $user = $request->user();
        abort_unless($user && $user->role === User::ROLE_GURU_MAPEL, 403, 'Hanya Guru Mapel yang dapat memverifikasi QR.');

        $validated = $request->validate([
            'qr_token' => ['required', 'string', 'max:40'],
        ], [
            'qr_token.required' => 'Masukkan atau pindai kode QR terlebih dahulu.',
        ]);

        $token = mb_strtoupper(trim($validated['qr_token']));
        $dispensation = Dispensation::query()
            ->with(['student', 'schoolClass', 'decider', 'scans.teacher'])
            ->whereRaw('UPPER(qr_token) = ?', [$token])
            ->first();

        if (! $dispensation) {
            return response()->json([
                'message' => "Kode QR \"{$token}\" tidak ditemukan atau belum diterbitkan.",
            ], 404);
        }

        if ($dispensation->status !== Dispensation::STATUS_APPROVED) {
            return response()->json([
                'message' => 'Status dispensasi untuk QR ini belum disetujui atau telah dibatalkan.',
            ], 422);
        }

        return response()->json([
            'dispensation' => $this->dataService->serializeDispensation($dispensation, $user),
        ]);
    }

    public function recordScan(Request $request): JsonResponse
    {
        $user = $request->user();
        abort_unless($user && $user->role === User::ROLE_GURU_MAPEL, 403, 'Hanya Guru Mapel yang dapat mengonfirmasi scan QR.');

        $validated = $request->validate([
            'qr_token' => ['required', 'string', 'max:40'],
            'subject_name' => ['nullable', 'string', 'max:120'],
            'notes' => ['nullable', 'string', 'max:250'],
        ]);

        $token = mb_strtoupper(trim($validated['qr_token']));
        $dispensation = Dispensation::query()
            ->with(['student', 'schoolClass', 'decider'])
            ->whereRaw('UPPER(qr_token) = ?', [$token])
            ->first();

        if (! $dispensation || $dispensation->status !== Dispensation::STATUS_APPROVED) {
            return response()->json([
                'message' => 'Kode QR tidak valid atau belum disetujui Guru Piket.',
            ], 422);
        }

        $alreadyScanned = DispensationScan::query()
            ->where('dispensation_id', $dispensation->id)
            ->where('teacher_id', $user->id)
            ->exists();

        if ($alreadyScanned) {
            return response()->json([
                'message' => 'QR Code siswa ini sudah Anda pindai dan tercatat di riwayat.',
            ], 422);
        }

        $subject = trim((string) ($validated['subject_name'] ?? ''))
            ?: ($user->subject_name ?: 'Mata Pelajaran Kelas');
        $notes = trim((string) ($validated['notes'] ?? ''))
            ?: 'QR Code tervalidasi saat jam pelajaran.';

        DB::transaction(function () use ($dispensation, $user, $subject, $notes): void {
            DispensationScan::create([
                'dispensation_id' => $dispensation->id,
                'teacher_id' => $user->id,
                'subject_name' => $subject,
                'notes' => $notes,
                'scanned_at' => now(),
            ]);

            $this->notifyUsers(
                [$dispensation->student_id],
                $dispensation->id,
                'QR Diverifikasi Guru Mapel',
                "Izin \"{$dispensation->title}\" ({$dispensation->qr_token}) dicatat oleh {$user->name}.",
                'scanned'
            );
        });

        return response()->json([
            'message' => "QR Code {$dispensation->student?->name} tervalidasi & tercatat di riwayat kelas!",
            'bootstrap' => $this->dataService->buildBootstrapPayload($user->fresh()),
        ], 201);
    }

    public function downloadReceipt(Request $request, Dispensation $dispensation): StreamedResponse
    {
        $user = $request->user();
        abort_unless($this->canAccessDispensation($user, $dispensation), 403);

        $dispensation->loadMissing(['student', 'schoolClass', 'decider', 'scans.teacher']);

        $lines = [
            'BUKTI DISPENSASI SISWA — TELKOM SCHOOLS E-DISPEN',
            '====================================================',
            'Nama Siswa    : ' . ($dispensation->student?->name ?? '-'),
            'NIS           : ' . ($dispensation->student?->identity_number ?? '-'),
            'Kelas         : ' . ($dispensation->schoolClass?->name ?? '-'),
            'Kategori      : ' . $dispensation->categoryLabel(),
            'Keperluan     : ' . $dispensation->reason,
            'Tanggal       : ' . EDispenDataService::formatShortDate($dispensation->dispensation_date),
            'Waktu         : ' . ($dispensation->time_range ?: '-'),
            'Status        : ' . $dispensation->statusLabel(),
            'Kode QR       : ' . ($dispensation->qr_token ?: '-'),
            'Keputusan     : ' . ($dispensation->decider ? "{$dispensation->decider->name} (Guru Piket)" : 'Menunggu Guru Piket'),
            'Waktu Putus   : ' . ($dispensation->decided_at ? EDispenDataService::formatDateTime($dispensation->decided_at) : '-'),
            'Catatan       : ' . ($dispensation->reject_reason ?: $dispensation->decision_note ?: '-'),
        ];

        if ($dispensation->scans->isNotEmpty()) {
            $lines[] = '';
            $lines[] = 'Riwayat Scan Guru Mapel:';
            foreach ($dispensation->scans as $scan) {
                $lines[] = sprintf(
                    '- %s (%s) pada %s',
                    $scan->teacher?->name ?? 'Guru Mapel',
                    $scan->subject_name,
                    EDispenDataService::formatDateTime($scan->scanned_at)
                );
            }
        }

        $content = implode("\r\n", $lines) . "\r\n";

        return response()->streamDownload(function () use ($content): void {
            echo $content;
        }, "bukti-dispen-{$dispensation->id}.txt", [
            'Content-Type' => 'text/plain; charset=utf-8',
        ]);
    }

    public function downloadAttachment(Request $request, Dispensation $dispensation): Response
    {
        $user = $request->user();
        abort_unless($this->canAccessDispensation($user, $dispensation), 403);

        $resolved = $this->fileStorage->resolve($dispensation->attachment_path, 'local');
        abort_unless($resolved !== null, 404);

        $rawName = $dispensation->attachment_name ?: $resolved['name'] ?: basename((string) $dispensation->attachment_path);
        $safeName = preg_replace('/[^A-Za-z0-9._-]/', '_', Str::ascii($rawName)) ?: 'lampiran';

        return response()->streamDownload(function () use ($resolved): void {
            echo $resolved['bytes'];
        }, $safeName, [
            'Content-Type' => $resolved['mime'] ?: 'application/octet-stream',
            'X-Content-Type-Options' => 'nosniff',
        ]);
    }

    public function exportWaliReport(Request $request): StreamedResponse
    {
        $user = $request->user();
        abort_unless($user && $user->role === User::ROLE_WALI_KELAS, 403, 'Hanya Wali Kelas yang dapat mengunduh laporan kelas.');

        $class = $user->homeroomClass ?? $user->schoolClass ?? SchoolClass::query()->orderBy('name')->first();
        abort_if(! $class, 404, 'Kelas binaan belum diatur.');

        $month = trim((string) $request->query('month', 'all'));
        $format = trim((string) $request->query('format', 'csv'));

        $itemsQuery = Dispensation::query()
            ->with(['student', 'decider', 'scans.teacher'])
            ->where('school_class_id', $class->id)
            ->where('status', '!=', Dispensation::STATUS_CANCELLED);

        $this->dataService->applyRetentionWindow($itemsQuery, $this->dataService->semesterCutoff());

        $items = $itemsQuery
            ->orderByDesc('dispensation_date')
            ->orderByDesc('id')
            ->get()
            ->filter(function (Dispensation $item) use ($month): bool {
                if ($month === '' || $month === 'all') {
                    return true;
                }

                return $item->dispensation_date?->format('Y-m') === $month;
            })
            ->values();

        $slugClass = Str::slug($class->name);
        $slugMonth = $month === '' || $month === 'all' ? 'semua-periode' : $month;

        if ($format === 'txt') {
            $lines = [
                'LAPORAN REKAP DISPENSASI KELAS',
                "Kelas      : {$class->name}",
                "Wali Kelas : {$user->name}",
                'Periode    : ' . EDispenDataService::formatMonthHeading($month ?: 'all'),
                'Dicetak    : ' . EDispenDataService::formatDateTime(now()),
                '----------------------------------------------------',
                'Total      : ' . $items->count(),
                'Menunggu   : ' . $items->where('status', Dispensation::STATUS_PENDING)->count(),
                'Disetujui  : ' . $items->where('status', Dispensation::STATUS_APPROVED)->count(),
                'Ditolak    : ' . $items->where('status', Dispensation::STATUS_REJECTED)->count(),
                '',
                'Daftar Dispensasi:',
            ];

            foreach ($items as $idx => $item) {
                $lines[] = sprintf(
                    '%d. %s (%s) | %s | %s | %s | QR: %s',
                    $idx + 1,
                    $item->student?->name ?? '-',
                    $item->student?->identity_number ?? '-',
                    EDispenDataService::formatShortDate($item->dispensation_date),
                    $item->title,
                    $item->statusLabel(),
                    $item->qr_token ?: '-'
                );
            }

            $content = implode("\r\n", $lines) . "\r\n";

            return response()->streamDownload(function () use ($content): void {
                echo $content;
            }, "laporan-dispen-{$slugClass}-{$slugMonth}.txt", [
                'Content-Type' => 'text/plain; charset=utf-8',
            ]);
        }

        return response()->streamDownload(function () use ($items, $class): void {
            $out = fopen('php://output', 'w');
            // UTF-8 BOM untuk Excel
            fwrite($out, "\xEF\xBB\xBF");
            fputcsv($out, [
                'No',
                'Kelas',
                'NIS',
                'Nama Siswa',
                'Kategori',
                'Keperluan',
                'Tanggal',
                'Waktu',
                'Status',
                'Kode QR',
                'Pemutus Guru Piket',
                'Jumlah Scan Mapel',
                'Catatan / Alasan Tolak',
            ]);

            foreach ($items as $idx => $item) {
                fputcsv($out, [
                    $idx + 1,
                    $class->name,
                    $item->student?->identity_number ?? '-',
                    $item->student?->name ?? '-',
                    $item->categoryLabel(),
                    $item->title,
                    EDispenDataService::formatShortDate($item->dispensation_date),
                    $item->time_range ?: '-',
                    $item->statusLabel(),
                    $item->qr_token ?: '-',
                    $item->decider?->name ?? '-',
                    $item->scans->count(),
                    $item->reject_reason ?: $item->decision_note ?: '-',
                ]);
            }

            fclose($out);
        }, "laporan-dispen-{$slugClass}-{$slugMonth}.csv", [
            'Content-Type' => 'text/csv; charset=utf-8',
        ]);
    }

    private function canAccessDispensation(?User $user, Dispensation $dispensation): bool
    {
        if (! $user) {
            return false;
        }

        if (in_array($user->role, [User::ROLE_GURU_PIKET, User::ROLE_GURU_MAPEL], true)) {
            return true;
        }

        if ($user->role === User::ROLE_SISWA) {
            return $dispensation->student_id === $user->id;
        }

        if ($user->role === User::ROLE_WALI_KELAS) {
            $class = $user->homeroomClass ?? $user->schoolClass;

            return $class && $dispensation->school_class_id === $class->id;
        }

        return false;
    }

    private function findHomeroomTeacherIds(int $schoolClassId): array
    {
        $classTeacherId = SchoolClass::where('id', $schoolClassId)->value('homeroom_teacher_id');

        return User::query()
            ->where('role', User::ROLE_WALI_KELAS)
            ->where(function ($query) use ($schoolClassId, $classTeacherId): void {
                $query->where('school_class_id', $schoolClassId);
                if ($classTeacherId) {
                    $query->orWhere('id', $classTeacherId);
                }
            })
            ->pluck('id')
            ->all();
    }

    private function notifyUsers(iterable $userIds, int $dispensationId, string $title, string $body, string $type): void
    {
        $now = now();
        $rows = [];
        foreach (collect($userIds)->unique()->filter() as $uid) {
            $rows[] = [
                'user_id' => $uid,
                'dispensation_id' => $dispensationId,
                'title' => $title,
                'body' => $body,
                'type' => $type,
                'is_read' => false,
                'created_at' => $now,
                'updated_at' => $now,
            ];
        }

        if ($rows !== []) {
            AppNotification::insert($rows);
        }
    }
}
