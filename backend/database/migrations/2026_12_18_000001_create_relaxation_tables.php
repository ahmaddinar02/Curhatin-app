<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Buat dan lengkapi tabel Pojok Relaksasi sesuai skema curhatin.sql.
     */
    public function up(): void
    {
        $hasUserIdPk = Schema::hasTable('users') && Schema::hasColumn('users', 'id_user');

        if (!Schema::hasTable('materi_relaksasi')) {
            Schema::create('materi_relaksasi', function (Blueprint $table) {
                $table->id('id_materi');
                $table->string('judul', 150);
                $table->text('deskripsi')->nullable();
                $table->string('jenis', 50);
                $table->string('kategori', 100);
                $table->string('thumbnail', 500)->nullable();
                $table->unsignedInteger('durasi_menit')->nullable();
                $table->enum('status', ['aktif', 'nonaktif'])->default('aktif');
                $table->timestamps();
            });
        }

        if (!Schema::hasTable('relaksasi_audio')) {
            Schema::create('relaksasi_audio', function (Blueprint $table) {
                $table->unsignedBigInteger('id_materi')->primary();
                $table->string('tipe_audio', 50)->default('musik');
                $table->string('artis', 150)->nullable();
                $table->string('file_audio', 500);
                $table->string('kategori_audio', 100)->nullable()->index('idx_relaksasi_audio_kategori');
                $table->unsignedInteger('durasi_detik');
                $table->boolean('loop_audio')->default(false);

                $table->foreign('id_materi', 'fk_audio_materi')
                    ->references('id_materi')
                    ->on('materi_relaksasi')
                    ->cascadeOnDelete();
            });
        } else {
            Schema::table('relaksasi_audio', function (Blueprint $table) {
                if (!Schema::hasColumn('relaksasi_audio', 'tipe_audio')) {
                    $table->string('tipe_audio', 50)->default('musik')->after('id_materi');
                }
                if (!Schema::hasColumn('relaksasi_audio', 'artis')) {
                    $table->string('artis', 150)->nullable()->after('tipe_audio');
                }
                if (!Schema::hasColumn('relaksasi_audio', 'kategori_audio')) {
                    $table->string('kategori_audio', 100)
                        ->nullable()
                        ->after('file_audio')
                        ->index('idx_relaksasi_audio_kategori');
                }
            });
        }

        if (!Schema::hasTable('relaksasi_video')) {
            Schema::create('relaksasi_video', function (Blueprint $table) {
                $table->unsignedBigInteger('id_materi')->primary();
                $table->string('file_video', 500);
                $table->unsignedInteger('durasi_detik');
                $table->boolean('autoplay')->default(false);

                $table->foreign('id_materi', 'fk_video_materi')
                    ->references('id_materi')
                    ->on('materi_relaksasi')
                    ->cascadeOnDelete();
            });
        }

        if (!Schema::hasTable('relaksasi_timer')) {
            Schema::create('relaksasi_timer', function (Blueprint $table) {
                $table->unsignedBigInteger('id_materi')->primary();
                $table->string('tipe_timer', 50);
                $table->unsignedInteger('durasi_total_detik');
                $table->unsignedInteger('jumlah_pengulangan')->default(1);
                $table->string('suara_panduan', 500)->nullable();

                $table->foreign('id_materi', 'fk_timer_materi')
                    ->references('id_materi')
                    ->on('materi_relaksasi')
                    ->cascadeOnDelete();
            });
        }

        if (!Schema::hasTable('tahapan_timer')) {
            Schema::create('tahapan_timer', function (Blueprint $table) {
                $table->id('id_tahapan');
                $table->unsignedBigInteger('id_materi');
                $table->unsignedInteger('urutan');
                $table->string('nama_tahapan', 100);
                $table->text('instruksi')->nullable();
                $table->unsignedInteger('durasi_detik');
                $table->string('tipe_animasi', 50)->nullable();

                $table->unique(['id_materi', 'urutan'], 'uq_tahapan_urutan');
                $table->foreign('id_materi', 'fk_tahapan_timer')
                    ->references('id_materi')
                    ->on('relaksasi_timer')
                    ->cascadeOnDelete();
            });
        }

        if (!Schema::hasTable('relaksasi_bacaan')) {
            Schema::create('relaksasi_bacaan', function (Blueprint $table) {
                $table->unsignedBigInteger('id_materi')->primary();
                $table->string('penulis', 150)->nullable();
                $table->text('ringkasan')->nullable();
                $table->longText('konten');
                $table->unsignedInteger('estimasi_baca_menit')->default(3);

                $table->foreign('id_materi', 'fk_bacaan_materi')
                    ->references('id_materi')
                    ->on('materi_relaksasi')
                    ->cascadeOnDelete();
            });
        }

        if (!Schema::hasTable('like_relaksasi')) {
            Schema::create('like_relaksasi', function (Blueprint $table) use ($hasUserIdPk) {
                $table->id('id_like');
                $table->unsignedBigInteger('id_user');
                $table->unsignedBigInteger('id_materi');
                $table->timestamp('created_at')->nullable()->useCurrent();

                $table->unique(['id_user', 'id_materi'], 'uq_like_relaksasi');
                $table->foreign('id_materi', 'fk_like_relaksasi_materi')
                    ->references('id_materi')
                    ->on('materi_relaksasi')
                    ->cascadeOnDelete();

                if ($hasUserIdPk) {
                    $table->foreign('id_user', 'fk_like_relaksasi_user')
                        ->references('id_user')
                        ->on('users')
                        ->cascadeOnDelete();
                } else {
                    $table->index('id_user', 'idx_like_relaksasi_user');
                }
            });
        }

        if (!Schema::hasTable('penggunaan_relaksasi')) {
            Schema::create('penggunaan_relaksasi', function (Blueprint $table) use ($hasUserIdPk) {
                $table->id('id_penggunaan');
                $table->unsignedBigInteger('id_user');
                $table->unsignedBigInteger('id_materi');
                $table->dateTime('waktu_mulai');
                $table->dateTime('waktu_selesai')->nullable();
                $table->unsignedInteger('durasi_penggunaan')->default(0);
                $table->enum('status', ['berlangsung', 'selesai', 'dibatalkan'])->default('berlangsung');

                $table->index(['id_user', 'waktu_mulai'], 'idx_penggunaan_user_waktu');
                $table->index(['id_materi', 'waktu_mulai'], 'idx_penggunaan_materi_waktu');
                $table->foreign('id_materi', 'fk_penggunaan_materi')
                    ->references('id_materi')
                    ->on('materi_relaksasi')
                    ->cascadeOnDelete();

                if ($hasUserIdPk) {
                    $table->foreign('id_user', 'fk_penggunaan_user')
                        ->references('id_user')
                        ->on('users')
                        ->cascadeOnDelete();
                }
            });
        }
    }

    /**
     * Rollback tabel tambahan/relaksasi.
     */
    public function down(): void
    {
        Schema::dropIfExists('penggunaan_relaksasi');
        Schema::dropIfExists('like_relaksasi');
        Schema::dropIfExists('relaksasi_bacaan');
        Schema::dropIfExists('tahapan_timer');
        Schema::dropIfExists('relaksasi_timer');
        Schema::dropIfExists('relaksasi_video');
        Schema::dropIfExists('relaksasi_audio');
        Schema::dropIfExists('materi_relaksasi');
    }
};
