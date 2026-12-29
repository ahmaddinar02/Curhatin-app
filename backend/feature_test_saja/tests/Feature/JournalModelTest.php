<?php

namespace Tests\Feature;

use App\Models\Journal;
use Tests\Concerns\SkemaCurhatin;
use Tests\TestCase;

/** CRUD model utama: Journal. */
class JournalModelTest extends TestCase
{
    use SkemaCurhatin;

    protected function setUp(): void
    {
        parent::setUp();
        $this->buatSkema();
    }

    private function buatJurnal(): Journal
    {
        return Journal::create([
            'id_user'              => $this->buatUser()->id_user,
            'judul_encrypted'      => 'Hari pertama',
            'isi_jurnal_encrypted' => 'Cukup tenang.',
            'status'               => 'aktif',
            'tanggal'              => now()->toDateString(),
        ]);
    }

    public function test_create_jurnal(): void
    {
        $jurnal = $this->buatJurnal();

        $this->assertNotNull($jurnal->id_jurnal);
        $this->assertDatabaseHas('jurnal', ['judul_encrypted' => 'Hari pertama']);
        $this->assertDatabaseCount('jurnal', 1);
    }

    public function test_read_jurnal_beserta_pemiliknya(): void
    {
        $jurnal = Journal::find($this->buatJurnal()->id_jurnal);

        $this->assertEquals('Hari pertama', $jurnal->title);
        $this->assertEquals('Budi Santoso', $jurnal->user->nama);
    }

    public function test_update_jurnal(): void
    {
        $jurnal = $this->buatJurnal();
        $jurnal->update(['judul_encrypted' => 'Judul baru']);

        $this->assertDatabaseHas('jurnal', ['judul_encrypted' => 'Judul baru']);
        $this->assertDatabaseMissing('jurnal', ['judul_encrypted' => 'Hari pertama']);
    }

    public function test_delete_jurnal(): void
    {
        $jurnal = $this->buatJurnal();
        $jurnal->delete();

        $this->assertDatabaseMissing('jurnal', ['id_jurnal' => $jurnal->id_jurnal]);
        $this->assertDatabaseCount('jurnal', 0);
    }
}
