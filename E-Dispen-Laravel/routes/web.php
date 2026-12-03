<?php

use App\Http\Controllers\AdminDashboardController;
use App\Http\Controllers\AppController;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\DispensationController;
use App\Http\Controllers\NotificationController;
use App\Http\Controllers\ProfileController;
use Illuminate\Support\Facades\Route;

Route::get('/', [AppController::class, 'index'])->name('app');
Route::get('/api/bootstrap', [AppController::class, 'bootstrap'])->name('api.bootstrap');

Route::get('/mobile-app', function () {
    $index = public_path('mobile-app/index.html');
    abort_unless(file_exists($index), 404);

    return response()->file($index, ['Content-Type' => 'text/html; charset=utf-8']);
})->name('mobile.app');

Route::get('/admin', [AdminDashboardController::class, 'index'])->name('admin.dashboard');
Route::post('/admin/login', [AdminDashboardController::class, 'login'])->name('admin.login');
Route::post('/admin/logout', [AdminDashboardController::class, 'logout'])->name('admin.logout');

Route::post('/login', [AuthController::class, 'login'])->name('auth.login');
Route::post('/register', [AuthController::class, 'register'])->name('auth.register');
Route::post('/logout', [AuthController::class, 'logout'])->name('auth.logout');

Route::middleware('auth')->group(function (): void {
    // Profil & Pengaturan Akun
    Route::get('/media/avatars/{user}', [ProfileController::class, 'showAvatar'])->name('media.avatar');
    Route::post('/api/profile/avatar', [ProfileController::class, 'updateAvatar'])->name('profile.avatar.update');
    Route::delete('/api/profile/avatar', [ProfileController::class, 'deleteAvatar'])->name('profile.avatar.delete');
    Route::post('/api/profile/password', [ProfileController::class, 'updatePassword'])->name('profile.password.update');

    // Notifikasi Bersama
    Route::post('/api/notifications/read-all', [NotificationController::class, 'markAllRead'])->name('notifications.readAll');
    Route::post('/api/notifications/{notification}/read', [NotificationController::class, 'markRead'])->name('notifications.read');

    // Siswa
    Route::post('/api/siswa/dispensations', [DispensationController::class, 'store'])->name('siswa.dispensations.store');
    Route::post('/api/siswa/dispensations/{dispensation}/cancel', [DispensationController::class, 'cancel'])->name('siswa.dispensations.cancel');

    // Guru Piket (Pemutus utama & penerbit QR)
    Route::post('/api/piket/dispensations/{dispensation}/approve', [DispensationController::class, 'approve'])->name('piket.dispensations.approve');
    Route::post('/api/piket/dispensations/{dispensation}/reject', [DispensationController::class, 'reject'])->name('piket.dispensations.reject');

    // Guru Mapel (Scan & validasi QR)
    Route::post('/api/guru-mapel/scans/lookup', [DispensationController::class, 'lookupQr'])->name('mapel.scans.lookup');
    Route::post('/api/guru-mapel/scans', [DispensationController::class, 'recordScan'])->name('mapel.scans.store');

    // Wali Kelas (Pemantau kelas & unduh rekap laporan)
    Route::get('/wali/reports/export', [DispensationController::class, 'exportWaliReport'])->name('wali.reports.export');

    // Unduh Bukti & Lampiran
    Route::get('/dispensations/{dispensation}/receipt', [DispensationController::class, 'downloadReceipt'])->name('dispensations.receipt');
    Route::get('/dispensations/{dispensation}/attachment', [DispensationController::class, 'downloadAttachment'])->name('dispensations.attachment');

    // Admin Dashboard Web API (terhubung langsung ke data Mobile & Desktop)
    Route::get('/admin/api/overview', [AdminDashboardController::class, 'overview'])->name('admin.api.overview');
    Route::post('/admin/api/dispensations/{dispensation}/approve', [AdminDashboardController::class, 'approve'])->name('admin.api.approve');
    Route::post('/admin/api/dispensations/{dispensation}/reject', [AdminDashboardController::class, 'reject'])->name('admin.api.reject');
    Route::delete('/admin/api/dispensations/{dispensation}', [AdminDashboardController::class, 'destroy'])->name('admin.api.destroy');
    Route::get('/admin/export/csv', [AdminDashboardController::class, 'exportCsv'])->name('admin.export.csv');
});
