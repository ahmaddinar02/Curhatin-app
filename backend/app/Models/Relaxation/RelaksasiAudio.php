<?php

namespace App\Models\Relaxation;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class RelaksasiAudio extends Model
{
    /**
     * Sub-tabel materi relaksasi audio (musik & ruang cerita).
     */
    protected $table = 'relaksasi_audio';

    protected $primaryKey = 'id_materi';

    public $incrementing = false;

    public $timestamps = false;

    protected $fillable = [
        'id_materi',
        'tipe_audio',
        'artis',
        'file_audio',
        'kategori_audio',
        'durasi_detik',
        'loop_audio',
    ];

    protected function casts(): array
    {
        return [
            'durasi_detik' => 'integer',
            'loop_audio'   => 'boolean',
        ];
    }

    public function materi(): BelongsTo
    {
        return $this->belongsTo(MateriRelaksasi::class, 'id_materi', 'id_materi');
    }
}
