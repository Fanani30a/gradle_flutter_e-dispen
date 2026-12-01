<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/**
 * Representasi file unggahan (foto profil dan lampiran dispensasi) yang disimpan permanen di database.
 */
class StoredFile extends Model
{
    protected $fillable = [
        'path',
        'disk',
        'original_name',
        'mime_type',
        'size',
        'content_base64',
    ];

    protected function casts(): array
    {
        return [
            'size' => 'integer',
        ];
    }

    /**
     * Dekode isi file biner dari payload base64 tersimpan.
     */
    public function decodedContent(): ?string
    {
        $decoded = base64_decode((string) $this->content_base64, true);

        return $decoded === false ? null : $decoded;
    }
}
