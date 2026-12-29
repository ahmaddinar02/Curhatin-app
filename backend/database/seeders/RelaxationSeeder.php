<?php

namespace Database\Seeders;

use App\Models\Relaxation\MateriRelaksasi;
use App\Models\Relaxation\RelaksasiAudio;
use App\Models\Relaxation\RelaksasiBacaan;
use App\Models\Relaxation\RelaksasiTimer;
use App\Models\Relaxation\RelaksasiVideo;
use App\Models\Relaxation\TahapanTimer;
use Illuminate\Database\Seeder;

class RelaxationSeeder extends Seeder
{
    /**
     * Isi data awal Pojok Relaksasi untuk 5 fitur utama:
     * Meditasi, Pernapasan, Musik Relaksasi, Ruang Pustaka, dan Ruang Cerita.
     */
    public function run(): void
    {
        $this->seedCoreExistingMaterials();
        $this->seedMeditationMaterials();
        $this->seedBreathingMaterials();
        $this->seedMusicMaterials();
        $this->seedLibraryArticles();
        $this->seedAudioStories();
    }

    /**
     * Pastikan 5 materi bawaan curhatin.sql tetap sinkron tanpa merusak FK existing.
     */
    private function seedCoreExistingMaterials(): void
    {
        $rain = $this->upsertMaterialByIdOrTitle(1, [
            'judul'        => 'Suara Hujan',
            'deskripsi'    => 'Audio hujan untuk relaksasi',
            'jenis'        => 'audio',
            'kategori'     => 'Tenang',
            'thumbnail'    => 'demo/hujan.jpg',
            'durasi_menit' => 10,
            'status'       => 'aktif',
        ]);
        RelaksasiAudio::updateOrCreate(
            ['id_materi' => $rain->id_materi],
            [
                'tipe_audio'     => 'musik',
                'artis'          => 'Alunan Alam',
                'file_audio'     => 'demo/audio/hujan.mp3',
                'kategori_audio' => 'Tenang',
                'durasi_detik'   => 600,
                'loop_audio'     => true,
            ],
        );

        $piano = $this->upsertMaterialByIdOrTitle(2, [
            'judul'        => 'Musik Piano Tenang',
            'deskripsi'    => 'Musik instrumental',
            'jenis'        => 'audio',
            'kategori'     => 'Tenang',
            'thumbnail'    => 'demo/piano.jpg',
            'durasi_menit' => 8,
            'status'       => 'aktif',
        ]);
        RelaksasiAudio::updateOrCreate(
            ['id_materi' => $piano->id_materi],
            [
                'tipe_audio'     => 'musik',
                'artis'          => 'Piano Hening',
                'file_audio'     => 'demo/audio/piano.mp3',
                'kategori_audio' => 'Tenang',
                'durasi_detik'   => 480,
                'loop_audio'     => false,
            ],
        );

        $seaMeditation = $this->upsertMaterialByIdOrTitle(3, [
            'judul'        => 'Meditasi Pemandangan Laut',
            'deskripsi'    => 'Video relaksasi visual',
            'jenis'        => 'video',
            'kategori'     => 'meditasi',
            'thumbnail'    => 'demo/laut.jpg',
            'durasi_menit' => 5,
            'status'       => 'aktif',
        ]);
        RelaksasiVideo::updateOrCreate(
            ['id_materi' => $seaMeditation->id_materi],
            [
                'file_video'   => 'demo/video/laut.mp4',
                'durasi_detik' => 300,
                'autoplay'     => false,
            ],
        );

        $breathing444 = $this->upsertMaterialByIdOrTitle(4, [
            'judul'        => 'Pernapasan 4-4-4',
            'deskripsi'    => 'Latihan pernapasan berpola (Box Breathing)',
            'jenis'        => 'timer',
            'kategori'     => 'pernapasan',
            'thumbnail'    => 'demo/napas.jpg',
            'durasi_menit' => 3,
            'status'       => 'aktif',
        ]);
        $this->upsertTimerWithSteps(
            $breathing444->id_materi,
            'pernapasan',
            180,
            15,
            null,
            [
                ['Tarik napas', 'Tarik napas perlahan', 4, 'membesar'],
                ['Tahan napas', 'Tahan sebentar', 4, 'diam'],
                ['Hembuskan', 'Hembuskan perlahan', 4, 'mengecil'],
            ],
        );

        $grounding = $this->upsertMaterialByIdOrTitle(5, [
            'judul'        => 'Grounding 5-4-3-2-1',
            'deskripsi'    => 'Latihan perhatian pada lingkungan',
            'jenis'        => 'timer',
            'kategori'     => 'grounding',
            'thumbnail'    => 'demo/grounding.jpg',
            'durasi_menit' => 5,
            'status'       => 'aktif',
        ]);
        $this->upsertTimerWithSteps(
            $grounding->id_materi,
            'grounding',
            300,
            1,
            null,
            [
                ['Lihat', 'Sebutkan lima hal yang terlihat', 60, 'teks'],
                ['Sentuh', 'Sebutkan empat hal yang terasa', 60, 'teks'],
                ['Dengar', 'Sebutkan tiga suara', 60, 'teks'],
                ['Cium', 'Sebutkan dua aroma', 60, 'teks'],
                ['Rasakan', 'Sebutkan satu rasa', 60, 'teks'],
            ],
        );
    }

