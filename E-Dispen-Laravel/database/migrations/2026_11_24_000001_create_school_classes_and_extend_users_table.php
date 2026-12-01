<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('school_classes', function (Blueprint $table): void {
            $table->id();
            $table->string('name', 50)->unique();
            $table->string('grade', 10);
            $table->string('major', 120);
            $table->unsignedBigInteger('homeroom_teacher_id')->nullable()->index();
            $table->timestamps();
        });

        Schema::table('users', function (Blueprint $table): void {
            $table->string('username', 80)->nullable()->unique();
            $table->string('role', 32)->default('siswa')->index();
            $table->string('identity_number', 50)->nullable()->index();
            $table->foreignId('school_class_id')->nullable()->constrained('school_classes')->nullOnDelete();
            $table->string('subject_name', 120)->nullable();
            $table->string('duty_schedule', 120)->nullable();
            $table->string('avatar_path')->nullable();
            $table->timestamp('first_login_at')->nullable();
            $table->timestamp('last_login_at')->nullable();
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table): void {
            $table->dropConstrainedForeignId('school_class_id');
            $table->dropColumn([
                'username',
                'role',
                'identity_number',
                'subject_name',
                'duty_schedule',
                'avatar_path',
                'first_login_at',
                'last_login_at',
            ]);
        });

        Schema::dropIfExists('school_classes');
    }
};
