<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Tests\Concerns\SetsUpCurhatinDatabase;
use Tests\TestCase;

class UserModelTest extends TestCase
{
    use SetsUpCurhatinDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->setUpCurhatinSchema();
    }

    public function test_user_model_crud_and_accessors(): void
    {
        // Create
        $user = User::create([
            'nama'          => 'Nadia Putri',
            'email'         => 'nadia@curhatin.test',
            'no_telepon'    => '+6281234567890',
            'password_hash' => Hash::make('rahasia123'),
            'role'          => 'user',
            'status'        => 'aktif',
            'streak'        => 2,
        ]);

        $this->assertDatabaseHas('users', [
            'id_user'    => $user->id_user,
            'nama'       => 'Nadia Putri',
            'no_telepon' => '+6281234567890',
            'role'       => 'user',
        ]);
        $this->assertDatabaseCount('users', 1);

        // Read & Accessors
        $found = User::find($user->id_user);
        $this->assertNotNull($found);
        $this->assertEquals('Nadia Putri', $found->name);
        $this->assertEquals('+6281234567890', $found->phone);
        $this->assertTrue(Hash::check('rahasia123', $found->getAuthPassword()));

        // Update via mutators & attributes
        $found->name = 'Nadia Putri Updated';
        $found->phone = '+6281299998888';
        $found->streak = 5;
        $found->save();

        $this->assertDatabaseHas('users', [
            'id_user'    => $user->id_user,
            'nama'       => 'Nadia Putri Updated',
            'no_telepon' => '+6281299998888',
            'streak'     => 5,
        ]);

        // Delete
        $found->delete();

        $this->assertDatabaseMissing('users', [
            'id_user' => $user->id_user,
        ]);
        $this->assertDatabaseCount('users', 0);
    }
}