    private function seedMeditationMaterials(): void
    {
        $sessions = [
            [
                'judul'     => 'Lepaskan Cemas & Stres',
                'deskripsi' => 'Sesi meditasi terpandu bersama Athena untuk meredakan kecemasan dan menenangkan pikiran.',
                'durasi'    => 10,
                'sound'     => 'Suara Alam',
                'steps'     => [
                    ['Duduk dengan Nyaman', 'Ambil posisi duduk yang santai dan pejamkan mata perlahan.', 60, 'membesar'],
                    ['Sadar akan Napas', 'Perhatikan aliran napas masuk dan keluar tanpa mengubah ritmenya.', 180, 'diam'],
                    ['Lepaskan Ketegangan', 'Sadari beban di bahu dan rahang, lalu biarkan keduanya mengendur.', 240, 'mengecil'],
                    ['Penutup Tenang', 'Tarik napas dalam satu kali lagi dan buka mata perlahan saat siap.', 120, 'teks'],
                ],
            ],
            [
                'judul'     => 'Meditasi Pagi — Mulai Hari dengan Tenang',
                'deskripsi' => 'Sesi singkat untuk menenangkan pikiran sebelum memulai aktivitas.',
                'durasi'    => 5,
                'sound'     => 'Hujan Tenang',
                'steps'     => [
                    ['Posisi Nyaman', 'Duduk dengan nyaman, tutup mata perlahan.', 30, 'teks'],
                    ['Tarik Napas Dalam', 'Tarik napas dalam selama 4 hitungan.', 60, 'membesar'],
                    ['Tahan Napas', 'Tahan napas selama 4 hitungan.', 60, 'diam'],
                    ['Hembuskan Perlahan', 'Hembuskan perlahan selama 6 hitungan.', 60, 'mengecil'],
                    ['Hadir Saat Ini', 'Fokuskan perhatian pada momen sekarang.', 45, 'teks'],
                    ['Ulangi dengan Tenang', 'Ulangi selama 5 menit hingga merasa siap memulai hari.', 45, 'teks'],
                ],
            ],
            [
                'judul'     => 'Meditasi Tubuh — Body Scan',
                'deskripsi' => 'Lepaskan ketegangan di setiap bagian tubuh secara perlahan.',
                'durasi'    => 10,
                'sound'     => 'Angin Hutan',
                'steps'     => [
                    ['Persiapan', 'Berbaring atau duduk dengan nyaman.', 60, 'teks'],
                    ['Napas Awal', 'Tutup mata dan tarik napas dalam.', 60, 'membesar'],
                    ['Ujung Kaki', 'Fokuskan perhatian ke ujung jari kaki.', 120, 'teks'],
                    ['Tungkai Bawah & Atas', 'Perlahan naikkan perhatian ke betis, lutut, paha.', 120, 'teks'],
                    ['Tubuh Bagian Atas', 'Lanjutkan ke perut, dada, bahu, leher, dan kepala.', 120, 'teks'],
                    ['Rileks Menyeluruh', 'Rasakan setiap bagian tubuh menjadi lebih rileks.', 120, 'mengecil'],
                ],
            ],
            [
                'judul'     => 'Meditasi Malam — Lepas Beban Hari Ini',
                'deskripsi' => 'Siapkan pikiran untuk tidur yang berkualitas.',
                'durasi'    => 8,
                'sound'     => 'Hujan Tenang',
                'steps'     => [
                    ['Berbaring Nyaman', 'Berbaring di tempat tidur dengan nyaman.', 60, 'teks'],
                    ['Lepaskan Pikiran', 'Lepaskan semua pikiran tentang hari ini.', 90, 'teks'],
                    ['Visualisasi Hangat', 'Bayangkan cahaya hangat yang menyelimuti tubuhmu.', 120, 'membesar'],
                    ['Hembuskan Beban', 'Tarik napas perlahan dan rasakan beban menghilang.', 120, 'mengecil'],
                    ['Izinkan Beristirahat', 'Izinkan dirimu untuk istirahat sepenuhnya.', 90, 'diam'],
                ],
            ],
        ];

        foreach ($sessions as $session) {
            $materi = MateriRelaksasi::updateOrCreate(
                ['judul' => $session['judul'], 'jenis' => 'timer'],
                [
                    'deskripsi'    => $session['deskripsi'],
                    'kategori'     => 'meditasi',
                    'thumbnail'    => 'assets/image/maskot 7.png',
                    'durasi_menit' => $session['durasi'],
                    'status'       => 'aktif',
                ],
            );

            $this->upsertTimerWithSteps(
                $materi->id_materi,
                'meditasi',
                $session['durasi'] * 60,
                1,
                $session['sound'],
                $session['steps'],
            );
        }
    }

