<?php

namespace Tests\Unit;

use App\Services\GeminiService;
use Illuminate\Support\Facades\Http;
use RuntimeException;
use Tests\TestCase;

class GeminiServiceTest extends TestCase
{
    public function test_throws_exception_when_api_key_is_missing(): void
    {
        config(['services.gemini.api_key' => '']);

        $service = new GeminiService();

        $this->expectException(RuntimeException::class);
        $this->expectExceptionMessage('GEMINI_API_KEY belum dikonfigurasi pada server.');

        $service->generateReply([
            ['role' => 'user', 'text' => 'Halo'],
        ]);
    }

    public function test_throws_exception_when_conversation_history_is_empty_after_trim(): void
    {
        config([
            'services.gemini.api_key' => 'test-key',
            'services.gemini.model' => 'gemini-3.5-flash-lite',
        ]);

        $service = new GeminiService();

        $this->expectException(RuntimeException::class);
        $this->expectExceptionMessage('Riwayat percakapan kosong.');

        $service->generateReply([
            ['role' => 'user', 'text' => '   '],
            ['role' => 'model', 'text' => ''],
        ]);
    }

    public function test_normalizes_model_fallback_and_roles_then_returns_reply(): void
    {
        config([
            'services.gemini.api_key' => 'test-key',
            'services.gemini.model' => 'gemini-2.5-flash',
        ]);

        Http::fake([
            'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent' => Http::response([
                'candidates' => [
                    [
                        'content' => [
                            'parts' => [
                                ['text' => 'Halo, aku dengerin kok.'],
                                ['text' => 'Tarik napas pelan dulu ya.'],
                            ],
                        ],
                    ],
                ],
            ], 200),
        ]);

        $service = new GeminiService();
        $reply = $service->generateReply([
            ['role' => 'admin', 'text' => '  Aku lagi capek  '],
            ['role' => 'model', 'text' => 'Ceritain aja.'],
            ['role' => 'user', 'text' => '   '],
        ]);

        $this->assertEquals("Halo, aku dengerin kok.\nTarik napas pelan dulu ya.", $reply);

        Http::assertSent(function ($request) {
            $contents = $request['contents'] ?? [];
            return str_contains($request->url(), 'models/gemini-3.5-flash-lite:generateContent')
                && count($contents) === 2
                && $contents[0]['role'] === 'user'
                && $contents[1]['role'] === 'model';
        });
    }

    public function test_throws_exception_when_gemini_api_fails(): void
    {
        config([
            'services.gemini.api_key' => 'test-key',
            'services.gemini.model' => 'gemini-3.5-flash-lite',
        ]);

        Http::fake([
            '*' => Http::response([
                'error' => ['message' => 'Quota exceeded'],
            ], 429),
        ]);

        $service = new GeminiService();

        $this->expectException(RuntimeException::class);
        $this->expectExceptionMessage('Quota exceeded');

        $service->generateReply([
            ['role' => 'user', 'text' => 'Halo'],
        ]);
    }
}