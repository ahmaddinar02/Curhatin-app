<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/**
 * @property int $id_hasil
 * @property int $id_user
 * @property int $id_asesmen
 * @property int|null $id_hasil_awal
 * @property \Illuminate\Support\Carbon|null $tanggal
 * @property int|null $skor_stres
 * @property int|null $skor_kecemasan
 * @property int|null $skor_depresi
 * @property int|null $skor_total
 * @property string|null $interpretasi
 * @property-read Assessment|null $assessment
 * @property-read User|null $user
 */
class AssessmentResult extends Model
{
    protected $table = 'hasil_asesmen';
    protected $primaryKey = 'id_hasil';

    const CREATED_AT = 'tanggal';
    const UPDATED_AT = null;

    protected $fillable = [
        'id_user',
        'id_asesmen',
        'id_hasil_awal',
        'tanggal',
        'skor_stres',
        'skor_kecemasan',
        'skor_depresi',
        'skor_total',
        'interpretasi',
    ];

    protected function casts(): array
    {
        return [
            'id_user'        => 'integer',
            'id_asesmen'     => 'integer',
            'id_hasil_awal'  => 'integer',
            'skor_stres'     => 'integer',
            'skor_kecemasan' => 'integer',
            'skor_depresi'   => 'integer',
            'skor_total'     => 'integer',
            'tanggal'        => 'datetime',
        ];
    }

    public function assessment()
    {
        return $this->belongsTo(Assessment::class, 'id_asesmen', 'id_asesmen');
    }

    public function user()
    {
        return $this->belongsTo(User::class, 'id_user', 'id_user');
    }
}
