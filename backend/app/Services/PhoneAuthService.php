<?php

namespace App\Services;

class PhoneAuthService
{
    /**
     * Normalisasi nomor telepon Indonesia ke format E.164 (+62...).
     * Mengembalikan null jika input kosong atau tidak mengandung digit.
     */
    public function normalizePhone(?string $phone): ?string
    {
        if ($phone === null) {
            return null;
        }

        $digits = preg_replace('/[^0-9]/', '', $phone) ?? '';
        if ($digits === '') {
            return null;
        }

        if (str_starts_with($digits, '0')) {
            $digits = '62' . substr($digits, 1);
        } elseif (!str_starts_with($digits, '62')) {
            $digits = '62' . $digits;
        }

        return '+' . $digits;
    }

    /**
     * Validasi input registrasi dan kembalikan pesan error pertama, atau null jika valid.
     *
     * @param  array<string, mixed>  $input
     */
    public function validateRegistrationInput(array $input): ?string
    {
        $name = trim((string) ($input['nama'] ?? $input['name'] ?? ''));
        if ($name === '') {
            return 'Nama lengkap harus diisi.';
        }

        $rawPhone = trim((string) ($input['no_telepon'] ?? $input['phone'] ?? ''));
        if ($rawPhone === '' || $this->normalizePhone($rawPhone) === null) {
            return 'Nomor telepon harus diisi.';
        }

        $password = (string) ($input['password'] ?? '');
        if (!$this->isPasswordStrong($password)) {
            return 'Password minimal harus 6 karakter.';
        }

        $confirmation = (string) ($input['password_confirmation'] ?? $input['confirmPassword'] ?? '');
        if ($confirmation !== '' && $password !== $confirmation) {
            return 'Konfirmasi password tidak cocok.';
        }

        return null;
    }

    /**
     * Cek apakah password memenuhi panjang minimum (6 karakter).
     */
    public function isPasswordStrong(?string $password): bool
    {
        return $password !== null && strlen($password) >= 6;
    }

    /**
     * Cek apakah status akun mengizinkan pengguna untuk login.
     */
    public function canAccountLogin(?string $status): bool
    {
        return strtolower(trim((string) $status)) === 'aktif';
    }

    /**
     * Sensor bagian tengah nomor telepon untuk tampilan privasi.
     */
    public function maskPhoneNumber(?string $phone): ?string
    {
        $normalized = $this->normalizePhone($phone);
        if ($normalized === null || strlen($normalized) < 8) {
            return null;
        }

        $prefix = substr($normalized, 0, 5);
        $suffix = substr($normalized, -4);
        $maskedLength = max(2, strlen($normalized) - 9);

        return $prefix . str_repeat('*', $maskedLength) . $suffix;
    }
}
