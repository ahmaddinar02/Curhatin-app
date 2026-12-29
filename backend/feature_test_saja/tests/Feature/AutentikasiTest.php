<?php

namespace Tests\Feature;

use Illuminate\Support\Facades\Hash;
use Tests\Concerns\SkemaCurhatin;
use Tests\TestCase;

/** Status 401 pada AuthController dan route yang dilindungi Sanctum. */
class AutentikasiTest extends TestCase
{
    use SkemaCurhatin;

    protected function setUp(): void
    {
        parent::setUp();
        $this->buatSkema();
    }

    public function test_401_profil_tanpa_token(): void
    {
        $this->getJson('/api/profile')->assertStatus(401);
    }

    public function test_401_login_password_salah(): void
    {
        $this->buatUser(['password_hash' => Hash::make('rahasia123')]);

        $this->postJson('/api/login', ['identifier' => 'Budi Santoso', 'password' => 'salah'])
            ->assertStatus(401);
    }
}
