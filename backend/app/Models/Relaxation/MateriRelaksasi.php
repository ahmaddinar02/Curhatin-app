<?php

namespace App\Models\Relaxation;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

class MateriRelaksasi extends Model
{
    /**
     * Nama tabel materi relaksasi sesuai skema curhatin.sql.
     */
    protected $table = 'materi_relaksasi';

    protected $primaryKey = 'id_materi';

    protected $fillable = [
        'judul',
        'deskripsi',
        'jenis',
        'kategori',
        'thumbnail',
        'durasi_menit',
        'status',
    ];

    protected function casts(): array
    {
        return [
            'durasi_menit' => 'integer',
        ];
    }

    public function audio(): HasOne
    {
        return $this->hasOne(RelaksasiAudio::class, 'id_materi', 'id_materi');
    }

    public function video(): HasOne
    {
        return $this->hasOne(RelaksasiVideo::class, 'id_materi', 'id_materi');
    }

    public function timer(): HasOne
    {
        return $this->hasOne(RelaksasiTimer::class, 'id_materi', 'id_materi');
    }

    public function bacaan(): HasOne
    {
        return $this->hasOne(RelaksasiBacaan::class, 'id_materi', 'id_materi');
    }

    public function likes(): HasMany
    {
        return $this->hasMany(LikeRelaksasi::class, 'id_materi', 'id_materi');
    }

    public function usages(): HasMany
    {
        return $this->hasMany(PenggunaanRelaksasi::class, 'id_materi', 'id_materi');
    }

    public function scopeAktif(Builder $query): Builder
    {
        return $query->where('status', 'aktif');
    }

    /**
     * Filter materi berdasarkan salah satu dari 5 fitur Pojok Relaksasi.
     */
    public function scopeForFeature(Builder $query, string $feature): Builder
    {
        return match (strtolower(trim($feature))) {
            'meditasi', 'meditation' => $query->whereRaw('LOWER(kategori) = ?', ['meditasi']),
            'pernapasan', 'breathing' => $query->whereRaw('LOWER(kategori) = ?', ['pernapasan']),
            'musik', 'music' => $query->where('jenis', 'audio')
                ->where(function (Builder $q) {
                    $q->whereHas('audio', fn (Builder $a) => $a->where('tipe_audio', 'musik'))
                        ->orWhereDoesntHave('audio');
                }),
            'pustaka', 'reading', 'library', 'bacaan' => $query->where('jenis', 'bacaan')
                ->whereHas('bacaan'),
            'cerita', 'story', 'stories' => $query->where(function (Builder $q) {
                $q->where('jenis', 'cerita')
                    ->orWhere(function (Builder $sub) {
                        $sub->where('jenis', 'audio')
                            ->whereHas('audio', fn (Builder $a) => $a->where('tipe_audio', 'cerita'));
                    });
            }),
            default => $query,
        };
    }
}
