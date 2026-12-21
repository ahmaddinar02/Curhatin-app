<?php

namespace App\Http\Controllers;

use App\Models\Relaxation\LikeRelaksasi;
use App\Models\Relaxation\MateriRelaksasi;
use App\Models\Relaxation\PenggunaanRelaksasi;
use App\Models\User;
use Carbon\Carbon;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

class RelaxationController extends Controller
{
    private const DEFAULT_AMBIENT_SOUNDS = [
        'Suara Alam',
        'Hujan Tenang',
        'Angin Hutan',
    ];

    /**
     * Ringkasan 5 fitur Pojok Relaksasi dan statistik penggunaan user aktif.
     */
    public function overview(Request $request): JsonResponse
    {
        $user = $this->resolveActiveUser($request);

        $features = [
            'meditasi'   => 'Meditasi',
            'pernapasan' => 'Pernapasan',
            'musik'      => 'Musik Relaksasi',
            'pustaka'    => 'Ruang Pustaka',
            'cerita'     => 'Ruang Cerita',
        ];

        $counts = [];
        foreach ($features as $key => $label) {
            $counts[$key] = [
                'key'   => $key,
                'label' => $label,
                'total' => MateriRelaksasi::aktif()->forFeature($key)->count(),
            ];
        }

        $completedQuery = PenggunaanRelaksasi::where('id_user', $user->id_user)
            ->where('status', 'selesai');

        $completedSessions = (clone $completedQuery)->count();
        $totalSeconds = (int) (clone $completedQuery)->sum('durasi_penggunaan');

        $recentUsages = PenggunaanRelaksasi::with('materi')
            ->where('id_user', $user->id_user)
            ->orderByDesc('waktu_mulai')
            ->orderByDesc('id_penggunaan')
            ->limit(5)
            ->get()
            ->map(fn (PenggunaanRelaksasi $usage) => $this->formatUsageSession($usage))
            ->values();

        return response()->json([
            'status'       => 'success',
            'current_user' => $this->formatUserSummary($user),
            'stats'        => [
                'streak'             => (int) $user->streak,
                'completed_sessions' => $completedSessions,
                'total_seconds'      => $totalSeconds,
                'total_minutes'      => (int) round($totalSeconds / 60),
                'total_likes'        => LikeRelaksasi::where('id_user', $user->id_user)->count(),
            ],
            'features'       => $counts,
            'ambient_sounds' => self::DEFAULT_AMBIENT_SOUNDS,
            'recent_sessions' => $recentUsages,
        ]);
    }

    /**
     * Ambil daftar materi Pojok Relaksasi (mendukung filter fitur, jenis, kategori, search).
     */
    public function index(Request $request): JsonResponse
    {
        $user = $this->resolveActiveUser($request);
        $fitur = $request->query('fitur');
        $kategori = $request->query('kategori');
        $jenis = $request->query('jenis');
        $search = $request->query('search');

        $materials = $this->fetchMaterials(
            user: $user,
            feature: is_string($fitur) ? $fitur : null,
            category: is_string($kategori) ? $kategori : null,
            jenis: is_string($jenis) ? $jenis : null,
            search: is_string($search) ? $search : null,
            includeBody: filter_var($request->query('include_body', false), FILTER_VALIDATE_BOOL),
        );

        return response()->json([
            'status' => 'success',
            'data'   => $materials,
        ]);
    }

    /**
     * 1. Fitur Meditasi: daftar materi meditasi, opsi durasi, & suara latar.
     */
    public function meditation(Request $request): JsonResponse
    {
        $user = $this->resolveActiveUser($request);
        $materials = $this->fetchMaterials($user, feature: 'meditasi', includeBody: true);

        return response()->json([
            'status'           => 'success',
            'duration_options' => [3, 5, 10],
            'ambient_sounds'   => self::DEFAULT_AMBIENT_SOUNDS,
            'streak'           => (int) $user->streak,
            'data'             => $materials,
        ]);
    }

