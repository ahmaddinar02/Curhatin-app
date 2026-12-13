<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/**
 * @property int $id_like
 * @property int $id_user
 * @property int $id_materi
 * @property \Illuminate\Support\Carbon|null $created_at
 */
class RelaxationLike extends Model
{
    protected $table = 'like_relaksasi';
    protected $primaryKey = 'id_like';

    const CREATED_AT = 'created_at';
    const UPDATED_AT = null;

    protected $fillable = [
        'id_user',
        'id_materi',
        'created_at',
    ];

    protected function casts(): array
    {
        return [
            'id_user'    => 'integer',
            'id_materi'  => 'integer',
            'created_at' => 'datetime',
        ];
    }
}
