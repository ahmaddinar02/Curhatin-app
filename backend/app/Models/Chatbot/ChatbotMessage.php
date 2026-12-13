<?php

namespace App\Models\Chatbot;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class ChatbotMessage extends Model
{
    /**
     * Nama tabel pesan chatbot sesuai skema curhatin.sql.
     */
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
            'waktu_kirim' => 'datetime',
        ];
    }

    public function session(): BelongsTo
    {
        return $this->belongsTo(ChatbotSession::class, 'id_sesi', 'id_sesi');
    }

    public function getDecryptedMessageAttribute(): string
    {
        return ChatbotSession::decryptText($this->pesan_encrypted);
    }
}
