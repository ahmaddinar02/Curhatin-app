<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Tambahkan kolom kategori_audio ke tabel relaksasi_audio.
     */
    public function up(): void
    {
        if (!Schema::hasTable('relaksasi_audio')) {
            return;
        }

        if (!Schema::hasColumn('relaksasi_audio', 'kategori_audio')) {
            Schema::table('relaksasi_audio', function (Blueprint $table) {
                $table->string('kategori_audio', 100)
                    ->nullable()
                    ->after('file_audio')
                    ->index('idx_relaksasi_audio_kategori');
            });

            DB::table('relaksasi_audio')
                ->whereNull('kategori_audio')
                ->whereIn('id_materi', [1, 2])
                ->update(['kategori_audio' => 'Tenang']);
        }
    }

    /**
     * Rollback: hapus kolom kategori_audio dari tabel relaksasi_audio.
     */
    public function down(): void
    {
        if (Schema::hasTable('relaksasi_audio') && Schema::hasColumn('relaksasi_audio', 'kategori_audio')) {
            Schema::table('relaksasi_audio', function (Blueprint $table) {
                $table->dropIndex('idx_relaksasi_audio_kategori');
                $table->dropColumn('kategori_audio');
            });
        }
    }
};
