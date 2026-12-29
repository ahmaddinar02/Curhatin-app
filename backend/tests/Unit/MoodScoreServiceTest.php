<?php

namespace Tests\Unit;

use App\Services\MoodScoreService;
use InvalidArgumentException;
use PHPUnit\Framework\TestCase;

class MoodScoreServiceTest extends TestCase
{
    public function test_average_and_classification(): void
    {
        $service = new MoodScoreService();

        $this->assertEquals(0.0, $service->calculateAverage([]));
        $this->assertEquals(3.5, $service->calculateAverage([3, 4]));
        $this->assertEquals('perlu_perhatian', $service->classifyMood(2.0));
        $this->assertEquals('stabil', $service->classifyMood(3.2));
        $this->assertEquals('positif', $service->classifyMood(4.6));
    }

    public function test_out_of_range_score_throws(): void
    {
        $service = new MoodScoreService();

        $this->expectException(InvalidArgumentException::class);
        $service->classifyMood(5.5);
    }
}