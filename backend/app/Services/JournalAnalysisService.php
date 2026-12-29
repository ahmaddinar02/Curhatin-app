<?php

namespace App\Services;

use Carbon\CarbonImmutable;
use DateTimeInterface;

class JournalAnalysisService
{
    private const DEMO_PREFIX = 'DEMO_ONLY_NOT_ENCRYPTED: ';

    /**
     * Bersihkan prefix demo pada judul/isi jurnal.
     */
    public function cleanDemoText(?string $text): string
    {
        if ($text === null || $text === '') {
            return '';
        }

        return str_replace(self::DEMO_PREFIX, '', $text);
    }

    /**
     * Hitung jumlah kata dari isi jurnal secara akurat.
     */
    public function countWords(string $content): int
    {
        $plain = trim(strip_tags($this->cleanDemoText($content)));
        if ($plain === '') {
            return 0;
        }

        $words = preg_split('/\s+/u', $plain, -1, PREG_SPLIT_NO_EMPTY);

        return is_array($words) ? count($words) : 0;
    }

    /**
     * Estimasi waktu baca jurnal dalam menit.
     */
    public function estimateReadingMinutes(string $content, int $wordsPerMinute = 200): int
    {
        $wordCount = $this->countWords($content);
        if ($wordCount === 0) {
            return 0;
        }

        return max(1, (int) ceil($wordCount / max(1, $wordsPerMinute)));
    }

    /**
     * Klasifikasikan panjang tulisan jurnal berdasarkan jumlah kata.
     */
    public function classifyJournalLength(string $content): string
    {
        $wordCount = $this->countWords($content);

        if ($wordCount === 0) {
            return 'kosong';
        }
        if ($wordCount <= 20) {
            return 'singkat';
        }
        if ($wordCount <= 100) {
            return 'sedang';
        }

        return 'panjang';
    }

    /**
     * Hitung sisa masa retensi kotak sampah (default 30 hari).
     *
     * @return array{deleted_days_ago: int, days_remaining: int, is_expired: bool, purge_at: ?string}
     */
    public function calculateTrashRetention(
        ?DateTimeInterface $deletedAt,
        ?DateTimeInterface $reference = null,
        int $retentionDays = 30,
    ): array {
        if ($deletedAt === null) {
            return [
                'deleted_days_ago' => 0,
                'days_remaining'   => $retentionDays,
                'is_expired'       => false,
                'purge_at'         => null,
            ];
        }

        $now = $reference !== null
            ? CarbonImmutable::instance($reference)
            : CarbonImmutable::now();
        $deleted = CarbonImmutable::instance($deletedAt);

        $deletedDaysAgo = $deleted->lessThan($now)
            ? (int) $deleted->diffInDays($now)
            : 0;
        $daysRemaining = max(0, $retentionDays - $deletedDaysAgo);

        return [
            'deleted_days_ago' => $deletedDaysAgo,
            'days_remaining'   => $daysRemaining,
            'is_expired'       => $daysRemaining === 0,
            'purge_at'         => $deleted->addDays($retentionDays)->toIso8601String(),
        ];
    }

    /**
     * Ekstrak tagar (#hashtag) unik dalam huruf kecil dari isi jurnal.
     *
     * @return array<int, string>
     */
    public function extractTags(string $content): array
    {
        preg_match_all('/#([\p{L}\p{N}_]+)/u', $content, $matches);
        if (empty($matches[1])) {
            return [];
        }

        $unique = [];
        foreach ($matches[1] as $tag) {
            $lower = mb_strtolower($tag);
            if (!in_array($lower, $unique, true)) {
                $unique[] = $lower;
            }
        }

        return $unique;
    }
}
