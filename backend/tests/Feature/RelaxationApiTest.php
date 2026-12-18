<?php

namespace Tests\Feature;

use App\Models\Relaxation\MateriRelaksasi;
use App\Models\User;
use Database\Seeders\RelaxationSeeder;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Tests\TestCase;

class RelaxationApiTest extends TestCase
{
    private User $activeUser;
    private User $adminUser;

    protected function setUp(): void
    {
        parent::setUp();

        Schema::dropIfExists('penggunaan_relaksasi');
        Schema::dropIfExists('like_relaksasi');
        Schema::dropIfExists('relaksasi_bacaan');
        Schema::dropIfExists('tahapan_timer');
        Schema::dropIfExists('relaksasi_timer');
        Schema::dropIfExists('relaksasi_video');
        Schema::dropIfExists('relaksasi_audio');
        Schema::dropIfExists('materi_relaksasi');
        Schema::dropIfExists('users');

        Schema::create('users', function (Blueprint $table) {
            $table->id('id_user');
            $table->string('google_uid', 128)->nullable();
            $table->string('password_hash')->nullable();
            $table->string('nama', 150);
            $table->string('email')->nullable();
            $table->string('no_telepon', 20)->nullable();
            $table->enum('role', ['user', 'admin'])->default('user');
            $table->enum('status', ['aktif', 'nonaktif'])->default('aktif');
            $table->unsignedInteger('streak')->default(0);
            $table->timestamps();
        });

        $migration = require database_path('migrations/2026_12_18_000001_create_relaxation_tables.php');
        $migration->up();

        $kategoriMigration = require database_path('migrations/2026_12_17_000001_add_kategori_audio_to_relaksasi_audio_table.php');
        $kategoriMigration->up();

        $this->activeUser = User::create([
            'nama'   => 'Nadia Putri',
            'email'  => 'nadia@curhatin.test',
            'role'   => 'user',
            'status' => 'aktif',
            'streak' => 4,
        ]);

        $this->adminUser = User::create([
            'nama'   => 'Admin Curhatin',
            'email'  => 'admin@curhatin.test',
            'role'   => 'admin',
            'status' => 'aktif',
            'streak' => 0,
        ]);

        $this->seed(RelaxationSeeder::class);
    }

    public function test_seeder_is_idempotent_and_seeds_all_five_features(): void
    {
        $firstCount = MateriRelaksasi::count();
        $this->seed(RelaxationSeeder::class);
        $secondCount = MateriRelaksasi::count();

        $this->assertSame($firstCount, $secondCount);
        $this->assertGreaterThanOrEqual(30, $firstCount);

        $response = $this->getJson('/api/relaxation/overview?user_id=' . $this->activeUser->id_user);
        $response->assertOk()
            ->assertJsonPath('status', 'success')
            ->assertJsonPath('stats.streak', 4)
            ->assertJsonStructure([
                'features' => ['meditasi', 'pernapasan', 'musik', 'pustaka', 'cerita'],
                'ambient_sounds',
            ]);

        $features = $response->json('features');
        $this->assertGreaterThanOrEqual(4, $features['meditasi']['total']);
        $this->assertGreaterThanOrEqual(3, $features['pernapasan']['total']);
        $this->assertGreaterThanOrEqual(15, $features['musik']['total']);
        $this->assertSame(5, $features['pustaka']['total']);
        $this->assertSame(5, $features['cerita']['total']);
    }

    public function test_meditation_and_breathing_endpoints_return_structured_materials(): void
    {
        $meditationRes = $this->getJson('/api/relaxation/meditation?user_id=' . $this->activeUser->id_user);
        $meditationRes->assertOk()
            ->assertJsonPath('status', 'success')
            ->assertJsonPath('duration_options', [3, 5, 10])
            ->assertJsonFragment(['judul' => 'Lepaskan Cemas & Stres']);

        $breathingRes = $this->getJson('/api/relaxation/breathing?user_id=' . $this->activeUser->id_user);
        $breathingRes->assertOk()
            ->assertJsonPath('status', 'success')
            ->assertJsonPath('duration_options', [1, 3, 5])
            ->assertJsonPath('streak', 4);

        $breathingList = collect($breathingRes->json('data'));
        $boxBreathing = $breathingList->firstWhere('judul', 'Pernapasan 4-4-4');
        $this->assertNotNull($boxBreathing);
        $this->assertSame(4, $boxBreathing['inhale_seconds']);
        $this->assertSame(4, $boxBreathing['hold_seconds']);
        $this->assertSame(4, $boxBreathing['exhale_seconds']);
        $this->assertCount(3, $boxBreathing['timer']['tahapan']);
    }

