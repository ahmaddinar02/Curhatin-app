<?php

namespace Tests\Unit;

use App\Services\GeminiService;
use Illuminate\Support\Facades\Http;
use RuntimeException;
use Tests\TestCase;

class GeminiServiceTest extends TestCase
{
    private GeminiService $service;

    protected function setUp(): void
    {
        parent::setUp();
        $this->service = new GeminiService();
    }

    public function test_resolve_model_handles_deprecated_names_and_builds_payload(): void
    {
        $this->assertEquals('gemini-3.5-flash-lite', $this->service->resolveModel(''));
        $this->assertEquals('gemini-3.5-flash-lite', $this->service->resolveModel('gemini-2.5-flash'));
        $this->assertEquals('gemini-3.5-flash-lite', $this->service->resolveModel('gemini-2.5flash'));
        $this->assertEquals('gemini-2.0-flash', $this->service->resolveModel('gemini-2.0-flash'));

        $contents = $this->service->buildContentsPayload([
            ['role' => 'user', 'text' => 'Halo Athena'],
            ['role' => 'model', 'text' => '   '],
            ['role' => 'model', 'text' => 'Hai, aku di sini mendengarkanmu.'],
        ]);

        $this->assertCount(2, $contents);
        $this->assertEquals('user', $contents[0]['role']);
        $this->assertEquals('model', $contents[1]['role']);
    }

    public function test_extract_reply_text_handles_missing_and_multipart_responses(): void
    {
        $this->assertNull($this->service->extractReplyText([]));
        $this->assertNull($this->service->extractReplyText([
            'candidates' => [['content' => ['parts' => [['text' => '   ']]]]],
        ]));

        $reply = $this->service->extractReplyText([
            'candidates' => [
                [
                    'content' => [
                        'parts' => [
                            ['text' => 'Aku mengerti perasaanmu.'],
                            ['text' => 'Coba tarik napas perlahan dulu ya.'],
                        ],
                    ],
                ],
            ],
        ]);

        $this->assertNotNull($reply);
        $this->assertEquals("Aku mengerti perasaanmu.\nCoba tarik napas perlahan dulu ya.", $reply);
    }

    public function test_generate_reply_calls_gemini_and_validates_configuration(): void
    {
        config()->set('services.gemini.api_key', 'test-api-key');
        config()->set('services.gemini.model', 'gemini-2.5-flash');

        Http::fake([
            'generativelanguage.googleapis.com/*' => Http::response([
                'candidates' => [
                    [
                        'content' => [
                            'parts' => [
                                ['text' => 'Terima kasih sudah bercerita.'],
                            ],
                        ],
                    ],
                ],
            ], 200),
        ]);

        $reply = $this->service->generateReply([
            ['role' => 'user', 'text' => 'Hari ini cukup berat.'],
        ]);

        $this->assertEquals('Terima kasih sudah bercerita.', $reply);
        $this->assertTrue(str_contains($reply, 'bercerita'));
        $this->assertFalse(str_contains($reply, 'diagnosis'));
    }

    public function test_generate_reply_throws_exception_when_api_key_missing(): void
    {
        config()->set('services.gemini.api_key', '');

        $this->expectException(RuntimeException::class);
        $this->expectExceptionMessage('GEMINI_API_KEY belum dikonfigurasi pada server.');

        $this->service->generateReply([
            ['role' => 'user', 'text' => 'Halo'],
        ]);
    }
}
