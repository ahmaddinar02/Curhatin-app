<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/**
 * @property int $id_pesan
 * @property int $id_sesi
 * @property string $pengirim
 * @property string $pesan_encrypted
 * @property \Illuminate\Support\Carbon|null $waktu_kirim
 * @property-read ChatbotSession|null $session
 */
class ChatbotMessage extends Model
{
    protected $table = 'chatbot_message';
    protected $primaryKey = 'id_pesan';
    public $timestamps = false;

    protected $fillable = [
        'id_sesi',
        'pengirim',
        'pesan_encrypted',
        'waktu_kirim',
    ];

    protected function casts(): array
    {
        return [
            'id_sesi'     => 'integer',
            'waktu_kirim' => 'datetime',
        ];
    }

    public function session()
    {
        return $this->belongsTo(ChatbotSession::class, 'id_sesi', 'id_sesi');
    }
}
