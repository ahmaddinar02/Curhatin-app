<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/**
 * @property int $id_catatan_mood
 * @property int $id_user
 * @property int $id_mood
 * @property int|null $id_jurnal
 * @property \Illuminate\Support\Carbon|null $tanggal
 * @property string $sumber
 * @property string|null $catatan_encrypted
 * @property \Illuminate\Support\Carbon|null $created_at
 * @property-read Mood|null $mood
 * @property-read User|null $user
 */
class MoodEntry extends Model
{
    /**
     * Nama tabel catatan mood harian sesuai skema curhatin.sql
     */
    protected $table = 'catatan_mood';

    /**
     * Primary key tabel catatan_mood
     */
    protected $primaryKey = 'id_catatan_mood';

    /**
     * Tabel catatan_mood hanya memiliki created_at (tanpa updated_at)
     */
    const CREATED_AT = 'created_at';
    const UPDATED_AT = null;

    protected $fillable = [
        'id_user',
        'id_mood',
        'id_jurnal',
        'tanggal',
        'sumber',
        'catatan_encrypted',
        'created_at',
    ];

    protected function casts(): array
    {
        return [
            'id_user'    => 'integer',
            'id_mood'    => 'integer',
            'id_jurnal'  => 'integer',
            'tanggal'    => 'date',
            'created_at' => 'datetime',
        ];
    }

    public function mood()
    {
        return $this->belongsTo(Mood::class, 'id_mood', 'id_mood');
    }

    public function user()
    {
        return $this->belongsTo(User::class, 'id_user', 'id_user');
    }
}