    /**
     * 2. Fitur Pernapasan: daftar latihan pernapasan beserta tahapan timer.
     */
    public function breathing(Request $request): JsonResponse
    {
        $user = $this->resolveActiveUser($request);
        $materials = $this->fetchMaterials($user, feature: 'pernapasan', includeBody: true);

        return response()->json([
            'status'           => 'success',
            'duration_options' => [1, 3, 5],
            'streak'           => (int) $user->streak,
            'data'             => $materials,
        ]);
    }

    /**
     * 3. Fitur Musik Relaksasi: daftar audio musik beserta filter kategori/genre.
     */
    public function music(Request $request): JsonResponse
    {
        $user = $this->resolveActiveUser($request);
        $kategori = $request->query('kategori');
        $materials = $this->fetchMaterials(
            user: $user,
            feature: 'musik',
            category: is_string($kategori) ? $kategori : null,
        );

        $categories = MateriRelaksasi::aktif()
            ->forFeature('musik')
            ->with('audio')
            ->get()
            ->map(fn (MateriRelaksasi $m) => $m->audio?->kategori_audio ?: $m->kategori)
            ->filter()
            ->unique()
            ->values();

        return response()->json([
            'status'     => 'success',
            'categories' => $categories,
            'data'       => $materials,
        ]);
    }

    /**
     * 4. Fitur Ruang Pustaka: daftar artikel bacaan kesehatan mental & mindfulness.
     */
    public function library(Request $request): JsonResponse
    {
        $user = $this->resolveActiveUser($request);
        $kategori = $request->query('kategori');
        $materials = $this->fetchMaterials(
            user: $user,
            feature: 'pustaka',
            category: is_string($kategori) ? $kategori : null,
            includeBody: true,
        );

        $categories = MateriRelaksasi::aktif()
            ->forFeature('pustaka')
            ->pluck('kategori')
            ->filter()
            ->unique()
            ->values();

        return response()->json([
            'status'     => 'success',
            'categories' => $categories,
            'data'       => $materials,
        ]);
    }

    /**
     * 5. Fitur Ruang Cerita: daftar audio cerita relaksasi.
     */
    public function stories(Request $request): JsonResponse
    {
        $user = $this->resolveActiveUser($request);
        $materials = $this->fetchMaterials($user, feature: 'cerita');

        return response()->json([
            'status' => 'success',
            'data'   => $materials,
        ]);
    }

