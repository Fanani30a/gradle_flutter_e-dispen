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

    protected $description = 'Pastikan skema migrasi dan data awal XI PPLG 4 siap pada database MySQL atau PostgreSQL.';

    public function handle(): int
    {
        $driver = config('database.default');
        if (! in_array($driver, ['mysql', 'mariadb', 'pgsql'], true)) {
            return self::SUCCESS;
        }

        $dbConfig = config("database.connections.{$driver}");
        $hasTarget = ! empty($dbConfig['url']) || ! empty($dbConfig['host']);

        if (! $hasTarget) {
            $this->line('Target database cloud belum dikonfigurasi; melewati auto-migrasi.');

            return self::SUCCESS;
        }

        $attempts = 0;
        $maxAttempts = 3;

        while ($attempts < $maxAttempts) {
            $attempts++;
            try {
                DB::connection($driver)->getPdo();
                break;
            } catch (Throwable $e) {
                if ($attempts >= $maxAttempts) {
                    $this->warn('Gagal terhubung ke database saat startup: ' . $e->getMessage());

                    return self::SUCCESS;
                }
                sleep(1);
            }
        }

        $locked = false;
        try {
            if ($driver === 'pgsql') {
                DB::connection($driver)->select('SELECT pg_advisory_lock(884201)');
            } else {
                DB::connection($driver)->select("SELECT GET_LOCK('edispen_ensure_db', 10)");
            }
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
            $this->warn('Auto-migrasi database dilewati: ' . $e->getMessage());
        } finally {
            if ($locked) {
                try {
                    if ($driver === 'pgsql') {
                        DB::connection($driver)->select('SELECT pg_advisory_unlock(884201)');
                    } else {
                        DB::connection($driver)->select("SELECT RELEASE_LOCK('edispen_ensure_db')");
                    }
                } catch (Throwable) {
                }
            }
        }

        return self::SUCCESS;
    }
}
