<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/**
 * @property int $id_sesi
 * @property int $id_user
 * @property string|null $judul_sesi_encrypted
 * @property \Illuminate\Support\Carbon|null $waktu_mulai
 * @property \Illuminate\Support\Carbon|null $waktu_terakhir
 * @property string $status
 * @property-read User|null $user
 * @property-read \Illuminate\Database\Eloquent\Collection<int, ChatbotMessage> $messages
 */
class ChatbotSession extends Model
{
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
            'id_user'        => 'integer',
            'waktu_mulai'    => 'datetime',
            'waktu_terakhir' => 'datetime',
        ];
    }

    public function user()
    {
        return $this->belongsTo(User::class, 'id_user', 'id_user');
    }

    public function messages()
    {
        return $this->hasMany(ChatbotMessage::class, 'id_sesi', 'id_sesi')
            ->orderBy('waktu_kirim', 'asc')
            ->orderBy('id_pesan', 'asc');
    }
}