    public function test_music_library_and_stories_endpoints_support_filtering_and_content(): void
    {
        $musicRes = $this->getJson('/api/relaxation/music?kategori=Pop&user_id=' . $this->activeUser->id_user);
        $musicRes->assertOk()
            ->assertJsonPath('status', 'success')
            ->assertJsonFragment(['title' => 'Fix You', 'artist' => 'Coldplay', 'category' => 'Pop']);
        $this->assertCount(4, $musicRes->json('data'));

        $libraryRes = $this->getJson('/api/relaxation/library?kategori=Mindfulness&user_id=' . $this->activeUser->id_user);
        $libraryRes->assertOk()
            ->assertJsonPath('status', 'success')
            ->assertJsonFragment(['title' => 'Mindfulness: Hadir di Momen Ini']);
        $this->assertCount(2, $libraryRes->json('data'));
        $this->assertNotEmpty($libraryRes->json('data.0.content'));

        $storiesRes = $this->getJson('/api/relaxation/stories?user_id=' . $this->activeUser->id_user);
        $storiesRes->assertOk()
            ->assertJsonPath('status', 'success')
            ->assertJsonFragment([
                'title'    => 'Sampai sekarang belum lupa',
                'author'   => 'Rintik Sedu',
                'duration' => '6 mnt 53 dtk',
            ]);
        $this->assertCount(5, $storiesRes->json('data'));
    }

    public function test_like_toggle_and_session_tracking_persist_to_database_and_update_streak(): void
    {
        $material = MateriRelaksasi::where('judul', 'Pernapasan 4-4-4')->firstOrFail();

        $likeRes = $this->postJson(
            "/api/relaxation/materials/{$material->id_materi}/like",
            ['user_id' => $this->activeUser->id_user],
        );
        $likeRes->assertOk()
            ->assertJsonPath('data.is_liked', true)
            ->assertJsonPath('data.like_count', 1);

        $this->assertDatabaseHas('like_relaksasi', [
            'id_user'   => $this->activeUser->id_user,
            'id_materi' => $material->id_materi,
        ]);

        $unlikeRes = $this->postJson(
            "/api/relaxation/materials/{$material->id_materi}/like",
            ['user_id' => $this->activeUser->id_user],
        );
        $unlikeRes->assertOk()
            ->assertJsonPath('data.is_liked', false)
            ->assertJsonPath('data.like_count', 0);

        $startRes = $this->postJson('/api/relaxation/sessions', [
            'user_id'   => $this->activeUser->id_user,
            'id_materi' => $material->id_materi,
            'status'    => 'berlangsung',
        ]);
        $startRes->assertCreated()
            ->assertJsonPath('data.status', 'berlangsung');

        $sessionId = $startRes->json('data.id_penggunaan');

        $completeRes = $this->patchJson("/api/relaxation/sessions/{$sessionId}", [
            'user_id'           => $this->activeUser->id_user,
            'durasi_penggunaan' => 180,
            'status'            => 'selesai',
        ]);
        $completeRes->assertOk()
            ->assertJsonPath('data.status', 'selesai')
            ->assertJsonPath('data.durasi_penggunaan', 180)
            ->assertJsonPath('streak', 5);

        $this->assertDatabaseHas('penggunaan_relaksasi', [
            'id_penggunaan'     => $sessionId,
            'id_user'           => $this->activeUser->id_user,
            'durasi_penggunaan' => 180,
            'status'            => 'selesai',
        ]);
        $this->assertSame(5, (int) $this->activeUser->fresh()->streak);

        // Sesi kedua di hari yang sama tidak menggandakan streak
        $secondRes = $this->postJson('/api/relaxation/sessions', [
            'user_id'           => $this->activeUser->id_user,
            'fitur'             => 'meditasi',
            'durasi_penggunaan' => 300,
            'status'            => 'selesai',
        ]);
        $secondRes->assertCreated()
            ->assertJsonPath('streak', 5);
    }

    public function test_non_user_role_is_rejected_with_403(): void
    {
        $res = $this->getJson('/api/relaxation/overview?user_id=' . $this->adminUser->id_user);
        $res->assertStatus(403)
            ->assertJsonPath('status', 'error');
    }
}
