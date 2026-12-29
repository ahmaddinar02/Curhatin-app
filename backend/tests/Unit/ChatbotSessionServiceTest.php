<?php

namespace Tests\Unit;

use App\Services\ChatbotSessionService;
use PHPUnit\Framework\TestCase;

class ChatbotSessionServiceTest extends TestCase
{
    private ChatbotSessionService $service;

    protected function setUp(): void
    {
        parent::setUp();
        $this->service = new ChatbotSessionService();
    }

    public function test_build_session_title_truncates_long_messages(): void
    {
        $this->assertEquals('Percakapan baru', $this->service->buildSessionTitle('   '));
        $this->assertEquals('Halo Athena', $this->service->buildSessionTitle("  Halo   Athena \n "));

        $longMessage = 'Hari ini aku merasa sangat kewalahan dengan semua tugas kuliah yang menumpuk';
        $title = $this->service->buildSessionTitle($longMessage);
        $this->assertEquals('Hari ini aku merasa sangat kewalahan dengan semu...', $title);
    }

    public function test_prepare_conversation_history_and_sender_labels(): void
    {
        $this->assertEquals('bot', $this->service->resolveSenderLabel('assistant'));
        $this->assertEquals('user', $this->service->resolveSenderLabel('user'));
        $this->assertEquals('user', $this->service->resolveSenderLabel(null));

        $messages = [
            ['pengirim' => 'user', 'text' => 'Pesan pertama'],
            ['pengirim' => 'assistant', 'text' => '   '],
            ['pengirim' => 'assistant', 'text' => 'Balasan Athena'],
            ['pengirim' => 'user', 'text' => 'Pesan kedua'],
            ['pengirim' => 'assistant', 'text' => 'Balasan kedua'],
        ];

        $history = $this->service->prepareConversationHistory($messages, 3);
        $this->assertCount(3, $history);
        $this->assertEquals('model', $history[0]['role']);
        $this->assertEquals('Balasan Athena', $history[0]['text']);
        $this->assertEquals('user', $history[1]['role']);
        $this->assertEquals('model', $history[2]['role']);
    }

    public function test_detect_crisis_message_and_find_last_assistant_message(): void
    {
        $this->assertTrue($this->service->detectCrisisMessage('Saya merasa putus asa dan ingin mati'));
        $this->assertFalse($this->service->detectCrisisMessage('Hari ini aku lelah tapi ingin istirahat saja.'));
        $this->assertFalse($this->service->detectCrisisMessage(''));

        $onlyUser = [
            ['pengirim' => 'user', 'text' => 'Halo'],
        ];
        $this->assertNull($this->service->findLastAssistantMessage($onlyUser));

        $withBot = [
            ['pengirim' => 'user', 'text' => 'Halo'],
            ['pengirim' => 'assistant', 'text' => 'Halo, ada yang bisa dibantu?'],
            ['pengirim' => 'user', 'text' => 'Saya lelah'],
        ];
        $lastBot = $this->service->findLastAssistantMessage($withBot);
        $this->assertNotNull($lastBot);
        $this->assertEquals('Halo, ada yang bisa dibantu?', $lastBot['text']);
    }
}
