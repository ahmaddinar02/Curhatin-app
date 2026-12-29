<?php

namespace Tests\Feature;

use App\Models\Journal;
use App\Models\User;
use Tests\Concerns\SetsUpCurhatinDatabase;
use Tests\TestCase;

class JournalControllerTest extends TestCase
{
    use SetsUpCurhatinDatabase;

    private User $user;

    protected function setUp(): void
    {
        parent::setUp();
        $this->setUpCurhatinSchema();

        $this->user = User::create([
            'nama'       => 'Nadia Putri',
            'email'      => 'nadia@curhatin.test',
            'no_telepon' => '+6281100000002',
            'role'       => 'user',
            'status'     => 'aktif',
        ]);
    }

    public function test_get_all_journals_and_trash_list(): void
    {
        Journal::create([
            'id_user'              => $this->user->id_user,
            'judul_encrypted'      => 'DEMO_ONLY_NOT_ENCRYPTED: Jurnal Aktif 1',
            'isi_jurnal_encrypted' => 'DEMO_ONLY_NOT_ENCRYPTED: Isi jurnal aktif pertama.',
            'jenis'                => 'permanen',
            'status'               => 'aktif',
            'tanggal'              => '2026-12-27',
        ]);

        Journal::create([
            'id_user'              => $this->user->id_user,
            'judul_encrypted'      => 'DEMO_ONLY_NOT_ENCRYPTED: Jurnal Aktif 2',
            'isi_jurnal_encrypted' => 'DEMO_ONLY_NOT_ENCRYPTED: Isi jurnal aktif kedua.',
            'jenis'                => 'permanen',
            'status'               => 'aktif',
            'tanggal'              => '2026-12-28',
        ]);

        Journal::create([
            'id_user'              => $this->user->id_user,
            'judul_encrypted'      => 'Jurnal di Sampah',
            'isi_jurnal_encrypted' => 'Isi jurnal sampah.',
            'jenis'                => 'sementara',
            'status'               => 'sampah',
            'tanggal'              => '2026-12-25',
            'deleted_at'           => now()->subDays(5),
        ]);

        $response = $this->getJson('/api/journals?user_id=' . $this->user->id_user);

        $response->assertStatus(200)
            ->assertOK()
            ->assertJsonCount(2, 'data')
            ->assertJson([
                'status'      => 'success',
                'trash_count' => 1,
            ]);

        $trashResponse = $this->getJson('/api/journals/trash?user_id=' . $this->user->id_user);
        $trashResponse->assertOK()
            ->assertJsonCount(1, 'data')
            ->assertJson([
                'status' => 'success',
                'data'   => [
                    [
                        'title'  => 'Jurnal di Sampah',
                        'status' => 'sampah',
                    ],
                ],
            ]);
    }

    public function test_get_journal_detail_by_id_and_not_found(): void
    {
        $journal = Journal::create([
            'id_user'              => $this->user->id_user,
            'judul_encrypted'      => 'DEMO_ONLY_NOT_ENCRYPTED: Refleksi Pagi',
            'isi_jurnal_encrypted' => 'DEMO_ONLY_NOT_ENCRYPTED: Saya merasa lebih tenang pagi ini.',
            'jenis'                => 'permanen',
            'status'               => 'aktif',
            'tanggal'              => '2026-12-28',
        ]);

        $response = $this->getJson('/api/journals/' . $journal->id_jurnal);
        $response->assertOK()
            ->assertJson([
                'status' => 'success',
                'data'   => [
                    'id'         => (string) $journal->id_jurnal,
                    'title'      => 'Refleksi Pagi',
                    'content'    => 'Saya merasa lebih tenang pagi ini.',
                    'word_count' => 6,
                ],
            ]);

        $notFound = $this->getJson('/api/journals/999999');
        $notFound->assertNotFound()
            ->assertJson([
                'status'  => 'error',
                'message' => 'Jurnal tidak ditemukan.',
            ]);
    }

