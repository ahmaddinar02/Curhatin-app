<?php

namespace Tests\Feature;

use Tests\Concerns\SkemaCurhatin;
use Tests\TestCase;

/** Controller selain utama: ForumController. */
class ForumControllerTest extends TestCase
{
    use SkemaCurhatin;

    private int $idUser;

    protected function setUp(): void
    {
        parent::setUp();
        $this->buatSkema();
        $this->idUser = $this->buatUser()->id_user;
    }

    public function test_membuat_dan_menampilkan_postingan(): void
    {
        $this->postJson('/api/forum/posts', ['user_id' => $this->idUser, 'isi' => 'Butuh teman cerita'])
            ->assertCreated();

        $this->getJson("/api/forum/posts?user_id={$this->idUser}")
            ->assertOk()
            ->assertJsonCount(1, 'data');

        $this->assertDatabaseHas('forum_postingan', ['isi' => 'Butuh teman cerita']);
    }

    public function test_validasi_isi_wajib(): void
    {
        $this->postJson('/api/forum/posts', ['user_id' => $this->idUser])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['isi']);
    }

    public function test_like_postingan_tidak_ada(): void
    {
        $this->postJson('/api/forum/posts/999/like', ['user_id' => $this->idUser])
            ->assertNotFound();
    }
}
