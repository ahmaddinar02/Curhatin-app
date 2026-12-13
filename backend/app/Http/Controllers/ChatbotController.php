<?php

namespace App\Http\Controllers;

use App\Models\ChatbotMessage;
use App\Models\ChatbotSession;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class ChatbotController extends Controller
{
    private function resolveUserId(Request $request): int
    {
        /** @var User|null $user */
        $user = $request->user('sanctum');

        return (int) ($user?->id_user ?? $request->input('user_id') ?? 2);
    }

    private function cleanText(?string $value): string
    {
        return str_replace('DEMO_ONLY_NOT_ENCRYPTED: ', '', $value ?? '');
    }

    private function generateAthenaReply(string $userText): string
    {
        $lower = mb_strtolower($userText);

        if (str_contains($lower, 'cemas') || str_contains($lower, 'khawatir') || str_contains($lower, 'takut') || str_contains($lower, 'panik')) {
            return 'Wajar kalau kamu merasa cemas saat ini. Coba tarik napas pelan 4 detik, tahan 4 detik, lalu embuskan 4 detik. Bagian mana yang paling membebani pikiranmu?';
        }
        if (str_contains($lower, 'stres') || str_contains($lower, 'lelah') || str_contains($lower, 'capek') || str_contains($lower, 'tugas') || str_contains($lower, 'skripsi')) {
            return 'Kedengarannya kamu sedang membawa beban yang cukup berat. Kamu tidak harus menyelesaikan semuanya sekaligus. Mau pilih satu langkah kecil paling ringan dulu hari ini?';
        }
        if (str_contains($lower, 'sedih') || str_contains($lower, 'nangis') || str_contains($lower, 'kecewa') || str_contains($lower, 'sendiri')) {
            return 'Aku ikut merasakan betapa tidak nyamannya perasaan itu. Terima kasih sudah mau bercerita di sini. Aku siap mendengarkan kalau kamu ingin mencurahkan lebih banyak lagi.';
        }
        if (str_contains($lower, 'tidur') || str_contains($lower, 'insomnia') || str_contains($lower, 'begadang')) {
            return 'Pikiran yang terus berputar memang sering membuat sulit tidur. Kamu bisa coba latihan pernapasan atau mendengarkan suara hujan di Pojok Relaksasi sebelum beristirahat.';
        }

        return 'Terima kasih sudah berbagi ceritamu dengan Athena. Aku mendengarkanmu tanpa menghakimi. Ceritakan lebih lanjut apa yang paling ingin kamu rasakan lega hari ini?';
    }

    private function formatSession(ChatbotSession $session): array
    {
        return [
            'id'         => (string) $session->id_sesi,
            'user_id'    => (int) $session->id_user,
            'title'      => $this->cleanText($session->judul_sesi_encrypted) ?: 'Percakapan baru',
            'status'     => $session->status,
            'updated_at' => $session->waktu_terakhir?->toIso8601String() ?? now()->toIso8601String(),
            'messages'   => $session->messages->map(fn (ChatbotMessage $m) => [
                'id'        => (string) $m->id_pesan,
                'sender'    => $m->pengirim === 'user' ? 'user' : 'bot',
                'text'      => $this->cleanText($m->pesan_encrypted),
                'timestamp' => $m->waktu_kirim?->toIso8601String() ?? now()->toIso8601String(),
            ])->values(),
        ];
    }

    /**
     * Ambil daftar sesi percakapan chatbot user.
     */
    public function index(Request $request): JsonResponse
    {
        $userId = $this->resolveUserId($request);

        $sessions = ChatbotSession::with('messages')
            ->where('id_user', $userId)
            ->where('status', '!=', 'dihapus')
            ->orderBy('waktu_terakhir', 'desc')
            ->orderBy('id_sesi', 'desc')
            ->limit(15)
            ->get()
            ->map(fn (ChatbotSession $s) => $this->formatSession($s));

        return response()->json([
            'status' => 'success',
            'data'   => $sessions,
        ]);
    }

    /**
     * Kirim pesan ke Athena dan simpan sesi + balasan ke database.
     */
    public function sendMessage(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'message'    => 'required|string|max:5000',
            'session_id' => 'nullable|integer',
            'bot_reply'  => 'nullable|string|max:5000',
        ]);

        $userId = $this->resolveUserId($request);
        $userText = trim($validated['message']);
        $now = now();

        $session = null;
        if (!empty($validated['session_id'])) {
            $session = ChatbotSession::where('id_user', $userId)
                ->where('status', '!=', 'dihapus')
                ->find($validated['session_id']);
        }

        if (!$session) {
            $session = ChatbotSession::create([
                'id_user'              => $userId,
                'judul_sesi_encrypted' => Str::limit(str_replace("\n", ' ', $userText), 40, '...'),
                'waktu_mulai'          => $now,
                'waktu_terakhir'       => $now,
                'status'               => 'aktif',
            ]);
        } else {
            $session->waktu_terakhir = $now;
            $session->save();
        }

        $userMessage = ChatbotMessage::create([
            'id_sesi'         => $session->id_sesi,
            'pengirim'        => 'user',
            'pesan_encrypted' => $userText,
            'waktu_kirim'     => $now,
        ]);

        $replyText = !empty($validated['bot_reply'])
            ? trim($validated['bot_reply'])
            : $this->generateAthenaReply($userText);

        $botMessage = ChatbotMessage::create([
            'id_sesi'         => $session->id_sesi,
            'pengirim'        => 'assistant',
            'pesan_encrypted' => $replyText,
            'waktu_kirim'     => now(),
        ]);

        $session->load('messages');

        return response()->json([
            'status' => 'success',
            'data'   => [
                'session'      => $this->formatSession($session),
                'user_message' => [
                    'id'        => (string) $userMessage->id_pesan,
                    'sender'    => 'user',
                    'text'      => $userMessage->pesan_encrypted,
                    'timestamp' => $userMessage->waktu_kirim?->toIso8601String(),
                ],
                'bot_message'  => [
                    'id'        => (string) $botMessage->id_pesan,
                    'sender'    => 'bot',
                    'text'      => $botMessage->pesan_encrypted,
                    'timestamp' => $botMessage->waktu_kirim?->toIso8601String(),
                ],
            ],
        ], 201);
    }

    /**
     * Hapus sesi percakapan (soft delete status = dihapus).
     */
    public function destroySession(Request $request, int $id): JsonResponse
    {
        $userId = $this->resolveUserId($request);

        $session = ChatbotSession::where('id_user', $userId)
            ->where('status', '!=', 'dihapus')
            ->find($id);

        if (!$session) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Sesi percakapan tidak ditemukan.',
            ], 404);
        }

        $session->status = 'dihapus';
        $session->save();

        return response()->json([
            'status'  => 'success',
            'message' => 'Percakapan berhasil dihapus.',
        ]);
    }
}
