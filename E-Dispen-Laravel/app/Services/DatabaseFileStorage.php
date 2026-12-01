<?php

namespace App\Services;

use App\Models\StoredFile;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Throwable;

/**
 * Mengelola penyimpanan file unggahan secara permanen di database (Neon/PostgreSQL & SQLite)
 * sambil menjaga cerminan disk lokal opsional untuk kompatibilitas lingkungan dev & pengujian.
 */
class DatabaseFileStorage
{
    /**
     * Simpan file unggahan ke tabel stored_files dan cerminkan ke disk bila memungkinkan.
     */
    public function storeUploadedFile(UploadedFile $file, string $directory, string $disk = 'local'): string
    {
        $bytes = $file->get();
        $path = trim($directory, '/') . '/' . $file->hashName();
        $mimeType = $file->getMimeType() ?: $file->getClientMimeType() ?: 'application/octet-stream';
        $originalName = $file->getClientOriginalName() ?: basename($path);
        $size = (int) ($file->getSize() ?: strlen($bytes));

        StoredFile::updateOrCreate(
            ['path' => $path],
            [
                'disk' => $disk,
                'original_name' => Str::limit($originalName, 255, ''),
                'mime_type' => Str::limit($mimeType, 150, ''),
                'size' => $size,
                'content_base64' => base64_encode($bytes),
            ]
        );

        try {
            Storage::disk($disk)->put($path, $bytes);
        } catch (Throwable) {
            // Di container Vercel yang bersifat sementara, penyimpanan database sudah menjadi sumber utama.
        }

        return $path;
    }

    /**
     * Impor file yang sudah ada di disk lokal ke tabel stored_files (untuk migrasi data lama).
     */
    public function importFromDiskIfPresent(string $path, string $disk = 'local', ?string $originalName = null): bool
    {
        if (StoredFile::where('path', $path)->exists()) {
            return true;
        }

        try {
            if (! Storage::disk($disk)->exists($path)) {
                return false;
            }

            $bytes = Storage::disk($disk)->get($path);
            if (! is_string($bytes)) {
                return false;
            }

            $mimeType = Storage::disk($disk)->mimeType($path) ?: 'application/octet-stream';
            StoredFile::create([
                'path' => $path,
                'disk' => $disk,
                'original_name' => Str::limit($originalName ?: basename($path), 255, ''),
                'mime_type' => Str::limit($mimeType, 150, ''),
                'size' => strlen($bytes),
                'content_base64' => base64_encode($bytes),
            ]);

            return true;
        } catch (Throwable) {
            return false;
        }
    }

    /**
     * Ambil konten biner dan metadata file dari database (dengan fallback ke disk lokal).
     *
     * @return array{bytes: string, name: string, mime: string, size: int}|null
     */
    public function resolve(?string $path, string $disk = 'local'): ?array
    {
        if (! $path) {
            return null;
        }

        $record = StoredFile::where('path', $path)->first();
        if ($record) {
            $bytes = $record->decodedContent();
            if ($bytes !== null) {
                return [
                    'bytes' => $bytes,
                    'name' => $record->original_name ?: basename($path),
                    'mime' => $record->mime_type ?: 'application/octet-stream',
                    'size' => $record->size ?: strlen($bytes),
                ];
            }
        }

        try {
            if (Storage::disk($disk)->exists($path)) {
                $bytes = Storage::disk($disk)->get($path);
                if (is_string($bytes)) {
                    return [
                        'bytes' => $bytes,
                        'name' => basename($path),
                        'mime' => Storage::disk($disk)->mimeType($path) ?: 'application/octet-stream',
                        'size' => strlen($bytes),
                    ];
                }
            }
        } catch (Throwable) {
            return null;
        }

        return null;
    }

    /**
     * Hapus file dari database dan disk lokal jika ada.
     */
    public function delete(?string $path, string $disk = 'local'): void
    {
        if (! $path) {
            return;
        }

        StoredFile::where('path', $path)->delete();

        try {
            Storage::disk($disk)->delete($path);
        } catch (Throwable) {
        }
    }
}