    private function seedBreathingMaterials(): void
    {
        $exercises = [
            [
                'judul'     => 'Teknik 4-7-8',
                'deskripsi' => 'Menenangkan sistem saraf dan mengurangi kecemasan dengan cepat.',
                'durasi'    => 2,
                'rounds'    => 4,
                'steps'     => [
                    ['Tarik napas', 'Tarik napas perlahan melalui hidung selama 4 detik.', 4, 'membesar'],
                    ['Tahan napas', 'Tahan napas dengan tenang selama 7 detik.', 7, 'diam'],
                    ['Hembuskan', 'Hembuskan napas perlahan lewat mulut selama 8 detik.', 8, 'mengecil'],
                ],
            ],
            [
                'judul'     => 'Napas Perut (Diaphragmatic)',
                'deskripsi' => 'Mengaktifkan respons relaksasi tubuh secara alami.',
                'durasi'    => 2,
                'rounds'    => 8,
                'steps'     => [
                    ['Tarik napas', 'Tarik napas dalam hingga perut mengembang selama 5 detik.', 5, 'membesar'],
                    ['Tahan napas', 'Tahan napas sebentar selama 2 detik.', 2, 'diam'],
                    ['Hembuskan', 'Hembuskan perlahan hingga perut mengempis selama 5 detik.', 5, 'mengecil'],
                ],
            ],
        ];

        foreach ($exercises as $ex) {
            $cycleSeconds = array_sum(array_column($ex['steps'], 2));
            $totalSeconds = $cycleSeconds * $ex['rounds'];

            $materi = MateriRelaksasi::updateOrCreate(
                ['judul' => $ex['judul'], 'jenis' => 'timer'],
                [
                    'deskripsi'    => $ex['deskripsi'],
                    'kategori'     => 'pernapasan',
                    'thumbnail'    => 'assets/image/maskot pernapasan.png',
                    'durasi_menit' => $ex['durasi'],
                    'status'       => 'aktif',
                ],
            );

            $this->upsertTimerWithSteps(
                $materi->id_materi,
                'pernapasan',
                $totalSeconds,
                $ex['rounds'],
                null,
                $ex['steps'],
            );
        }
    }

