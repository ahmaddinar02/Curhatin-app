<?php

namespace Tests\Concerns;

use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

trait SetsUpCurhatinDatabase
{
    /**
     * Siapkan skema tabel SQLite in-memory sesuai struktur curhatin.sql
     * (untuk modul User, Auth/Sanctum, Jurnal, Forum, dan Chatbot).
     */
    protected function setUpCurhatinSchema(): void
    {
        Schema::dropIfExists('chatbot_message');
        Schema::dropIfExists('chatbot_session');
        Schema::dropIfExists('forum_like');
        Schema::dropIfExists('forum_komentar');
        Schema::dropIfExists('forum_postingan');
        Schema::dropIfExists('jurnal');
        Schema::dropIfExists('personal_access_tokens');
        Schema::dropIfExists('users');

        Schema::create('users', function (Blueprint $table) {
            $table->id('id_user');
            $table->string('google_uid', 128)->nullable()->unique();
            $table->string('password_hash')->nullable();
            $table->string('nama', 150);
            $table->string('email')->nullable()->unique();
            $table->dateTime('email_verified_at')->nullable();
            $table->string('no_telepon', 20)->nullable()->unique();
            $table->dateTime('no_telepon_verified_at')->nullable();
            $table->string('foto_profil', 500)->nullable();
            $table->enum('role', ['user', 'admin'])->default('user');
            $table->enum('status', ['aktif', 'nonaktif'])->default('aktif');
            $table->unsignedInteger('streak')->default(0);
            $table->rememberToken();
            $table->timestamps();
        });

        Schema::create('personal_access_tokens', function (Blueprint $table) {
            $table->id();
            $table->morphs('tokenable');
            $table->text('name');
            $table->string('token', 64)->unique();
            $table->text('abilities')->nullable();
            $table->timestamp('last_used_at')->nullable();
            $table->timestamp('expires_at')->nullable();
            $table->timestamps();
        });

        Schema::create('jurnal', function (Blueprint $table) {
            $table->id('id_jurnal');
            $table->unsignedBigInteger('id_user');
            $table->unsignedBigInteger('id_mood')->nullable();
            $table->text('judul_encrypted');
            $table->longText('isi_jurnal_encrypted');
            $table->enum('jenis', ['permanen', 'sementara'])->default('permanen');
            $table->enum('status', ['aktif', 'sampah'])->default('aktif');
            $table->date('tanggal');
            $table->dateTime('expires_at')->nullable();
            $table->dateTime('deleted_at')->nullable();
            $table->dateTime('purge_at')->nullable();
            $table->timestamps();
        });

        Schema::create('forum_postingan', function (Blueprint $table) {
            $table->id('id_postingan');
            $table->unsignedBigInteger('id_user');
            $table->string('judul', 255);
            $table->text('isi');
            $table->boolean('anonim')->default(false);
            $table->enum('status', ['aktif', 'disembunyikan', 'dihapus'])->default('aktif');
            $table->dateTime('tanggal');
            $table->timestamp('updated_at')->nullable();
        });

        Schema::create('forum_komentar', function (Blueprint $table) {
            $table->id('id_komentar');
            $table->unsignedBigInteger('id_postingan');
            $table->unsignedBigInteger('id_user');
            $table->text('isi');
            $table->boolean('anonim')->default(false);
            $table->enum('status', ['aktif', 'disembunyikan', 'dihapus'])->default('aktif');
            $table->dateTime('tanggal');
        });

        Schema::create('forum_like', function (Blueprint $table) {
            $table->id('id_like');
            $table->unsignedBigInteger('id_user');
            $table->unsignedBigInteger('id_postingan');
            $table->timestamp('created_at')->nullable();
            $table->unique(['id_user', 'id_postingan']);
        });

        Schema::create('chatbot_session', function (Blueprint $table) {
            $table->id('id_sesi');
            $table->unsignedBigInteger('id_user');
            $table->text('judul_sesi_encrypted')->nullable();
            $table->dateTime('waktu_mulai');
            $table->dateTime('waktu_terakhir');
            $table->enum('status', ['aktif', 'selesai', 'dihapus'])->default('aktif');
        });

        Schema::create('chatbot_message', function (Blueprint $table) {
            $table->id('id_pesan');
            $table->unsignedBigInteger('id_sesi');
            $table->enum('pengirim', ['user', 'assistant']);
            $table->longText('pesan_encrypted');
            $table->dateTime('waktu_kirim');
        });
    }
}
