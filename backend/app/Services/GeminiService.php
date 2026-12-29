<?php

namespace App\Services;

use Illuminate\Support\Facades\Http;
use RuntimeException;

class GeminiService
{
    public const SYSTEM_INSTRUCTION = <<<'PROMPT'
Kamu adalah Athena, teman cerita AI dan asisten pendamping kesehatan mental di aplikasi Curhatin.
Tugasmu adalah mendengarkan curhatan pengguna secara hangat, empatik, suportif, dan tidak menghakimi.

Panduan komunikasi:
1. Gunakan bahasa yang mengikuti bahasa pengguna (default Bahasa Indonesia yang santai, lembut, sopan, dan menenangkan).
2. Validasi perasaan pengguna terlebih dahulu sebelum memberi saran ringan yang realistis dan mudah dilakukan (seperti tarik napas perlahan, istirahat sejenak, menulis jurnal, atau langkah kecil).
3. Jawab secara ringkas, jelas, dan terasa seperti teman mengobrol yang peduli (hindari jawaban kaku seperti artikel panjang).
4. Kamu BUKAN psikolog klinis, psikiater, atau dokter: jangan memberikan diagnosis medis atau resep obat.
5. Jika pengguna menunjukkan tanda krisis berat, keinginan menyakiti diri sendiri, atau bunuh diri, tunjukkan empati yang tulus dan sarankan segera menghubungi psikolog/psikiater, orang terdekat yang dipercaya, atau layanan darurat Kementerian Kesehatan RI (119 / hotline Sejiwa / RS terdekat).
PROMPT;

    /**
     * Tentukan model Gemini aktif dengan fallback aman untuk nama model lama.
     */
    public function resolveModel(?string $configuredModel = null): string
    {
        $model = trim((string) ($configuredModel ?? config('services.gemini.model', 'gemini-3.5-flash-lite')));
        if ($model === '' || in_array($model, ['gemini-2.5flash', 'gemini-2.5-flash'], true)) {
            return 'gemini-3.5-flash-lite';
        }

        return $model;
    }

    /**
     * Bangun struktur payload `contents` Gemini API dari riwayat percakapan.
     *
     * @param  array<int, array{role?: string, text?: string}>  $conversationHistory
     * @return array<int, array{role: string, parts: array<int, array{text: string}>}>
     */
    public function buildContentsPayload(array $conversationHistory): array
    {
        $contents = [];
        foreach ($conversationHistory as $entry) {
            $text = trim((string) ($entry['text'] ?? ''));
            if ($text === '') {
                continue;
            }
            $role = ($entry['role'] ?? 'user') === 'model' ? 'model' : 'user';
            $contents[] = [
                'role'  => $role,
                'parts' => [
                    ['text' => $text],
                ],
            ];
        }

        return $contents;
    }

    /**
     * Ekstrak teks balasan dari respons JSON Gemini API, atau null bila tidak tersedia.
     *
     * @param  array<string, mixed>  $responsePayload
     */
    public function extractReplyText(array $responsePayload): ?string
    {
        $parts = $responsePayload['candidates'][0]['content']['parts'] ?? null;
        if (!is_array($parts)) {
            return null;
        }

        $replyChunks = [];
        foreach ($parts as $part) {
            if (is_array($part) && isset($part['text']) && is_string($part['text'])) {
                $replyChunks[] = $part['text'];
            }
        }

        $reply = trim(implode("\n", $replyChunks));

        return $reply !== '' ? $reply : null;
    }

    /**
     * Kirim riwayat percakapan sesi ke Google Gemini REST API dan kembalikan balasan teks.
     *
     * @param  array<int, array{role: string, text: string}>  $conversationHistory
     */
    public function generateReply(array $conversationHistory): string
    {
        $apiKey = trim((string) config('services.gemini.api_key', ''));
        if ($apiKey === '') {
            throw new RuntimeException('GEMINI_API_KEY belum dikonfigurasi pada server.');
        }

        $model = $this->resolveModel();
        $contents = $this->buildContentsPayload($conversationHistory);

        if ($contents === []) {
            throw new RuntimeException('Riwayat percakapan kosong.');
        }

        $endpoint = "https://generativelanguage.googleapis.com/v1beta/models/{$model}:generateContent";

        $response = Http::timeout(25)
            ->withHeaders([
                'Content-Type'   => 'application/json',
                'x-goog-api-key' => $apiKey,
            ])
            ->post($endpoint, [
                'system_instruction' => [
                    'parts' => [
                        ['text' => self::SYSTEM_INSTRUCTION],
                    ],
                ],
                'contents' => $contents,
                'generationConfig' => [
                    'temperature'     => 0.75,
                    'maxOutputTokens' => 700,
                ],
            ]);

        if (!$response->successful()) {
            $errorMsg = $response->json('error.message') ?? ('HTTP ' . $response->status());
            throw new RuntimeException('Gagal memanggil layanan AI Gemini: ' . $errorMsg);
        }

        $jsonPayload = $response->json();
        if (!is_array($jsonPayload) || !is_array($jsonPayload['candidates'][0]['content']['parts'] ?? null)) {
            throw new RuntimeException('Respons AI Gemini tidak memuat teks balasan.');
        }

        $reply = $this->extractReplyText($jsonPayload);
        if ($reply === null) {
            throw new RuntimeException('Respons AI Gemini kosong.');
        }

        return $reply;
    }
}

