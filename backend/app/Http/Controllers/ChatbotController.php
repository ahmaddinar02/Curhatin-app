<?php

namespace App\Http\Controllers;

use App\Models\Chatbot\ChatbotMessage;
use App\Models\Chatbot\ChatbotSession;
use App\Models\User;
use App\Services\GeminiService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Throwable;

class ChatbotController extends Controller
{
    public function __construct(
        private readonly GeminiService $gemini,
    ) {}

    private function resolveActiveUser(Request $request): User
    {
        /** @var User $user */
        $user = $request->attributes->get('active_user')
            ?? $request->attributes->get('forum_user');

        return $user;
    }

    /**
     * Ambil maksimal 10 riwayat sesi chat terakhir milik user aktif.
     */
    public function index(Request $request): JsonResponse
    {
        $user = $this->resolveActiveUser($request);
        $limit = max(1, min(10, (int) $request->query('limit', 10)));

        $sessions = ChatbotSession::withCount('messages')
            ->where('id_user', $user->id_user)
            ->where('status', '!=', 'dihapus')
            ->orderByDesc('waktu_terakhir')
            ->orderByDesc('id_sesi')
            ->limit($limit)
            ->get();

        return response()->json([
            'status'       => 'success',
            'current_user' => [
                'id'   => $user->id_user,
                'name' => $user->nama,
                'role' => $user->role,
            ],
            'data' => $sessions->map(
                fn (ChatbotSession $session) => $this->formatSession($session)
            )->values(),
        ]);
    }

