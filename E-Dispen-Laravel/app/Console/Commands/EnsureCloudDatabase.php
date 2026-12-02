<?php

namespace App\Console\Commands;

use App\Models\User;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\DB;
use Throwable;

class EnsureCloudDatabase extends Command
{
    protected $signature = 'edispen:ensure-database';

    protected $description = 'Pastikan skema migrasi dan data awal XI PPLG 4 siap pada database PostgreSQL cloud.';

    public function handle(): int
    {
        if (config('database.default') !== 'pgsql') {
            return self::SUCCESS;
        }

        $pgConfig = config('database.connections.pgsql');
        $hasRemoteTarget = ! empty($pgConfig['url']) || ! in_array($pgConfig['host'] ?? '127.0.0.1', ['127.0.0.1', 'localhost', ''], true);

        if (! $hasRemoteTarget) {
            $this->line('Target PostgreSQL cloud belum dikonfigurasi; melewati auto-migrasi.');

            return self::SUCCESS;
        }

        $attempts = 0;
        $maxAttempts = 3;

        while ($attempts < $maxAttempts) {
            $attempts++;
            try {
                DB::connection('pgsql')->getPdo();
                break;
            } catch (Throwable $e) {
                if ($attempts >= $maxAttempts) {
                    $this->warn('Gagal terhubung ke PostgreSQL cloud saat startup: ' . $e->getMessage());

                    return self::SUCCESS;
                }
                sleep(1);
            }
        }

        $locked = false;
        try {
            DB::connection('pgsql')->select('SELECT pg_advisory_lock(8421001)');
            $locked = true;

            Artisan::call('migrate', ['--force' => true]);
            $this->output->write(Artisan::output());

            if (User::query()->count() === 0) {
                Artisan::call('db:seed', ['--force' => true]);
                $this->info('Data awal 29 siswa XI PPLG 4 & akun demo berhasil diisi.');
            } elseif (User::query()->where('role', User::ROLE_ADMIN)->doesntExist()) {
                User::ensureDefaultAdmin();
            }
        } catch (Throwable $e) {
            $this->warn('Auto-migrasi PostgreSQL cloud dilewati: ' . $e->getMessage());
        } finally {
            if ($locked) {
                try {
                    DB::connection('pgsql')->select('SELECT pg_advisory_unlock(8421001)');
                } catch (Throwable) {
                }
            }
        }

        return self::SUCCESS;
    }
}
