<?php

namespace App\Models\Relaxation;

use App\Models\User;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class LikeRelaksasi extends Model
{
    /**
     * Tabel favorit/like materi Pojok Relaksasi.
     */
    protected $table = 'like_relaksasi';

    protected $primaryKey = 'id_like';

    public $timestamps = false;

    protected $fillable = [
        'id_user',
        'id_materi',
        'created_at',
    ];

    protected function casts(): array
    {
        return [
            'created_at' => 'datetime',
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
