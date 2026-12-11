<?php

namespace App\Models\Forum;

use App\Models\User;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class ForumPost extends Model
{
    /**
     * Nama tabel postingan forum sesuai skema curhatin.sql.
     */
    protected $table = 'forum_postingan';

    protected $primaryKey = 'id_postingan';

    public $timestamps = false;

    protected $fillable = [
        'id_user',
        'judul',
        'isi',
        'anonim',
        'status',
        'tanggal',
        'updated_at',
    ];

    protected function casts(): array
    {
        return [
            'anonim'     => 'boolean',
            'tanggal'    => 'datetime',
            'updated_at' => 'datetime',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'id_user', 'id_user');
    }

    public function comments(): HasMany
    {
        return $this->hasMany(ForumComment::class, 'id_postingan', 'id_postingan');
    }

    public function likes(): HasMany
    {
        return $this->hasMany(ForumLike::class, 'id_postingan', 'id_postingan');
    }
}
