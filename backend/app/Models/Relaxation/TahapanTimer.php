<?php

namespace App\Models\Relaxation;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class TahapanTimer extends Model
{
    /**
     * Tahapan instruksi berurutan untuk materi timer.
     */
    protected $table = 'tahapan_timer';

    protected $primaryKey = 'id_tahapan';

    public $timestamps = false;

    protected $fillable = [
        'id_materi',
        'urutan',
        'nama_tahapan',
        'instruksi',
        'durasi_detik',
        'tipe_animasi',
    ];

    protected function casts(): array
    {
        return [
            'urutan'       => 'integer',
            'durasi_detik' => 'integer',
        ];
    }

    public function timer(): BelongsTo
    {
        return $this->belongsTo(RelaksasiTimer::class, 'id_materi', 'id_materi');
    }
}
