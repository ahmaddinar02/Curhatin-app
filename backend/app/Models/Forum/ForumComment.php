<?php

namespace App\Models\Forum;

use App\Models\User;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class ForumComment extends Model
{
    /**
     * Nama tabel komentar forum sesuai skema curhatin.sql.
     */
    protected $table = 'forum_komentar';

    protected $primaryKey = 'id_komentar';

    public $timestamps = false;

    protected $fillable = [
        'id_postingan',
        'id_user',
        'isi',
        'anonim',
        'status',
        'tanggal',
    ];

    protected function casts(): array
    {
        return [
            'anonim'  => 'boolean',
            'tanggal' => 'datetime',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'id_user', 'id_user');
    }

    public function post(): BelongsTo
    {
        return $this->belongsTo(ForumPost::class, 'id_postingan', 'id_postingan');
    }
}
