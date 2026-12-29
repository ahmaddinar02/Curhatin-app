<?php

namespace Tests\Feature;

use App\Models\Chatbot\ChatbotSession;
use App\Models\User;
use Illuminate\Support\Facades\Http;
use Tests\Concerns\SetsUpCurhatinDatabase;
use Tests\TestCase;

class ChatbotControllerTest extends TestCase
{
    use SetsUpCurhatinDatabase;

    private User $activeUser;

    protected function setUp(): void
    {
        parent::setUp();
        $this->setUpCurhatinSchema();

        $this->activeUser = User::create([
            'nama'       => 'Nadia Putri',
            'email'      => 'nadia@curhatin.test',
            'no_telepon' => '+6281100000002',
            'role'       => 'user',
            'status'     => 'aktif',
        ]);
    }

    public function test_send_message_creates_session_continues_conversation_and_validates(): void
    {
        config()->set('services.gemini.api_key', 'test-gemini-key');
        config()->set('services.gemini.model', 'gemini-3.5-flash-lite');

        Http::fake([
            'generativelanguage.googleapis.com/*' => Http::sequence()
                ->push([
                    'candidates' => [
                        ['content' => ['parts' => [['text' => 'Aku mengerti rasanya lelah. Mau cerita bagian tersulitnya?']]]],
                    ],
                ], 200)
                ->push([
                    'candidates' => [
                        ['content' => ['parts' => [['text' => 'Coba tarik napas perlahan 4 detik lalu istirahat sejenak.']]]],
                    ],
                ], 200),
        ]);

        // Validasi pesan kosong -> 422
        $this->postJson('/api/chatbot/messages', [
            'user_id' => $this->activeUser->id_user,
            'message' => '',
        ])->assertStatus(422)
            ->assertJsonValidationErrors(['message']);

        // Kirim pesan pertama (buat sesi baru) -> 201
        $firstRes = $this->postJson('/api/chatbot/messages', [
            'user_id' => $this->activeUser->id_user,
            'message' => 'Halo Athena, hari ini aku merasa cukup lelah.',
        ]);

        $firstRes->assertCreated()
            ->assertJson([
                'status'  => 'success',
                'message' => 'Balasan Athena berhasil dibuat.',
                'user_message' => [
                    'sender' => 'user',
                    'text'   => 'Halo Athena, hari ini aku merasa cukup lelah.',
                ],
                'bot_message' => [
                    'sender' => 'bot',
                    'text'   => 'Aku mengerti rasanya lelah. Mau cerita bagian tersulitnya?',
                ],
            ]);

        $sessionId = (int) $firstRes->json('session.id');

        $this->assertDatabaseHas('chatbot_session', [
            'id_sesi' => $sessionId,
            'id_user' => $this->activeUser->id_user,
            'status'  => 'aktif',
        ]);
        $this->assertDatabaseCount('chatbot_message', 2);

        // Lanjutkan sesi yang sama -> 201
        $secondRes = $this->postJson('/api/chatbot/messages', [
            'user_id'    => $this->activeUser->id_user,
            'session_id' => $sessionId,
            'message'    => 'Bagaimana cara tenang malam ini?',
        ]);
        $secondRes->assertCreated()
            ->assertJson([
                'session' => [
                    'id'             => (string) $sessionId,
                    'messages_count' => 4,
                ],
            ]);

        $this->assertDatabaseCount('chatbot_message', 4);

        // List sesi & list pesan
        $this->getJson('/api/chatbot/sessions?user_id=' . $this->activeUser->id_user)
            ->assertStatus(200)
            ->assertOK()
            ->assertJsonCount(1, 'data');

        $this->getJson("/api/chatbot/sessions/{$sessionId}/messages?user_id=" . $this->activeUser->id_user)
            ->assertOK()
            ->assertJsonCount(4, 'data');

        // Soft delete sesi
        $this->deleteJson("/api/chatbot/sessions/{$sessionId}?user_id=" . $this->activeUser->id_user)
            ->assertOK()
            ->assertJson([
                'status'  => 'success',
                'message' => 'Percakapan berhasil dihapus.',
            ]);

        $this->assertDatabaseHas('chatbot_session', [
            'id_sesi' => $sessionId,
            'status'  => 'dihapus',
        ]);

        // Sesi yang dihapus tidak tampil di daftar
        $this->getJson('/api/chatbot/sessions?user_id=' . $this->activeUser->id_user)
            ->assertOK()
            ->assertJsonCount(0, 'data');
    }

    public function test_chatbot_not_found_and_transaction_rollback_on_ai_error(): void
    {
        $this->getJson('/api/chatbot/sessions/999999/messages?user_id=' . $this->activeUser->id_user)
            ->assertNotFound();

        $this->deleteJson('/api/chatbot/sessions/999999?user_id=' . $this->activeUser->id_user)
            ->assertNotFound();

        $this->postJson('/api/chatbot/messages', [
            'user_id'    => $this->activeUser->id_user,
            'session_id' => 999999,
            'message'    => 'Halo',
        ])->assertNotFound();

        config()->set('services.gemini.api_key', 'test-gemini-key');
        Http::fake([
            'generativelanguage.googleapis.com/*' => Http::response(['error' => ['message' => 'Upstream down']], 500),
        ]);

        $this->postJson('/api/chatbot/messages', [
            'user_id' => $this->activeUser->id_user,
            'message' => 'Pesan saat AI error',
        ])->assertStatus(502)
            ->assertJson(['status' => 'error']);

        // Transaksi di-rollback saat Gemini gagal
        $this->assertDatabaseCount('chatbot_session', 0);
        $this->assertDatabaseCount('chatbot_message', 0);
    }
}
