<?php

namespace Tests\Unit;

use App\Services\AssessmentRiskService;
use PHPUnit\Framework\TestCase;

class AssessmentRiskServiceTest extends TestCase
{
    public function test_percentage_and_level(): void
    {
        $service = new AssessmentRiskService();

        $this->assertEquals(0.0, $service->calculatePercentage(0, 20));
        $this->assertEquals(50.0, $service->calculatePercentage(10, 20));
        $this->assertEquals('rendah', $service->resolveLevel(20.0));
        $this->assertEquals('sedang', $service->resolveLevel(50.0));
        $this->assertEquals('tinggi', $service->resolveLevel(80.0));
    }
}