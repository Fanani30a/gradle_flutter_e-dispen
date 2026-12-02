<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;

class User extends Authenticatable
{
    /** @use HasFactory<\Database\Factories\UserFactory> */
    use HasFactory, Notifiable;

    public const ROLE_SISWA = 'siswa';
    public const ROLE_GURU_MAPEL = 'guru_mapel';
    public const ROLE_GURU_PIKET = 'guru_piket';
    public const ROLE_WALI_KELAS = 'wali_kelas';
    public const ROLE_ADMIN = 'admin';

    public const PUBLIC_ROLES = [
        self::ROLE_SISWA => 'Siswa',
        self::ROLE_GURU_MAPEL => 'Guru Mapel',
        self::ROLE_GURU_PIKET => 'Guru Piket',
        self::ROLE_WALI_KELAS => 'Wali Kelas',
    ];

    public const ROLES = [
        ...self::PUBLIC_ROLES,
        self::ROLE_ADMIN => 'Admin Sekolah',
    ];

    protected $fillable = [
        'name',
        'email',
        'username',
        'role',
        'identity_number',
        'gender',
        'school_class_id',
        'subject_name',
        'duty_schedule',
        'avatar_path',
        'first_login_at',
        'last_login_at',
        'password',
    ];

    protected $hidden = [
        'password',
        'remember_token',
    ];

    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'first_login_at' => 'datetime',
            'last_login_at' => 'datetime',
            'password' => 'hashed',
        ];
    }

    public function schoolClass(): BelongsTo
    {
        return $this->belongsTo(SchoolClass::class, 'school_class_id');
    }

    public function homeroomClass(): HasOne
    {
        return $this->hasOne(SchoolClass::class, 'homeroom_teacher_id');
    }

    public function dispensations(): HasMany
    {
        return $this->hasMany(Dispensation::class, 'student_id');
    }

    public function decidedDispensations(): HasMany
    {
        return $this->hasMany(Dispensation::class, 'decided_by');
    }

    public function dispensationScans(): HasMany
    {
        return $this->hasMany(DispensationScan::class, 'teacher_id');
    }

    public function appNotifications(): HasMany
    {
        return $this->hasMany(AppNotification::class, 'user_id');
    }

    public static function ensureDefaultAdmin(): self
    {
        return self::query()->firstOrCreate(
            ['email' => 'admin@sekolah.sch.id'],
            [
                'name' => 'Admin E-DISPEN Sekolah',
                'username' => 'admin.edispen',
                'role' => self::ROLE_ADMIN,
                'identity_number' => '198001012010011001',
                'gender' => 'L',
                'subject_name' => 'Administrator Sistem',
                'first_login_at' => now(),
                'last_login_at' => now(),
                'password' => 'password123',
            ]
        );
    }

    public function roleLabel(): string
    {
        return self::ROLES[$this->role] ?? ucfirst($this->role);
    }

    public function genderLabel(): string
    {
        return match ($this->gender) {
            'L' => 'Laki-laki',
            'P' => 'Perempuan',
            default => '-',
        };
    }

    public function avatarUrl(): ?string
    {
        if (! $this->avatar_path) {
            return null;
        }

        return route('media.avatar', [
            'user' => $this->id,
            'v' => substr(sha1($this->avatar_path), 0, 12),
        ], false);
    }

    public function initials(): string
    {
        $parts = preg_split('/\s+/', trim($this->name)) ?: [];
        $letters = '';
        foreach (array_slice($parts, 0, 2) as $part) {
            $letters .= mb_strtoupper(mb_substr($part, 0, 1));
        }

        return $letters ?: 'ED';
    }
}
