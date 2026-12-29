<?php

namespace Tests\Unit;

use App\Services\PhoneAuthService;
use PHPUnit\Framework\TestCase;

class PhoneAuthServiceTest extends TestCase
{
    private PhoneAuthService $service;

    protected function setUp(): void
    {
        parent::setUp();
        $this->service = new PhoneAuthService();
    }

    public function test_normalize_phone_handles_indonesian_prefixes_and_invalid_inputs(): void
    {
        $this->assertEquals('+6281234567890', $this->service->normalizePhone('081234567890'));
        $this->assertEquals('+6281234567890', $this->service->normalizePhone('6281234567890'));
        $this->assertEquals('+6281234567890', $this->service->normalizePhone('812-3456-7890'));
        $this->assertEquals('+6281234567890', $this->service->normalizePhone('+62 812 3456 7890'));
        $this->assertNull($this->service->normalizePhone(null));
        $this->assertNull($this->service->normalizePhone('   ---   '));
    }

    public function test_validate_registration_input_branches(): void
    {
        $validResult = $this->service->validateRegistrationInput([
            'nama'                  => 'Nadia Putri',
            'no_telepon'            => '081234567890',
            'password'              => 'rahasia123',
            'password_confirmation' => 'rahasia123',
        ]);
        $this->assertNull($validResult);

        $missingName = $this->service->validateRegistrationInput([
            'no_telepon' => '081234567890',
            'password'   => 'rahasia123',
        ]);
        $this->assertNotNull($missingName);
        $this->assertEquals('Nama lengkap harus diisi.', $missingName);

        $shortPassword = $this->service->validateRegistrationInput([
            'nama'       => 'Nadia Putri',
            'no_telepon' => '081234567890',
            'password'   => '12345',
        ]);
        $this->assertEquals('Password minimal harus 6 karakter.', $shortPassword);

        $mismatchPassword = $this->service->validateRegistrationInput([
            'nama'                  => 'Nadia Putri',
            'no_telepon'            => '081234567890',
            'password'              => 'rahasia123',
            'password_confirmation' => 'berbeda123',
        ]);
        $this->assertEquals('Konfirmasi password tidak cocok.', $mismatchPassword);
    }

    public function test_password_strength_and_account_login_status_checks(): void
    {
        $this->assertTrue($this->service->isPasswordStrong('rahasia123'));
        $this->assertFalse($this->service->isPasswordStrong('12345'));
        $this->assertFalse($this->service->isPasswordStrong(null));

        $this->assertTrue($this->service->canAccountLogin('aktif'));
        $this->assertTrue($this->service->canAccountLogin('AKTIF'));
        $this->assertFalse($this->service->canAccountLogin('nonaktif'));
        $this->assertFalse($this->service->canAccountLogin(null));
    }

    public function test_mask_phone_number_hides_middle_digits(): void
    {
        $masked = $this->service->maskPhoneNumber('081234567890');
        $this->assertNotNull($masked);
        $this->assertEquals('+6281*****7890', $masked);
        $this->assertNull($this->service->maskPhoneNumber('123'));
    }
}
