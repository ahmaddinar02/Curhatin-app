<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/**
 * @property int $id_penggunaan
 * @property int $id_user
 * @property int $id_materi
 * @property \Illuminate\Support\Carbon|null $waktu_mulai
 * @property \Illuminate\Support\Carbon|null $waktu_selesai
 * @property int $durasi_penggunaan
 * @property string $status
 */
class RelaxationUsage extends Model
{
    protected $table = 'penggunaan_relaksasi';
    protected $primaryKey = 'id_penggunaan';
    public $timestamps = false;

    protected $fillable = [
        'id_user',
        'id_materi',
        'waktu_mulai',
        'waktu_selesai',
        'durasi_penggunaan',
        'status',
    ];

    protected function casts(): array
    {
        return [
            'id_user'           => 'integer',
            'id_materi'         => 'integer',
            'durasi_penggunaan' => 'integer',
            'waktu_mulai'       => 'datetime',
            'waktu_selesai'     => 'datetime',
        ];
    }
}
