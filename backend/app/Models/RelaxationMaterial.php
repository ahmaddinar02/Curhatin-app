<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/**
 * @property int $id_materi
 * @property string $judul
 * @property string|null $deskripsi
 * @property string $jenis
 * @property string $kategori
 * @property string|null $thumbnail
 * @property int|null $durasi_menit
 * @property string $status
 */
class RelaxationMaterial extends Model
{
    protected $table = 'materi_relaksasi';
    protected $primaryKey = 'id_materi';

    protected $fillable = [
        'judul',
        'deskripsi',
        'jenis',
        'kategori',
        'thumbnail',
        'durasi_menit',
        'status',
    ];

    protected function casts(): array
    {
        return [
            'durasi_menit' => 'integer',
        ];
    }
}
