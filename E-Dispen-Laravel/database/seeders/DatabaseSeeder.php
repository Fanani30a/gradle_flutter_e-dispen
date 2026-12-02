<?php

namespace Database\Seeders;

use App\Models\AppNotification;
use App\Models\Dispensation;
use App\Models\DispensationScan;
use App\Models\SchoolClass;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $classes = collect([
            ['name' => 'XI PPLG 1', 'grade' => 'XI', 'major' => 'Rekayasa Perangkat Lunak'],
            ['name' => 'XI PPLG 2', 'grade' => 'XI', 'major' => 'Rekayasa Perangkat Lunak'],
            ['name' => 'XI PPLG 3', 'grade' => 'XI', 'major' => 'Rekayasa Perangkat Lunak'],
            ['name' => 'XI PPLG 4', 'grade' => 'XI', 'major' => 'Rekayasa Perangkat Lunak'],
        ])->mapWithKeys(function (array $row): array {
            $model = SchoolClass::updateOrCreate(
                ['name' => $row['name']],
                ['grade' => $row['grade'], 'major' => $row['major']]
            );

            return [$row['name'] => $model];
        });

        $defaultPassword = Hash::make('password123');
        $firstLogin = now()->subMonths(4)->startOfDay();
        $lastLogin = now()->subMinutes(12);

        $guruMapel = User::updateOrCreate(
            ['email' => 'guru@sekolah.sch.id'],
            [
                'name' => 'Budi Santoso, S.Pd.',
                'username' => 'budi.santoso',
                'role' => User::ROLE_GURU_MAPEL,
                'identity_number' => '198912312019031001',
                'gender' => 'L',
                'school_class_id' => $classes['XI PPLG 4']->id,
                'subject_name' => 'Matematika · XI PPLG 4',
                'first_login_at' => $firstLogin,
                'last_login_at' => $lastLogin,
                'password' => $defaultPassword,
            ]
        );

        $guruPiket = User::updateOrCreate(
            ['email' => 'piket@sekolah.sch.id'],
            [
                'name' => 'Ibu Sari Wijaya, S.Pd.',
                'username' => 'sari.wijaya',
                'role' => User::ROLE_GURU_PIKET,
                'identity_number' => '198705142015042002',
                'gender' => 'P',
                'duty_schedule' => 'Senin & Kamis',
                'subject_name' => 'Guru Piket Harian',
                'first_login_at' => $firstLogin,
                'last_login_at' => $lastLogin,
                'password' => $defaultPassword,
            ]
        );

        $waliKelas = User::updateOrCreate(
            ['email' => 'walikelas@sekolah.sch.id'],
            [
                'name' => 'FIRDA AYU NIRMALA, S.Kom',
                'username' => 'firda.ayu',
                'role' => User::ROLE_WALI_KELAS,
                'identity_number' => '199205142019032004',
                'gender' => 'P',
                'school_class_id' => $classes['XI PPLG 4']->id,
                'first_login_at' => $firstLogin,
                'last_login_at' => $lastLogin,
                'password' => $defaultPassword,
            ]
        );

        $classes['XI PPLG 4']->update(['homeroom_teacher_id' => $waliKelas->id]);

        User::updateOrCreate(
            ['email' => 'admin@sekolah.sch.id'],
            [
                'name' => 'Admin E-DISPEN Sekolah',
                'username' => 'admin.edispen',
                'role' => User::ROLE_ADMIN,
                'identity_number' => '198001012010011001',
                'gender' => 'L',
                'subject_name' => 'Administrator Sistem',
                'first_login_at' => $firstLogin,
                'last_login_at' => $lastLogin,
                'password' => $defaultPassword,
            ]
        );

        // Daftar Resmi Peserta Didik Kelas XI PPLG 4 SMK Telkom Purwokerto (TA 2026/2027) — 29 Siswa (20 L, 9 P)
        $rosterXiPplg4 = [
            ['nis' => '541251004', 'name' => 'ACHMAD FANANI', 'gender' => 'L', 'email' => 'siswa@sekolah.sch.id'],
            ['nis' => '541251013', 'name' => 'AFRIN SHABRIA ESHAL', 'gender' => 'P'],
            ['nis' => '541251040', 'name' => 'ANABELLA EARLINE ANDIWA', 'gender' => 'P'],
            ['nis' => '541251041', 'name' => 'ANANDA YOSI MARSANIA', 'gender' => 'P'],
            ['nis' => '541251047', 'name' => 'ANNISA AZALIA ZAIN', 'gender' => 'P'],
            ['nis' => '541251058', 'name' => 'AUFA ABDURRAHMAN', 'gender' => 'L'],
            ['nis' => '541251062', 'name' => 'AVILA SAVERO IMAN', 'gender' => 'L'],
            ['nis' => '541251077', 'name' => 'CRESENDO ASSYABANI DARMAWAN', 'gender' => 'L'],
            ['nis' => '541251097', 'name' => 'EZAR NIRBANA', 'gender' => 'L'],
            ['nis' => '541251106', 'name' => 'FALAH RAUF ALVARO WARADANA', 'gender' => 'L'],
            ['nis' => '541251107', 'name' => 'FARIS KAELAN AKBAR NUGROHO', 'gender' => 'L'],
            ['nis' => '541251108', 'name' => 'FATHAN ATHAYA DIMYATI', 'gender' => 'L'],
            ['nis' => '541251126', 'name' => 'GRISELDA FELIXIA SANTOSO', 'gender' => 'P'],
            ['nis' => '541251127', 'name' => 'HAFIZH ADITYA', 'gender' => 'L'],
            ['nis' => '541251141', 'name' => "HUGA FAYYADH ARFA'", 'gender' => 'L'],
            ['nis' => '541251185', 'name' => 'MOHAMAD IRGI', 'gender' => 'L'],
            ['nis' => '541251196', 'name' => 'MUHAMMAD GHAZY PUTRA FETRIAN', 'gender' => 'L'],
            ['nis' => '541251197', 'name' => 'MUHAMMAD HANIF RENDRAKA UTOMO', 'gender' => 'L'],
            ['nis' => '541251216', 'name' => 'NAUFAL AZKA ILHAMI', 'gender' => 'L'],
            ['nis' => '541251217', 'name' => 'NAUFAL MIRZA NUGRAHA', 'gender' => 'L'],
            ['nis' => '541251240', 'name' => 'RADITHYA AGUN PRATAMA', 'gender' => 'L'],
            ['nis' => '541251248', 'name' => 'RAFASYAH JAVAS NARARYA', 'gender' => 'L'],
            ['nis' => '541251250', 'name' => 'RAFFAEL REYNDRA SETIAWAN', 'gender' => 'L'],
            ['nis' => '541251254', 'name' => 'RAFIKA KHOERUNNISA', 'gender' => 'P'],
            ['nis' => '541251276', 'name' => 'SEKAR AYU WIJAYA KUSUMA WARDANI', 'gender' => 'P'],
            ['nis' => '541251277', 'name' => 'SHASKIA AYU AURELLIA', 'gender' => 'P'],
            ['nis' => '541251286', 'name' => 'TANIA NURILIA ADINDA', 'gender' => 'P'],
            ['nis' => '541251292', 'name' => 'VADEL RASENDRIYA SYAKIEB', 'gender' => 'L'],
            ['nis' => '541251302', 'name' => 'WISHAGF GHAIZKA LILIANT', 'gender' => 'L'],
        ];

        $studentsByNis = [];
        foreach ($rosterXiPplg4 as $item) {
            $slug = Str::slug($item['name'], '.');
            $email = $item['email'] ?? "{$slug}@student.sch.id";

            $studentsByNis[$item['nis']] = User::updateOrCreate(
                ['email' => $email],
                [
                    'name' => $item['name'],
                    'username' => $slug,
                    'role' => User::ROLE_SISWA,
                    'identity_number' => $item['nis'],
                    'gender' => $item['gender'],
                    'school_class_id' => $classes['XI PPLG 4']->id,
                    'first_login_at' => $firstLogin,
                    'last_login_at' => $lastLogin,
                    'password' => $defaultPassword,
                ]
            );
        }

        if (Dispensation::query()->exists()) {
            return;
        }

        $today = now()->startOfDay();
        $thisMonthEarlier = now()->startOfMonth()->addDays(2);
        $prevMonth = now()->subMonth()->startOfMonth()->addDays(12);

        $fanani = $studentsByNis['541251004'];
        $afrin = $studentsByNis['541251013'];
        $anabella = $studentsByNis['541251040'];
        $falah = $studentsByNis['541251106'];
        $faris = $studentsByNis['541251107'];
        $griselda = $studentsByNis['541251126'];
        $hanif = $studentsByNis['541251197'];
        $rafika = $studentsByNis['541251254'];

        $d1 = Dispensation::create([
            'student_id' => $fanani->id,
            'school_class_id' => $fanani->school_class_id,
            'category' => 'lomba',
            'title' => 'Lomba Kompetensi Siswa (LKS) Web Tech',
            'reason' => 'Mengikuti bimbingan dan uji coba teknis LKS Web Technologies tingkat kabupaten di aula sekolah.',
            'dispensation_date' => $today->toDateString(),
            'time_range' => '09.00 – 14.00 WIB',
            'attachment_name' => 'Surat_Tugas_LKS_2026.pdf',
            'attachment_size' => 245760,
            'status' => Dispensation::STATUS_PENDING,
        ]);

        $d2 = Dispensation::create([
            'student_id' => $afrin->id,
            'school_class_id' => $afrin->school_class_id,
            'category' => 'organisasi',
            'title' => 'Rapat OSIS Persiapan Pentas Seni',
            'reason' => 'Koordinasi panitia inti pentas seni bersama pembina OSIS di ruang serbaguna.',
            'dispensation_date' => $today->toDateString(),
            'time_range' => '09.00 – 11.30 WIB',
            'attachment_name' => 'Surat_Undangan_OSIS.pdf',
            'attachment_size' => 198400,
            'status' => Dispensation::STATUS_PENDING,
        ]);

        Dispensation::create([
            'student_id' => $anabella->id,
            'school_class_id' => $anabella->school_class_id,
            'category' => 'sakit',
            'title' => 'Kontrol Kesehatan Gigi',
            'reason' => 'Jadwal kontrol rutin di klinik gigi bersama orang tua.',
            'dispensation_date' => $today->copy()->addDay()->toDateString(),
            'time_range' => '10.00 – 12.30 WIB',
            'status' => Dispensation::STATUS_PENDING,
        ]);

        $approvedFanani = Dispensation::create([
            'student_id' => $fanani->id,
            'school_class_id' => $fanani->school_class_id,
            'category' => 'organisasi',
            'title' => 'Rapat Koordinasi MPK & OSIS',
            'reason' => 'Evaluasi program kerja tengah semester pengurus MPK dan OSIS.',
            'dispensation_date' => $today->toDateString(),
            'time_range' => '08.30 – 11.00 WIB',
            'attachment_name' => 'Disposisi_Pembina_OSIS.pdf',
            'attachment_size' => 164200,
            'status' => Dispensation::STATUS_APPROVED,
            'qr_token' => 'DSP-2026-8790',
            'qr_issued_at' => now()->subHours(2),
            'decided_by' => $guruPiket->id,
            'decided_at' => now()->subHours(2),
            'decision_note' => 'Disetujui Guru Piket, harap tunjukkan QR ke Guru Mapel terkait.',
        ]);

        Dispensation::create([
            'student_id' => $falah->id,
            'school_class_id' => $falah->school_class_id,
            'category' => 'lomba',
            'title' => 'Pelatihan Tim Lomba UI/UX',
            'reason' => 'Pendampingan intensif bersama mentor jurusan PPLG di laboratorium.',
            'dispensation_date' => $today->toDateString(),
            'time_range' => '07.30 – 12.00 WIB',
            'status' => Dispensation::STATUS_APPROVED,
            'qr_token' => 'DSP-2026-8841',
            'qr_issued_at' => now()->subHours(3),
            'decided_by' => $guruPiket->id,
            'decided_at' => now()->subHours(3),
            'decision_note' => 'Surat tugas pembina valid dan lengkap.',
        ]);

        $approvedFaris = Dispensation::create([
            'student_id' => $faris->id,
            'school_class_id' => $faris->school_class_id,
            'category' => 'organisasi',
            'title' => 'Latihan Upacara Hari Guru',
            'reason' => 'Gladi bersih petugas upacara peringatan Hari Guru Nasional.',
            'dispensation_date' => $thisMonthEarlier->toDateString(),
            'time_range' => '07.00 – 09.30 WIB',
            'status' => Dispensation::STATUS_APPROVED,
            'qr_token' => 'DSP-2026-8805',
            'qr_issued_at' => $thisMonthEarlier->copy()->setTime(7, 10),
            'decided_by' => $guruPiket->id,
            'decided_at' => $thisMonthEarlier->copy()->setTime(7, 10),
            'decision_note' => 'Disetujui dan telah diverifikasi saat jam pelajaran pertama.',
        ]);

        Dispensation::create([
            'student_id' => $griselda->id,
            'school_class_id' => $griselda->school_class_id,
            'category' => 'keluarga',
            'title' => 'Keperluan Keluarga di Luar Kota',
            'reason' => 'Menghadiri acara keluarga tanpa melampirkan surat izin orang tua.',
            'dispensation_date' => $thisMonthEarlier->toDateString(),
            'time_range' => '10.00 – 15.00 WIB',
            'status' => Dispensation::STATUS_REJECTED,
            'decided_by' => $guruPiket->id,
            'decided_at' => $thisMonthEarlier->copy()->setTime(8, 45),
            'reject_reason' => 'Bukti izin resmi dari orang tua/wali belum dilampirkan.',
            'decision_note' => 'Silakan ajukan ulang dengan melampirkan surat keterangan orang tua.',
        ]);

        $prevApproved = Dispensation::create([
            'student_id' => $hanif->id,
            'school_class_id' => $hanif->school_class_id,
            'category' => 'lomba',
            'title' => 'Olimpiade Sains Terapan Provinsi',
            'reason' => 'Mewakili SMK Telkom Purwokerto dalam lomba tingkat provinsi.',
            'dispensation_date' => $prevMonth->toDateString(),
            'time_range' => '07.00 – 15.30 WIB',
            'status' => Dispensation::STATUS_APPROVED,
            'qr_token' => 'DSP-2026-8410',
            'qr_issued_at' => $prevMonth->copy()->setTime(6, 55),
            'decided_by' => $guruPiket->id,
            'decided_at' => $prevMonth->copy()->setTime(6, 55),
            'decision_note' => 'Surat tugas kepala sekolah telah diverifikasi.',
        ]);

        Dispensation::create([
            'student_id' => $rafika->id,
            'school_class_id' => $rafika->school_class_id,
            'category' => 'lainnya',
            'title' => 'Pembuatan KTP Kecamatan',
            'reason' => 'Perekaman e-KTP di kantor kecamatan setempat.',
            'dispensation_date' => $prevMonth->toDateString(),
            'time_range' => '11.00 – 14.00 WIB',
            'status' => Dispensation::STATUS_REJECTED,
            'decided_by' => $guruPiket->id,
            'decided_at' => $prevMonth->copy()->setTime(9, 20),
            'reject_reason' => 'Jadwal bentrok dengan penilaian tengah semester di kelas.',
            'decision_note' => 'Silakan menjadwalkan ulang di luar jam evaluasi.',
        ]);

        // Catat hasil scan Guru Mapel untuk 2 QR yang sudah dipakai
        DispensationScan::create([
            'dispensation_id' => $approvedFaris->id,
            'teacher_id' => $guruMapel->id,
            'subject_name' => 'Matematika',
            'notes' => 'QR Code valid & kehadiran tugas upacara dicatat.',
            'scanned_at' => $thisMonthEarlier->copy()->setTime(7, 25),
        ]);

        DispensationScan::create([
            'dispensation_id' => $prevApproved->id,
            'teacher_id' => $guruMapel->id,
            'subject_name' => 'Matematika',
            'notes' => 'Terverifikasi saat jam ke-1 & ke-2.',
            'scanned_at' => $prevMonth->copy()->setTime(7, 15),
        ]);

        // Notifikasi awal lintas role
        AppNotification::insert([
            [
                'user_id' => $fanani->id,
                'dispensation_id' => $approvedFanani->id,
                'title' => 'QR Code Dispen Aktif',
                'body' => 'Dispensasi Rapat Koordinasi MPK & OSIS disetujui Guru Piket (Kode: DSP-2026-8790).',
                'type' => 'approved',
                'is_read' => false,
                'created_at' => now()->subHours(2),
                'updated_at' => now()->subHours(2),
            ],
            [
                'user_id' => $fanani->id,
                'dispensation_id' => $d1->id,
                'title' => 'Pengajuan Menunggu Piket',
                'body' => 'Pengajuan Lomba Kompetensi Siswa (LKS) Web Tech sedang menunggu keputusan Guru Piket.',
                'type' => 'submitted',
                'is_read' => true,
                'created_at' => now()->subMinutes(40),
                'updated_at' => now()->subMinutes(40),
            ],
            [
                'user_id' => $guruPiket->id,
                'dispensation_id' => $d1->id,
                'title' => 'Pengajuan Baru dari XI PPLG 4',
                'body' => 'ACHMAD FANANI mengajukan dispensasi Lomba Kompetensi Siswa (LKS) Web Tech.',
                'type' => 'submitted',
                'is_read' => false,
                'created_at' => now()->subMinutes(35),
                'updated_at' => now()->subMinutes(35),
            ],
            [
                'user_id' => $guruPiket->id,
                'dispensation_id' => $d2->id,
                'title' => 'Pengajuan Rapat OSIS Masuk',
                'body' => 'AFRIN SHABRIA ESHAL (XI PPLG 4) menunggu pemeriksaan dan penerbitan QR.',
                'type' => 'submitted',
                'is_read' => false,
                'created_at' => now()->subMinutes(20),
                'updated_at' => now()->subMinutes(20),
            ],
            [
                'user_id' => $waliKelas->id,
                'dispensation_id' => $d1->id,
                'title' => 'Pantauan Kelas XI PPLG 4',
                'body' => 'ACHMAD FANANI mengajukan dispensasi (Menunggu verifikasi Guru Piket).',
                'type' => 'submitted',
                'is_read' => false,
                'created_at' => now()->subMinutes(35),
                'updated_at' => now()->subMinutes(35),
            ],
            [
                'user_id' => $waliKelas->id,
                'dispensation_id' => $approvedFanani->id,
                'title' => 'Dispensasi XI PPLG 4 Disetujui Piket',
                'body' => 'ACHMAD FANANI mendapat ACC Guru Piket untuk Rapat Koordinasi MPK & OSIS.',
                'type' => 'approved',
                'is_read' => false,
                'created_at' => now()->subHours(2),
                'updated_at' => now()->subHours(2),
            ],
            [
                'user_id' => $guruMapel->id,
                'dispensation_id' => $approvedFanani->id,
                'title' => 'QR Dispensasi Siap Dipindai',
                'body' => 'ACHMAD FANANI & FALAH RAUF ALVARO WARADANA (XI PPLG 4) sudah di-ACC Guru Piket.',
                'type' => 'approved',
                'is_read' => false,
                'created_at' => now()->subHours(2),
                'updated_at' => now()->subHours(2),
            ],
        ]);
    }
}
