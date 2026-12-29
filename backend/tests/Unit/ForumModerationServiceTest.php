<?php

namespace Tests\Unit;

use App\Services\ForumModerationService;
use PHPUnit\Framework\TestCase;

class ForumModerationServiceTest extends TestCase
{
    private ForumModerationService $service;

    protected function setUp(): void
    {
        parent::setUp();
        $this->service = new ForumModerationService();
    }

    public function test_resolve_title_and_combined_content(): void
    {
        $this->assertEquals('Judul Khusus', $this->service->resolveTitle('  Judul Khusus  ', 'Isi postingan panjang'));

        $longBody = str_repeat('a', 80);
        $autoTitle = $this->service->resolveTitle('', $longBody);
        $this->assertEquals(60, mb_strlen($autoTitle));

        $this->assertEquals(
            "Judul\nIsi curhatan",
            $this->service->buildCombinedContent('Judul', 'Isi curhatan')
        );
        $this->assertEquals(
            'Judul sama dengan awal isi',
            $this->service->buildCombinedContent('Judul sama', 'Judul sama dengan awal isi')
        );
    }

    public function test_resolve_display_author_respects_anonymous_flag(): void
    {
        $this->assertEquals('Anonim', $this->service->resolveDisplayAuthor(true, 'Nadia Putri'));
        $this->assertEquals('Nadia Putri', $this->service->resolveDisplayAuthor(false, 'Nadia Putri'));
        $this->assertEquals('Pengguna', $this->service->resolveDisplayAuthor(false, null));
        $this->assertEquals('Pengguna', $this->service->resolveDisplayAuthor(false, '   '));
    }

    public function test_sensitive_keyword_detection_and_validation(): void
    {
        $safeText = 'Hari ini mencoba teknik pernapasan dan terasa lebih tenang.';
        $safeMatches = $this->service->detectSensitiveKeywords($safeText);
        $this->assertCount(0, $safeMatches);
        $this->assertFalse($this->service->needsSupportBanner($safeText));

        $crisisText = 'Aku merasa ingin menyakiti diri dan berpikir untuk bunuh diri.';
        $crisisMatches = $this->service->detectSensitiveKeywords($crisisText);
        $this->assertCount(2, $crisisMatches);
        $this->assertEquals(['bunuh diri', 'menyakiti diri'], $crisisMatches);
        $this->assertTrue($this->service->needsSupportBanner($crisisText));

        $this->assertNull($this->service->findValidationIssue('Curhatan yang valid dan cukup.'));
        $this->assertNotNull($this->service->findValidationIssue('   '));
        $this->assertEquals('Isi postingan tidak boleh kosong.', $this->service->findValidationIssue(''));
    }
}