    private function seedMusicMaterials(): void
    {
        $tracks = [
            ['Faint', 'Linkin Park', 'Semangat', 162],
            ['Numb', 'Linkin Park', 'Semangat', 187],
            ['New Divide', 'Linkin Park', 'Semangat', 268],
            ["What I've Done", 'Linkin Park', 'Semangat', 205],
            ['In the End', 'Linkin Park', 'Semangat', 216],
            ['So Far Away', 'Linkin Park', 'Semangat', 234],
            ['Crawling', 'Linkin Park', 'Semangat', 209],
            ['Hujan di Jendela', 'Alunan Alam', 'Tenang', 255],
            ['Senja yang Teduh', 'Piano Hening', 'Tenang', 230],
            ['Ombak Malam', 'Suara Pantai', 'Tenang', 310],
            ['Angin Pagi', 'Akustik Damai', 'Tenang', 242, null],
            ['Hati-Hati di Jalan', 'Tulus', 'Pop', 242, 'assets/audio/hati_hati_di_jalan.mp3'],
            ['Monokrom', 'Tulus', 'Pop', 215, null],
            ['Fix You', 'Coldplay', 'Pop', 295, null],
            ['Yellow', 'Coldplay', 'Pop', 269, null],
        ];

        foreach ($tracks as $track) {
            [$judul, $artis, $kategori, $durasiDetik] = $track;
            $customUrl = $track[4] ?? null;
            $slug = strtolower(preg_replace('/[^a-z0-9]+/i', '-', $judul) ?? 'track');
            $slug = trim($slug, '-');

            $materi = MateriRelaksasi::updateOrCreate(
                ['judul' => $judul, 'jenis' => 'audio'],
                [
                    'deskripsi'    => "$judul oleh $artis",
                    'kategori'     => $kategori,
                    'thumbnail'    => 'assets/image/maskot musik.png',
                    'durasi_menit' => max(1, (int) ceil($durasiDetik / 60)),
                    'status'       => 'aktif',
                ],
            );

            RelaksasiAudio::updateOrCreate(
                ['id_materi' => $materi->id_materi],
                [
                    'tipe_audio'     => 'musik',
                    'artis'          => $artis,
                    'file_audio'     => $customUrl ?: "demo/audio/music/$slug.mp3",
                    'kategori_audio' => $kategori,
                    'durasi_detik'   => $durasiDetik,
                    'loop_audio'     => $kategori === 'Tenang',
                ],
            );
        }
    }

