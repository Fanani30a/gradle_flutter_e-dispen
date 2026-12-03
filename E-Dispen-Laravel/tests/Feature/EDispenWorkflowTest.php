<?php

namespace Tests\Feature;

use App\Models\AppNotification;
use App\Models\Dispensation;
use App\Models\DispensationScan;
use App\Models\SchoolClass;
use App\Models\StoredFile;
use App\Models\User;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class EDispenWorkflowTest extends TestCase
{
    use RefreshDatabase;

    public function test_home_page_renders_mobile_shell_and_bootstrap_json(): void
    {
        $this->seed(DatabaseSeeder::class);

        $response = $this->get('/');

        $response->assertOk()
            ->assertSee('Telkom Schools E-Dispen Mobile')
            ->assertSee('__EDISPEN_BOOTSTRAP__', false)
            ->assertSee('/css/dispen.css', false)
            ->assertSee('/js/dispen.js', false);
    }

    public function test_register_and_role_restricted_login_flow(): void
    {
        $this->seed(DatabaseSeeder::class);
        $class = SchoolClass::where('name', 'XI PPLG 4')->firstOrFail();

        $registerRes = $this->postJson('/register', [
            'role' => 'siswa',
            'email' => 'siswa.baru@sekolah.sch.id',
            'identity_number' => '541299999',
            'name' => 'Bagas Pratama',
            'password' => 'rahasia123',
            'school_class_id' => $class->id,
        ]);

        $registerRes->assertCreated();
        $this->assertDatabaseHas('users', [
            'email' => 'siswa.baru@sekolah.sch.id',
            'role' => 'siswa',
            'school_class_id' => $class->id,
        ]);

        // Mismatch role rejected cleanly
        $wrongRole = $this->postJson('/login', [
            'role' => 'guru_piket',
            'email' => 'siswa.baru@sekolah.sch.id',
            'password' => 'rahasia123',
        ]);
        $wrongRole->assertStatus(422);

        // Matching role succeeds
        $loginOk = $this->postJson('/login', [
            'role' => 'siswa',
            'email' => 'siswa.baru@sekolah.sch.id',
            'password' => 'rahasia123',
        ]);
        $loginOk->assertOk()
            ->assertJsonPath('bootstrap.authenticated', true)
            ->assertJsonPath('bootstrap.user.role', 'siswa')
            ->assertJsonPath('bootstrap.user.className', 'XI PPLG 4');
    }

    public function test_connected_four_role_dispensation_workflow(): void
    {
        Storage::fake('local');
        $this->seed(DatabaseSeeder::class);

        $siswa = User::where('email', 'siswa@sekolah.sch.id')->firstOrFail();
        $guruPiket = User::where('email', 'piket@sekolah.sch.id')->firstOrFail();
        $waliKelas = User::where('email', 'walikelas@sekolah.sch.id')->firstOrFail();
        $guruMapel = User::where('email', 'guru@sekolah.sch.id')->firstOrFail();

        // 1. Siswa mengajukan dispensasi + lampiran PDF
        $submitRes = $this->actingAs($siswa)->post('/api/siswa/dispensations', [
            'category' => 'lomba',
            'dispensation_date' => now()->toDateString(),
            'time_range' => '08.00 – 13.00 WIB',
            'reason' => 'Mengikuti final lomba hackathon tingkat nasional.',
            'lampiran' => UploadedFile::fake()->create('surat-hackathon.pdf', 120, 'application/pdf'),
        ], ['Accept' => 'application/json']);

        $submitRes->assertCreated();
        $dispId = $submitRes->json('dispensation.id');
        $this->assertNotNull($dispId);

        $dispensation = Dispensation::findOrFail($dispId);
        $this->assertSame(Dispensation::STATUS_PENDING, $dispensation->status);
        $this->assertNull($dispensation->qr_token);
        Storage::disk('local')->assertExists($dispensation->attachment_path);

        // Notifikasi langsung terkirim ke Guru Piket & Wali Kelas
        $this->assertTrue(AppNotification::where('user_id', $guruPiket->id)->where('dispensation_id', $dispId)->exists());
        $this->assertTrue(AppNotification::where('user_id', $waliKelas->id)->where('dispensation_id', $dispId)->exists());

        // 2. Wali Kelas hanya memantau & ekspor laporan — dilarang memutus (403)
        $this->actingAs($waliKelas)
            ->postJson("/api/piket/dispensations/{$dispId}/approve")
            ->assertForbidden();

        $waliBootstrap = $this->actingAs($waliKelas)->getJson('/api/bootstrap');
        $waliBootstrap->assertOk()
            ->assertJsonPath('user.role', 'wali_kelas');
        $this->assertTrue(
            collect($waliBootstrap->json('dashboard.items'))->contains('id', $dispId),
            'Pengajuan siswa harus terlihat langsung di dashboard Wali Kelas.'
        );

        // 3. Guru Piket menyetujui -> QR Token otomatis terbit + notifikasi lintas role
        $approveRes = $this->actingAs($guruPiket)->postJson("/api/piket/dispensations/{$dispId}/approve");
        $approveRes->assertOk();

        $dispensation->refresh();
        $this->assertSame(Dispensation::STATUS_APPROVED, $dispensation->status);
        $this->assertNotNull($dispensation->qr_token);
        $this->assertSame($guruPiket->id, $dispensation->decided_by);
        $this->assertTrue(AppNotification::where('user_id', $guruMapel->id)->where('dispensation_id', $dispId)->exists());

        // 4. Guru Mapel cek token QR & konfirmasi scan siswa
        $lookupRes = $this->actingAs($guruMapel)->postJson('/api/guru-mapel/scans/lookup', [
            'qr_token' => $dispensation->qr_token,
        ]);
        $lookupRes->assertOk()
            ->assertJsonPath('dispensation.id', $dispId)
            ->assertJsonPath('dispensation.scannedByViewer', false);

        $scanRes = $this->actingAs($guruMapel)->postJson('/api/guru-mapel/scans', [
            'qr_token' => $dispensation->qr_token,
            'notes' => 'Hadir sesuai izin kompetisi.',
        ]);
        $scanRes->assertCreated();

        $this->assertDatabaseHas('dispensation_scans', [
            'dispensation_id' => $dispId,
            'teacher_id' => $guruMapel->id,
        ]);

        // Cegah scan ganda oleh Guru Mapel yang sama
        $this->actingAs($guruMapel)->postJson('/api/guru-mapel/scans', [
            'qr_token' => $dispensation->qr_token,
        ])->assertStatus(422);

        // 5. Unduh bukti (Siswa/Wali) & unduh laporan kelas (Wali Kelas)
        $receiptRes = $this->actingAs($siswa)->get("/dispensations/{$dispId}/receipt");
        $receiptRes->assertOk();
        $this->assertStringContainsString($dispensation->qr_token, $receiptRes->streamedContent());

        $csvRes = $this->actingAs($waliKelas)->get('/wali/reports/export?format=csv');
        $csvRes->assertOk();
        $csvBody = $csvRes->streamedContent();
        $this->assertStringContainsString($dispensation->qr_token, $csvBody);
        $this->assertStringContainsString('ACHMAD FANANI', $csvBody);

        // 6. Guru Piket menolak pengajuan pending lain -> alasan penolakan tersimpan
        $otherPending = Dispensation::where('status', Dispensation::STATUS_PENDING)->firstOrFail();
        $this->actingAs($guruPiket)->postJson("/api/piket/dispensations/{$otherPending->id}/reject", [
            'reject_reason' => 'Surat izin orang tua belum ditandatangani.',
        ])->assertOk();

        $otherPending->refresh();
        $this->assertSame(Dispensation::STATUS_REJECTED, $otherPending->status);
        $this->assertSame('Surat izin orang tua belum ditandatangani.', $otherPending->reject_reason);
    }

    public function test_siswa_can_cancel_own_pending_dispensation_and_profile_updates_work(): void
    {
        Storage::fake('public');
        $this->seed(DatabaseSeeder::class);

        $siswa = User::where('email', 'siswa@sekolah.sch.id')->firstOrFail();
        $otherSiswa = User::where('email', 'afrin.shabria.eshal@student.sch.id')->firstOrFail();

        $ownPending = Dispensation::where('student_id', $siswa->id)
            ->where('status', Dispensation::STATUS_PENDING)
            ->firstOrFail();

        // Siswa lain dilarang membatalkan milik Achmad Fanani
        $this->actingAs($otherSiswa)
            ->postJson("/api/siswa/dispensations/{$ownPending->id}/cancel")
            ->assertForbidden();

        // Pemilik sah berhasil membatalkan
        $this->actingAs($siswa)
            ->postJson("/api/siswa/dispensations/{$ownPending->id}/cancel")
            ->assertOk();
        $this->assertSame(Dispensation::STATUS_CANCELLED, $ownPending->fresh()->status);

        // Upload avatar, hapus avatar, ubah password & tandai notifikasi dibaca
        $avatarRes = $this->actingAs($siswa)->post('/api/profile/avatar', [
            'avatar' => UploadedFile::fake()->image('profil.png', 120, 120),
        ], ['Accept' => 'application/json']);
        $avatarRes->assertOk();
        $this->assertNotNull($siswa->fresh()->avatar_path);
        Storage::disk('public')->assertExists($siswa->fresh()->avatar_path);

        $this->actingAs($siswa)->deleteJson('/api/profile/avatar')->assertOk();
        $this->assertNull($siswa->fresh()->avatar_path);

        $this->actingAs($siswa)->postJson('/api/profile/password', [
            'current_password' => 'password123',
            'password' => 'baru12345',
            'password_confirmation' => 'baru12345',
        ])->assertOk();
        $this->assertTrue(Hash::check('baru12345', $siswa->fresh()->password));

        $this->actingAs($siswa)->postJson('/api/notifications/read-all')->assertOk();
        $this->assertSame(0, $siswa->appNotifications()->where('is_read', false)->count());
    }

    public function test_all_four_demo_accounts_can_login_and_rotate_csrf_tokens_on_logout(): void
    {
        $this->seed(DatabaseSeeder::class);

        $accounts = [
            ['role' => 'siswa', 'email' => 'siswa@sekolah.sch.id'],
            ['role' => 'guru_mapel', 'email' => 'guru@sekolah.sch.id'],
            ['role' => 'guru_piket', 'email' => 'piket@sekolah.sch.id'],
            ['role' => 'wali_kelas', 'email' => 'walikelas@sekolah.sch.id'],
        ];

        foreach ($accounts as $account) {
            $loginRes = $this->postJson('/login', [
                'role' => $account['role'],
                'email' => $account['email'],
                'password' => 'password123',
            ]);

            $loginRes->assertOk()
                ->assertJsonPath('bootstrap.authenticated', true)
                ->assertJsonPath('bootstrap.user.role', $account['role'])
                ->assertJsonStructure(['bootstrap' => ['csrfToken']]);

            $logoutRes = $this->postJson('/logout');
            $logoutRes->assertOk()
                ->assertJsonPath('bootstrap.authenticated', false)
                ->assertJsonStructure(['bootstrap' => ['csrfToken']]);
        }

        // Pastikan seluruh 29 siswa XI PPLG 4 & Wali Kelas FIRDA AYU NIRMALA, S.Kom tersedia
        $wali = User::where('email', 'walikelas@sekolah.sch.id')->firstOrFail();
        $waliBootstrap = $this->actingAs($wali)->getJson('/api/bootstrap')->assertOk();
        $waliBootstrap->assertJsonPath('user.name', 'FIRDA AYU NIRMALA, S.Kom')
            ->assertJsonPath('dashboard.className', 'XI PPLG 4')
            ->assertJsonPath('dashboard.studentCount', 29)
            ->assertJsonPath('dashboard.maleCount', 20)
            ->assertJsonPath('dashboard.femaleCount', 9);
    }

    public function test_xi_pplg_4_students_can_login_directly_by_nis(): void
    {
        $this->seed(DatabaseSeeder::class);

        $rosterSamples = [
            ['nis' => '541251004', 'name' => 'ACHMAD FANANI'],
            ['nis' => '541251013', 'name' => 'AFRIN SHABRIA ESHAL'],
            ['nis' => '541251141', 'name' => "HUGA FAYYADH ARFA'"],
            ['nis' => '541251302', 'name' => 'WISHAGF GHAIZKA LILIANT'],
        ];

        foreach ($rosterSamples as $sample) {
            $res = $this->postJson('/login', [
                'role' => 'siswa',
                'identifier' => $sample['nis'],
                'password' => 'password123',
            ]);

            $res->assertOk()
                ->assertJsonPath('bootstrap.authenticated', true)
                ->assertJsonPath('bootstrap.user.identityNumber', $sample['nis'])
                ->assertJsonPath('bootstrap.user.name', $sample['name'])
                ->assertJsonPath('bootstrap.user.className', 'XI PPLG 4');

            $this->postJson('/logout')->assertOk();
        }
    }

    public function test_avatars_and_attachments_persist_in_database_across_ephemeral_disk_resets(): void
    {
        Storage::fake('local');
        Storage::fake('public');
        $this->seed(DatabaseSeeder::class);

        $siswa = User::where('identity_number', '541251004')->firstOrFail();
        $guruPiket = User::where('email', 'piket@sekolah.sch.id')->firstOrFail();

        // 1. Upload avatar -> hapus file disk sementara -> URL avatar tetap 200 OK dari database
        $avatarRes = $this->actingAs($siswa)->post('/api/profile/avatar', [
            'avatar' => UploadedFile::fake()->image('foto-fanani.png', 160, 160),
        ], ['Accept' => 'application/json']);

        $avatarRes->assertOk();
        $siswa->refresh();
        $avatarUrl = $siswa->avatarUrl();
        $this->assertNotNull($siswa->avatar_path);
        $this->assertStringStartsWith('/media/avatars/', (string) $avatarUrl);
        $this->assertDatabaseHas('stored_files', ['path' => $siswa->avatar_path, 'disk' => 'public']);

        // Simulasikan reset filesystem /tmp container
        Storage::disk('public')->delete($siswa->avatar_path);
        Storage::disk('public')->assertMissing($siswa->avatar_path);

        $this->actingAs($siswa)
            ->get($avatarUrl)
            ->assertOk()
            ->assertHeader('Content-Type', 'image/png');

        // 2. Upload lampiran PDF -> hapus file disk sementara -> tetap bisa diunduh oleh Guru Piket
        $pdfRes = $this->actingAs($siswa)->post('/api/siswa/dispensations', [
            'category' => 'lomba',
            'dispensation_date' => now()->toDateString(),
            'reason' => 'Surat pengantar resmi tersimpan permanen di database.',
            'lampiran' => UploadedFile::fake()->create('surat-resmi-permanen.pdf', 80, 'application/pdf'),
        ], ['Accept' => 'application/json']);

        $pdfRes->assertCreated();
        $dispId = $pdfRes->json('dispensation.id');
        $disp = Dispensation::findOrFail($dispId);

        $this->assertDatabaseHas('stored_files', ['path' => $disp->attachment_path, 'disk' => 'local']);
        Storage::disk('local')->delete($disp->attachment_path);
        Storage::disk('local')->assertMissing($disp->attachment_path);

        $this->actingAs($guruPiket)
            ->get("/dispensations/{$dispId}/attachment")
            ->assertOk()
            ->assertHeader('Content-Type', 'application/pdf');

        // 3. Hapus avatar membersihkan stored_files & mereset avatarUrl jadi null
        $oldAvatarPath = $siswa->avatar_path;
        $this->actingAs($siswa)->deleteJson('/api/profile/avatar')->assertOk();
        $this->assertNull($siswa->fresh()->avatar_path);
        $this->assertNull(StoredFile::where('path', $oldAvatarPath)->first());
    }

    public function test_history_resets_after_one_week_for_siswa_mapel_piket_and_six_months_for_wali_kelas(): void
    {
        $this->seed(DatabaseSeeder::class);

        $siswa = User::where('email', 'siswa@sekolah.sch.id')->firstOrFail();
        $guruPiket = User::where('email', 'piket@sekolah.sch.id')->firstOrFail();
        $guruMapel = User::where('email', 'guru@sekolah.sch.id')->firstOrFail();
        $waliKelas = User::where('email', 'walikelas@sekolah.sch.id')->firstOrFail();

        $recent = Dispensation::create([
            'student_id' => $siswa->id,
            'school_class_id' => $siswa->school_class_id,
            'category' => 'lomba',
            'title' => 'Riwayat 3 Hari Lalu',
            'reason' => 'Masih dalam batas waktu reset 1 minggu.',
            'dispensation_date' => now()->subDays(3)->toDateString(),
            'status' => Dispensation::STATUS_APPROVED,
            'qr_token' => 'DSP-2026-9901',
            'qr_issued_at' => now()->subDays(3),
            'decided_by' => $guruPiket->id,
            'decided_at' => now()->subDays(3),
        ]);

        DispensationScan::create([
            'dispensation_id' => $recent->id,
            'teacher_id' => $guruMapel->id,
            'subject_name' => 'Matematika',
            'notes' => 'Scan 3 hari lalu.',
            'scanned_at' => now()->subDays(3),
        ]);

        $overWeek = Dispensation::create([
            'student_id' => $siswa->id,
            'school_class_id' => $siswa->school_class_id,
            'category' => 'organisasi',
            'title' => 'Riwayat 8 Hari Lalu',
            'reason' => 'Sudah melewati batas reset 1 minggu.',
            'dispensation_date' => now()->subDays(8)->toDateString(),
            'status' => Dispensation::STATUS_APPROVED,
            'qr_token' => 'DSP-2026-9902',
            'qr_issued_at' => now()->subDays(8),
            'decided_by' => $guruPiket->id,
            'decided_at' => now()->subDays(8),
        ]);

        DispensationScan::create([
            'dispensation_id' => $overWeek->id,
            'teacher_id' => $guruMapel->id,
            'subject_name' => 'Matematika',
            'notes' => 'Scan 8 hari lalu.',
            'scanned_at' => now()->subDays(8),
        ]);

        $withinSemester = Dispensation::create([
            'student_id' => $siswa->id,
            'school_class_id' => $siswa->school_class_id,
            'category' => 'sakit',
            'title' => 'Riwayat 4 Bulan Lalu',
            'reason' => 'Masih dalam batas 1 semester (6 bulan).',
            'dispensation_date' => now()->subMonths(4)->toDateString(),
            'status' => Dispensation::STATUS_REJECTED,
            'decided_by' => $guruPiket->id,
            'decided_at' => now()->subMonths(4),
            'reject_reason' => 'Lampiran belum lengkap.',
        ]);

        $overSemester = Dispensation::create([
            'student_id' => $siswa->id,
            'school_class_id' => $siswa->school_class_id,
            'category' => 'keluarga',
            'title' => 'Riwayat 7 Bulan Lalu',
            'reason' => 'Sudah melewati batas 1 semester (6 bulan).',
            'dispensation_date' => now()->subMonths(7)->toDateString(),
            'status' => Dispensation::STATUS_APPROVED,
            'qr_token' => 'DSP-2026-9903',
            'qr_issued_at' => now()->subMonths(7),
            'decided_by' => $guruPiket->id,
            'decided_at' => now()->subMonths(7),
        ]);

        // Siswa: hanya <= 6 hari yang tampil di riwayat
        $siswaItems = collect($this->actingAs($siswa)->getJson('/api/bootstrap')->assertOk()->json('dashboard.items'));
        $this->assertTrue($siswaItems->contains('id', $recent->id));
        $this->assertFalse($siswaItems->contains('id', $overWeek->id));
        $this->assertFalse($siswaItems->contains('id', $withinSemester->id));
        $this->assertFalse($siswaItems->contains('id', $overSemester->id));

        // Guru Piket: hanya <= 6 hari yang tampil untuk riwayat keputusan
        $piketItems = collect($this->actingAs($guruPiket)->getJson('/api/bootstrap')->assertOk()->json('dashboard.items'));
        $this->assertTrue($piketItems->contains('id', $recent->id));
        $this->assertFalse($piketItems->contains('id', $overWeek->id));
        $this->assertFalse($piketItems->contains('id', $withinSemester->id));
        $this->assertFalse($piketItems->contains('id', $overSemester->id));

        // Guru Mapel: historyItems, approvedItems, dan myScans hanya <= 6 hari
        $mapelDash = $this->actingAs($guruMapel)->getJson('/api/bootstrap')->assertOk()->json('dashboard');
        $this->assertTrue(collect($mapelDash['historyItems'])->contains('id', $recent->id));
        $this->assertFalse(collect($mapelDash['historyItems'])->contains('id', $overWeek->id));
        $this->assertFalse(collect($mapelDash['historyItems'])->contains('id', $withinSemester->id));
        $this->assertFalse(collect($mapelDash['historyItems'])->contains('id', $overSemester->id));
        $this->assertTrue(collect($mapelDash['myScans'])->contains('dispensationId', $recent->id));
        $this->assertFalse(collect($mapelDash['myScans'])->contains('dispensationId', $overWeek->id));

        // Wali Kelas: tetap menyimpan riwayat sampai 1 semester (6 bulan), reset jika >= 6 bulan
        $waliDash = $this->actingAs($waliKelas)->getJson('/api/bootstrap')->assertOk()->json('dashboard');
        $waliItems = collect($waliDash['items']);
        $this->assertTrue($waliItems->contains('id', $recent->id));
        $this->assertTrue($waliItems->contains('id', $overWeek->id));
        $this->assertTrue($waliItems->contains('id', $withinSemester->id));
        $this->assertFalse($waliItems->contains('id', $overSemester->id));

        $csvBody = $this->actingAs($waliKelas)->get('/wali/reports/export?format=csv')->assertOk()->streamedContent();
        $this->assertStringContainsString('Riwayat 4 Bulan Lalu', $csvBody);
        $this->assertStringNotContainsString('Riwayat 7 Bulan Lalu', $csvBody);
    }

    public function test_admin_web_dashboard_connects_to_mobile_workflow(): void
    {
        $this->seed(DatabaseSeeder::class);

        $siswa = User::where('email', 'siswa@sekolah.sch.id')->firstOrFail();
        $admin = User::where('email', 'admin@sekolah.sch.id')->firstOrFail();

        // Guest melihat halaman login admin, non-admin dilarang akses API admin
        $this->get('/admin')->assertOk()->assertSee('Masuk Dashboard Admin');
        $this->actingAs($siswa)->getJson('/admin/api/overview')->assertForbidden();

        // Pendaftaran publik tidak boleh membuat role admin
        $this->postJson('/register', [
            'role' => 'admin',
            'email' => 'fakeadmin@sekolah.sch.id',
            'identity_number' => '99999999',
            'name' => 'Fake Admin',
            'password' => 'rahasia123',
        ])->assertStatus(422);

        // Login admin dan cek pengajuan siswa masuk ke overview
        $this->postJson('/admin/login', [
            'identifier' => 'admin@sekolah.sch.id',
            'password' => 'password123',
        ])->assertOk()->assertJsonPath('adminUser.role', 'admin');

        $submitRes = $this->actingAs($siswa)->postJson('/api/siswa/dispensations', [
            'category' => 'lomba',
            'dispensation_date' => now()->toDateString(),
            'reason' => 'Mengikuti lomba LKS tingkat provinsi.',
        ])->assertCreated();
        $dispId = $submitRes->json('dispensation.id');

        $overview = $this->actingAs($admin)->getJson('/admin/api/overview')->assertOk();
        $this->assertTrue(collect($overview->json('dispensations'))->contains('id', $dispId));

        // Admin menyetujui dari web -> QR aktif & notif langsung masuk ke siswa (mobile)
        $approveRes = $this->actingAs($admin)
            ->postJson("/admin/api/dispensations/{$dispId}/approve")
            ->assertOk();
        $this->assertNotEmpty(
            collect($approveRes->json('overview.dispensations'))->firstWhere('id', $dispId)['qrToken'] ?? null
        );

        $siswaBootstrap = $this->actingAs($siswa)->getJson('/api/bootstrap')->assertOk();
        $siswaDisp = collect($siswaBootstrap->json('dashboard.items'))->firstWhere('id', $dispId);
        $this->assertSame('approved', $siswaDisp['status']);
        $this->assertSame('Approved · Disetujui', $siswaDisp['statusLabel']);
        $this->assertNotEmpty($siswaDisp['qrToken']);
        $this->assertTrue(AppNotification::where('user_id', $siswa->id)->where('dispensation_id', $dispId)->exists());

        // Elemen DB badge & Ekspor Rekap Excel di hero sudah dihapus dari halaman admin
        $adminPage = $this->actingAs($admin)->get('/admin')->assertOk();
        $adminPage->assertDontSee('dbConnectionBadge');
        $adminPage->assertDontSee('Ekspor Rekap Excel');
        $adminPage->assertSee('Hapus Permanen');

        // Non-admin dilarang menghapus data dispensasi
        $this->actingAs($siswa)->deleteJson("/admin/api/dispensations/{$dispId}")->assertForbidden();

        // Admin dapat menghapus data dispensasi siswa beserta notifikasi terkait
        $deleteRes = $this->actingAs($admin)
            ->deleteJson("/admin/api/dispensations/{$dispId}")
            ->assertOk();
        $this->assertFalse(collect($deleteRes->json('overview.dispensations'))->contains('id', $dispId));
        $this->assertDatabaseMissing('dispensations', ['id' => $dispId]);
        $this->assertDatabaseMissing('app_notifications', ['dispensation_id' => $dispId]);
    }
}
