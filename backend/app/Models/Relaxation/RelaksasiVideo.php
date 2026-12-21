<?php

namespace App\Models\Relaxation;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class RelaksasiVideo extends Model
{
    /**
     * Sub-tabel materi relaksasi video.
     */
    protected $table = 'relaksasi_video';

    protected $primaryKey = 'id_materi';

    public $incrementing = false;

    public $timestamps = false;

    protected $fillable = [
        'id_materi',
        'file_video',
        'durasi_detik',
        'autoplay',
    ];

    protected function casts(): array
    {
        return [
            'durasi_detik' => 'integer',
            'autoplay'     => 'boolean',
        ];
    }

    public function materi(): BelongsTo
    {
        return $this->belongsTo(MateriRelaksasi::class, 'id_materi', 'id_materi');
    }
}