    private function seedLibraryArticles(): void
    {
        $articles = [
            [
                'judul'    => '5 Cara Sederhana Menjaga Kesehatan Mental',
                'penulis'  => 'Dr. Rina Kusuma, Psikolog',
                'kategori' => 'Kesehatan Mental',
                'menit'    => 5,
                'ringkasan' => 'Kesehatan mental bukan kemewahan — ia adalah kebutuhan dasar setiap manusia.',
                'konten'   => "Kesehatan mental bukan kemewahan — ia adalah kebutuhan dasar setiap manusia.\n\n"
                    . "**1. Tidur yang Cukup**\nTidur 7–9 jam per malam membantu otak memproses emosi dan memperbarui energi.\n\n"
                    . "**2. Gerak Tubuh Setiap Hari**\nCukup 30 menit jalan kaki dapat meningkatkan mood secara signifikan.\n\n"
                    . "**3. Batasi Media Sosial**\nTerlalu banyak scroll dapat memperburuk kecemasan dan perasaan tidak cukup baik.\n\n"
                    . "**4. Berbicara dengan Seseorang**\nJangan pendam sendiri. Cerita kepada teman atau profesional.\n\n"
                    . "**5. Lakukan Hal yang Kamu Sukai**\nSisihkan waktu untuk hobi dan aktivitas yang membawa kebahagiaan.",
            ],
            [
                'judul'    => 'Mindfulness: Hadir di Momen Ini',
                'penulis'  => 'Tim Curhatin',
                'kategori' => 'Mindfulness',
                'menit'    => 4,
                'ringkasan' => 'Pikiran kita sering melanglang ke masa lalu atau masa depan. Mindfulness membawa kita kembali.',
                'konten'   => "Pikiran kita sering melanglang ke masa lalu atau masa depan. Mindfulness membawa kita kembali ke momen ini.\n\n"
                    . "Cobalah latihan sederhana ini:\n\n"
                    . "• Lihat 5 hal di sekitarmu\n"
                    . "• Sentuh 4 benda berbeda\n"
                    . "• Dengarkan 3 suara\n"
                    . "• Cium 2 aroma\n"
                    . "• Rasakan 1 rasa\n\n"
                    . "Teknik 5-4-3-2-1 ini membantu mengembalikan pikiranmu ke saat ini dan mengurangi kecemasan dengan cepat.",
            ],
            [
                'judul'    => 'Mengenal Batas Diri (Boundaries)',
                'penulis'  => 'Dr. Rina Kusuma, Psikolog',
                'kategori' => 'Refleksi Diri',
                'menit'    => 4,
                'ringkasan' => 'Mengatakan tidak dengan tenang adalah bentuk kepedulian terhadap energi dan ketenanganmu.',
                'konten'   => "Menetapkan batas diri bukan berarti egois. Justru batas yang sehat membantu kita tetap tulus saat hadir untuk orang lain.\n\n"
                    . "**1. Kenali Batas Energimu**\nPerhatikan kapan tubuh dan pikiranmu mulai lelah sebelum memaksakan diri.\n\n"
                    . "**2. Sampaikan dengan Jelas dan Lembut**\nKamu berhak menolak permintaan tanpa harus merasa bersalah berlebihan.\n\n"
                    . "**3. Konsisten Menjaga Ruang Pribadi**\nSisihkan waktu setiap hari untuk benar-benar beristirahat dari tuntutan luar.",
            ],
            [
                'judul'    => 'Cara Tenang Menghadapi Overthinking',
                'penulis'  => 'Tim Curhatin',
                'kategori' => 'Mindfulness',
                'menit'    => 5,
                'ringkasan' => 'Saat pikiran berputar tanpa henti, langkah kecil untuk kembali ke napas bisa menenangkan segalanya.',
                'konten'   => "Overthinking sering muncul ketika kita mencoba mengendalikan hal-hal yang belum terjadi.\n\n"
                    . "**1. Sadari Pola Pikirannya**\nKatakan dalam hati bahwa pikiran hanyalah pikiran, bukan fakta yang pasti terjadi.\n\n"
                    . "**2. Tuliskan di Kertas atau Jurnal**\nMemindahkan kekhawatiran ke tulisan membantu otak melihat masalah dengan lebih jernih.\n\n"
                    . "**3. Fokus pada Satu Langkah Berikutnya**\nPilih satu hal kecil yang bisa kamu lakukan hari ini, lalu lepaskan sisanya.",
            ],
            [
                'judul'    => 'Istirahat Bukan Berarti Malas',
                'penulis'  => 'Tim Curhatin',
                'kategori' => 'Refleksi Diri',
                'menit'    => 3,
                'ringkasan' => 'Berhenti sejenak memberi ruang bagi hati dan tubuh untuk pulih sebelum melangkah kembali.',
                'konten'   => "Di tengah kesibukan, kita sering merasa bersalah saat beristirahat. Padahal istirahat adalah bagian penting dari bertumbuh.\n\n"
                    . "**1. Hargai Ritme Tubuhmu**\nTidak setiap hari harus berjalan dengan kecepatan penuh.\n\n"
                    . "**2. Beri Izin untuk Melambat**\nMinum segelas air hangat, pejamkan mata sejenak, dan syukuri usaha yang sudah kamu lakukan hari ini.",
            ],
        ];

        foreach ($articles as $article) {
            $materi = MateriRelaksasi::updateOrCreate(
                ['judul' => $article['judul'], 'jenis' => 'bacaan'],
                [
                    'deskripsi'    => $article['ringkasan'],
                    'kategori'     => $article['kategori'],
                    'thumbnail'    => 'assets/image/maskot baca.png',
                    'durasi_menit' => $article['menit'],
                    'status'       => 'aktif',
                ],
            );

            RelaksasiBacaan::updateOrCreate(
                ['id_materi' => $materi->id_materi],
                [
                    'penulis'             => $article['penulis'],
                    'ringkasan'           => $article['ringkasan'],
                    'konten'              => $article['konten'],
                    'estimasi_baca_menit' => $article['menit'],
                ],
            );
        }
    }