    /**
     * Ambil detail satu materi Pojok Relaksasi.
     */
    public function show(Request $request, int $id): JsonResponse
    {
        $user = $this->resolveActiveUser($request);

        $material = MateriRelaksasi::with(['audio', 'video', 'timer.tahapan', 'bacaan'])
            ->withCount('likes')
            ->aktif()
            ->where('id_materi', $id)
            ->first();

        if (!$material) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Materi relaksasi tidak ditemukan.',
            ], 404);
        }

        $isLiked = LikeRelaksasi::where('id_user', $user->id_user)
            ->where('id_materi', $material->id_materi)
            ->exists();

        return response()->json([
            'status' => 'success',
            'data'   => $this->formatMaterial($material, $isLiked, true),
        ]);
    }

    /**
     * Toggle favorit/like materi relaksasi pada tabel like_relaksasi.
     */
    public function toggleLike(Request $request, int $id): JsonResponse
    {
        $user = $this->resolveActiveUser($request);

        $material = MateriRelaksasi::aktif()->where('id_materi', $id)->first();
        if (!$material) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Materi relaksasi tidak ditemukan.',
            ], 404);
        }

        $existing = LikeRelaksasi::where('id_user', $user->id_user)
            ->where('id_materi', $id)
            ->first();

        if ($existing) {
            $existing->delete();
            $isLiked = false;
        } else {
            LikeRelaksasi::create([
                'id_user'    => $user->id_user,
                'id_materi'  => $id,
                'created_at' => now(),
            ]);
            $isLiked = true;
        }

        $likeCount = LikeRelaksasi::where('id_materi', $id)->count();

        return response()->json([
            'status' => 'success',
            'data'   => [
                'id_materi'  => (string) $id,
                'is_liked'   => $isLiked,
                'like_count' => $likeCount,
            ],
        ]);
    }

    /**
     * Ambil riwayat penggunaan Pojok Relaksasi milik user aktif.
     */
    public function sessions(Request $request): JsonResponse
    {
        $user = $this->resolveActiveUser($request);
        $limit = max(1, min(50, (int) $request->query('limit', 20)));
        $fitur = $request->query('fitur');

        $query = PenggunaanRelaksasi::with('materi')
            ->where('id_user', $user->id_user)
            ->orderByDesc('waktu_mulai')
            ->orderByDesc('id_penggunaan');

        if (is_string($fitur) && trim($fitur) !== '') {
            $query->whereHas('materi', fn (Builder $q) => $q->forFeature($fitur));
        }

        $sessions = $query->limit($limit)->get();

        $completedQuery = PenggunaanRelaksasi::where('id_user', $user->id_user)
            ->where('status', 'selesai');

        return response()->json([
            'status' => 'success',
            'stats'  => [
                'streak'             => (int) $user->streak,
                'completed_sessions' => (clone $completedQuery)->count(),
                'total_seconds'      => (int) (clone $completedQuery)->sum('durasi_penggunaan'),
            ],
            'data' => $sessions->map(
                fn (PenggunaanRelaksasi $usage) => $this->formatUsageSession($usage)
            )->values(),
        ]);
    }

    /**
     * Catat mulai atau selesai sesi relaksasi ke tabel penggunaan_relaksasi.
     */
    public function startOrLogSession(Request $request): JsonResponse
    {
        $user = $this->resolveActiveUser($request);

        $validated = $request->validate([
            'id_materi'         => 'nullable|integer',
            'fitur'             => 'nullable|string|in:meditasi,meditation,pernapasan,breathing,musik,music,pustaka,reading,library,bacaan,cerita,story,stories',
            'durasi_penggunaan' => 'nullable|integer|min:0|max:86400',
            'status'            => 'nullable|string|in:berlangsung,selesai,dibatalkan',
            'waktu_mulai'       => 'nullable|date',
            'waktu_selesai'     => 'nullable|date',
        ]);

        $material = $this->resolveTargetMaterial(
            $validated['id_materi'] ?? null,
            $validated['fitur'] ?? null,
        );

        if (!$material) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Materi relaksasi tidak ditemukan.',
            ], 404);
        }

        $status = $validated['status'] ?? 'berlangsung';
        $duration = (int) ($validated['durasi_penggunaan'] ?? 0);
        $startedAt = isset($validated['waktu_mulai'])
            ? Carbon::parse($validated['waktu_mulai'])
            : ($status === 'selesai' && $duration > 0 ? now()->subSeconds($duration) : now());

        $endedAt = null;
        if (isset($validated['waktu_selesai'])) {
            $endedAt = Carbon::parse($validated['waktu_selesai']);
        } elseif ($status !== 'berlangsung') {
            $endedAt = now();
        }

        $result = DB::transaction(function () use ($user, $material, $startedAt, $endedAt, $duration, $status) {
            $usage = PenggunaanRelaksasi::create([
                'id_user'           => $user->id_user,
                'id_materi'         => $material->id_materi,
                'waktu_mulai'       => $startedAt,
                'waktu_selesai'     => $endedAt,
                'durasi_penggunaan' => $duration,
                'status'            => $status,
            ]);

            $streak = (int) $user->streak;
            if ($status === 'selesai') {
                $streak = $this->syncUserStreakOnCompletion($user, (int) $usage->id_penggunaan);
            }

            return [$usage, $streak];
        });

        /** @var PenggunaanRelaksasi $usage */
        [$usage, $streak] = $result;
        $usage->setRelation('materi', $material);

        return response()->json([
            'status'  => 'success',
            'message' => 'Sesi relaksasi berhasil dicatat.',
            'streak'  => $streak,
            'data'    => $this->formatUsageSession($usage),
        ], 201);
    }

    /**
     * Perbarui status/durasi sesi relaksasi yang sedang berlangsung.
     */
    public function updateSession(Request $request, int $id): JsonResponse
    {
        $user = $this->resolveActiveUser($request);

        $usage = PenggunaanRelaksasi::with('materi')
            ->where('id_penggunaan', $id)
            ->where('id_user', $user->id_user)
            ->first();

        if (!$usage) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Sesi penggunaan relaksasi tidak ditemukan.',
            ], 404);
        }

        $validated = $request->validate([
            'durasi_penggunaan' => 'nullable|integer|min:0|max:86400',
            'status'            => 'nullable|string|in:berlangsung,selesai,dibatalkan',
            'waktu_selesai'     => 'nullable|date',
        ]);

        $previousStatus = $usage->status;
        $nextStatus = $validated['status'] ?? $usage->status;

        $streak = DB::transaction(function () use ($usage, $validated, $previousStatus, $nextStatus, $user) {
            $updates = [
                'status' => $nextStatus,
            ];

            if (array_key_exists('durasi_penggunaan', $validated)) {
                $updates['durasi_penggunaan'] = (int) $validated['durasi_penggunaan'];
            }

            if (isset($validated['waktu_selesai'])) {
                $updates['waktu_selesai'] = Carbon::parse($validated['waktu_selesai']);
            } elseif ($nextStatus !== 'berlangsung' && $usage->waktu_selesai === null) {
                $updates['waktu_selesai'] = now();
            }

            $usage->update($updates);

            if ($nextStatus === 'selesai' && $previousStatus !== 'selesai') {
                return $this->syncUserStreakOnCompletion($user, (int) $usage->id_penggunaan);
            }

            return (int) $user->streak;
        });

        return response()->json([
            'status'  => 'success',
            'message' => 'Sesi relaksasi berhasil diperbarui.',
            'streak'  => $streak,
            'data'    => $this->formatUsageSession($usage->fresh('materi')),
        ]);
    }

    private function resolveActiveUser(Request $request): User
    {
        /** @var User $user */
        $user = $request->attributes->get('active_user')
            ?? $request->attributes->get('forum_user');

        return $user;
    }

    private function resolveTargetMaterial(?int $materiId, ?string $feature): ?MateriRelaksasi
    {
        if ($materiId !== null) {
            return MateriRelaksasi::aktif()->where('id_materi', $materiId)->first();
        }

        if ($feature !== null && trim($feature) !== '') {
            return MateriRelaksasi::aktif()
                ->forFeature($feature)
                ->orderBy('id_materi')
                ->first();
        }

        return null;
    }

    /**
     * @return Collection<int, array<string, mixed>>
     */
    private function fetchMaterials(
        User $user,
        ?string $feature = null,
        ?string $category = null,
        ?string $jenis = null,
        ?string $search = null,
        bool $includeBody = false,
    ): Collection {
        $query = MateriRelaksasi::with(['audio', 'video', 'timer.tahapan', 'bacaan'])
            ->withCount('likes')
            ->aktif()
            ->orderBy('id_materi');

        if ($feature !== null && trim($feature) !== '') {
            $query->forFeature($feature);
        }

        if ($jenis !== null && trim($jenis) !== '') {
            $query->where('jenis', trim($jenis));
        }

        if ($category !== null && trim($category) !== '' && strcasecmp(trim($category), 'Semua') !== 0) {
            $normalizedCat = strtolower(trim($category));
            $query->where(function (Builder $q) use ($normalizedCat) {
                $q->whereRaw('LOWER(kategori) = ?', [$normalizedCat])
                    ->orWhereHas('audio', fn (Builder $a) => $a->whereRaw('LOWER(kategori_audio) = ?', [$normalizedCat]));
            });
        }

        if ($search !== null && trim($search) !== '') {
            $term = '%' . trim($search) . '%';
            $query->where(function (Builder $q) use ($term) {
                $q->where('judul', 'like', $term)
                    ->orWhere('deskripsi', 'like', $term);
            });
        }

        $materials = $query->get();

        $likedIds = LikeRelaksasi::where('id_user', $user->id_user)
            ->pluck('id_materi')
            ->flip();

        return $materials->map(fn (MateriRelaksasi $material) => $this->formatMaterial(
            $material,
            $likedIds->has($material->id_materi),
            $includeBody,
        ))->values();
    }

    private function formatMaterial(
        MateriRelaksasi $material,
        bool $isLiked,
        bool $includeBody = false,
    ): array {
        $payload = [
            'id'           => (string) $material->id_materi,
            'id_materi'    => (int) $material->id_materi,
            'judul'        => $material->judul,
            'title'        => $material->judul,
            'deskripsi'    => $material->deskripsi ?? '',
            'description'  => $material->deskripsi ?? '',
            'jenis'        => $material->jenis,
            'kategori'     => $material->kategori,
            'category'     => $material->kategori,
            'thumbnail'    => $material->thumbnail,
            'durasi_menit' => (int) ($material->durasi_menit ?? 0),
            'status'       => $material->status,
            'is_liked'     => $isLiked,
            'like_count'   => (int) ($material->likes_count ?? 0),
        ];

        if ($material->audio) {
            $audio = $material->audio;
            $durationSeconds = (int) $audio->durasi_detik;
            $category = $audio->kategori_audio ?: $material->kategori;
            $artist = $audio->artis ?: 'Tim Curhatin';

            $payload['category'] = $category;
            $payload['artist'] = $artist;
            $payload['author'] = $artist;
            $payload['duration_seconds'] = $durationSeconds;
            $payload['duration'] = $audio->tipe_audio === 'cerita' || $material->jenis === 'cerita'
                ? $this->formatAudioDurationHuman($durationSeconds)
                : $this->formatAudioDurationClock($durationSeconds);
            $payload['audio'] = [
                'tipe_audio'     => $audio->tipe_audio,
                'artis'          => $artist,
                'file_audio'     => $audio->file_audio,
                'kategori_audio' => $category,
                'durasi_detik'   => $durationSeconds,
                'loop_audio'     => (bool) $audio->loop_audio,
            ];
        }

        if ($material->video) {
            $video = $material->video;
            $payload['video'] = [
                'file_video'   => $video->file_video,
                'durasi_detik' => (int) $video->durasi_detik,
                'autoplay'     => (bool) $video->autoplay,
            ];
        }

        if ($material->timer) {
            $timer = $material->timer;
            $steps = $timer->tahapan->map(fn ($step) => [
                'id_tahapan'   => (int) $step->id_tahapan,
                'urutan'       => (int) $step->urutan,
                'nama_tahapan' => $step->nama_tahapan,
                'instruksi'    => $step->instruksi ?? '',
                'durasi_detik' => (int) $step->durasi_detik,
                'tipe_animasi' => $step->tipe_animasi,
            ])->values()->all();

            $payload['timer'] = [
                'tipe_timer'         => $timer->tipe_timer,
                'durasi_total_detik' => (int) $timer->durasi_total_detik,
                'jumlah_pengulangan' => (int) $timer->jumlah_pengulangan,
                'suara_panduan'      => $timer->suara_panduan,
                'tahapan'            => $steps,
            ];

            if ($timer->tipe_timer === 'pernapasan') {
                $payload['inhale_seconds'] = $this->findPhaseDuration($steps, ['tarik', 'inhale'], 4);
                $payload['hold_seconds'] = $this->findPhaseDuration($steps, ['tahan', 'hold'], 4);
                $payload['exhale_seconds'] = $this->findPhaseDuration($steps, ['hembus', 'exhale'], 4);
                $payload['rounds'] = (int) $timer->jumlah_pengulangan;
            }
        }

        if ($material->bacaan) {
            $bacaan = $material->bacaan;
            $payload['author'] = $bacaan->penulis ?: 'Tim Curhatin';
            $payload['excerpt'] = $bacaan->ringkasan ?: ($material->deskripsi ?? '');
            $payload['reading_minutes'] = (int) $bacaan->estimasi_baca_menit;
            if ($includeBody) {
                $payload['content'] = $bacaan->konten;
            }
            $payload['bacaan'] = [
                'penulis'             => $payload['author'],
                'ringkasan'           => $payload['excerpt'],
                'estimasi_baca_menit' => (int) $bacaan->estimasi_baca_menit,
                ...($includeBody ? ['konten' => $bacaan->konten] : []),
            ];
        }

        return $payload;
    }

    /**
     * @param array<int, array<string, mixed>> $steps
     * @param array<int, string> $keywords
     */
    private function findPhaseDuration(array $steps, array $keywords, int $default): int
    {
        foreach ($steps as $step) {
            $name = strtolower((string) ($step['nama_tahapan'] ?? ''));
            foreach ($keywords as $keyword) {
                if (str_contains($name, $keyword)) {
                    return max(1, (int) ($step['durasi_detik'] ?? $default));
                }
            }
        }

        return $default;
    }

    private function formatAudioDurationClock(int $seconds): string
    {
        $safe = max(0, $seconds);
        $mins = str_pad((string) intdiv($safe, 60), 2, '0', STR_PAD_LEFT);
        $secs = str_pad((string) ($safe % 60), 2, '0', STR_PAD_LEFT);

        return "$mins:$secs";
    }

    private function formatAudioDurationHuman(int $seconds): string
    {
        $safe = max(0, $seconds);
        $mins = intdiv($safe, 60);
        $secs = $safe % 60;

        return "$mins mnt $secs dtk";
    }

    private function formatUsageSession(PenggunaanRelaksasi $usage): array
    {
        return [
            'id'                => (string) $usage->id_penggunaan,
            'id_penggunaan'     => (int) $usage->id_penggunaan,
            'id_user'           => (int) $usage->id_user,
            'id_materi'         => (int) $usage->id_materi,
            'judul_materi'      => $usage->materi?->judul,
            'jenis_materi'      => $usage->materi?->jenis,
            'kategori_materi'   => $usage->materi?->kategori,
            'waktu_mulai'       => $usage->waktu_mulai?->toIso8601String(),
            'waktu_selesai'     => $usage->waktu_selesai?->toIso8601String(),
            'durasi_penggunaan' => (int) $usage->durasi_penggunaan,
            'status'            => $usage->status,
        ];
    }

    private function formatUserSummary(User $user): array
    {
        return [
            'id'     => $user->id_user,
            'name'   => $user->nama,
            'role'   => $user->role,
            'streak' => (int) $user->streak,
        ];
    }

    private function syncUserStreakOnCompletion(User $user, int $excludeUsageId): int
    {
        $todayStart = now()->startOfDay();
        $yesterdayStart = now()->subDay()->startOfDay();

        $completedToday = PenggunaanRelaksasi::where('id_user', $user->id_user)
            ->where('id_penggunaan', '!=', $excludeUsageId)
            ->where('status', 'selesai')
            ->where('waktu_mulai', '>=', $todayStart)
            ->exists();

        if ($completedToday) {
            return (int) $user->streak;
        }

        $hasAnyPriorCompleted = PenggunaanRelaksasi::where('id_user', $user->id_user)
            ->where('id_penggunaan', '!=', $excludeUsageId)
            ->where('status', 'selesai')
            ->exists();

        $completedYesterday = PenggunaanRelaksasi::where('id_user', $user->id_user)
            ->where('id_penggunaan', '!=', $excludeUsageId)
            ->where('status', 'selesai')
            ->whereBetween('waktu_mulai', [$yesterdayStart, $todayStart->copy()->subSecond()])
            ->exists();

        $currentStreak = (int) $user->streak;
        if ($completedYesterday || !$hasAnyPriorCompleted) {
            $nextStreak = $currentStreak + 1;
        } else {
            $nextStreak = 1;
        }

        $user->update(['streak' => $nextStreak]);

        return $nextStreak;
    }
}
