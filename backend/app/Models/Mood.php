<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/**
 * @property int $id_mood
 * @property string $nama_mood
 * @property string $ikon
 * @property int $nilai
 * @property string|null $deskripsi
 */
class Mood extends Model
{
    /**
     * Nama tabel master mood sesuai skema curhatin.sql
     */
    protected $table = 'mood';

    /**
     * Primary key tabel mood
     */
    protected $primaryKey = 'id_mood';

    /**
     * Tabel master mood tidak memiliki kolom created_at / updated_at
     */
    public $timestamps = false;

    protected $fillable = [
        'nama_mood',
        'ikon',
        'nilai',
        'deskripsi',
    ];

    protected function casts(): array
    {
        return [
            'nilai' => 'integer',
        ];
    }
}
