<?php

namespace App\Services;

use InvalidArgumentException;

class MoodScoreService
{
    public function calculateAverage(array $scores): float
    {
        if ($scores === []) {
            return 0.0;
        }

        return round(array_sum($scores) / count($scores), 2);
    }

    public function classifyMood(float $score): string
    {
        if ($score < 1.0 || $score > 5.0) {
            throw new InvalidArgumentException('Skor mood harus antara 1 sampai 5.');
        }

        if ($score < 2.5) {
            return 'perlu_perhatian';
        }

        if ($score < 4.0) {
            return 'stabil';
        }

        return 'positif';
    }
}