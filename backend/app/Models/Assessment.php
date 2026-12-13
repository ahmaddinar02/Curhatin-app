<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/**
 * @property int $id_asesmen
 * @property string $judul
 * @property string|null $deskripsi
 * @property string $tipe
 * @property string $status
 */
class Assessment extends Model
{
    protected $table = 'asesmen';
    protected $primaryKey = 'id_asesmen';

    protected $fillable = [
        'judul',
        'deskripsi',
        'tipe',
        'status',
    ];
}
