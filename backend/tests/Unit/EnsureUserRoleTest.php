<?php

namespace Tests\Unit;

use App\Http\Middleware\EnsureUserRole;
use App\Models\User;
use Illuminate\Http\Request;
use Tests\TestCase;

/** Validasi hak akses berdasarkan role dan status akun. */
class EnsureUserRoleTest extends TestCase
{
    private function jalankan(string $role, string $status): array
    {
        $user = new User(['nama' => 'Uji', 'role' => $role, 'status' => $status]);
        $request = Request::create('/api/forum/posts');
        $request->setUserResolver(fn () => $user);

        $diteruskan = false;
        $response = (new EnsureUserRole())->handle($request, function () use (&$diteruskan) {
            $diteruskan = true;

            return response('ok');
        });

        return [$diteruskan, $response->getStatusCode(), $request->attributes->get('active_user')];
    }

    public function test_user_aktif_diizinkan(): void
    {
        [$diteruskan, , $userAktif] = $this->jalankan('user', 'aktif');

        $this->assertTrue($diteruskan);
        $this->assertNotNull($userAktif);
    }

    public function test_admin_ditolak(): void
    {
        [$diteruskan, $kode, $userAktif] = $this->jalankan('admin', 'aktif');

        $this->assertFalse($diteruskan);
        $this->assertEquals(403, $kode);
        $this->assertNull($userAktif);
    }

    public function test_hanya_akun_user_aktif_yang_lolos(): void
    {
        $akun = [['user', 'aktif'], ['admin', 'aktif'], ['user', 'nonaktif']];

        $lolos = array_filter($akun, fn (array $a) => $this->jalankan(...$a)[0]);

        $this->assertCount(1, $lolos);
    }
}