    /**
     * Ambil seluruh pesan dari sebuah sesi percakapan milik user aktif.
     */
    public function messages(Request $request, int $id): JsonResponse
    {
        $user = $this->resolveActiveUser($request);

        $session = ChatbotSession::where('id_sesi', $id)
            ->where('id_user', $user->id_user)
            ->where('status', '!=', 'dihapus')
            ->first();

        if (!$session) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Sesi percakapan tidak ditemukan.',
            ], 404);
        }

        $messages = ChatbotMessage::where('id_sesi', $session->id_sesi)
            ->orderBy('waktu_kirim')
            ->orderBy('id_pesan')
            ->get();

        return response()->json([
            'status'  => 'success',
            'session' => $this->formatSession($session, $messages->count()),
            'data'    => $messages->map(
                fn (ChatbotMessage $msg) => $this->formatMessage($msg)
            )->values(),
        ]);
    }

    /**
     * Kirim pesan user ke Athena AI, simpan ke database, dan kembalikan balasan Gemini.
     */
    public function sendMessage(Request $request): JsonResponse
    {
        $user = $this->resolveActiveUser($request);

        if (!$request->filled('message') && $request->filled('pesan')) {
            $request->merge(['message' => $request->input('pesan')]);
        }

        $validated = $request->validate([
            'message'    => 'required|string|max:4000',
            'session_id' => 'nullable|integer',
        ]);

        $plainMessage = trim($validated['message']);
        if ($plainMessage === '') {
            return response()->json([
                'status'  => 'error',
                'message' => 'Pesan tidak boleh kosong.',
            ], 422);
        }

        $sessionId = $validated['session_id'] ?? null;

        DB::beginTransaction();
        try {
            if ($sessionId !== null) {
                $session = ChatbotSession::where('id_sesi', $sessionId)
                    ->where('id_user', $user->id_user)
                    ->where('status', '!=', 'dihapus')
                    ->first();

                if (!$session) {
                    DB::rollBack();
                    return response()->json([
                        'status'  => 'error',
                        'message' => 'Sesi percakapan tidak ditemukan.',
                    ], 404);
                }
            } else {
                $now = now();
                $session = ChatbotSession::create([
                    'id_user'              => $user->id_user,
                    'judul_sesi_encrypted' => ChatbotSession::encryptText(
                        $this->buildSessionTitle($plainMessage)
                    ),
                    'waktu_mulai'          => $now,
                    'waktu_terakhir'       => $now,
                    'status'               => 'aktif',
                ]);
            }

            $userMessage = ChatbotMessage::create([
                'id_sesi'         => $session->id_sesi,
                'pengirim'        => 'user',
                'pesan_encrypted' => ChatbotSession::encryptText($plainMessage),
                'waktu_kirim'     => now(),
            ]);

            $recentMessages = ChatbotMessage::where('id_sesi', $session->id_sesi)
                ->orderByDesc('waktu_kirim')
                ->orderByDesc('id_pesan')
                ->limit(20)
                ->get()
                ->reverse()
                ->values();

            $history = $recentMessages->map(function (ChatbotMessage $msg) {
                return [
                    'role' => $msg->pengirim === 'assistant' ? 'model' : 'user',
                    'text' => $msg->decrypted_message,
                ];
            })->all();

            $replyText = $this->gemini->generateReply($history);
            $replyTime = now();

            $botMessage = ChatbotMessage::create([
                'id_sesi'         => $session->id_sesi,
                'pengirim'        => 'assistant',
                'pesan_encrypted' => ChatbotSession::encryptText($replyText),
                'waktu_kirim'     => $replyTime,
            ]);

            $session->update([
                'waktu_terakhir' => $replyTime,
                'status'         => 'aktif',
            ]);

            DB::commit();

            $totalMessages = ChatbotMessage::where('id_sesi', $session->id_sesi)->count();

            return response()->json([
                'status'       => 'success',
                'message'      => 'Balasan Athena berhasil dibuat.',
                'session'      => $this->formatSession($session->fresh(), $totalMessages),
                'user_message' => $this->formatMessage($userMessage),
                'bot_message'  => $this->formatMessage($botMessage),
            ], 201);
        } catch (Throwable $e) {
            DB::rollBack();

            return response()->json([
                'status'  => 'error',
                'message' => 'Maaf, Athena sedang mengalami kendala koneksi AI. Silakan coba sesaat lagi.',
                'detail'  => $e->getMessage(),
            ], 502);
        }
    }

    /**
     * Tandai sesi percakapan sebagai dihapus (soft delete status = 'dihapus').
     */
    public function destroy(Request $request, int $id): JsonResponse
    {
        $user = $this->resolveActiveUser($request);

        $session = ChatbotSession::where('id_sesi', $id)
            ->where('id_user', $user->id_user)
            ->where('status', '!=', 'dihapus')
            ->first();

        if (!$session) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Sesi percakapan tidak ditemukan.',
            ], 404);
        }

        $session->update(['status' => 'dihapus']);

        return response()->json([
            'status'  => 'success',
            'message' => 'Percakapan berhasil dihapus.',
        ]);
    }

    private function buildSessionTitle(string $firstMessage): string
    {
        $cleaned = preg_replace('/\s+/', ' ', trim($firstMessage)) ?? '';
        if (mb_strlen($cleaned) <= 48) {
            return $cleaned;
        }

        return rtrim(mb_substr($cleaned, 0, 48)) . '...';
    }

    private function formatSession(ChatbotSession $session, ?int $messagesCount = null): array
    {
        $title = $session->decrypted_title;
        if ($title === '') {
            $title = 'Percakapan baru';
        }

        return [
            'id'             => (string) $session->id_sesi,
            'title'          => $title,
            'status'         => $session->status,
            'started_at'     => $session->waktu_mulai?->toIso8601String(),
            'updated_at'     => $session->waktu_terakhir?->toIso8601String(),
            'messages_count' => $messagesCount ?? (int) ($session->messages_count ?? 0),
        ];
    }

    private function formatMessage(ChatbotMessage $message): array
    {
        return [
            'id'         => (string) $message->id_pesan,
            'session_id' => (string) $message->id_sesi,
            'sender'     => $message->pengirim === 'assistant' ? 'bot' : 'user',
            'pengirim'   => $message->pengirim,
            'text'       => $message->decrypted_message,
            'timestamp'  => $message->waktu_kirim?->toIso8601String(),
        ];
    }
}
