<?php

namespace App\Models\Forum;

use App\Models\User;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class ForumLike extends Model
{
    /**
     * Nama tabel like forum sesuai skema curhatin.sql.
     */
    protected $table = 'forum_like';

    protected $primaryKey = 'id_like';

    public $timestamps = false;

    protected $fillable = [
        'id_user',
        'id_postingan',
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

    public function post(): BelongsTo
    {
        return $this->belongsTo(ForumPost::class, 'id_postingan', 'id_postingan');
    }
}
