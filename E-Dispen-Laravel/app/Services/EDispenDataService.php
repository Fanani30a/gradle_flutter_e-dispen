<?php

namespace App\Services;

use App\Models\AppNotification;
use App\Models\Dispensation;
use App\Models\DispensationScan;
use App\Models\SchoolClass;
use App\Models\User;
use Carbon\CarbonInterface;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Collection;

class EDispenDataService
{
    public const WEEKLY_RESET_DAYS = 7;
    public const SEMESTER_RESET_MONTHS = 6;
    private const SHORT_MONTHS = [
        1 => 'Jan', 2 => 'Feb', 3 => 'Mar', 4 => 'Apr',
        5 => 'Mei', 6 => 'Jun', 7 => 'Jul', 8 => 'Agu',
        9 => 'Sep', 10 => 'Okt', 11 => 'Nov', 12 => 'Des',
    ];

    private const FULL_MONTHS = [
        1 => 'Januari', 2 => 'Februari', 3 => 'Maret', 4 => 'April',
        5 => 'Mei', 6 => 'Juni', 7 => 'Juli', 8 => 'Agustus',
        9 => 'September', 10 => 'Oktober', 11 => 'November', 12 => 'Desember',
    ];

    private const DAYS_ID = [
        0 => 'Minggu', 1 => 'Senin', 2 => 'Selasa', 3 => 'Rabu',
        4 => 'Kamis', 5 => 'Jumat', 6 => 'Sabtu',
    ];

    public static function formatShortDate(?CarbonInterface $date): string
    {
        if (! $date) {
            return '-';
        }

        return sprintf(
            '%d %s %s',
            $date->day,
            self::SHORT_MONTHS[$date->month] ?? $date->format('M'),
            $date->format('Y')
        );
    }

    public static function formatFullDate(?CarbonInterface $date): string
    {
        if (! $date) {
            return '-';
        }

        $dayName = self::DAYS_ID[$date->dayOfWeek] ?? '';
        $monthName = self::FULL_MONTHS[$date->month] ?? $date->format('F');

        return sprintf('%s, %d %s %s', $dayName, $date->day, $monthName, $date->format('Y'));
    }

    public static function formatDateTime(?CarbonInterface $date): string
    {
        if (! $date) {
            return '-';
        }

        return self::formatShortDate($date) . ', ' . $date->format('H:i');
    }

    public static function formatMonthHeading(string $monthKey): string
    {
        if ($monthKey === 'all') {
            return 'SEMUA PERIODE';
        }

        if (preg_match('/^(\d{4})-(\d{2})$/', $monthKey, $matches)) {
            $year = $matches[1];
            $month = (int) $matches[2];
            $name = self::FULL_MONTHS[$month] ?? $monthKey;

            return mb_strtoupper($name . ' ' . $year);
        }

        return mb_strtoupper($monthKey);
    }

    public static function formatMonthLabel(string $monthKey): string
    {
        if ($monthKey === 'all') {
            return 'Semua Bulan';
        }

        if (preg_match('/^(\d{4})-(\d{2})$/', $monthKey, $matches)) {
            $year = $matches[1];
            $month = (int) $matches[2];

            return (self::SHORT_MONTHS[$month] ?? $matches[2]) . ' ' . $year;
        }

        return $monthKey;
    }

    public function buildBootstrapPayload(?User $user): array
    {
        $classes = SchoolClass::query()
            ->orderBy('name')
            ->get()
            ->map(fn (SchoolClass $class): array => [
                'id' => $class->id,
                'name' => $class->name,
                'grade' => $class->grade,
                'major' => $class->major,
            ])
            ->values();

        if (! $user) {
            return [
                'authenticated' => false,
                'csrfToken' => csrf_token(),
                'user' => null,
                'classes' => $classes,
                'dashboard' => null,
                'notifications' => [],
                'unreadCount' => 0,
            ];
        }

        $user->loadMissing(['schoolClass', 'homeroomClass']);

        $notifications = $user->appNotifications()
            ->latest('created_at')
            ->limit(25)
            ->get()
            ->map(fn (AppNotification $n): array => [
                'id' => $n->id,
                'dispensationId' => $n->dispensation_id,
                'title' => $n->title,
                'body' => $n->body,
                'type' => $n->type,
                'unread' => ! $n->is_read,
                'time' => $n->created_at ? self::formatDateTime($n->created_at) : 'Baru saja',
            ])
            ->values();

        return [
            'authenticated' => true,
            'csrfToken' => csrf_token(),
            'user' => $this->serializeUser($user),
            'classes' => $classes,
            'notifications' => $notifications,
            'unreadCount' => $user->appNotifications()->where('is_read', false)->count(),
            'dashboard' => $this->buildRoleDashboard($user),
        ];
    }

