<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/**
 * @property int $id_like
 * @property int $id_user
 * @property int $id_postingan
 * @property \Illuminate\Support\Carbon|null $created_at
 * @property-read User|null $user
 * @property-read ForumPost|null $post
 */
class ForumLike extends Model
{
    /**
     * Nama tabel like forum sesuai skema curhatin.sql
     */
    protected $table = 'forum_like';

    /**
     * Primary key tabel forum_like
     */
    protected $primaryKey = 'id_like';

    const CREATED_AT = 'created_at';
    const UPDATED_AT = null;

    protected $fillable = [
        'id_user',
        'id_postingan',
        'created_at',
    ];

    protected function casts(): array
    {
        return [
            'id_user'      => 'integer',
            'id_postingan' => 'integer',
            'created_at'   => 'datetime',
        ];
    }

    public function user()
    {
        return $this->belongsTo(User::class, 'id_user', 'id_user');
    }

    public function post()
    {
        return $this->belongsTo(ForumPost::class, 'id_postingan', 'id_postingan');
    }
}
