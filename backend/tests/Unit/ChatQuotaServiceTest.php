<?php

namespace Tests\Unit;

use App\Services\ChatQuotaService;
use PHPUnit\Framework\TestCase;

class ChatQuotaServiceTest extends TestCase
{
    public function test_remaining_and_can_send(): void
    {
        $service = new ChatQuotaService();

        $this->assertEquals(7, $service->remainingMessages(10, 3));
        $this->assertEquals(0, $service->remainingMessages(10, 12));
        $this->assertTrue($service->canSend(10, 9));
        $this->assertFalse($service->canSend(10, 10));
    }
}