    public function serializeUser(User $user): array
    {
        $homeroom = $user->homeroomClass ?? ($user->role === User::ROLE_WALI_KELAS ? $user->schoolClass : null);
        $effectiveClass = $homeroom ?? $user->schoolClass;

        return [
            'id' => $user->id,
            'name' => $user->name,
            'email' => $user->email,
            'username' => $user->username ?: explode('@', $user->email)[0],
            'role' => $user->role,
            'roleLabel' => $user->roleLabel(),
            'identityNumber' => $user->identity_number ?: '-',
            'gender' => $user->gender,
            'genderLabel' => $user->genderLabel(),
            'className' => $effectiveClass?->name ?? '-',
            'major' => $effectiveClass?->major ?? 'Rekayasa Perangkat Lunak',
            'schoolClassId' => $effectiveClass?->id,
            'subjectName' => $user->subject_name ?: '-',
            'dutySchedule' => $user->duty_schedule ?: '-',
            'avatarUrl' => $user->avatarUrl(),
            'initials' => $user->initials(),
            'firstLoginAt' => self::formatFullDate($user->first_login_at ?? $user->created_at),
            'lastLoginAt' => self::formatFullDate($user->last_login_at ?? now()),
        ];
    }

    public function serializeDispensation(Dispensation $item, ?User $viewer = null): array
    {
        $item->loadMissing(['student', 'schoolClass', 'decider', 'scans.teacher']);

        $student = $item->student;
        $className = $item->schoolClass?->name ?? '-';
        $decider = $item->decider;
        $latestScan = $item->scans->first();
        $viewerScanned = $viewer
            ? $item->scans->contains(fn (DispensationScan $scan): bool => $scan->teacher_id === $viewer->id)
            : false;

        return [
            'id' => $item->id,
            'studentId' => $item->student_id,
            'studentName' => $student?->name ?? 'Siswa',
            'studentInitials' => $student?->initials() ?? 'SW',
            'studentIdentity' => $student?->identity_number ?? '-',
            'className' => $className,
            'schoolClassId' => $item->school_class_id,
            'category' => $item->category,
            'categoryLabel' => $item->categoryLabel(),
            'title' => $item->title,
            'reason' => $item->reason,
            'date' => self::formatShortDate($item->dispensation_date),
            'dateIso' => $item->dispensation_date?->toDateString(),
            'monthKey' => $item->dispensation_date?->format('Y-m') ?? now()->format('Y-m'),
            'monthLabel' => self::formatMonthLabel($item->dispensation_date?->format('Y-m') ?? now()->format('Y-m')),
            'timeRange' => $item->time_range ?: '09.00 – 11.30 WIB',
            'submittedAt' => self::formatDateTime($item->created_at),
            'status' => $item->status,
            'statusLabel' => $item->statusLabel(),
            'qrToken' => $item->qr_token,
            'qrIssuedAt' => $item->qr_issued_at ? self::formatDateTime($item->qr_issued_at) : null,
            'deciderName' => $decider?->name,
            'deciderLabel' => $decider ? "{$decider->name} (Guru Piket)" : null,
            'decidedAt' => $item->decided_at ? self::formatDateTime($item->decided_at) : null,
            'rejectReason' => $item->reject_reason,
            'decisionNote' => $item->decision_note,
            'hasAttachment' => (bool) ($item->attachment_name || $item->attachment_path),
            'attachmentName' => $item->attachment_name,
            'attachmentSizeText' => $this->formatBytes($item->attachment_size),
            'attachmentUrl' => $item->attachment_path ? route('dispensations.attachment', $item) : null,
            'receiptUrl' => route('dispensations.receipt', $item),
            'scanCount' => $item->scans->count(),
            'isScanned' => $item->scans->isNotEmpty(),
            'scannedByViewer' => $viewerScanned,
            'latestScanAt' => $latestScan ? self::formatDateTime($latestScan->scanned_at) : null,
            'latestScanTeacher' => $latestScan?->teacher?->name,
            'scans' => $item->scans->map(fn (DispensationScan $scan): array => [
                'id' => $scan->id,
                'teacherName' => $scan->teacher?->name ?? 'Guru Mapel',
                'subjectName' => $scan->subject_name,
                'notes' => $scan->notes,
                'scannedAt' => self::formatDateTime($scan->scanned_at),
            ])->values(),
        ];
    }

