<?php

namespace Tests\Feature;

use App\Models\Journal;
use Tests\Concerns\SkemaCurhatin;
use Tests\TestCase;

/** API test controller utama: JournalController. */
class JournalControllerTest extends TestCase
{
    use SkemaCurhatin;

    private int $idUser;

    protected function setUp(): void
    {
        parent::setUp();
        $this->buatSkema();
        $this->idUser = $this->buatUser()->id_user;
    }

    private function buatJurnal(string $judul = 'Catatan'): Journal
    {
        return Journal::create([
            'id_user'              => $this->idUser,
            'judul_encrypted'      => $judul,
            'isi_jurnal_encrypted' => 'Isi catatan',
            'status'               => 'aktif',
            'tanggal'              => now()->toDateString(),
        ]);
    }

    public function test_get_semua_jurnal(): void
    {
        $this->buatJurnal('Satu');
        $this->buatJurnal('Dua');

        $this->getJson("/api/journals?user_id={$this->idUser}")
            ->assertStatus(200)
            ->assertJsonCount(2, 'data');
    }

    public function test_get_detail_jurnal(): void
    {
        $jurnal = $this->buatJurnal();

        $this->getJson("/api/journals/{$jurnal->id_jurnal}")
            ->assertOk()
            ->assertJson(['data' => ['title' => 'Catatan']]);
    }

    public function test_post_membuat_jurnal(): void
    {
        $this->postJson('/api/journals', ['user_id' => $this->idUser, 'title' => 'Baru', 'content' => 'Isi'])
            ->assertCreated()
            ->assertJson(['status' => 'success']);

        $this->assertDatabaseHas('jurnal', ['judul_encrypted' => 'Baru']);
    }

    public function test_put_memperbarui_jurnal(): void
    {
        $jurnal = $this->buatJurnal();

        $this->putJson("/api/journals/{$jurnal->id_jurnal}", ['title' => 'Diubah'])->assertOk();

        $this->assertDatabaseHas('jurnal', ['judul_encrypted' => 'Diubah']);
    }

    public function test_delete_memindahkan_ke_sampah(): void
    {
        $jurnal = $this->buatJurnal();

        $this->deleteJson("/api/journals/{$jurnal->id_jurnal}")->assertOk();

        $this->assertDatabaseHas('jurnal', ['id_jurnal' => $jurnal->id_jurnal, 'status' => 'sampah']);
    }

    public function test_validasi_gagal_jika_data_kosong(): void
    {
        // Laravel memakai 422 (bukan 400) untuk kegagalan validasi
        $this->postJson('/api/journals', [])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['title', 'content']);

        $this->assertDatabaseCount('jurnal', 0);
    }

    public function test_404_jurnal_tidak_ditemukan(): void
    {
        $this->getJson('/api/journals/999')->assertNotFound();
        $this->putJson('/api/journals/999', ['title' => 'x'])->assertNotFound();
        $this->deleteJson('/api/journals/999')->assertNotFound();
    }
}
