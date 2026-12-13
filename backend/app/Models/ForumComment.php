<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/**
 * @property int $id_komentar
 * @property int $id_postingan
 * @property int $id_user
 * @property string $isi
 * @property bool $anonim
 * @property string $status
 * @property \Illuminate\Support\Carbon|null $tanggal
 * @property-read User|null $user
 * @property-read ForumPost|null $post
 */
class ForumComment extends Model
{
    /**
     * Nama tabel komentar forum sesuai skema curhatin.sql
     */
    protected $table = 'forum_komentar';

    /**
     * Primary key tabel forum_komentar
     */
    protected $primaryKey = 'id_komentar';

    const CREATED_AT = 'tanggal';
    const UPDATED_AT = null;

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
            'id_postingan' => 'integer',
            'id_user'      => 'integer',
            'anonim'       => 'boolean',
            'tanggal'      => 'datetime',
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
