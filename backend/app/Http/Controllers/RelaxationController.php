<?php

namespace App\Http\Controllers;

use App\Models\RelaxationLike;
use App\Models\RelaxationMaterial;
use App\Models\RelaxationUsage;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class RelaxationController extends Controller
{
    private function resolveUserId(Request $request): int
    {
        /** @var User|null $user */
        $user = $request->user('sanctum');

        return (int) ($user?->id_user ?? $request->input('user_id') ?? 2);
    }

    /**
     * Ambil daftar materi relaksasi yang aktif.
     */
    public function index(Request $request): JsonResponse
    {
        $userId = $this->resolveUserId($request);

        $likedIds = RelaxationLike::where('id_user', $userId)
            ->pluck('id_materi')
            ->all();

        $materials = RelaxationMaterial::where('status', 'aktif')
            ->orderBy('id_materi')
            ->get()
            ->map(function (RelaxationMaterial $m) use ($likedIds) {
                return [
                    'id'           => (string) $m->id_materi,
                    'title'        => $m->judul,
                    'description'  => $m->deskripsi,
                    'type'         => $m->jenis,
                    'category'     => $m->kategori,
                    'thumbnail'    => $m->thumbnail,
                    'duration_min' => $m->durasi_menit,
                    'is_liked'     => in_array($m->id_materi, $likedIds, true),
                ];
            });

        return response()->json([
            'status' => 'success',
            'data'   => $materials,
        ]);
    }

    /**
     * Catat penggunaan materi / sesi relaksasi user ke penggunaan_relaksasi.
     */
    public function storeUsage(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'material_id'      => 'nullable|integer',
            'duration_seconds' => 'nullable|integer|min:0',
            'status'           => 'nullable|in:berlangsung,selesai,dibatalkan',
        ]);

        $userId = $this->resolveUserId($request);
        $material = RelaxationMaterial::find($validated['material_id'] ?? 1) ?? RelaxationMaterial::first();

        if (!$material) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Materi relaksasi tidak ditemukan.',
            ], 404);
        }

        $duration = (int) ($validated['duration_seconds'] ?? (($material->durasi_menit ?? 3) * 60));
        $status = $validated['status'] ?? 'selesai';
        $now = now();

        $usage = RelaxationUsage::create([
            'id_user'           => $userId,
            'id_materi'         => $material->id_materi,
            'waktu_mulai'       => $now->copy()->subSeconds($duration),
            'waktu_selesai'     => $status === 'selesai' ? $now : null,
            'durasi_penggunaan' => $duration,
            'status'            => $status,
        ]);

        return response()->json([
            'status'  => 'success',
            'message' => 'Aktivitas relaksasi berhasil dicatat.',
            'data'    => [
                'id'               => (string) $usage->id_penggunaan,
                'material_id'      => (int) $usage->id_materi,
                'duration_seconds' => (int) $usage->durasi_penggunaan,
                'status'           => $usage->status,
            ],
        ], 201);
    }

    /**
     * Toggle like pada materi relaksasi.
     */
    public function toggleLike(Request $request, int $id): JsonResponse
    {
        $material = RelaxationMaterial::find($id);
        if (!$material) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Materi relaksasi tidak ditemukan.',
            ], 404);
        }

        $userId = $this->resolveUserId($request);
        $existing = RelaxationLike::where('id_user', $userId)
            ->where('id_materi', $id)
            ->first();

        if ($existing) {
            $existing->delete();
            $isLiked = false;
        } else {
            RelaxationLike::create([
                'id_user'    => $userId,
                'id_materi'  => $id,
                'created_at' => now(),
            ]);
            $isLiked = true;
        }

        return response()->json([
            'status' => 'success',
            'data'   => [
                'material_id' => (string) $id,
                'is_liked'    => $isLiked,
            ],
        ]);
    }
}
