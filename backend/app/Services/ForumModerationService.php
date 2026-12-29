<?php

namespace App\Services;

class ForumModerationService
{
    /** @var array<int, string> */
    private const SENSITIVE_KEYWORDS = [
        'bunuh diri',
        'ingin mati',
        'menyakiti diri',
        'akhiri hidup',
        'self harm',
    ];

    /**
     * Tentukan judul postingan forum; potong 60 karakter awal isi bila judul kosong.
     */
    public function resolveTitle(?string $judul, string $isi): string
    {
        $trimmedTitle = trim((string) ($judul ?? ''));
        if ($trimmedTitle !== '') {
            return $trimmedTitle;
        }

        return mb_substr(trim($isi), 0, 60);
    }

    /**
     * Gabungkan judul dan isi menjadi teks tampilan postingan forum.
     */
    public function buildCombinedContent(string $judul, string $isi): string
    {
        $cleanTitle = trim($judul);
        $cleanBody = trim($isi);

        if ($cleanTitle !== '' && !str_starts_with($cleanBody, $cleanTitle)) {
            return "$cleanTitle\n$cleanBody";
        }

        return $cleanBody;
    }

    /**
     * Tentukan nama penulis yang ditampilkan (menghormati mode anonim).
     */
    public function resolveDisplayAuthor(bool $isAnonim, ?string $authorName): string
    {
        if ($isAnonim) {
            return 'Anonim';
        }

        $trimmed = trim((string) ($authorName ?? ''));

        return $trimmed !== '' ? $trimmed : 'Pengguna';
    }

    /**
     * Deteksi kata kunci sensitif terkait krisis kesehatan mental pada teks postingan.
     *
     * @return array<int, string>
     */
    public function detectSensitiveKeywords(string $text): array
    {
        $normalized = mb_strtolower(trim($text));
        if ($normalized === '') {
            return [];
        }

        $matched = [];
        foreach (self::SENSITIVE_KEYWORDS as $keyword) {
            if (str_contains($normalized, $keyword)) {
                $matched[] = $keyword;
            }
        }

        return $matched;
    }

    /**
     * Cek apakah postingan perlu menampilkan banner dukungan darurat.
     */
    public function needsSupportBanner(string $text): bool
    {
        return count($this->detectSensitiveKeywords($text)) > 0;
    }

    /**
     * Validasi isi postingan forum dan kembalikan pesan error atau null bila valid.
     */
    public function findValidationIssue(?string $isi, int $maxLength = 2000): ?string
    {
        $trimmed = trim((string) ($isi ?? ''));
        if ($trimmed === '') {
            return 'Isi postingan tidak boleh kosong.';
        }

        if (mb_strlen($trimmed) > $maxLength) {
            return "Isi postingan maksimal {$maxLength} karakter.";
        }

        return null;
    }
}
