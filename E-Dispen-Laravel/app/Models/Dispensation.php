<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Dispensation extends Model
{
    use HasFactory;

    public const STATUS_PENDING = 'pending';
    public const STATUS_APPROVED = 'approved';
    public const STATUS_REJECTED = 'rejected';
    public const STATUS_CANCELLED = 'cancelled';

    public const CATEGORIES = [
        'lomba' => 'Lomba / Delegasi Sekolah',
        'organisasi' => 'Kegiatan OSIS / Ekstrakurikuler',
        'sakit' => 'Izin Sakit / Kontrol Medis',
        'keluarga' => 'Keperluan Keluarga Mendesak',
        'lainnya' => 'Keperluan Lainnya',
    ];

    public const STATUS_LABELS = [
        self::STATUS_PENDING => 'Pending · Menunggu',
        self::STATUS_APPROVED => 'Approved · Disetujui',
        self::STATUS_REJECTED => 'Rejected · Ditolak',
        self::STATUS_CANCELLED => 'Cancelled · Dibatalkan',
    ];

    protected $fillable = [
        'student_id',
        'school_class_id',
        'category',
        'title',
        'reason',
        'dispensation_date',
        'time_range',
        'attachment_path',
        'attachment_name',
        'attachment_size',
        'status',
        'qr_token',
        'qr_issued_at',
        'decided_by',
        'decided_at',
        'reject_reason',
        'decision_note',
    ];

    protected function casts(): array
    {
        return [
            'dispensation_date' => 'date',
            'qr_issued_at' => 'datetime',
            'decided_at' => 'datetime',
        ];
    }

    public function student(): BelongsTo
    {
        return $this->belongsTo(User::class, 'student_id');
    }

    public function schoolClass(): BelongsTo
    {
        return $this->belongsTo(SchoolClass::class, 'school_class_id');
    }

    public function decider(): BelongsTo
    {
        return $this->belongsTo(User::class, 'decided_by');
    }

    public function scans(): HasMany
    {
        return $this->hasMany(DispensationScan::class, 'dispensation_id')
            ->orderByDesc('scanned_at');
    }

    public function categoryLabel(): string
    {
        return self::CATEGORIES[$this->category] ?? ucfirst($this->category);
    }

    public function statusLabel(): string
    {
        return self::STATUS_LABELS[$this->status] ?? ucfirst($this->status);
    }

    public static function generateUniqueQrToken(): string
    {
        $year = now()->format('Y');
        do {
            $token = sprintf('DSP-%s-%04d', $year, random_int(1000, 9999));
        } while (self::where('qr_token', $token)->exists());

        return $token;
    }
}