    public function weeklyCutoff(): CarbonInterface
    {
        return now()->subDays(self::WEEKLY_RESET_DAYS);
    }

    public function semesterCutoff(): CarbonInterface
    {
        return now()->subMonths(self::SEMESTER_RESET_MONTHS);
    }

    /**
     * Filter dispensations within a retention window. When $keepActivePending is true,
     * pending items remain visible so active requests are not dropped before a decision.
     */
    public function applyRetentionWindow(Builder $query, CarbonInterface $cutoff, bool $keepActivePending = false): Builder
    {
        $cutoffDate = $cutoff->toDateString();

        return $query->where(function (Builder $outer) use ($cutoff, $cutoffDate, $keepActivePending): void {
            if ($keepActivePending) {
                $outer->where('status', Dispensation::STATUS_PENDING)
                    ->orWhere(function (Builder $q) use ($cutoff, $cutoffDate): void {
                        $q->where('dispensation_date', '>', $cutoffDate)
                            ->where(function (Builder $decided) use ($cutoff): void {
                                $decided->whereNull('decided_at')
                                    ->orWhere('decided_at', '>', $cutoff);
                            });
                    });

                return;
            }

            $outer->where('dispensation_date', '>', $cutoffDate)
                ->where(function (Builder $decided) use ($cutoff): void {
                    $decided->whereNull('decided_at')
                        ->orWhere('decided_at', '>', $cutoff);
                });
        });
    }

    private function buildRoleDashboard(User $user): array
    {
        return match ($user->role) {
            User::ROLE_SISWA => $this->buildSiswaDashboard($user),
            User::ROLE_GURU_PIKET => $this->buildPiketDashboard($user),
            User::ROLE_GURU_MAPEL => $this->buildGuruMapelDashboard($user),
            User::ROLE_WALI_KELAS => $this->buildWaliDashboard($user),
            default => [],
        };
    }

    private function buildSiswaDashboard(User $user): array
    {
        $weekCutoff = $this->weeklyCutoff();

        $itemsQuery = Dispensation::query()
            ->with(['student', 'schoolClass', 'decider', 'scans.teacher'])
            ->where('student_id', $user->id);

        $this->applyRetentionWindow($itemsQuery, $weekCutoff, keepActivePending: true);

        $items = $itemsQuery
            ->orderByDesc('dispensation_date')
            ->orderByDesc('id')
            ->get();

        return [
            'stats' => [
                'pending' => $items->where('status', Dispensation::STATUS_PENDING)->count(),
                'approved' => $items->where('status', Dispensation::STATUS_APPROVED)->count(),
                'rejected' => $items->where('status', Dispensation::STATUS_REJECTED)->count(),
            ],
            'items' => $items->map(fn (Dispensation $d): array => $this->serializeDispensation($d, $user))->values(),
        ];
    }

