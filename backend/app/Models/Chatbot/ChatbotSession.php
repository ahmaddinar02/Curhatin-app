<?php

namespace App\Models\Chatbot;

use App\Models\User;
use Illuminate\Contracts\Encryption\DecryptException;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Support\Facades\Crypt;

class ChatbotSession extends Model
{
    /**
     * Nama tabel sesi chatbot sesuai skema curhatin.sql.
     */
    protected $table = 'chatbot_session';

    protected $primaryKey = 'id_sesi';

    public $timestamps = false;

    protected $fillable = [
        'id_user',
        'judul_sesi_encrypted',
        'waktu_mulai',
        'waktu_terakhir',
        'status',
    ];

    protected function casts(): array
    {
        return [
            'waktu_mulai'    => 'datetime',
            'waktu_terakhir' => 'datetime',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'id_user', 'id_user');
    }

    public function messages(): HasMany
    {
        return $this->hasMany(ChatbotMessage::class, 'id_sesi', 'id_sesi');
    }

    public function getDecryptedTitleAttribute(): string
    {
        return self::decryptText($this->judul_sesi_encrypted);
    }

    public static function encryptText(string $plain): string
    {
        return Crypt::encryptString($plain);
    }

    public static function decryptText(?string $cipher): string
    {
        if ($cipher === null || $cipher === '') {
            return '';
        }

        if (str_starts_with($cipher, 'DEMO_ONLY_NOT_ENCRYPTED: ')) {
            return substr($cipher, strlen('DEMO_ONLY_NOT_ENCRYPTED: '));
        }

        try {
            return Crypt::decryptString($cipher);
        } catch (DecryptException) {
            return $cipher;
        }
    }
}
