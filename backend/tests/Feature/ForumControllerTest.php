<?php

namespace Tests\Feature;

use App\Models\Forum\ForumPost;
use App\Models\User;
use Tests\Concerns\SetsUpCurhatinDatabase;
use Tests\TestCase;

class ForumControllerTest extends TestCase
{
    use SetsUpCurhatinDatabase;

    private User $activeUser;
    private User $adminUser;

    protected function setUp(): void
    {
        parent::setUp();
        $this->setUpCurhatinSchema();

        $this->activeUser = User::create([
            'nama'       => 'Nadia Putri',
            'email'      => 'nadia@curhatin.test',
            'no_telepon' => '+6281100000002',
            'role'       => 'user',
            'status'     => 'aktif',
        ]);

        $this->adminUser = User::create([
            'nama'   => 'Admin Curhatin',
            'email'  => 'admin@curhatin.test',
            'role'   => 'admin',
            'status' => 'aktif',
        ]);
    }

    public function test_list_and_create_forum_posts_with_validation(): void
    {
        $invalidRes = $this->postJson('/api/forum/posts?user_id=' . $this->activeUser->id_user, [
            'judul' => 'Tanpa Isi',
        ]);
        $invalidRes->assertStatus(422)
            ->assertJsonValidationErrors(['isi']);

        $createRes = $this->postJson('/api/forum/posts', [
            'user_id' => $this->activeUser->id_user,
            'judul'   => 'Berbagi Cerita',
            'isi'     => 'Hari ini belajar mengatur waktu istirahat.',
            'anonim'  => true,
        ]);

        $createRes->assertCreated()
            ->assertJson([
                'status'  => 'success',
                'message' => 'Postingan forum berhasil dibuat.',
                'data'    => [
                    'user_name' => 'Anonim',
                    'judul'     => 'Berbagi Cerita',
                    'anonim'    => true,
                ],
            ]);

        $this->assertDatabaseHas('forum_postingan', [
            'id_user' => $this->activeUser->id_user,
            'judul'   => 'Berbagi Cerita',
            'anonim'  => 1,
            'status'  => 'aktif',
        ]);
        $this->assertDatabaseCount('forum_postingan', 1);

        $listRes = $this->getJson('/api/forum/posts?user_id=' . $this->activeUser->id_user);
        $listRes->assertStatus(200)
            ->assertOK()
            ->assertJsonCount(1, 'data')
            ->assertJson([
                'status'       => 'success',
                'current_user' => [
                    'id'   => $this->activeUser->id_user,
                    'role' => 'user',
                ],
            ]);
    }

    public function test_toggle_like_and_comments_on_forum_post(): void
    {
        $post = ForumPost::create([
            'id_user' => $this->activeUser->id_user,
            'judul'   => 'Topik Diskusi',
            'isi'     => 'Bagaimana cara kalian menjaga fokus?',
            'anonim'  => false,
            'status'  => 'aktif',
            'tanggal' => now(),
        ]);

        // Like
        $likeRes = $this->postJson("/api/forum/posts/{$post->id_postingan}/like", [
            'user_id' => $this->activeUser->id_user,
        ]);
        $likeRes->assertOK()
            ->assertJson([
                'status' => 'success',
                'data'   => [
                    'id_postingan' => (string) $post->id_postingan,
                    'is_liked'     => true,
                    'like_count'   => 1,
                ],
            ]);

        $this->assertDatabaseHas('forum_like', [
            'id_user'      => $this->activeUser->id_user,
            'id_postingan' => $post->id_postingan,
        ]);

        // Unlike
        $unlikeRes = $this->postJson("/api/forum/posts/{$post->id_postingan}/like", [
            'user_id' => $this->activeUser->id_user,
        ]);
        $unlikeRes->assertOK()
            ->assertJson([
                'data' => [
                    'is_liked'   => false,
                    'like_count' => 0,
                ],
            ]);

        $this->assertDatabaseMissing('forum_like', [
            'id_user'      => $this->activeUser->id_user,
            'id_postingan' => $post->id_postingan,
        ]);

        // Validasi komentar kosong
        $this->postJson("/api/forum/posts/{$post->id_postingan}/comments", [
            'user_id' => $this->activeUser->id_user,
        ])->assertStatus(422)
            ->assertJsonValidationErrors(['isi']);

        // Kirim komentar
        $commentRes = $this->postJson("/api/forum/posts/{$post->id_postingan}/comments", [
            'user_id' => $this->activeUser->id_user,
            'isi'     => 'Coba teknik pomodoro ya!',
            'anonim'  => false,
        ]);
        $commentRes->assertCreated()
            ->assertJson([
                'status'        => 'success',
                'comment_count' => 1,
                'data'          => [
                    'user_name' => 'Nadia Putri',
                    'content'   => 'Coba teknik pomodoro ya!',
                ],
            ]);

        $this->assertDatabaseHas('forum_komentar', [
            'id_postingan' => $post->id_postingan,
            'isi'          => 'Coba teknik pomodoro ya!',
        ]);

        // List komentar
        $commentsList = $this->getJson("/api/forum/posts/{$post->id_postingan}/comments?user_id=" . $this->activeUser->id_user);
        $commentsList->assertOK()
            ->assertJsonCount(1, 'data');

        // 404 Not Found
        $this->postJson('/api/forum/posts/999999/like', ['user_id' => $this->activeUser->id_user])->assertNotFound();
        $this->getJson('/api/forum/posts/999999/comments?user_id=' . $this->activeUser->id_user)->assertNotFound();
        $this->postJson('/api/forum/posts/999999/comments', [
            'user_id' => $this->activeUser->id_user,
            'isi'     => 'Tes',
        ])->assertNotFound();
    }

    public function test_forum_middleware_rejects_admin_role_and_unknown_user(): void
    {
        $this->getJson('/api/forum/posts?user_id=' . $this->adminUser->id_user)
            ->assertStatus(403)
            ->assertJson(['status' => 'error']);

        $this->getJson('/api/forum/posts?user_id=999999')
            ->assertNotFound()
            ->assertJson(['status' => 'error']);
    }
}