    private function buildPiketDashboard(User $user): array
    {
        $weekCutoff = $this->weeklyCutoff();

        $itemsQuery = Dispensation::query()
            ->with(['student', 'schoolClass', 'decider', 'scans.teacher'])
            ->where('status', '!=', Dispensation::STATUS_CANCELLED);

        $this->applyRetentionWindow($itemsQuery, $weekCutoff, keepActivePending: true);

        $items = $itemsQuery
            ->orderByRaw("CASE WHEN status = 'pending' THEN 0 ELSE 1 END")
            ->orderByDesc('dispensation_date')
            ->orderByDesc('id')
            ->get();

        $approved = $items->where('status', Dispensation::STATUS_APPROVED);

        return [
            'stats' => [
                'total' => $items->count(),
                'pending' => $items->where('status', Dispensation::STATUS_PENDING)->count(),
                'approved' => $approved->count(),
                'rejected' => $items->where('status', Dispensation::STATUS_REJECTED)->count(),
                'qrActive' => $approved->filter(fn (Dispensation $d): bool => $d->scans->isEmpty())->count(),
                'qrUsed' => $approved->filter(fn (Dispensation $d): bool => $d->scans->isNotEmpty())->count(),
            ],
            'items' => $items->map(fn (Dispensation $d): array => $this->serializeDispensation($d, $user))->values(),
        ];
    }

    private function buildGuruMapelDashboard(User $user): array
    {
        $weekCutoff = $this->weeklyCutoff();

        $approvedQuery = Dispensation::query()
            ->with(['student', 'schoolClass', 'decider', 'scans.teacher'])
            ->where('status', Dispensation::STATUS_APPROVED);
        $this->applyRetentionWindow($approvedQuery, $weekCutoff);
        $approvedItems = $approvedQuery
            ->orderByDesc('dispensation_date')
            ->orderByDesc('id')
            ->get();

        $decidedQuery = Dispensation::query()
            ->with(['student', 'schoolClass', 'decider', 'scans.teacher'])
            ->whereIn('status', [Dispensation::STATUS_APPROVED, Dispensation::STATUS_REJECTED]);
        $this->applyRetentionWindow($decidedQuery, $weekCutoff);
        $allDecided = $decidedQuery
            ->orderByDesc('decided_at')
            ->orderByDesc('id')
            ->get();

        $myScans = DispensationScan::query()
            ->with(['dispensation.student', 'dispensation.schoolClass', 'dispensation.decider', 'teacher'])
            ->where('teacher_id', $user->id)
            ->where('scanned_at', '>', $weekCutoff)
            ->orderByDesc('scanned_at')
            ->get()
            ->map(function (DispensationScan $scan) use ($user): array {
                $disp = $scan->dispensation;

                return [
                    'scanId' => $scan->id,
                    'dispensationId' => $scan->dispensation_id,
                    'qrToken' => $disp?->qr_token,
                    'studentName' => $disp?->student?->name ?? 'Siswa',
                    'studentIdentity' => $disp?->student?->identity_number ?? '-',
                    'className' => $disp?->schoolClass?->name ?? '-',
                    'reason' => $disp?->title ?? '-',
                    'date' => self::formatShortDate($disp?->dispensation_date),
                    'timeRange' => $disp?->time_range ?? '-',
                    'subjectName' => $scan->subject_name,
                    'notes' => $scan->notes,
                    'scannedAt' => self::formatDateTime($scan->scanned_at),
                    'deciderLabel' => $disp?->decider ? "{$disp->decider->name} (Guru Piket)" : 'Guru Piket',
                    'status' => 'scanned',
                    'statusLabel' => 'Sudah Dipindai',
                    'scannedByViewer' => true,
                ];
            })
            ->values();

        return [
            'stats' => [
                'approved' => $allDecided->where('status', Dispensation::STATUS_APPROVED)->count(),
                'rejected' => $allDecided->where('status', Dispensation::STATUS_REJECTED)->count(),
                'myScanCount' => $myScans->count(),
            ],
            'approvedItems' => $approvedItems->map(fn (Dispensation $d): array => $this->serializeDispensation($d, $user))->values(),
            'historyItems' => $allDecided->map(fn (Dispensation $d): array => $this->serializeDispensation($d, $user))->values(),
            'myScans' => $myScans,
        ];
    }

