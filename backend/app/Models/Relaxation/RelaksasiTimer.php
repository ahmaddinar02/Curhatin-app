<?php

namespace App\Models\Relaxation;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class RelaksasiTimer extends Model
{
    /**
     * Sub-tabel materi relaksasi timer (pernapasan, meditasi, grounding).
     */
    protected $table = 'relaksasi_timer';

    protected $primaryKey = 'id_materi';

    public $incrementing = false;

    public $timestamps = false;

    protected $fillable = [
        'id_materi',
        'tipe_timer',
        'durasi_total_detik',
        'jumlah_pengulangan',
        'suara_panduan',
    ];

    protected function casts(): array
    {
        return [
            'durasi_total_detik' => 'integer',
            'jumlah_pengulangan' => 'integer',
        ];
    }

    public function materi(): BelongsTo
    {
        return $this->belongsTo(MateriRelaksasi::class, 'id_materi', 'id_materi');
    }

    public function tahapan(): HasMany
    {
        return $this->hasMany(TahapanTimer::class, 'id_materi', 'id_materi')
            ->orderBy('urutan');
    }
}
