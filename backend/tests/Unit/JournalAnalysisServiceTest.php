<?php

namespace Tests\Unit;

use App\Services\JournalAnalysisService;
use Carbon\CarbonImmutable;
use PHPUnit\Framework\TestCase;

class JournalAnalysisServiceTest extends TestCase
{
    private JournalAnalysisService $service;

    protected function setUp(): void
    {
        parent::setUp();
        $this->service = new JournalAnalysisService();
    }

    public function test_clean_demo_text_and_word_counting(): void
    {
        $this->assertEquals(
            'Hari ini saya merasa lebih tenang',
            $this->service->cleanDemoText('DEMO_ONLY_NOT_ENCRYPTED: Hari ini saya merasa lebih tenang')
        );
        $this->assertEquals('', $this->service->cleanDemoText(null));

        $this->assertEquals(0, $this->service->countWords('   '));
        $this->assertEquals(6, $this->service->countWords('DEMO_ONLY_NOT_ENCRYPTED: Hari ini saya merasa lebih tenang'));
        $this->assertEquals(4, $this->service->countWords("<p>Menulis   jurnal\nsetiap\thari</p>"));
    }

    public function test_classify_journal_length_and_reading_minutes(): void
    {
        $this->assertEquals('kosong', $this->service->classifyJournalLength('   '));
        $this->assertEquals(0, $this->service->estimateReadingMinutes(''));

        $shortText = 'Hari ini saya cukup lelah tetapi bersyukur masih bisa beristirahat.';
        $this->assertEquals('singkat', $this->service->classifyJournalLength($shortText));
        $this->assertEquals(1, $this->service->estimateReadingMinutes($shortText));

        $mediumText = implode(' ', array_fill(0, 35, 'refleksi'));
        $this->assertEquals('sedang', $this->service->classifyJournalLength($mediumText));

        $longText = implode(' ', array_fill(0, 250, 'tenang'));
        $this->assertEquals('panjang', $this->service->classifyJournalLength($longText));
        $this->assertEquals(2, $this->service->estimateReadingMinutes($longText));
    }

    public function test_calculate_trash_retention_branches(): void
    {
        $activeRetention = $this->service->calculateTrashRetention(null);
        $this->assertEquals(0, $activeRetention['deleted_days_ago']);
        $this->assertEquals(30, $activeRetention['days_remaining']);
        $this->assertFalse($activeRetention['is_expired']);
        $this->assertNull($activeRetention['purge_at']);

        $now = CarbonImmutable::parse('2026-12-28 10:00:00');
        $deletedTenDaysAgo = CarbonImmutable::parse('2026-12-18 10:00:00');

        $inTrash = $this->service->calculateTrashRetention($deletedTenDaysAgo, $now);
        $this->assertEquals(10, $inTrash['deleted_days_ago']);
        $this->assertEquals(20, $inTrash['days_remaining']);
        $this->assertFalse($inTrash['is_expired']);
        $this->assertNotNull($inTrash['purge_at']);

        $deletedFortyDaysAgo = CarbonImmutable::parse('2026-11-18 10:00:00');
        $expired = $this->service->calculateTrashRetention($deletedFortyDaysAgo, $now);
        $this->assertEquals(40, $expired['deleted_days_ago']);
        $this->assertEquals(0, $expired['days_remaining']);
        $this->assertTrue($expired['is_expired']);
    }

    public function test_extract_unique_tags_from_journal_content(): void
    {
        $tags = $this->service->extractTags('Hari ini #Syukur dan #tenang, semoga terus #syukur setiap hari!');
        $this->assertCount(2, $tags);
        $this->assertEquals(['syukur', 'tenang'], $tags);
        $this->assertCount(0, $this->service->extractTags('Catatan tanpa tagar sama sekali.'));
    }
}
