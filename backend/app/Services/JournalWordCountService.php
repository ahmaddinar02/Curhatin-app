<?php

namespace App\Services;

class JournalWordCountService
{
    public function countWords(string $content): int
    {
        $trimmed = trim($content);
        if ($trimmed === '') {
            return 0;
        }

        $parts = preg_split('/\s+/u', $trimmed);
        return is_array($parts) ? count($parts) : 0;
    }

    public function meetsMinimum(string $content, int $minWords = 10): bool
    {
        return $this->countWords($content) >= $minWords;
    }
}