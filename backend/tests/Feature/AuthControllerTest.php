<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Tests\Concerns\SetsUpCurhatinDatabase;
use Tests\TestCase;

class AuthControllerTest extends TestCase
{
    use SetsUpCurhatinDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->setUpCurhatinSchema();
    }

    public function test_register_creates_user_and_sanctum_token(): void
    {
        $response = $this->postJson('/api/register', [
            'nama'                  => 'Bima Saputra',
            'no_telepon'            => '081299990001',
            'password'              => 'rahasia123',
            'password_confirmation' => 'rahasia123',
        ]);

        $response->assertCreated()
            ->assertJson([
                'status' => 'success',
                'data'   => [
                    'user' => [
                        'name'  => 'Bima Saputra',
                        'phone' => '+6281299990001',
                        'role'  => 'user',
                    ],
                ],
            ]);

        $this->assertDatabaseHas('users', [
            'nama'       => 'Bima Saputra',
            'no_telepon' => '+6281299990001',
            'role'       => 'user',
            'status'     => 'aktif',
        ]);
        $this->assertDatabaseCount('personal_access_tokens', 1);
    }

    public function test_register_rejects_invalid_and_duplicate_inputs(): void
    {
        $missingName = $this->postJson('/api/register', [
            'no_telepon' => '081299990001',
            'password'   => 'rahasia123',
        ]);
        $missingName->assertStatus(422)
            ->assertJson([
                'status'  => 'error',
                'message' => 'Nama lengkap harus diisi.',
            ]);

        User::create([
            'nama'          => 'Salsa Amalia',
            'no_telepon'    => '+6281100000004',
            'password_hash' => Hash::make('rahasia123'),
            'role'          => 'user',
            'status'        => 'aktif',
        ]);

        $duplicate = $this->postJson('/api/register', [
            'nama'       => 'User Lain',
            'no_telepon' => '081100000004',
            'password'   => 'rahasia123',
        ]);
        $duplicate->assertStatus(422)
            ->assertJson(['status' => 'error']);
    }

    public function test_login_handles_success_unauthorized_401_and_inactive_403(): void
    {
        User::create([
            'nama'          => 'Nadia Putri',
            'email'         => 'nadia@curhatin.test',
            'no_telepon'    => '+6281100000002',
            'password_hash' => Hash::make('rahasia123'),
            'role'          => 'user',
            'status'        => 'aktif',
            'streak'        => 3,
        ]);

        User::create([
            'nama'          => 'Akun Nonaktif',
            'no_telepon'    => '+6281100000099',
            'password_hash' => Hash::make('rahasia123'),
            'role'          => 'user',
            'status'        => 'nonaktif',
        ]);

        // 401 Unauthorized: password salah
        $wrongPassword = $this->postJson('/api/login', [
            'identifier' => '081100000002',
            'password'   => 'passwordsalah',
        ]);
        $wrongPassword->assertStatus(401)
            ->assertJson([
                'status'  => 'error',
                'message' => 'Nama/Nomor telepon atau password yang dimasukkan salah.',
            ]);

        // 403 Forbidden: akun nonaktif
        $inactiveRes = $this->postJson('/api/login', [
            'identifier' => '081100000099',
            'password'   => 'rahasia123',
        ]);
        $inactiveRes->assertStatus(403)
            ->assertJson(['status' => 'error']);

        // 200 OK: login berhasil via nomor telepon
        $loginRes = $this->postJson('/api/login', [
            'identifier' => '081100000002',
            'password'   => 'rahasia123',
        ]);
        $loginRes->assertStatus(200)
            ->assertOK()
            ->assertJson([
                'status' => 'success',
                'data'   => [
                    'user' => [
                        'name'   => 'Nadia Putri',
                        'phone'  => '+6281100000002',
                        'streak' => 3,
                    ],
                ],
            ]);
    }

    public function test_sanctum_protected_routes_return_401_without_token_and_200_with_token(): void
    {
        // 401 Unauthorized tanpa token Sanctum
        $this->getJson('/api/profile')->assertStatus(401);
        $this->getJson('/api/user')->assertStatus(401);
        $this->postJson('/api/logout')->assertStatus(401);

        $user = User::create([
            'nama'          => 'Nadia Putri',
            'email'         => 'nadia@curhatin.test',
            'no_telepon'    => '+6281100000002',
            'password_hash' => Hash::make('rahasia123'),
            'role'          => 'user',
            'status'        => 'aktif',
            'streak'        => 4,
        ]);

        $token = $user->createToken('curhatin-test')->plainTextToken;
        $this->assertDatabaseCount('personal_access_tokens', 1);

        // 200 OK dengan Bearer token
        $profileRes = $this->withToken($token)->getJson('/api/profile');
        $profileRes->assertOK()
            ->assertJson([
                'status' => 'success',
                'data'   => [
                    'user' => [
                        'id'    => $user->id_user,
                        'name'  => 'Nadia Putri',
                        'email' => 'nadia@curhatin.test',
                    ],
                ],
            ]);

        $userRes = $this->withToken($token)->getJson('/api/user');
        $userRes->assertStatus(200)
            ->assertJson([
                'id_user' => $user->id_user,
                'nama'    => 'Nadia Putri',
            ]);

        // Logout menghapus token dari tabel personal_access_tokens
        $logoutRes = $this->withToken($token)->postJson('/api/logout');
        $logoutRes->assertOK()
            ->assertJson([
                'status'  => 'success',
                'message' => 'Logout berhasil.',
            ]);

        $this->assertDatabaseCount('personal_access_tokens', 0);
    }

    public function test_update_profile_saves_only_own_account_and_rejects_duplicates(): void
    {
        $this->putJson('/api/profile', ['nama' => 'Neno'])->assertStatus(401);

        $neno = User::create([
            'nama'       => 'Neno',
            'no_telepon' => '+6281100000010',
            'role'       => 'user',
            'status'     => 'aktif',
        ]);
        $other = User::create([
            'nama'       => 'Nadia Putri',
            'email'      => 'nadia@curhatin.test',
            'no_telepon' => '+6281100000002',
            'role'       => 'user',
            'status'     => 'aktif',
        ]);
        $this->withToken($neno->createToken('curhatin-test')->plainTextToken);

        $valid = ['nama' => 'Neno Baru', 'email' => 'neno@curhatin.test', 'no_telepon' => '081100000011'];

        // id dan role dari klien harus diabaikan
        $this->putJson('/api/profile', $valid + ['id_user' => $other->id_user, 'role' => 'admin'])
            ->assertOK()
            ->assertJsonPath('data.user.id', $neno->id_user)
            ->assertJsonPath('data.user.name', 'Neno Baru')
            ->assertJsonPath('data.user.email', 'neno@curhatin.test')
            ->assertJsonPath('data.user.phone', '+6281100000011')
            ->assertJsonPath('data.user.role', 'user');
        $this->assertDatabaseHas('users', ['id_user' => $neno->id_user, 'nama' => 'Neno Baru', 'role' => 'user']);
        $this->assertDatabaseHas('users', ['id_user' => $other->id_user, 'nama' => 'Nadia Putri']);

        // Menyimpan ulang data milik sendiri tidak dianggap duplikat
        $this->putJson('/api/profile', $valid)->assertOK();

        $this->putJson('/api/profile', ['nama' => ''] + $valid)->assertStatus(422);
        $this->putJson('/api/profile', ['email' => 'bukan-email'] + $valid)->assertStatus(422);
        $this->putJson('/api/profile', ['email' => 'nadia@curhatin.test'] + $valid)->assertStatus(422);
        $this->putJson('/api/profile', ['no_telepon' => '081100000002'] + $valid)->assertStatus(422);
    }
}
