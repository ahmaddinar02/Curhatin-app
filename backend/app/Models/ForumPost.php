<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/**
 * @property int $id_postingan
 * @property int $id_user
 * @property string $judul
 * @property string $isi
 * @property bool $anonim
 * @property string $status
 * @property \Illuminate\Support\Carbon|null $tanggal
 * @property \Illuminate\Support\Carbon|null $updated_at
 * @property-read User|null $user
 * @property-read \Illuminate\Database\Eloquent\Collection<int, ForumComment> $comments
 * @property-read \Illuminate\Database\Eloquent\Collection<int, ForumLike> $likes
 */
class ForumPost extends Model
{
    /**
     * Nama tabel postingan forum sesuai skema curhatin.sql
     */
    protected $table = 'forum_postingan';

    /**
     * Primary key tabel forum_postingan
     */
    protected $primaryKey = 'id_postingan';

    const CREATED_AT = 'tanggal';
    const UPDATED_AT = 'updated_at';

    protected $fillable = [
        'id_user',
        'judul',
        'isi',
        'anonim',
        'status',
        'tanggal',
    ];

    protected function casts(): array
    {
        return [
            'id_user'    => 'integer',
            'anonim'     => 'boolean',
            'tanggal'    => 'datetime',
            'updated_at' => 'datetime',
        ];
    }

    public function user()
    {
        return $this->belongsTo(User::class, 'id_user', 'id_user');
    }

    public function comments()
    {
        return $this->hasMany(ForumComment::class, 'id_postingan', 'id_postingan')
            ->where('status', 'aktif');
    }

    public function likes()
    {
        return $this->hasMany(ForumLike::class, 'id_postingan', 'id_postingan');
    }
}