    private function buildWaliDashboard(User $user): array
    {
        $class = $user->homeroomClass ?? $user->schoolClass ?? SchoolClass::query()->orderBy('name')->first();

        if (! $class) {
            return [
                'className' => '-',
                'studentCount' => 0,
                'maleCount' => 0,
                'femaleCount' => 0,
                'stats' => ['total' => 0, 'pending' => 0, 'approved' => 0, 'rejected' => 0],
                'months' => [],
                'categoryBreakdown' => [],
                'items' => [],
                'students' => [],
            ];
        }

        $semesterCutoff = $this->semesterCutoff();

        $itemsQuery = Dispensation::query()
            ->with(['student', 'schoolClass', 'decider', 'scans.teacher'])
            ->where('school_class_id', $class->id)
            ->where('status', '!=', Dispensation::STATUS_CANCELLED);

        $this->applyRetentionWindow($itemsQuery, $semesterCutoff);

        $items = $itemsQuery
            ->orderByDesc('dispensation_date')
            ->orderByDesc('id')
            ->get();

        $students = User::query()
            ->where('role', User::ROLE_SISWA)
            ->where('school_class_id', $class->id)
            ->withCount([
                'dispensations as total_count' => fn (Builder $q) => $this->applyRetentionWindow(
                    $q->where('status', '!=', Dispensation::STATUS_CANCELLED),
                    $semesterCutoff
                ),
                'dispensations as pending_count' => fn (Builder $q) => $this->applyRetentionWindow(
                    $q->where('status', Dispensation::STATUS_PENDING),
                    $semesterCutoff
                ),
                'dispensations as approved_count' => fn (Builder $q) => $this->applyRetentionWindow(
                    $q->where('status', Dispensation::STATUS_APPROVED),
                    $semesterCutoff
                ),
                'dispensations as rejected_count' => fn (Builder $q) => $this->applyRetentionWindow(
                    $q->where('status', Dispensation::STATUS_REJECTED),
                    $semesterCutoff
                ),
            ])
            ->orderBy('identity_number')
            ->orderBy('name')
            ->get()
            ->map(fn (User $student): array => [
                'id' => $student->id,
                'name' => $student->name,
                'initials' => $student->initials(),
                'nis' => $student->identity_number ?: '-',
                'gender' => $student->gender,
                'genderLabel' => $student->genderLabel(),
                'email' => $student->email,
                'className' => $class->name,
                'total' => $student->total_count,
                'pending' => $student->pending_count,
                'approved' => $student->approved_count,
                'rejected' => $student->rejected_count,
            ])
            ->values();

        $months = $this->buildMonthOptions($items);

        $categoryBreakdown = collect(Dispensation::CATEGORIES)
            ->map(fn (string $label, string $key): array => [
                'key' => $key,
                'label' => $label,
                'count' => $items->where('category', $key)->count(),
            ])
            ->values();

        return [
            'className' => $class->name,
            'studentCount' => $students->count(),
            'maleCount' => $students->where('gender', 'L')->count(),
            'femaleCount' => $students->where('gender', 'P')->count(),
            'stats' => [
                'total' => $items->count(),
                'pending' => $items->where('status', Dispensation::STATUS_PENDING)->count(),
                'approved' => $items->where('status', Dispensation::STATUS_APPROVED)->count(),
                'rejected' => $items->where('status', Dispensation::STATUS_REJECTED)->count(),
            ],
            'months' => $months,
            'categoryBreakdown' => $categoryBreakdown,
            'items' => $items->map(fn (Dispensation $d): array => $this->serializeDispensation($d, $user))->values(),
            'students' => $students,
        ];
    }

    private function buildMonthOptions(Collection $items): array
    {
        $keys = $items
            ->map(fn (Dispensation $d): ?string => $d->dispensation_date?->format('Y-m'))
            ->filter()
            ->prepend(now()->format('Y-m'))
            ->unique()
            ->sortDesc()
            ->values();

        return $keys->map(fn (string $key): array => [
            'value' => $key,
            'label' => self::formatMonthLabel($key),
            'heading' => self::formatMonthHeading($key),
        ])->all();
    }

    private function formatBytes(?int $bytes): string
    {
        if (! $bytes) {
            return 'Lampiran';
        }
        if ($bytes < 1024) {
            return $bytes . ' B';
        }
        if ($bytes < 1024 * 1024) {
            return number_format($bytes / 1024, 1) . ' KB';
        }

        return number_format($bytes / (1024 * 1024), 2) . ' MB';
    }
}
