<?php

namespace App\Http\Controllers;

use App\Models\Forum\ForumComment;
use App\Models\Forum\ForumLike;
use App\Models\Forum\ForumPost;
use App\Models\User;
use App\Services\ForumModerationService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ForumController extends Controller
{
    public function __construct(
        private readonly ForumModerationService $forumModeration,
    ) {}
    /**
     * Ambil daftar postingan forum yang aktif beserta jumlah like & komentar.
     */
    public function index(Request $request): JsonResponse
    {
        /** @var User $forumUser */
        $forumUser = $request->attributes->get('forum_user');

        $posts = ForumPost::with('user')
            ->withCount([
                'likes',
                'comments as active_comments_count' => function ($query) {
                    $query->where('status', 'aktif');
                },
            ])
            ->where('status', 'aktif')
            ->orderByDesc('tanggal')
            ->orderByDesc('id_postingan')
            ->get();

        $likedPostIds = ForumLike::where('id_user', $forumUser->id_user)
            ->pluck('id_postingan')
            ->flip();

        $data = $posts->map(function (ForumPost $post) use ($likedPostIds) {
            return $this->formatPost(
                $post,
                (int) ($post->likes_count ?? 0),
                (int) ($post->active_comments_count ?? 0),
                $likedPostIds->has($post->id_postingan),
            );
        })->values();

        return response()->json([
            'status'       => 'success',
            'current_user' => [
                'id'   => $forumUser->id_user,
                'name' => $forumUser->nama,
                'role' => $forumUser->role,
            ],
            'data' => $data,
        ]);
    }

    /**
     * Simpan postingan diskusi baru ke tabel forum_postingan.
     */
    public function store(Request $request): JsonResponse
    {
        /** @var User $forumUser */
        $forumUser = $request->attributes->get('forum_user');

        $validated = $request->validate([
            'isi'    => 'required|string|max:2000',
            'judul'  => 'nullable|string|max:255',
            'anonim' => 'nullable|boolean',
        ]);

        $isi = trim($validated['isi']);
        $judul = $this->forumModeration->resolveTitle($validated['judul'] ?? null, $isi);

        $post = ForumPost::create([
            'id_user' => $forumUser->id_user,
            'judul'   => $judul,
            'isi'     => $isi,
            'anonim'  => (bool) ($validated['anonim'] ?? false),
            'status'  => 'aktif',
            'tanggal' => now(),
        ]);
        $post->setRelation('user', $forumUser);

        return response()->json([
            'status'  => 'success',
            'message' => 'Postingan forum berhasil dibuat.',
            'data'    => $this->formatPost($post, 0, 0, false),
        ], 201);
    }

    /**
     * Toggle like pada postingan forum di tabel forum_like.
     */
    public function toggleLike(Request $request, int $id): JsonResponse
    {
        /** @var User $forumUser */
        $forumUser = $request->attributes->get('forum_user');

        $post = ForumPost::where('id_postingan', $id)
            ->where('status', 'aktif')
            ->first();

        if (!$post) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Postingan forum tidak ditemukan.',
            ], 404);
        }

        $existing = ForumLike::where('id_user', $forumUser->id_user)
            ->where('id_postingan', $id)
            ->first();

        if ($existing) {
            $existing->delete();
            $isLiked = false;
        } else {
            ForumLike::create([
                'id_user'      => $forumUser->id_user,
                'id_postingan' => $id,
                'created_at'   => now(),
            ]);
            $isLiked = true;
        }

        $likeCount = ForumLike::where('id_postingan', $id)->count();

        return response()->json([
            'status' => 'success',
            'data'   => [
                'id_postingan' => (string) $id,
                'is_liked'     => $isLiked,
                'like_count'   => $likeCount,
            ],
        ]);
    }

    /**
     * Ambil daftar komentar aktif untuk satu postingan forum.
     */
    public function comments(Request $request, int $id): JsonResponse
    {
        $post = ForumPost::where('id_postingan', $id)
            ->where('status', 'aktif')
            ->first();

        if (!$post) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Postingan forum tidak ditemukan.',
            ], 404);
        }

        $comments = ForumComment::with('user')
            ->where('id_postingan', $id)
            ->where('status', 'aktif')
            ->orderByDesc('tanggal')
            ->orderByDesc('id_komentar')
            ->get()
            ->map(fn (ForumComment $comment) => $this->formatComment($comment))
            ->values();

        return response()->json([
            'status' => 'success',
            'data'   => $comments,
        ]);
    }

    /**
     * Tambahkan komentar baru pada postingan forum di tabel forum_komentar.
     */
    public function storeComment(Request $request, int $id): JsonResponse
    {
        /** @var User $forumUser */
        $forumUser = $request->attributes->get('forum_user');

        $post = ForumPost::where('id_postingan', $id)
            ->where('status', 'aktif')
            ->first();

        if (!$post) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Postingan forum tidak ditemukan.',
            ], 404);
        }

        $validated = $request->validate([
            'isi'    => 'required|string|max:1000',
            'anonim' => 'nullable|boolean',
        ]);

        $comment = ForumComment::create([
            'id_postingan' => $id,
            'id_user'      => $forumUser->id_user,
            'isi'          => trim($validated['isi']),
            'anonim'       => (bool) ($validated['anonim'] ?? false),
            'status'       => 'aktif',
            'tanggal'      => now(),
        ]);
        $comment->setRelation('user', $forumUser);

        $commentCount = ForumComment::where('id_postingan', $id)
            ->where('status', 'aktif')
            ->count();

        return response()->json([
            'status'        => 'success',
            'message'       => 'Komentar berhasil dikirim.',
            'data'          => $this->formatComment($comment),
            'comment_count' => $commentCount,
        ], 201);
    }

    private function formatPost(
        ForumPost $post,
        int $likeCount,
        int $commentCount,
        bool $isLiked,
    ): array {
        $judul = trim((string) $post->judul);
        $isi = trim((string) $post->isi);
        $content = $this->forumModeration->buildCombinedContent($judul, $isi);

        return [
            'id'            => (string) $post->id_postingan,
            'user_id'       => (string) $post->id_user,
            'user_name'     => $this->forumModeration->resolveDisplayAuthor((bool) $post->anonim, $post->user?->nama),
            'user_avatar'   => $post->user?->foto_profil ?? '',
            'judul'         => $judul,
            'isi'           => $isi,
            'content'       => $content,
            'category'      => 'Curhat',
            'anonim'        => (bool) $post->anonim,
            'like_count'    => $likeCount,
            'comment_count' => $commentCount,
            'is_liked'      => $isLiked,
            'created_at'    => $post->tanggal?->toIso8601String() ?? now()->toIso8601String(),
        ];
    }

    private function formatComment(ForumComment $comment): array
    {
        return [
            'id'            => (string) $comment->id_komentar,
            'discussion_id' => (string) $comment->id_postingan,
            'user_id'       => (string) $comment->id_user,
            'user_name'     => $this->forumModeration->resolveDisplayAuthor((bool) $comment->anonim, $comment->user?->nama),
            'user_avatar'   => $comment->user?->foto_profil ?? '',
            'content'       => $comment->isi,
            'anonim'        => (bool) $comment->anonim,
            'created_at'    => $comment->tanggal?->toIso8601String() ?? now()->toIso8601String(),
        ];
    }
}
