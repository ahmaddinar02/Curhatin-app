<?php

namespace Tests\Concerns;

use App\Models\User;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/** Skema khusus testing, mengikuti database/curhatin.sql. Hanya dipakai di SQLite in-memory. */
trait SkemaCurhatin
{
    protected function buatSkema(): void
    {
        // Pengaman: jangan pernah menghapus tabel di database asli
        if (config('database.default') !== 'sqlite' || config('database.connections.sqlite.database') !== ':memory:') {
            $this->fail('Test harus memakai SQLite :memory:. Jalankan: php artisan config:clear');
        }

        foreach (['forum_like', 'forum_komentar', 'forum_postingan', 'jurnal', 'users'] as $tabel) {
            Schema::dropIfExists($tabel);
        }

        Schema::create('users', function (Blueprint $t) {
            $t->id('id_user');
            $t->string('google_uid')->nullable();
            $t->string('password_hash')->nullable();
            $t->string('nama');
            $t->string('email')->nullable();
            $t->timestamp('email_verified_at')->nullable();
            $t->string('no_telepon')->nullable();
            $t->timestamp('no_telepon_verified_at')->nullable();
            $t->string('foto_profil')->nullable();
            $t->string('role')->default('user');
            $t->string('status')->default('aktif');
            $t->unsignedInteger('streak')->default(0);
            $t->timestamps();
        });

        Schema::create('jurnal', function (Blueprint $t) {
            $t->id('id_jurnal');
            $t->unsignedBigInteger('id_user');
            $t->unsignedBigInteger('id_mood')->nullable();
            $t->text('judul_encrypted');
            $t->text('isi_jurnal_encrypted');
            $t->string('jenis')->default('permanen');
            $t->string('status')->default('aktif');
            $t->date('tanggal');
            $t->dateTime('expires_at')->nullable();
            $t->dateTime('deleted_at')->nullable();
            $t->dateTime('purge_at')->nullable();
            $t->timestamps();
        });

        Schema::create('forum_postingan', function (Blueprint $t) {
            $t->id('id_postingan');
            $t->unsignedBigInteger('id_user');
            $t->string('judul');
            $t->text('isi');
            $t->boolean('anonim')->default(false);
            $t->string('status')->default('aktif');
            $t->dateTime('tanggal');
            $t->dateTime('updated_at')->nullable();
        });

        Schema::create('forum_komentar', function (Blueprint $t) {
            $t->id('id_komentar');
            $t->unsignedBigInteger('id_postingan');
            $t->unsignedBigInteger('id_user');
            $t->text('isi');
            $t->boolean('anonim')->default(false);
            $t->string('status')->default('aktif');
            $t->dateTime('tanggal');
        });

        Schema::create('forum_like', function (Blueprint $t) {
            $t->id('id_like');
            $t->unsignedBigInteger('id_user');
            $t->unsignedBigInteger('id_postingan');
            $t->dateTime('created_at')->nullable();
        });
    }

    protected function buatUser(array $data = []): User
    {
        return User::create(array_merge([
            'nama'   => 'Budi Santoso',
            'role'   => 'user',
            'status' => 'aktif',
        ], $data));
    }
}
