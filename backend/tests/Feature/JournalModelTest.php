<?php

namespace Tests\Feature;

use App\Models\Journal;
use App\Models\User;
use Tests\Concerns\SetsUpCurhatinDatabase;
use Tests\TestCase;

class JournalModelTest extends TestCase
{
    use SetsUpCurhatinDatabase;

    private User $owner;

    protected function setUp(): void
    {
        parent::setUp();
        $this->setUpCurhatinSchema();

        $this->owner = User::create([
            'nama'       => 'Raka Pratama',
            'email'      => 'raka@curhatin.test',
            'no_telepon' => '+6281100000003',
            'role'       => 'user',
            'status'     => 'aktif',
        ]);
    }

    public function test_journal_model_crud_and_user_relationship(): void
    {
        // Create
        $journal = Journal::create([
            'id_user'              => $this->owner->id_user,
            'judul_encrypted'      => 'Hari yang Tenang',
            'isi_jurnal_encrypted' => 'Hari ini saya bisa menyelesaikan pekerjaan tepat waktu.',
            'jenis'                => 'permanen',
            'status'               => 'aktif',
            'tanggal'              => '2026-12-28',
        ]);

        $this->assertDatabaseHas('jurnal', [
            'id_jurnal'       => $journal->id_jurnal,
            'id_user'         => $this->owner->id_user,
            'judul_encrypted' => 'Hari yang Tenang',
            'status'          => 'aktif',
        ]);
        $this->assertDatabaseCount('jurnal', 1);

        // Read & Accessors + Relationship
        $found = Journal::with('user')->find($journal->id_jurnal);
        $this->assertNotNull($found);
        $this->assertEquals('Hari yang Tenang', $found->title);
        $this->assertEquals('Hari ini saya bisa menyelesaikan pekerjaan tepat waktu.', $found->content);
        $this->assertEquals('Raka Pratama', $found->user->nama);

        // Update (termasuk soft-delete ke sampah & restore)
        $found->update([
            'judul_encrypted' => 'Hari yang Sangat Tenang',
            'status'          => 'sampah',
            'deleted_at'      => now(),
            'purge_at'        => now()->addDays(30),
        ]);

        $this->assertDatabaseHas('jurnal', [
            'id_jurnal'       => $journal->id_jurnal,
            'judul_encrypted' => 'Hari yang Sangat Tenang',
            'status'          => 'sampah',
        ]);

        // Delete permanently
        $found->delete();

        $this->assertDatabaseMissing('jurnal', [
            'id_jurnal' => $journal->id_jurnal,
        ]);
        $this->assertDatabaseCount('jurnal', 0);
    }
}
