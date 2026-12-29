<?php

namespace App\Services;

class ChatQuotaService
{
    public function remainingMessages(int $dailyLimit, int $usedCount): int
    {
        return max(0, $dailyLimit - $usedCount);
    }

    public function canSend(int $dailyLimit, int $usedCount): bool
    {
        return $this->remainingMessages($dailyLimit, $usedCount) > 0;
    }
}