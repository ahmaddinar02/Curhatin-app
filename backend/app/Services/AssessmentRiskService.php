<?php

namespace App\Services;

class AssessmentRiskService
{
    public function calculatePercentage(int $score, int $maxScore): float
    {
        if ($maxScore <= 0 || $score <= 0) {
            return 0.0;
        }

        return round(($score / $maxScore) * 100, 2);
    }

    public function resolveLevel(float $percentage): string
    {
        if ($percentage >= 75.0) {
            return 'tinggi';
        }

        if ($percentage >= 40.0) {
            return 'sedang';
        }

        return 'rendah';
    }
}