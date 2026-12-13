<?php

namespace App\Http\Controllers;

use App\Models\Mood;
use App\Models\MoodEntry;
use App\Models\User;
use Carbon\Carbon;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class MoodController extends Controller
{
    private function resolveUserId(Request $request): int
    {
        /** @var User|null $user */
        $user = $request->user('sanctum');

        return (int) ($user?->id_user ?? $request->input('user_id') ?? 2);
    }

    private function cleanNote(?string $value): string
    {
        return str_replace('DEMO_ONLY_NOT_ENCRYPTED: ', '', $value ?? '');
    }

    private function formatEntry(MoodEntry $entry): array
    {
        $mood = $entry->mood;

        return [
            'id'         => (string) $entry->id_catatan_mood,
            'user_id'    => (int) $entry->id_user,
            'mood_id'    => (int) $entry->id_mood,
            'score'      => (int) ($mood?->nilai ?? $entry->id_mood),
            'label'      => $mood?->nama_mood ?? 'Biasa Saja',
            'icon'       => $mood?->ikon ?? ('mood_' . $entry->id_mood),
            'date'       => $entry->tanggal?->format('Y-m-d') ?? now()->toDateString(),
            'sumber'     => $entry->sumber,
            'note'       => $this->cleanNote($entry->catatan_encrypted),
            'created_at' => $entry->created_at?->toIso8601String() ?? now()->toIso8601String(),
        ];
    }

    /**
     * Daftar 5 level mood master.
     */
    public function levels(): JsonResponse
    {
        $levels = Mood::orderBy('nilai')->get();

        return response()->json([
            'status' => 'success',
            'data'   => $levels,
        ]);
    }

    /**
     * Ambil daftar catatan mood user (opsional filter start_date, end_date, atau month=YYYY-MM).
     */
    public function index(Request $request): JsonResponse
    {
        $userId = $this->resolveUserId($request);

        $query = MoodEntry::with('mood')
            ->where('id_user', $userId);

        $startDate = $request->query('start_date');
        $endDate = $request->query('end_date');
        $month = $request->query('month');

        if ($month && preg_match('/^\d{4}-\d{2}$/', $month)) {
            $parsed = Carbon::createFromFormat('Y-m', $month);
            $startDate = $parsed->copy()->startOfMonth()->toDateString();
            $endDate = $parsed->copy()->endOfMonth()->toDateString();
        }

        if ($startDate) {
            $query->whereDate('tanggal', '>=', $startDate);
        }
        if ($endDate) {
            $query->whereDate('tanggal', '<=', $endDate);
        }

        $entries = $query->orderBy('tanggal', 'desc')->get();
        $formatted = $entries->map(fn (MoodEntry $entry) => $this->formatEntry($entry));

        $targetDays = 7;
        if ($startDate && $endDate) {
            $start = Carbon::parse($startDate);
            $end = Carbon::parse($endDate);
            $targetDays = max(1, (int) $start->diffInDays($end) + 1);
        } elseif ($entries->count() > 7) {
            $targetDays = 30;
        }

        return response()->json([
            'status' => 'success',
            'data'   => $formatted,
            'stats'  => $this->buildStats($entries, $targetDays),
        ]);
    }

    /**
     * Ambil catatan mood pada tanggal tertentu (YYYY-MM-DD).
     */
    public function show(Request $request, string $date): JsonResponse
    {
        $userId = $this->resolveUserId($request);

        $entry = MoodEntry::with('mood')
            ->where('id_user', $userId)
            ->whereDate('tanggal', $date)
            ->first();

        if (!$entry) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Catatan mood untuk tanggal tersebut tidak ditemukan.',
            ], 404);
        }

        return response()->json([
            'status' => 'success',
            'data'   => $this->formatEntry($entry),
        ]);
    }

    /**
     * Simpan atau perbarui catatan mood harian (maksimal 1 entri per user per tanggal).
     */
    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'date'    => 'nullable|date_format:Y-m-d',
            'score'   => 'required_without:mood_id|integer|min:1|max:5',
            'mood_id' => 'required_without:score|integer|min:1|max:5',
            'note'    => 'nullable|string|max:2000',
            'sumber'  => 'nullable|in:harian,jurnal',
        ]);

        $userId = $this->resolveUserId($request);
        $date = $validated['date'] ?? now()->toDateString();
        $scoreOrId = (int) ($validated['score'] ?? $validated['mood_id']);

        $mood = Mood::where('nilai', $scoreOrId)->first()
            ?? Mood::find($validated['mood_id'] ?? $scoreOrId);

        if (!$mood) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Pilihan mood tidak valid.',
            ], 422);
        }

        $note = isset($validated['note']) ? trim($validated['note']) : '';
        $sumber = $validated['sumber'] ?? 'harian';

        $entry = MoodEntry::updateOrCreate(
            [
                'id_user' => $userId,
                'tanggal' => $date,
            ],
            [
                'id_mood'           => $mood->id_mood,
                'sumber'            => $sumber,
                'catatan_encrypted' => $note !== '' ? $note : null,
                'created_at'        => now(),
            ]
        );

        $entry->load('mood');

        return response()->json([
            'status'  => 'success',
            'message' => 'Catatan mood berhasil disimpan.',
            'data'    => $this->formatEntry($entry),
        ], $entry->wasRecentlyCreated ? 201 : 200);
    }

    /**
     * Hapus catatan mood pada tanggal tertentu (YYYY-MM-DD).
     */
    public function destroy(Request $request, string $date): JsonResponse
    {
        $userId = $this->resolveUserId($request);

        $entry = MoodEntry::where('id_user', $userId)
            ->whereDate('tanggal', $date)
            ->first();

        if (!$entry) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Catatan mood tidak ditemukan.',
            ], 404);
        }

        $entry->delete();

        return response()->json([
            'status'  => 'success',
            'message' => 'Catatan mood berhasil dihapus.',
        ]);
    }

    private function buildStats($entries, int $targetDays): array
    {
        $loggedDays = $entries->count();
        if ($loggedDays === 0) {
            return [
                'logged_days'         => 0,
                'target_days'         => $targetDays,
                'consistency_percent' => 0,
                'average_score'       => 0.0,
                'calm_index_percent'  => 0,
                'positive_percent'    => 0,
                'neutral_percent'     => 0,
                'anxious_percent'     => 0,
                'dominant_score'      => 3,
            ];
        }

        $totalScore = 0;
        $positiveCount = 0;
        $neutralCount = 0;
        $counts = [];

        foreach ($entries as $entry) {
            $score = (int) ($entry->mood?->nilai ?? $entry->id_mood);
            $totalScore += $score;
            $counts[$score] = ($counts[$score] ?? 0) + 1;

            if ($score >= 4) {
                $positiveCount++;
            } elseif ($score === 3) {
                $neutralCount++;
            }
        }

        $dominantScore = 3;
        $maxCount = -1;
        foreach ($counts as $score => $count) {
            if ($count > $maxCount || ($count === $maxCount && $score > $dominantScore)) {
                $maxCount = $count;
                $dominantScore = $score;
            }
        }

        $positivePercent = (int) round(($positiveCount / $loggedDays) * 100);
        $neutralPercent = min(100 - $positivePercent, (int) round(($neutralCount / $loggedDays) * 100));
        $anxiousPercent = max(0, 100 - $positivePercent - $neutralPercent);

        return [
            'logged_days'         => $loggedDays,
            'target_days'         => $targetDays,
            'consistency_percent' => min(100, (int) round(($loggedDays / max(1, $targetDays)) * 100)),
            'average_score'       => round($totalScore / $loggedDays, 2),
            'calm_index_percent'  => min(100, (int) round((($positiveCount + $neutralCount) / $loggedDays) * 100)),
            'positive_percent'    => $positivePercent,
            'neutral_percent'     => $neutralPercent,
            'anxious_percent'     => $anxiousPercent,
            'dominant_score'      => $dominantScore,
        ];
    }
}
