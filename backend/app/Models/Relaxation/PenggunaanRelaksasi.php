<?php

namespace App\Models\Relaxation;

use App\Models\User;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class PenggunaanRelaksasi extends Model
{
    /**
     * Tabel riwayat sesi penggunaan materi relaksasi oleh pengguna.
     */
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
            'waktu_mulai'       => 'datetime',
            'waktu_selesai'     => 'datetime',
            'durasi_penggunaan' => 'integer',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'id_user', 'id_user');
    }

    public function materi(): BelongsTo
    {
        return $this->belongsTo(MateriRelaksasi::class, 'id_materi', 'id_materi');
    }
}
