<?php

namespace App\Http\Controllers;

use App\Models\Assessment;
use App\Models\AssessmentResult;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AssessmentController extends Controller
{
    private function resolveUserId(Request $request): int
    {
        /** @var User|null $user */
        $user = $request->user('sanctum');

        return (int) ($user?->id_user ?? $request->input('user_id') ?? 2);
    }

    private function getLevel(int $score, string $category): string
    {
        return match ($category) {
            'depression' => match (true) {
                $score <= 9  => 'Normal',
                $score <= 13 => 'Ringan',
                $score <= 20 => 'Sedang',
                $score <= 27 => 'Parah',
                default      => 'Sangat Parah',
            },
            'anxiety' => match (true) {
                $score <= 7  => 'Normal',
                $score <= 9  => 'Ringan',
                $score <= 14 => 'Sedang',
                $score <= 19 => 'Parah',
                default      => 'Sangat Parah',
            },
            default => match (true) {
                $score <= 14 => 'Normal',
                $score <= 18 => 'Ringan',
                $score <= 25 => 'Sedang',
                $score <= 33 => 'Parah',
                default      => 'Sangat Parah',
            },
        };
    }

    private function formatResult(AssessmentResult $item): array
    {
        $dep = (int) ($item->skor_depresi ?? 0);
        $anx = (int) ($item->skor_kecemasan ?? 0);
        $str = (int) ($item->skor_stres ?? 0);

        $depLevel = $this->getLevel($dep, 'depression');
        $anxLevel = $this->getLevel($anx, 'anxiety');
        $strLevel = $this->getLevel($str, 'stress');

        return [
            'id'               => (string) $item->id_hasil,
            'user_id'          => (int) $item->id_user,
            'assessment_id'    => (int) $item->id_asesmen,
            'title'            => $item->assessment?->judul ?? 'Asesmen Mandiri DASS-21',
            'depression_score' => $dep,
            'anxiety_score'    => $anx,
            'stress_score'     => $str,
            'total_score'      => (int) ($item->skor_total ?? ($dep + $anx + $str)),
            'depression_level' => $depLevel,
            'anxiety_level'    => $anxLevel,
            'stress_level'     => $strLevel,
            'summary'          => $item->interpretasi ?: "Depresi: $depLevel • Cemas: $anxLevel • Stres: $strLevel",
            'date'             => $item->tanggal?->format('d M Y') ?? now()->format('d M Y'),
            'created_at'       => $item->tanggal?->toIso8601String() ?? now()->toIso8601String(),
        ];
    }

    /**
     * Ambil riwayat hasil asesmen user.
     */
    public function index(Request $request): JsonResponse
    {
        $userId = $this->resolveUserId($request);

        $results = AssessmentResult::with('assessment')
            ->where('id_user', $userId)
            ->orderBy('tanggal', 'desc')
            ->orderBy('id_hasil', 'desc')
            ->get()
            ->map(fn (AssessmentResult $item) => $this->formatResult($item));

        return response()->json([
            'status' => 'success',
            'data'   => $results,
        ]);
    }

    /**
     * Simpan hasil asesmen DASS-21 ke tabel hasil_asesmen.
     */
    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'depression_score' => 'required|integer|min:0|max:42',
            'anxiety_score'    => 'required|integer|min:0|max:42',
            'stress_score'     => 'required|integer|min:0|max:42',
            'assessment_id'    => 'nullable|integer',
            'interpretasi'     => 'nullable|string|max:1000',
        ]);

        $userId = $this->resolveUserId($request);
        $assessment = Assessment::find($validated['assessment_id'] ?? 1) ?? Assessment::first();

        if (!$assessment) {
            $assessment = Assessment::create([
                'judul'     => 'Asesmen Mandiri DASS-21',
                'deskripsi' => 'Instrumen skrining DASS-21',
                'tipe'      => 'awal',
                'status'    => 'aktif',
            ]);
        }

        $dep = (int) $validated['depression_score'];
        $anx = (int) $validated['anxiety_score'];
        $str = (int) $validated['stress_score'];
        $total = $dep + $anx + $str;

        $depLevel = $this->getLevel($dep, 'depression');
        $anxLevel = $this->getLevel($anx, 'anxiety');
        $strLevel = $this->getLevel($str, 'stress');

        $interpretasi = $validated['interpretasi']
            ?? "Depresi: $depLevel ($dep) • Kecemasan: $anxLevel ($anx) • Stres: $strLevel ($str)";

        $result = AssessmentResult::create([
            'id_user'        => $userId,
            'id_asesmen'     => $assessment->id_asesmen,
            'tanggal'        => now(),
            'skor_depresi'   => $dep,
            'skor_kecemasan' => $anx,
            'skor_stres'     => $str,
            'skor_total'     => $total,
            'interpretasi'   => $interpretasi,
        ]);

        $result->load('assessment');

        return response()->json([
            'status'  => 'success',
            'message' => 'Hasil asesmen berhasil disimpan.',
            'data'    => $this->formatResult($result),
        ], 201);
    }
}
