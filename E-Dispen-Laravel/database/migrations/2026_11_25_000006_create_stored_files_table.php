<?php

use App\Models\Dispensation;
use App\Models\User;
use App\Services\DatabaseFileStorage;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('stored_files', function (Blueprint $table): void {
            $table->id();
            $table->string('path')->unique();
            $table->string('disk', 32)->default('local')->index();
            $table->string('original_name');
            $table->string('mime_type', 150)->nullable();
            $table->unsignedBigInteger('size')->default(0);
            $table->longText('content_base64');
            $table->timestamps();
        });

        // Migrasikan file yang masih tersedia di disk dan bersihkan path yatim dari penyimpanan sementara lama.
        $fileStorage = app(DatabaseFileStorage::class);

        if (Schema::hasTable('users')) {
            User::query()
                ->whereNotNull('avatar_path')
                ->each(function (User $user) use ($fileStorage): void {
                    if (! $fileStorage->importFromDiskIfPresent((string) $user->avatar_path, 'public')) {
                        $user->forceFill(['avatar_path' => null])->save();
                    }
                });
        }

        if (Schema::hasTable('dispensations')) {
            Dispensation::query()
                ->whereNotNull('attachment_path')
                ->each(function (Dispensation $item) use ($fileStorage): void {
                    if (! $fileStorage->importFromDiskIfPresent((string) $item->attachment_path, 'local', $item->attachment_name)) {
                        $item->forceFill(['attachment_path' => null])->save();
                    }
                });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('stored_files');
    }
};
