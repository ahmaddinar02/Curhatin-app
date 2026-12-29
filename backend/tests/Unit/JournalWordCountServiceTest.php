<?php

namespace Tests\Unit;

use App\Services\JournalWordCountService;
use PHPUnit\Framework\TestCase;

class JournalWordCountServiceTest extends TestCase
{
    public function test_counts_words_and_checks_minimum(): void
    {
        $service = new JournalWordCountService();

        $this->assertEquals(0, $service->countWords('   '));
        $this->assertEquals(4, $service->countWords('Hari ini cukup tenang'));
        $this->assertFalse($service->meetsMinimum('Pendek', 5));
        $this->assertTrue($service->meetsMinimum('Satu dua tiga empat lima', 5));
    }
}