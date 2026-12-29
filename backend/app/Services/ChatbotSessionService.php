<?php

namespace App\Services;

use App\Models\Chatbot\ChatbotMessage;

class ChatbotSessionService
{
    /** @var array<int, string> */
    private const CRISIS_PHRASES = [
        'bunuh diri',
        'ingin mati',
        'menyakiti diri',
        'self harm',
        'akhiri hidup',
    ];

    /**
     * Bentuk judul sesi chatbot dari pesan pertama (maksimal 48 karakter).
     */
    public function buildSessionTitle(string $firstMessage, int $maxLength = 48): string
    {
        $cleaned = preg_replace('/\s+/', ' ', trim($firstMessage)) ?? '';
        if ($cleaned === '') {
            return 'Percakapan baru';
        }

        if (mb_strlen($cleaned) <= $maxLength) {
            return $cleaned;
        }

        return rtrim(mb_substr($cleaned, 0, $maxLength)) . '...';
    }

    /**
     * Konversi nilai kolom pengirim database menjadi label frontend ('bot' / 'user').
     */
    public function resolveSenderLabel(?string $pengirim): string
    {
        return $pengirim === 'assistant' ? 'bot' : 'user';
    }

    /**
     * Susun riwayat percakapan untuk dikirim ke Gemini API (maksimal $maxMessages pesan).
     *
     * @param  iterable<int, ChatbotMessage|array{pengirim?: string, role?: string, text?: string}>  $messages
     * @return array<int, array{role: string, text: string}>
     */
    public function prepareConversationHistory(iterable $messages, int $maxMessages = 20): array
    {
        $history = [];

        foreach ($messages as $message) {
            if ($message instanceof ChatbotMessage) {
                $sender = $message->pengirim;
                $text = trim($message->decrypted_message);
            } else {
                $sender = $message['pengirim'] ?? $message['role'] ?? 'user';
                $text = trim((string) ($message['text'] ?? ''));
            }

            if ($text === '') {
                continue;
            }

            $history[] = [
                'role' => ($sender === 'assistant' || $sender === 'model') ? 'model' : 'user',
                'text' => $text,
            ];
        }

        if ($maxMessages > 0 && count($history) > $maxMessages) {
            return array_slice($history, -$maxMessages);
        }

        return $history;
    }

    /**
     * Deteksi indikasi krisis pada pesan user agar dapat ditangani secara empatik.
     */
    public function detectCrisisMessage(string $message): bool
    {
        $lower = mb_strtolower(trim($message));
        if ($lower === '') {
            return false;
        }

        foreach (self::CRISIS_PHRASES as $phrase) {
            if (str_contains($lower, $phrase)) {
                return true;
            }
        }

        return false;
    }

    /**
     * Ambil pesan terakhir dari assistant dalam daftar pesan, atau null bila belum ada.
     *
     * @param  array<int, array<string, mixed>>  $messages
     * @return array<string, mixed>|null
     */
    public function findLastAssistantMessage(array $messages): ?array
    {
        for ($i = count($messages) - 1; $i >= 0; $i--) {
            $item = $messages[$i];
            $sender = $item['pengirim'] ?? $item['sender'] ?? null;
            if ($sender === 'assistant' || $sender === 'bot') {
                return $item;
            }
        }

        return null;
    }
}
