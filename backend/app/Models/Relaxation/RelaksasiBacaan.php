<?php

namespace App\Models\Relaxation;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class RelaksasiBacaan extends Model
{
    /**
     * Sub-tabel materi bacaan untuk Ruang Pustaka.
     */
    protected $table = 'relaksasi_bacaan';

    protected $primaryKey = 'id_materi';

    public $incrementing = false;

    public $timestamps = false;

    protected $fillable = [
        'id_materi',
        'penulis',
        'ringkasan',
        'konten',
        'estimasi_baca_menit',
    ];

    protected function casts(): array
    {
        return [
            'estimasi_baca_menit' => 'integer',
        ];
    }

    public function materi(): BelongsTo
    {
        return $this->belongsTo(MateriRelaksasi::class, 'id_materi', 'id_materi');
    }
}