    private function seedAudioStories(): void
    {
        $stories = [
            [
                'judul'     => 'Sampai sekarang belum lupa',
                'artis'     => 'Rintik Sedu',
                'deskripsi' => 'Tadinya dia adalah tokoh paling mungkin dipikiranku',
                'detik'     => 413,
            ],
            [
                'judul'     => 'Ga tau, bingung',
                'artis'     => 'Rintik Sedu',
                'deskripsi' => 'Kamu bingung? aku nggk.',
                'detik'     => 303,
            ],
            [
                'judul'     => 'Mulai jarang',
                'artis'     => 'Rintik Sedu',
                'deskripsi' => 'Perlahan hilang',
                'detik'     => 538,
            ],
            [
                'judul'     => 'Pulang ke Diri Sendiri',
                'artis'     => 'Rintik Sedu',
                'deskripsi' => 'Belajar berdamai dengan hal yang tidak bisa kita kendalikan.',
                'detik'     => 462,
            ],
            [
                'judul'     => 'Berdamai dengan Sepi',
                'artis'     => 'Rintik Sedu',
                'deskripsi' => 'Sepi bukan berarti sendiri, kadang ia ruang untuk bernapas.',
                'detik'     => 538,
            ],
        ];

        foreach ($stories as $story) {
            $slug = strtolower(preg_replace('/[^a-z0-9]+/i', '-', $story['judul']) ?? 'story');
            $slug = trim($slug, '-');

            $materi = MateriRelaksasi::updateOrCreate(
                ['judul' => $story['judul'], 'jenis' => 'cerita'],
                [
                    'deskripsi'    => $story['deskripsi'],
                    'kategori'     => 'Ruang Cerita',
                    'thumbnail'    => 'assets/image/maskot cerita.png',
                    'durasi_menit' => max(1, (int) ceil($story['detik'] / 60)),
                    'status'       => 'aktif',
                ],
            );

            RelaksasiAudio::updateOrCreate(
                ['id_materi' => $materi->id_materi],
                [
                    'tipe_audio'     => 'cerita',
                    'artis'          => $story['artis'],
                    'file_audio'     => "demo/audio/stories/$slug.mp3",
                    'kategori_audio' => 'Ruang Cerita',
                    'durasi_detik'   => $story['detik'],
                    'loop_audio'     => false,
                ],
            );
        }
    }

    private function upsertMaterialByIdOrTitle(int $id, array $attributes): MateriRelaksasi
    {
        $existing = MateriRelaksasi::find($id);
        if ($existing) {
            $existing->update($attributes);
            return $existing;
        }

        $byTitle = MateriRelaksasi::where('judul', $attributes['judul'])
            ->where('jenis', $attributes['jenis'])
            ->first();
        if ($byTitle) {
            $byTitle->update($attributes);
            return $byTitle;
        }

        $materi = new MateriRelaksasi($attributes);
        $materi->id_materi = $id;
        $materi->save();

        return $materi;
    }

    /**
     * @param array<int, array{0: string, 1: string, 2: int, 3: string}> $steps
     */
    private function upsertTimerWithSteps(
        int $materiId,
        string $tipeTimer,
        int $durasiTotalDetik,
        int $jumlahPengulangan,
        ?string $suaraPanduan,
        array $steps,
    ): void {
        RelaksasiTimer::updateOrCreate(
            ['id_materi' => $materiId],
            [
                'tipe_timer'         => $tipeTimer,
                'durasi_total_detik' => $durasiTotalDetik,
                'jumlah_pengulangan' => $jumlahPengulangan,
                'suara_panduan'      => $suaraPanduan,
            ],
        );

        foreach ($steps as $index => [$nama, $instruksi, $durasiDetik, $animasi]) {
            TahapanTimer::updateOrCreate(
                ['id_materi' => $materiId, 'urutan' => $index + 1],
                [
                    'nama_tahapan' => $nama,
                    'instruksi'    => $instruksi,
                    'durasi_detik' => $durasiDetik,
                    'tipe_animasi' => $animasi,
                ],
            );
        }

        TahapanTimer::where('id_materi', $materiId)
            ->where('urutan', '>', count($steps))
            ->delete();
    }
}