    public function test_create_journal_success_and_validation_error(): void
    {
        $invalidResponse = $this->postJson('/api/journals', [
            'user_id' => $this->user->id_user,
        ]);
        $invalidResponse->assertStatus(422)
            ->assertJsonValidationErrors(['title', 'content']);

        $this->assertDatabaseCount('jurnal', 0);

        $createResponse = $this->postJson('/api/journals', [
            'user_id' => $this->user->id_user,
            'title'   => 'Catatan Baru',
            'content' => 'Hari ini berjalan lancar dan penuh syukur.',
        ]);

        $createResponse->assertCreated()
            ->assertJson([
                'status'  => 'success',
                'message' => 'Jurnal berhasil disimpan.',
                'data'    => [
                    'title'   => 'Catatan Baru',
                    'content' => 'Hari ini berjalan lancar dan penuh syukur.',
                ],
            ]);

        $this->assertDatabaseHas('jurnal', [
            'id_user'         => $this->user->id_user,
            'judul_encrypted' => 'Catatan Baru',
            'status'          => 'aktif',
        ]);
        $this->assertDatabaseCount('jurnal', 1);
    }

    public function test_update_journal_success_validation_and_not_found(): void
    {
        $journal = Journal::create([
            'id_user'              => $this->user->id_user,
            'judul_encrypted'      => 'Judul Awal',
            'isi_jurnal_encrypted' => 'Isi awal',
            'jenis'                => 'permanen',
            'status'               => 'aktif',
            'tanggal'              => '2026-12-28',
        ]);

        $invalidUpdate = $this->putJson('/api/journals/' . $journal->id_jurnal, [
            'title' => '',
        ]);
        $invalidUpdate->assertStatus(422)
            ->assertJsonValidationErrors(['title']);

        $updateResponse = $this->putJson('/api/journals/' . $journal->id_jurnal, [
            'title'   => 'Judul Diperbarui',
            'content' => 'Isi jurnal telah diperbarui.',
        ]);

        $updateResponse->assertOK()
            ->assertJson([
                'status'  => 'success',
                'message' => 'Jurnal berhasil diperbarui.',
                'data'    => [
                    'id'      => (string) $journal->id_jurnal,
                    'title'   => 'Judul Diperbarui',
                    'content' => 'Isi jurnal telah diperbarui.',
                ],
            ]);

        $this->assertDatabaseHas('jurnal', [
            'id_jurnal'            => $journal->id_jurnal,
            'judul_encrypted'      => 'Judul Diperbarui',
            'isi_jurnal_encrypted' => 'Isi jurnal telah diperbarui.',
        ]);

        $notFound = $this->putJson('/api/journals/999999', [
            'title' => 'Tidak Ada',
        ]);
        $notFound->assertNotFound();
    }

    public function test_soft_delete_restore_and_permanent_delete_journal(): void
    {
        $journal = Journal::create([
            'id_user'              => $this->user->id_user,
            'judul_encrypted'      => 'Jurnal Sementara',
            'isi_jurnal_encrypted' => 'Isi jurnal sementara',
            'jenis'                => 'permanen',
            'status'               => 'aktif',
            'tanggal'              => '2026-12-28',
        ]);

        // Soft delete ke kotak sampah
        $trashRes = $this->deleteJson('/api/journals/' . $journal->id_jurnal);
        $trashRes->assertOK()
            ->assertJson([
                'status'  => 'success',
                'message' => 'Jurnal berhasil dipindahkan ke kotak sampah.',
            ]);

        $this->assertDatabaseHas('jurnal', [
            'id_jurnal' => $journal->id_jurnal,
            'status'    => 'sampah',
        ]);

        // Restore dari kotak sampah
        $restoreRes = $this->postJson('/api/journals/' . $journal->id_jurnal . '/restore');
        $restoreRes->assertOK()
            ->assertJson([
                'status'  => 'success',
                'message' => 'Jurnal berhasil dipulihkan.',
            ]);

        $this->assertDatabaseHas('jurnal', [
            'id_jurnal' => $journal->id_jurnal,
            'status'    => 'aktif',
        ]);

        // Permanent delete
        $forceRes = $this->deleteJson('/api/journals/' . $journal->id_jurnal . '/permanent');
        $forceRes->assertOK()
            ->assertJson([
                'status'  => 'success',
                'message' => 'Jurnal berhasil dihapus permanen.',
            ]);

        $this->assertDatabaseMissing('jurnal', [
            'id_jurnal' => $journal->id_jurnal,
        ]);
        $this->assertDatabaseCount('jurnal', 0);

        $this->deleteJson('/api/journals/999999')->assertNotFound();
        $this->postJson('/api/journals/999999/restore')->assertNotFound();
        $this->deleteJson('/api/journals/999999/permanent')->assertNotFound();
    }
}
