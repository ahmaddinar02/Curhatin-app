<?php

namespace App\Http\Controllers;

use App\Models\ForumComment;
use App\Models\ForumLike;
use App\Models\ForumPost;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class ForumController extends Controller
{
    private function resolveUserId(Request $request): int
    {
        /** @var User|null $user */
        $user = $request->user('sanctum');

        return (int) ($user?->id_user ?? $request->input('user_id') ?? 2);
    }

    private function formatPost(ForumPost $post, int $currentUserId): array
    {
        $isAnon = (bool) $post->anonim;
        $authorName = $isAnon
            ? 'Anonim'
            : ($post->user?->nama ?? 'Pengguna Curhatin');

        $likeCount = $post->likes_count ?? $post->likes()->count();
        $commentCount = $post->comments_count ?? $post->comments()->count();
        $isLiked = $post->likes->contains('id_user', $currentUserId);

        return [
            'id'            => (string) $post->id_postingan,
            'user_id'       => (string) $post->id_user,
            'user_name'     => $authorName,
            'user_avatar'   => 'https://i.pravatar.cc/150?u=' . $post->id_user,
            'title'         => $post->judul,
            'content'       => $post->isi,
            'category'      => 'Curhat',
            'is_anonymous'  => $isAnon,
            'like_count'    => (int) $likeCount,
            'comment_count' => (int) $commentCount,
            'is_liked'      => $isLiked,
            'created_at'    => $post->tanggal?->toIso8601String() ?? now()->toIso8601String(),
        ];
    }

    private function formatComment(ForumComment $comment): array
    {
        $isAnon = (bool) $comment->anonim;
        $authorName = $isAnon
            ? 'Anonim'
            : ($comment->user?->nama ?? 'Pengguna Curhatin');

        return [
            'id'            => (string) $comment->id_komentar,
            'discussion_id' => (string) $comment->id_postingan,
            'user_id'       => (string) $comment->id_user,
            'user_name'     => $authorName,
            'user_avatar'   => 'https://i.pravatar.cc/150?u=' . $comment->id_user,
            'content'       => $comment->isi,
            'is_anonymous'  => $isAnon,
            'like_count'    => 0,
            'is_liked'      => false,
            'replies'       => [],
            'created_at'    => $comment->tanggal?->toIso8601String() ?? now()->toIso8601String(),
        ];
    }

    /**
     * Ambil semua postingan ruang diskusi yang aktif (terbaru di atas).
     */
    public function index(Request $request): JsonResponse
    {
        $currentUserId = $this->resolveUserId($request);

        $posts = ForumPost::with(['user', 'likes'])
            ->withCount(['likes', 'comments'])
            ->where('status', 'aktif')
            ->orderBy('tanggal', 'desc')
            ->orderBy('id_postingan', 'desc')
            ->get()
            ->map(fn (ForumPost $post) => $this->formatPost($post, $currentUserId));

        return response()->json([
            'status' => 'success',
            'data'   => $posts,
        ]);
    }

    /**
     * Ambil detail 1 postingan beserta komentarnya.
     */
    public function show(Request $request, int $id): JsonResponse
    {
        $currentUserId = $this->resolveUserId($request);

        $post = ForumPost::with(['user', 'likes', 'comments.user'])
            ->withCount(['likes', 'comments'])
            ->where('status', 'aktif')
            ->find($id);

        if (!$post) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Diskusi tidak ditemukan.',
            ], 404);
        }

        $data = $this->formatPost($post, $currentUserId);
        $data['comments'] = $post->comments
            ->sortByDesc('tanggal')
            ->values()
            ->map(fn (ForumComment $c) => $this->formatComment($c));

        return response()->json([
            'status' => 'success',
            'data'   => $data,
        ]);
    }

    /**
     * Buat postingan diskusi baru.
     */
    public function store(Request $request): JsonResponse
    {
        $content = trim((string) ($request->input('content') ?? $request->input('isi') ?? ''));
        if ($content === '') {
            return response()->json([
                'status'  => 'error',
                'message' => 'Isi diskusi tidak boleh kosong.',
            ], 422);
        }

        $title = trim((string) ($request->input('title') ?? $request->input('judul') ?? ''));
        if ($title === '') {
            $title = Str::limit($content, 60, '...');
        }

        $userId = $this->resolveUserId($request);
        $isAnon = (bool) ($request->input('is_anonymous') ?? $request->input('anonim') ?? false);

        $post = ForumPost::create([
            'id_user' => $userId,
            'judul'   => $title,
            'isi'     => $content,
            'anonim'  => $isAnon,
            'status'  => 'aktif',
            'tanggal' => now(),
        ]);

        $post->load(['user', 'likes']);
        $post->loadCount(['likes', 'comments']);

        return response()->json([
            'status'  => 'success',
            'message' => 'Diskusi berhasil dipublikasikan.',
            'data'    => $this->formatPost($post, $userId),
        ], 201);
    }

    /**
     * Hapus postingan diskusi (soft delete via status = dihapus).
     */
    public function destroy(Request $request, int $id): JsonResponse
    {
        $post = ForumPost::where('status', 'aktif')->find($id);

        if (!$post) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Diskusi tidak ditemukan.',
            ], 404);
        }

        $post->status = 'dihapus';
        $post->save();

        return response()->json([
            'status'  => 'success',
            'message' => 'Diskusi berhasil dihapus.',
        ]);
    }

    /**
     * Toggle like / unlike pada postingan diskusi.
     */
    public function toggleLike(Request $request, int $id): JsonResponse
    {
        $post = ForumPost::where('status', 'aktif')->find($id);

        if (!$post) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Diskusi tidak ditemukan.',
            ], 404);
        }

        $userId = $this->resolveUserId($request);

        $existing = ForumLike::where('id_user', $userId)
            ->where('id_postingan', $id)
            ->first();

        if ($existing) {
            $existing->delete();
            $isLiked = false;
        } else {
            ForumLike::create([
                'id_user'      => $userId,
                'id_postingan' => $id,
                'created_at'   => now(),
            ]);
            $isLiked = true;
        }

        $likeCount = ForumLike::where('id_postingan', $id)->count();

        return response()->json([
            'status' => 'success',
            'data'   => [
                'id'         => (string) $id,
                'is_liked'   => $isLiked,
                'like_count' => $likeCount,
            ],
        ]);
    }

    /**
     * Ambil daftar komentar aktif untuk postingan tertentu.
     */
    public function comments(int $id): JsonResponse
    {
        $post = ForumPost::where('status', 'aktif')->find($id);

        if (!$post) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Diskusi tidak ditemukan.',
            ], 404);
        }

        $comments = ForumComment::with('user')
            ->where('id_postingan', $id)
            ->where('status', 'aktif')
            ->orderBy('tanggal', 'desc')
            ->orderBy('id_komentar', 'desc')
            ->get()
            ->map(fn (ForumComment $c) => $this->formatComment($c));

        return response()->json([
            'status' => 'success',
            'data'   => $comments,
        ]);
    }

    /**
     * Tambahkan komentar baru pada postingan diskusi.
     */
    public function storeComment(Request $request, int $id): JsonResponse
    {
        $post = ForumPost::where('status', 'aktif')->find($id);

        if (!$post) {
            return response()->json([
                'status'  => 'error',
                'message' => 'Diskusi tidak ditemukan.',
            ], 404);
        }

        $content = trim((string) ($request->input('content') ?? $request->input('isi') ?? ''));
        if ($content === '') {
            return response()->json([
                'status'  => 'error',
                'message' => 'Isi komentar tidak boleh kosong.',
            ], 422);
        }

        $userId = $this->resolveUserId($request);
        $isAnon = (bool) ($request->input('is_anonymous') ?? $request->input('anonim') ?? false);

        $comment = ForumComment::create([
            'id_postingan' => $id,
            'id_user'      => $userId,
            'isi'          => $content,
            'anonim'       => $isAnon,
            'status'       => 'aktif',
            'tanggal'      => now(),
        ]);

        $comment->load('user');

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
}
