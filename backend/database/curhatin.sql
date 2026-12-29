-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1:3306
-- Waktu pembuatan: 29 Des 2026 pada 15.32
-- Versi server: 8.0.30
-- Versi PHP: 8.5.3

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Basis data: `curhatin`
--

-- --------------------------------------------------------

--
-- Struktur dari tabel `aktivitas`
--

CREATE TABLE `aktivitas` (
  `id_aktivitas` bigint UNSIGNED NOT NULL,
  `id_materi` bigint UNSIGNED DEFAULT NULL,
  `judul` varchar(150) COLLATE utf8mb4_general_ci NOT NULL,
  `deskripsi` text COLLATE utf8mb4_general_ci,
  `jenis` enum('relaksasi','non_relaksasi') COLLATE utf8mb4_general_ci NOT NULL,
  `kategori` varchar(100) COLLATE utf8mb4_general_ci NOT NULL,
  `durasi_menit` int UNSIGNED DEFAULT NULL,
  `status` enum('aktif','nonaktif') COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'aktif'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `aktivitas`
--

INSERT INTO `aktivitas` (`id_aktivitas`, `id_materi`, `judul`, `deskripsi`, `jenis`, `kategori`, `durasi_menit`, `status`) VALUES
(1, 4, 'Latihan Pernapasan', 'Ikuti timer napas 4-4-4', 'relaksasi', 'pernapasan', 3, 'aktif'),
(2, 1, 'Dengarkan Suara Hujan', 'Dengarkan audio relaksasi', 'relaksasi', 'audio', 10, 'aktif'),
(3, NULL, 'Minum Air Putih', 'Minum air putih secukupnya', 'non_relaksasi', 'hidrasi', 2, 'aktif'),
(4, NULL, 'Jalan Santai', 'Berjalan santai di lingkungan aman', 'non_relaksasi', 'fisik', 15, 'aktif'),
(5, NULL, 'Menulis Jurnal', 'Luangkan waktu untuk refleksi', 'non_relaksasi', 'jurnal', 10, 'aktif'),
(6, 5, 'Latihan Grounding', 'Ikuti latihan grounding', 'relaksasi', 'grounding', 5, 'aktif'),
(7, 3, 'Meditasi Visual', 'Tonton video relaksasi', 'relaksasi', 'meditasi', 5, 'aktif');

-- --------------------------------------------------------

--
-- Struktur dari tabel `asesmen`
--

CREATE TABLE `asesmen` (
  `id_asesmen` bigint UNSIGNED NOT NULL,
  `judul` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `deskripsi` text COLLATE utf8mb4_unicode_ci,
  `tipe` enum('awal','lanjutan') COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('aktif','nonaktif') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'aktif',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `asesmen`
--

INSERT INTO `asesmen` (`id_asesmen`, `judul`, `deskripsi`, `tipe`, `status`, `created_at`, `updated_at`) VALUES
(1, 'Asesmen Mandiri DASS-21', 'Contoh ringkas untuk pengujian relasi, bukan instrumen DASS-21 lengkap', 'awal', 'aktif', '2026-10-30 13:44:09', '2026-10-30 13:44:09'),
(2, 'Asesmen Lanjutan Kecemasan', 'Pertanyaan tindak lanjut ilustratif', 'lanjutan', 'aktif', '2026-10-30 13:44:09', '2026-10-30 13:44:09'),
(3, 'Asesmen Lanjutan Stres', 'Pertanyaan tindak lanjut ilustratif', 'lanjutan', 'aktif', '2026-10-30 13:44:09', '2026-10-30 13:44:09');

-- --------------------------------------------------------

--
-- Struktur dari tabel `audit_log`
--

CREATE TABLE `audit_log` (
  `id_audit` bigint UNSIGNED NOT NULL,
  `id_user` bigint UNSIGNED DEFAULT NULL,
  `aksi` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nama_tabel` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `id_record` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `waktu` datetime NOT NULL,
  `ip_address` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `audit_log`
--

INSERT INTO `audit_log` (`id_audit`, `id_user`, `aksi`, `nama_tabel`, `id_record`, `waktu`, `ip_address`) VALUES
(1, 1, 'CREATE', 'materi_relaksasi', '5', '2026-10-27 09:00:00', '192.0.2.10'),
(2, 1, 'UPDATE', 'asesmen', '1', '2026-10-27 09:10:00', '192.0.2.10'),
(3, 1, 'UPDATE', 'forum_postingan', '2', '2026-10-28 09:00:00', '192.0.2.10'),
(4, 1, 'CREATE', 'aktivitas', '7', '2026-10-29 09:00:00', '192.0.2.10');

-- --------------------------------------------------------

--
-- Struktur dari tabel `catatan_mood`
--

CREATE TABLE `catatan_mood` (
  `id_catatan_mood` bigint UNSIGNED NOT NULL,
  `id_user` bigint UNSIGNED NOT NULL,
  `id_mood` bigint UNSIGNED NOT NULL,
  `id_jurnal` bigint UNSIGNED DEFAULT NULL,
  `tanggal` date NOT NULL,
  `sumber` enum('harian','jurnal') COLLATE utf8mb4_general_ci NOT NULL,
  `catatan_encrypted` text COLLATE utf8mb4_general_ci,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `catatan_mood`
--

INSERT INTO `catatan_mood` (`id_catatan_mood`, `id_user`, `id_mood`, `id_jurnal`, `tanggal`, `sumber`, `catatan_encrypted`, `created_at`) VALUES
(1, 2, 4, 1, '2026-10-28', 'jurnal', 'DEMO_ONLY_NOT_ENCRYPTED: Mood dari jurnal', '2026-10-30 13:44:10'),
(2, 2, 3, NULL, '2026-10-29', 'harian', 'DEMO_ONLY_NOT_ENCRYPTED: Mood dipilih langsung', '2026-10-30 13:44:10'),
(3, 3, 2, 3, '2026-10-29', 'jurnal', NULL, '2026-10-30 13:44:10'),
(4, 4, 4, NULL, '2026-10-29', 'harian', NULL, '2026-10-30 13:44:10'),
(5, 4, 5, NULL, '2026-10-30', 'harian', NULL, '2026-10-30 13:44:10'),
(6, 5, 4, NULL, '2026-11-04', 'harian', 'u2eWR2/adyjleBl2lC5MRxRMPQRTLWaaUM5ye6nAJCGeF2eAHlFUlcnsEUrW3UODDbcW/lEWoQKvks2Np2CqNNBWqkDgHYPNEA==', '2026-11-04 19:57:52');

-- --------------------------------------------------------

--
-- Struktur dari tabel `chatbot_message`
--

CREATE TABLE `chatbot_message` (
  `id_pesan` bigint UNSIGNED NOT NULL,
  `id_sesi` bigint UNSIGNED NOT NULL,
  `pengirim` enum('user','assistant') COLLATE utf8mb4_unicode_ci NOT NULL,
  `pesan_encrypted` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `waktu_kirim` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `chatbot_message`
--

INSERT INTO `chatbot_message` (`id_pesan`, `id_sesi`, `pengirim`, `pesan_encrypted`, `waktu_kirim`) VALUES
(1, 1, 'user', 'DEMO_ONLY_NOT_ENCRYPTED: Hari ini terasa sibuk.', '2026-10-28 19:00:00'),
(2, 1, 'assistant', 'DEMO_ONLY_NOT_ENCRYPTED: Mau cerita bagian yang paling melelahkan?', '2026-10-28 19:01:00'),
(3, 2, 'user', 'DEMO_ONLY_NOT_ENCRYPTED: Saya ingin mengatur waktu.', '2026-10-29 20:00:00'),
(4, 2, 'assistant', 'DEMO_ONLY_NOT_ENCRYPTED: Coba mulai dari tiga prioritas.', '2026-10-29 20:03:00'),
(5, 3, 'user', 'DEMO_ONLY_NOT_ENCRYPTED: Saya ingin refleksi singkat.', '2026-10-30 08:00:00'),
(13, 10, 'user', 'eyJpdiI6IjdyVzhzNGEzZUtYMkxUUkRyTmtSZGc9PSIsInZhbHVlIjoieTlsK1VkVWpNbzBFV1FBSndxWFM1anllbGl1MlRsblFPWlh0azc1Q1NSYVozM0NxOHduUXRZVWxISGErT2pUSiIsIm1hYyI6ImU0YzMwM2JiODc3NWY1OGNmNzU1MGY1YjZmMjUxZjUxNzExZDYzMGMzN2JlNTg3NTY0NmZjMzU3YzZlNmM3NWIiLCJ0YWciOiIifQ==', '2026-12-13 11:55:46'),
(14, 10, 'assistant', 'eyJpdiI6Im8ycW8rMUtZMkQrd0g0MXVYV05tU1E9PSIsInZhbHVlIjoiMWMyMmYzM2wyWmJVRjNWRnNXdkFwYm5LRzh0dlVNWTJKNEt3d1NpWlFoUTFhWHZheWlSR0NUTHNJVnNGaXUva2ozaXZwRlV2NnBqRWMyL3hGRlVKSEhIYnVYMDZEN3VqMGYvay9pZzBOZWJRVHhCcERvZVRWcmVibUIxS3V2S0M2TjcxYUlDbDdHQ3lpSTc4THVHTGRPRzd1eEJoc0FNRitCR2VWTGxUZ3U3RWhQbDNwOWJUaDlkQmxma3FXcjFEdFRtVkdhZDZ3T3hGbnl2dTZ3TGw0N2oveFU5Nk90cmhRVm1PTWZ6TmNKZW4vTUMxUU42UjVEZWpDV3hpMXVra0dWUml2R1BZNzlnYm5pcmVzNkR4UElCVytXbkNnR1hhcjRGL3J1OUV4M1A2bG44aklzaE9ieVlra0pVTThSQTZzNzY3amNUSG5oN0IxR2V6dnlSVmVkNzY3OGVETnFSc3dobkFWZ1hQbmxkWXVHb242bFNMZU10R0xEeE9VK21sWXY0Y3Z3U21yL1lMSGRpcGR0QmkxMWNQamI2Y2V5c1FKaWNTbnJOU1h4ZEpCM3QzZkVCR01CQmFyMkRwM1BvbVl4Y2V0ME8xY25abngyUmZES0pSZWZmYTFjSmJMb2JqQWRmMDFMK1VJZTl2K3FuYnhUNVdpLzRIemtNNXdqZWJtNjczSTlieEZBRzc3OHNyQkt3TTlaNS9Dd0NmTGhWQTZYRW4wOTVsL3Nqa0RwdFYxN2xHbVVoVnV6aWpCUmF1R0pvRmRDUGRFNEJUenFtRjNiNGZLYVB3RGVIdzlJd0pZZjhLNkVyV0lJQ3RES1hoU1ZHTS9ySDR4YjVERnRYRC9Nd2lIZzlxRFF4ZkZ3Q3A3ZVNxRncyai8yWEpHZ2d4TERpaUpDWXF2dSs3ZUZaUlVsSlBvcEFrMzNuM2gwU3ZRZ2dpMUMzNFNYbm1nOUphTEhRK3NnVWFVUVRNTXJGTDBNT3pGWTZwTHlMWjZsSm5GL2d5ZHVWV010M3FsYkh1dEgwWElmemUzZUlvVUhZb1krK0tQejcvbnRUbmt0ZUVUTzM5RXMzTy9vc1ZEdW5qS1hKd01iYkJuT2ZDNFVEcis1ZEpPb3ZBTnV3OWNrMDYzYkFPdFpLRzAxMUpPb3RicGdKMDJnWEtJZWxxdUdLV1lmdzhDRzFWVUloYzgyT2t6SHVkZjRCRTZvdlhKMnY1bFBrWUdhakRqckhkYXhhU3J6RnhLWU02S3Fxc0xiYXloUmlPSEtWbGZ5QUJpU0Zid3hYcHltUU45Z0Q3WXhwbHFhTVZDeTIwUytSdjhTTmtXd1B0bjkzcERZMTBnWnB1ZDdKSnl5eGQ1RGIrbGFQb01xd1p5RUszYnQ3Zms3Z0M0MnVrNWRwOFhHM21zYjBWZGhWdjdwT0RqSHhmdFNYRmZxUVQzVWhqc05YWlFsQ3RJUUZpRjQvMDI0N09CRm1iSlkvWEZLYkVPQ2lNTGhPL21ZWlNnQ0xEbmM3SFNKZ0xrTnlNMk5xU3FvaUVKS0h4NzZTK3YwSjdrZ2dMNy81RXNMek5qbVg1TlNYVU92TFFMRno2Qmt4ejJtN29Gc1JLbDVoMXlwV0RzQXMrQmhNalpJOGJuSDU0NFY5VXA3Rnc2aEZFanpSVXhyeVYvTTc0ZWJlaEhaOUIwdExESVJqeDN5QmpJbEphZ2l1Nkp0SE9wN2c4VmpRa09jLzVtZGFGT1dJU1o1Y1FFWnVxVVYxNHZnZ3NndTVCRFB0bjh4N3pxdE0rdGNwL25tQmtvTGc0bnZ3S3R5eVg5clRpbE9lNmQyOE1ORmd5bSsyQThqKzJzN2RjZEFtZ3dFM2c4dnlDMXRQcFFTLy9lREgxUEtOSFp3anVqMjREY0FENFU1Zys5STN4UFhaMWo5WVZaMkliTGh4V0d0T20vTjJXTXoyQ2pxSy9DbDRlNDRTZERZRUxXNXhYUFVNL0tOZysxaU9aaklaVHJiN0VHYnlzRk53Njk0djUvZm96STBPOWhMNitwUnJzUFNiTnB5R2w1enY1dzN6RnB6K0N6emJrVkNqT0lRaG9SVlZYejFjUFVTUmtSYkVLb0UzOG1sU1dnWTFoZUdXSTFiTEpVNnUrYlZhYnd3Vjcrdm8wUHIzTy9YbTNOdDBocFQzS1d6L2N1UTAzMWVTM1hyU1ViU0xxTXlXNExmYlg5T0U3YlhIRDRnS0E3aEdvYXRYVU1oRTFTdXpKQVE0eUFvWmt2NTJRL2xQTlVLZnQ2VnJtL20rN3AyRjdBNDFGNWdabmhRUlpUaTFkWjU4dThXUkNadG1EQm1JYkFUYkRZdFlEYURUeWFTRHZUR2hkRGxMUXNxbzlnbktjQnQzelllRjAxRFJBd1pEb1lZMWtRZXhHazdrUmdlckZ4b3Zpb0xCV29tVFNzZ1oxdkFsT21pd2lPMXpFWlR4ejVOWitTMUdzMmZuZXZZVURXWVQ5Wk9HUnRqUExUMUwyWEMyTnlBPT0iLCJtYWMiOiI3NTc3M2E1NzQ1ZTIxNThhNGIyZWQ2NjFkODk0NjU2OGM3NWUzZDFmYTE5YWFjMmJlZWMxMWJmNTI2MWQ0MDkyIiwidGFnIjoiIn0=', '2026-12-13 11:55:49'),
(15, 10, 'user', 'eyJpdiI6IjFmM3RhSVpmbWhBdVgzcGo3R1FEZmc9PSIsInZhbHVlIjoiaTRUd0tsZmszOGg3TzltUzRTTDBZZz09IiwibWFjIjoiZTVmMWY4Mzc2MTA2NzBkMDBlYzZmMmE0NWMzYmVjZDdkN2FhMWUxOTc2ZGYzMGMyM2JlZWE1MTMxNmMzNzBlMSIsInRhZyI6IiJ9', '2026-12-13 11:56:05'),
(16, 10, 'assistant', 'eyJpdiI6IkgyYTZROFFCbm0vdXVyVkZYYXVUS3c9PSIsInZhbHVlIjoiSWtsdUNSdXJCSWljNGF0R1JJRTU0ejBpQTczTEdYRHdwMjZrYUhNSFIyOU9rRzNtWUp2YTh4NTFESmVOL1lGNVMvUUVzOXpNZURpdm1hSWJEaDhTR1htWWtSWGVGT2g4TDdyczdNamszWU1UWHcwTld5SkEwZG96STN1QXlMMTdOZTdybEFOUDFkMG83WkRibTRVZ3Y3UnRLRlQvZ25jSmFUbk1hbVY2UGZmTk9NWXNadDB6MFVCQkJHM3BKWlJYSks5NTF1WCt3R09JcjZ3MGpvc2lCTjYzdXNialhzSjEzRC9PM3I1TEttRGNjVWcyTmJqODJrbXB3LzA5SC9CNFVBUnNwa01LSGtkMUtWeUxFM1kvUnpsWFEwSVNpb3B2c2FSV3FzRjRKVnFHb1EzcWpHOFNCOWsvV01MbkI2bXo4eXhKYnM3UkRLNmVxa0c3REFkbVpCZ1FaOWpTaWpMSHJmSG1aOE9LN0d2elhENllLR2g0czhRVFpZTGlpUUZzeDAwZytieXhvQ2hnQ0hnZ0FqTmhqTm5vd0JKL1BkZDZpbFZHblRkanQ4T3Vzc25UQ0VaKzN0dS9mUXdQMU1SMzJMYjdEYU13YytKSlBOdjVpa2Y1VU9CVU9CNUZVd2tMdnd6VUFSU0RzQk5pUThMdC9SejI3NXZ2UHMzUzBjMVFVcUxnblZHOEsrOFFyNnRFQXBjVFAzVW5kWWZvL2ZDTGg1UUtqVGhmK1FBdWtCdEFWbUZtc3h1Sm93cWNNWXhDVnhBS2pjdCtzM2tTSkhQb2dNKzlQK0pOa2FUS3V3VDEyRmtMaXJFT052RTVMMVZ6Z1pUUGVaZityWDkvS1hzQyIsIm1hYyI6IjRiNTdmY2NkY2Y4YjYxMWE4YjY1MTkxNWMwZDBkM2IwMzdmOWExMTE3MzExODE3OGVmZDgyNTdhOTZiOTIxMmIiLCJ0YWciOiIifQ==', '2026-12-13 11:56:08'),
(17, 10, 'user', 'eyJpdiI6IklXN08wZGxvb1NUdWpxWjlCV0VadFE9PSIsInZhbHVlIjoiKzIwWCt6bU9BQURuUmx5cXErNXF5SlJOR0Zmb3d6SVA2dmQ4VXVjQmJsST0iLCJtYWMiOiI3NGFlMzM4ZWQ0OWEzNGExMmRkYTQ0NTkzODdjZjUwZWRhODcxZjM3NTY3MTQ4NDViYWNmODIwYTUzZjEyOGZkIiwidGFnIjoiIn0=', '2026-12-13 11:56:50'),
(18, 10, 'assistant', 'eyJpdiI6Ii9qdUxBWEVQSDcvNWhqME9YRUduQlE9PSIsInZhbHVlIjoiWVY2NjhyZzcrbHdHSE1ORWFsRW5PMUI5ejFkb1dZUXBoV0RGVVYyUXlxc3YxZkYwYU9oWWFTZDBzQlNOd0crMWM4SHdFUGlTZzJLQ3ZqcWs5eGY5L3dRWkpPQlRGZHB5Vnh4MGh0ZkRVSFBOY3hDcTlObHI3TE5zY2EvK05pYyt4MlpWMGhHWGtFTmdIYm5PTVVDcU5hQzdvN3NZUjRqdnM0aEtlQUhKbmdYWnF0eHYzVzFiaERlY0N0K2RwQzRkTXNnZ0Z5Z2cwRGUvemRjWW9INVdTZ0VwOUMrZlFpa1JJTndsSmNYTU41TkwwU285VEFNcGgyektRV05PNUVvQXZvYm0vUmZVa1cwU2d6VkNXaU14RzRzaDY5WXphYnFxeDB1YU1uZmlmSGJ0Z3l4L1c0cmJxem5JWlJycUtIZ0xnQXduNlJWYlRXUGNYSnNEeWROTGMwS1ZFWU5ESWswSVJQTDVTMnV2Uk9seTFzeWZuMWNxdGcxSlplblJzaEZWbklWMDFKUCtDeC85US9TUVpTTUVvQWpBZjl1WUlJa2FNcVZLUVRLY2x0U1JTdjBJZWlTRDdvZWNtTm9aaEpyakdlNXBoNFBJRXVDaWExYnY4d0VYOEZxaXY5TnQxTVhEWkRmSXZKN3JKb2dZbXJaSlZ3dDhNQVlFVEFNZlBRcjN5Wkw3U0NRaXBuWVk0VVdOSy9ZTHgwSStaNWtMZGlBSjRJU3RXZUx6UDhUNG12TytqM1hxOWNRUXZzbDJpU1l4WU9vK2FNZ3ZEa2Y0MGhZNCs1cG9iVFRtQlJGQTZiY0RmU2prQTBGWjdQOTNSWkRZclU3a3loSkhTaEd4VEF1WW9jWlRiZ0xFNk9uOXlqd2VuKzBud0c2blVMcVFzRUhKalFTS1o1Y3N1by83dDJhWkZBMlVnMUUvS3ozYXF0eTBuQzBQanVrekpCU3dQcFpXTHhBYmJFQ0tYZ2E0WTRibkNwYnZ3d21zQnNocTBhNnlVUDQyb0tYcFBrNnFkYm92UGFRSi9UVEJkY1M1NVQvR0hNcVJZeXAySWpvaE9OMEF1MmdYeHQzL05VZ2ljcVdBQ09mNnlNVmFWajMxcW5oSndMN3FuQ1NSSW13Mkd1QlE2TkxrdWpqbVlBZ2YweE1janZoZVh2L0MzQjhrSXl2b0pNYk5BS21DdkNLUWNjeEM3eW5QTFFGeW15eUwzQUx5NVF6YlJaOEpXVm9nTUF2THh6QTdPU2JWbzFvSVBxcUprcTFJUmU5bXpwOEMxS012U3A4TTNSN21YTXR2eG5sK28yWGlWOVV2aGR6Q1N0TkEzWEJudGpuZG5BUG1aamFMbXR0ZG9NbUYxYXFtaEZvWDMyaEJMV042aEo0akFpUENDVWgzUjU0a3NWVE5wV3FxQ3d2OHhXekszUis1V0RCTVJDaDFlN1ZZNElEdUlrWmciLCJtYWMiOiIxZmYzNzJiYWI0ZDBiOTZmZWU0YWVjYjRlNjY1OTBmNjRmZGJlMWU4NTM3MjdiZWNmMmUyODE2ZjU1YTRjYTE2IiwidGFnIjoiIn0=', '2026-12-13 11:56:53'),
(19, 10, 'user', 'eyJpdiI6IjRWTGpTR0g2b0hQVnVvamluRWk1eHc9PSIsInZhbHVlIjoibjNUZldjQnMxSm9GWjU1dWJTeU1hNHM0alA1V000a0tIRGVvVGpqVmZHbVdrYU5RckxBRUVWMWJzdWdKTmNmQnEvZFFyaE8yZlNzRld2OGI5dDhneEhieEI5ZHo4RUNCb0xSMTBlUXZVaHAzK3o1c3hKdHJpQ3FWblkvc29IQnAiLCJtYWMiOiJlYzI3MzBiNjFlMGVkNGNmZTAxYWY4ZjQ2ZjhkZmMwNGQ5M2Y0N2FjNDJmY2VjODI5YWI2NzE5OTY4ZDFiNGI3IiwidGFnIjoiIn0=', '2026-12-13 11:58:06'),
(20, 10, 'assistant', 'eyJpdiI6IlFKdlZBbTkrdS9CVFBEeEowNllmelE9PSIsInZhbHVlIjoiQklGUHZyOGxHVjRSSTlPM1Z6R2krMm9xYVJxTU54ZVIyN1ErY0haaktrRFFwYldCdHc1V2Vaekhabms1Mm9GbVU4d3NyMWlDMmtsZHRqZ3k3OUlEQW9BbGJIbHZ5Vjg1R3pnZlloNXhNcldrQnQ1elFQeUZzUXExNDlIQnExbFl2YStpOUppdnpuS1R4OU1WWXZIRElVZ1oySDJJZytLVnY0cDVDV3pOcTE1L0FGYnJkOGRYcUpqT1FkWk5BMU56em1OTldyNmkzVFNvUkd4WlRIUkE1aytjMjI1UzdpQnNlbGR4VlppVVVyMUJLRWszU0c3ckdWeGZGdWc3MHpsUndvd3VrMER0Si9VbFRLWEg3VDhZeXdHdDZUY1RkWDRYUlZOZFdJYlY3VE9qZXE3My9BaXNZQ1FDRHdpSk5MN0JGTWs3NUFNb2w4T3dzdnFxWGJraG45MmpBb0RJV1dtTEUrSXlNNTB2Z2pzeVlmM3NwOEsrcWpMaHB4Rm1EcndZNHZtQVFURXN3SElJcEp1S250a3NqYnZSbUVEajA1aktpY01DQlpyRHJjYzNiQmdJZEhGRnNRVUFKZmdFcGNERy94SkxXN05VUTdMSDVXcGZKSnJEZDBRSzFEKzVZcDlNT2lZNDR1QXpJTy9mK25ZNUgrblBmTFJTa3JxK2NUNzI0QitPVjVadXpBQ2hCY2NQdVgrYit4MnBoeFoxbm1sRHRUVmNnN2hWelp2L1NleCtKdjBveFA1d1dCUEFxNktwQ0pVQ1Erb2tvSlZmYmZFcDdvelp3TWMvZmo1RmV0QW9ndmd0U1hUUXRucXpWK3RJQmphcUZyTmN1UjVTckcvSW4wN2dlUng0Mk9yNVB1UzJYZkNCRVBWMHVxNlRQZm9FV1dsQjZHTHNHelZTY2RJVnRvOHdRZlN1NUtKS0hXaWNzeXpReFZXNGMydENVMmcwU1lpcjFpVkxxMk10QTJZYUE1ZWV0aHZGVnpDVWZBMzQ2ZnRHVWdaNFMrWHByTXkxcTNnWnk4SmxhcHpOYWtaQkU4bUIwby8vdTE2aDBOYlY4RUQrMCtGa05GUFY1R3YzTzlpWVcwRnhBVFFCN1ZFR3hDKzNWcnc1UmFhUURpWUNCcUNXVlhVbFplT0czOHJaNXRoZ2NLeGthQ0hWbUFLZWEyczZ2UW1RM3V1eUY5TG1jbHU5cm1zN0tkRHZUWWt0RCtpRHoxdlNHZGNFbGtIVUZnWGRZSDdoSUhydW9sckJGSG1sT3ZiV3p3Q3R3U1FHZnoyZlJKMFg4WDhEU0FGN1hMM1JIa29Va3hNRnFxQmtaa25ROGI1T3ZnbzdSdGp2ckc1YU9UdXBKcVJKZ3dSMkhUeU5ZR01XdUY4Z08wSDJ5ZHJFN1lYc3M5OFIxL2ZySEhkTmM2K1VxcFBhKzdjWmVPQTJweEYzZCtVODZ4cmQ3SHFseHJyNU93dXhTcGxwWFoxWlFvdU5odWtPSFVVZUlCemRtWkNiZTlvN0djOGpQbm5WZWh5L1B2VHJoZmswbWM3Q0FPUWQwVGk4QUo1U0o1R1VBNDNYcDM2S3JWa0xzb3hMbzJjYXI0YnYxbk5YMml6TldJZzlOUFowTFlXUWx3TlVabUN0QldJRG5YM1ZlWktQQy84ZVZmZEtoM2xMU3V5Z0NvdkNaQkM5VTZwclRSRzBLTWRGaDk2UENQbWtESWNCQUNLOGpnbXo4WUJzZmVzYlFDeVhlVXJXU01waEk0a0x2dmhSOWxkendLRDc0OFV5ejA4MTE2NUF4eSs2dTcwcTVkV3Y0VVFLWVdQVzFhU1IvdUwwaG9ITXhzeFJRQndBMFY2RXA4RmI0WGdQdnRCWEpUYjJ0bGhyZTcrUXl5ZUJDTGIyczNsK0tDSFFqT1BGWGpLZldzUHQ5a0pCVlNiVnVUY0lJcnZCUktIakQyYU9ZWGJ0RlU5K2JIelJKbkZkRm44M1FqZWpSRERXZG9nQzdZRnFIUnVBSEo1YXRnbnBhUUMvNjgvMEt1N1JkYitEdlo4SUQ5eW52VFJGM01LRm9YSTI0YUY3ZFduM2lwZkNmTUxKdmM3TkVPMGwxclgwVHdFamxZUG9uK2lDaXg2cW04MmpteWJPMmw0eVMxMkZlMG95bHJXNUl6MXJsNXE4SVFneERoMDNIVjlkektYOFVZeCtvV0kvdnN4L2hRTlVZN1BUTStFRmk3ZUFWTVFRZHR4YU00VU8xUEszNDZtUlJIMmtibWhnbVpabitjcGtvQ0dtOTZpdFFDRjRvMjAwVmY5M05ua01mb1FQMnA3UTNYeDdGRENUbjVoUFN0UVdyTjV1enZSd2tqZmhuZ0VkUXR4UXBDdUxXbmFUem8weEZzNjQrSkx2UktZdFZMeHI3TEtjYm5GTGIwR0pmbTJkZE4xc3RCbE5YTlBZaWpzOXBldjFNd0RqbnEwTTczMDA3SEI3V3IzeU1SLzk0K2YrenVFZjYzTk91YmoxWVpSV3RUTDFOTGNrN0YxWmthaVVNREowMGpvRTErZ1ZGa2V1ZGRpbk1LU2lsbVJ5ZjVsc2UxeDVMUHZEY0JVd0daY3YzVWRrc09RNHl4MGxlcXFONnFkbVFSaGd1eEFkOTFydnBENmVjUm5seCtGTkp2Mmc5TmFtSmFHcmhsY3ZUYkpjYWJleXNIK2hKZ1dCUVdJMUJvNkwwVU02d052NjVieDcwSFh1SGJTU1crMXkyckl3Z0c3dmRZMnBUTUE1MlZPT1NTVEJ1bjlXNWdKYXFzUkVxSGdzYmpkbnBoRWNXRFhnZG83NjRvdlRNQlpsNDBKRzUzbXlMZ1FwbDczcmtlVnhRL1lqOTZ6TDVLcU1uNllzUTk2NnlwVi9JZncyckNYL3paTXVXSXc3dDFhSEEzcWo0WEo2cEdQSU5lOEt6UEJrL1J5MTJ6b1B1aGhpWGN3UkZZRWpMNkh4RXdXcVpkM2dZUVRkMVlzeGpjOUsrS2lBdGxTaUxmNmV1clBsTSszVHZvRGJ3bW92RGhqbTdxTjFRalUwa014TU1aWlc2MFVwa1F1K2FGODU2b3RVNlhJM1dhL2RlRHljdnBMTmhJTGVQKys0TVNhclA5eWZQOFhJMXVZenhRdFQwWDhFSUQrWmhtU0pwa2cwWmlwNDhoUk4vOU1DaFhHQUp1TTMwQ2lOR3hxV28vTVJZYitENGZVWnNUNTlxek5EQ0E0UzlXQzdETE9PaU5ZSU5uOVNRZGZqcmk4MHNWcDZNTGg4UlVOKzJ1aUpYWEdWZzgxYUIzWXpyYnduRUN3ZVIxaWtnTXd2YXFCNlh2WWRDV3NUaW5DR2dtZERqK2hIbDNsRzdOV2ovajlJWmh3UndkeENTSWMwTzdKLzduZVdyR3MrYmdrOGdsUmhFTHk3V3lLL0ZTWmk0bnUvbG9EOTIzVCtBV3dnaWkvVFRCVjlNT3JxZVlHRSsrYlhBRkE2U2dmbFBoLzFwNmk1N2drOVhEUm0iLCJtYWMiOiI3NzRjNzliMjFmYTE2OWI1NmEzM2Y2N2QzNDAzNDEzYmYyMDllMmFmYmZjYTJjMTk1NzY1OGQxZjkwMzM1YzQ3IiwidGFnIjoiIn0=', '2026-12-13 11:58:10'),
(21, 11, 'user', 'eyJpdiI6ImpIN2syOWU4eW1hZFl6TENlQ29jeGc9PSIsInZhbHVlIjoiYWlycDhLa0RreVdtVUV0ZHJZd3Bvcm8zbmRlb2kxRUtEY2Z0blhtVVVFUitlVXF3T294QmhXZWhIdTdSVmVrWiIsIm1hYyI6ImE5NTg5ZjIwNTExYWZmOWEzMjkxYWY3MDMyZGNlMWMxN2EwY2RlYmJmMjRmMGM2ZDA5OTQ5MGM4NDZlZjA0OTEiLCJ0YWciOiIifQ==', '2026-12-13 12:24:06'),
(22, 11, 'assistant', 'eyJpdiI6IkJSSG9XYUZnZWJnblZuaXRwakc5WEE9PSIsInZhbHVlIjoib21yTWZsZ093WlhyV0VzUU96WTcyQ2N2Q01xeSt4Wkk1dHl6azljSEY1QVB6RVB2VTZ5eVk4elN6NjJQZWN1SkhWRGhzMTVmNm5xZk1oNU9TYUROQVRrZWNyY3VpT21hdWgxWlFtVndPRnltMnFwSGpwVTZzcjJQdEp6NDlwWVZnVlRDbCtMS3VxZlYyaFNFNUJqLzlRVTVZUnorUTh0T1Q3RWpuUVhoU2J4K3RBS0Jzc2E4VmZHVnpNMzFxL1NmaGZROWtKTnEzazBid2V6U3dTN2Z1Snd0U1BmYkRPRE5uL2Y2S3hzcUFoMFpWUmxZNmd5UTVVZnUvYUUySlVPdzZKdHNRampZbDZZQU1OckQwaG1GME91VVR4MWdXYk5SMExQcm5LYmFuQVBzVVJwTFB4aUthdkx6Um81Qkd5SVZEVlpnajgydGhNem5BVXdFcUdJbzlRdC9IZkg2elRyNTVjT3NBRmhHR0hJSm0rWGI1dm5sT0VJVC9zY0hoM21OWDhDWElldU9JblpwdFdMMm1WdlVaZjArbXU3SDQ5aW94UzdZaElhbTJ6ekI2Y2RnSWdkOGllRTRkWUtha3BsSHpMSWlubEJoY2ZFYzdxb2VGTzIwQmZVTGNNaUVxMDdKY254QXlPeVY5S1lDTEdUOFNERDBQZzZ3S1YrNExhTDVuV3UrZmpVZFFjb2VYVnI4Sk16aHU0bGZVNW9Mb3UzSk9nS3ZUN1p6dE53Q3VmSmhKK3llMlYzZ05NZXQxMWNUVlgyYzNSd2gwOWcveHYzU2ZqSHJrZFhNZEtpOFoxODVvSGdGb3p5MitMd2NDZmNxRktIYUFFSllPelNhMURrMGFyWTNYZXNqL2ljam44NDNiRUhWZ29XZm1kZHpzamVhUFJtOHVDdnZVa2JBalc2MnZiSFBRMmlzTmxBZzQwbVljMUo4b1hGL2phWU85K3dTSEthaDUvK3lSRm9Pamd6aFl2MytINlMxdlJVSXFTZG44anZBUHU0K250VjRCb2E0LzIrMzBUaktKbHlndzJQZkY2aEx3T3c0bWhEdmhMenFoUGJCeWVQQWNlUT0iLCJtYWMiOiJlY2M0ZTdkZTRkZDRmMTYxMTJjNGU5NjJhMmY0OTJhMDY3ODlkZjE5MjYwNDFiYzZhY2UzMGU3MmU3ZjA4MDQxIiwidGFnIjoiIn0=', '2026-12-13 12:24:08'),
(23, 12, 'user', 'eyJpdiI6Im1MYVNuWVpSOGU5VlVDbXczalczRXc9PSIsInZhbHVlIjoiRXlQNVpqcWE0TXVod3NFTjNJU2xrYXByZm1NNDBWclB1YXJzeVNFYVhJND0iLCJtYWMiOiI0MmIyOTE4YjU3MTgxOTY4YTMzY2I4ZmU1MGIzNDFiNmVjZDdjNGNhMTVkODA2ZmQxODIwMzhjNmIzN2QzZmIwIiwidGFnIjoiIn0=', '2026-12-16 17:41:26'),
(24, 12, 'assistant', 'eyJpdiI6IkJnMk1hMC94Z3d5UzlnWGs3TWhyVEE9PSIsInZhbHVlIjoiS3VRY0daT0JRQ1Z6WE9DRW8xOG9UM3dEeWF3RHpPcjFYVExNazdGQS9lVUQ5eGtxODRCY09DVE95MGVoRjhDYkt5VkdaL3A0VVNXY3ZyblVmaFczSGFCWHJUb1JhTEpDMDd5aFpWQzV1SlFTa2lhZGtHWWRjQVVhdWgxOEl4MEFaQzJVZWRlY044M1lYUkxlUks0bXZab0VxM3NEQlhjN1JpMi9mbXowdTQ1ZE4yczRZR25xcVRTdy92TlZuTFBFcWJNZFZ1ZFU0aktJT1NJbkpVMnk1YWlha252QVZaZ2ZXL09Wem9pY0tNMDBHNGZ4cW05WUFPWXQyMmU5NmdQTzM5RWNOVGRyeVY2TEFqZzVLK1pSVXYrUEpDRUFPRTczTlNzcDIyd3VDeWZ4MlBYUDR2aUZvb2Y2RVFTSnpGVjNTRFRzUTBudnI3UTR3QzZCbXJjSFlrckZ2cVhQOE5ZMDh6SytRVXQzbVFHQlFzUjhKNXZZS3U0cmZwL2VOM3JqOWlqdWdyNkxZQW1GK244Q0RIK3prZz09IiwibWFjIjoiMzc1ODM5ZWFjNWQwM2MwZmQ4NGVkYTVjOTUyMGNkMGE0ODI2NWQ5OGY1M2E2MzAwYmNmZDJmYzUxNzA3NDVmNSIsInRhZyI6IiJ9', '2026-12-16 17:41:39'),
(25, 13, 'user', 'eyJpdiI6IlNBQlJmSDcyU2Q1a0VJY3haY1R3U3c9PSIsInZhbHVlIjoiZUswcUtIQlVpM0dmNXF2WC9tVTRxUT09IiwibWFjIjoiYzQ1YjNjMTBmOGQ5NzUxZTAwYWYzYzZkMzQ0MTQ5MDhiNGZmZTBjZGVjY2MxODlhZWU4MTU1MGIwOWZiNjZjYiIsInRhZyI6IiJ9', '2026-12-20 14:43:03'),
(26, 13, 'assistant', 'eyJpdiI6Ii9sYlBOdlhHNkFGUFFwV1NXUlNWQmc9PSIsInZhbHVlIjoiYk5oOVZ3Qml3N0NHbXJsUFczbmU0TlM3ZjViazFRY3hGcG5QemVsKzlwNEoybjlBbGRackk0aWx3M1pJS1NzRjBMV1prd2ZodmFlQXJtZklicTM2OURaQ3Z3NDN1THgxMnp3QzFyL21lMWxYY0x5dlU0Rk50R1lHQkVLZmhGUXQraEJFa3BDTFB4bHg3VFI1V1pFdFR0UUlzdlI1SHlrTWszb3pYeStVaTZuR1pKbTFKZm1xY1YzWlh3T0JUSnZqQzhlOEpYUjZ2MWxmeE9KVnFjV0l3TGJGcnB5TDhMYm9WK29PcHJIZUd6VW1menI1U2V1QXJXOW14dUpncUVLRmV1c2NpaVVWbnQ0Rm1RTk1WL0Z2enc9PSIsIm1hYyI6IjAyZjMxYTJkY2YwMjg5NTI5NWVlYzg2Y2RhOWJmZTY1NThiNzQ4N2VmYjhkMmY4YTFhYzFmMzlkY2I2MDQ2ZWMiLCJ0YWciOiIifQ==', '2026-12-20 14:43:05'),
(27, 13, 'user', 'eyJpdiI6IkZ2aUMxMFlFODlOVGk0OXVxa2NaL1E9PSIsInZhbHVlIjoiZFRoZU44RUpLWmpUNGtzNVdOVW5nb2tlQkpXTzllR0ZmME1kZGoyNkh1RUxiWlVwTXdIL3dpcXpmdjVPeTR2ZnBuNDBZRjBCaURpZUFkdmRmeWpxYXc9PSIsIm1hYyI6IjJkZGVlMmYyYTA4NTQ0ZGEzODUwZDUxODk1OGU0ZTY5MGI0YmJkODliNjRiMzcxMzdhYWFlYzZjNTIzYmYxZmMiLCJ0YWciOiIifQ==', '2026-12-20 14:43:22'),
(28, 13, 'assistant', 'eyJpdiI6IkhXdHR4RDdNYU12SEg1cFpBbDl5Zmc9PSIsInZhbHVlIjoiQXZJM2IzOEcvdEpnYTluRlMzRWxIdVVqTFB6ZFpuRUdrbTdTcVlVRkozc09laGtiSnJtRFgrNDBWYXdSS2dTK0x5NnRTcG11L2JvRTlzQ1FiRWwxam42c1h5RTVaUmU5RXhOZVZMbEpOYStRbG1EblYwTGh0b1VOUm8wUWR0bUFzbXp5eGZ1NVlxM3JJL2htUVI0Nm9tbjFtNGNOZ205TEcvUmdlMXlKZUIvWlNoWitxZVYwdE9qYlZhM1JDUXlZWThINm1ERTlJaVZNREFLeGkxU0UveGQvNVU0TlpLTmNhd2luRk1BUkV2WlhzM09WTTdkaGF5bFZZWVNBa24yVWZ5aDE5ZExUelI3QUZNamJzSTI1THV6S3FIV3BUVUJUcm42eEZJTXpyU2RVYjlQNXA5d05qbjhpeEd4cHBhb0RoR3VYdjVzUU9SUVUyYStqQU4vTjRZSUV5MS9yZ00yVlFvbWVtVExQVi9lQjdhZVMxSG83QldZVy9nN0wwbWlWUXExb0kwYldMaFJEOTAwME1HNDdYTDF0RVJNTWcwTnBvTjYxdExlUnNxb0VVKzlGYXNUZmQxeW9SOS9IMGVpNkZTYmdrVXcyOVQvd0IycmlMOXM1QVZwQ1dQTUFKRmFQdnU3MHpoQWZhMXBxSzZrVlRIcTkvVjNyd3RmMFdxSGI0Mys0WDl2MkMxNElHUGlUK0NxUzkyRjNmVGRrVDRyU09qczEvWEUwU2RPNWZKd2ZUMkltU213M1hyVG53akFqNENVVmJEaW9waDdic013Q094K21rUVQxSEVhS0g1cW1EaWoxZzF6MEREMzhTWCt0QTYrSXdlNFNNTC8rQ1R0eUhBdDdIN0ZWa3luc3cyVUswVEVJOXRmdy80UnhSblNqQXNBNDMyM1p0c1p3QURwTS9tRzdDT1pNV2tKMnBKQU5BZHU3a0g0MnZ4OERBZXdvY2Rmd20yYzluR1NFSTV6QUtyQlZXZWZJVGF0ZGhDS0k5Y0NlSGlyYlRlYiszamo1SDBLbm5ML1cyM2RFSTdCS0ZhUDdFT3VHVXRhNnYwUkpjWm9jbUVwY1BONlJMSDNneWx5MDZwZU0rbzhKaVgvSE9NeWhJcWVvNEI4Zit0QWNJcFRNeUExLzlLZHBZV3hzVStzbkc1TDVEcVlDalNIQjZnRWZOb0h3Q1RUM3ZST0d4SmNaT1BrcUJpL1o1VmdlODhhVGZmK0Z1cnBYSGNlTmRUTU5GZnQ3dDMzRW82eDhidzlIeXhnUzFOT2JySnpxMHFidzc2aHdjSlNPQk45ZitBY1hzSHdyd1ZXTVA5U01IMVN2L0lSU0NBWFdSZ21QWkpjUmdIcVNyNlBHZE9SS0lPVHlkaHdENXQxdEtMRXlwSm5sS1ZTTmZzZ2Ryb2Zlc0FGTm5kdWRvNHM9IiwibWFjIjoiMzVhYTcyNTUzNTE4NWQxYTJkODRhOTJlNTI1M2ZlNmZjMTg5OTBkYWNiMjJkZDE4OTRiNzZiZjM5ZmRhOTUzYSIsInRhZyI6IiJ9', '2026-12-20 14:43:24');

-- --------------------------------------------------------

--
-- Struktur dari tabel `chatbot_session`
--

CREATE TABLE `chatbot_session` (
  `id_sesi` bigint UNSIGNED NOT NULL,
  `id_user` bigint UNSIGNED NOT NULL,
  `judul_sesi_encrypted` text COLLATE utf8mb4_unicode_ci,
  `waktu_mulai` datetime NOT NULL,
  `waktu_terakhir` datetime NOT NULL,
  `status` enum('aktif','selesai','dihapus') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'aktif'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `chatbot_session`
--

INSERT INTO `chatbot_session` (`id_sesi`, `id_user`, `judul_sesi_encrypted`, `waktu_mulai`, `waktu_terakhir`, `status`) VALUES
(1, 2, 'DEMO_ONLY_NOT_ENCRYPTED: Cerita hari ini', '2026-10-28 19:00:00', '2026-10-28 19:05:00', 'selesai'),
(2, 3, 'DEMO_ONLY_NOT_ENCRYPTED: Mengatur jadwal', '2026-10-29 20:00:00', '2026-10-29 20:03:00', 'selesai'),
(3, 4, 'DEMO_ONLY_NOT_ENCRYPTED: Refleksi', '2026-10-30 08:00:00', '2026-10-30 08:02:00', 'aktif'),
(10, 2, 'eyJpdiI6IlpsVlgvQUExb0NoT1RsTkhSa0VyNnc9PSIsInZhbHVlIjoiZlNIaFN2QTZOSlAzTlR2Tk9rRm9GNEVQRmZqeUM0cFlKOEx3TnNERmFBeG9admZDc1ZnNHdtMXNJRzcxcjJiayIsIm1hYyI6Ijg4ZjM5OWI3NzBmOTliODZmMmFhMzI5NjYwZGQ1MmZmZTlkMzNjMTlmNDU3OGM5MDMwYTg0OGYyZDc4ZDFmMDIiLCJ0YWciOiIifQ==', '2026-12-13 11:55:46', '2026-12-13 11:58:10', 'aktif'),
(11, 2, 'eyJpdiI6Ik53ejJaYTFiODU4Ly8yZkJ5eDdDUFE9PSIsInZhbHVlIjoiWUtWRy9SMHhpNDkxTnFlYUcvUnpHd2Y5bG9BcWwwNDlGUXFDZUlTcW1iNmVndW8zSitKUXdTaVJpNlNaL1piYiIsIm1hYyI6IjAxYWI3MjI0ZDc2ZjlkNzY2OWMzYmNkOTViMGE4MTdlMjQ0MDA5NzM1NWI1MTE1OTQ3YmM5OTFkMTMyMDZhNGIiLCJ0YWciOiIifQ==', '2026-12-13 12:24:06', '2026-12-13 12:24:08', 'aktif'),
(12, 2, 'eyJpdiI6IndQeHBjMXZFVEVsRm9QcEVsUHQ5Q1E9PSIsInZhbHVlIjoidW9qR3Fld3VtVHdORmpxYzdIaU9YaFYzVjRhM1d3M3NWWHkrVjR2YktOdz0iLCJtYWMiOiIzYWFjZDhjNDA0MGQ4ZWM3NmY4YjI1Nzc3NWQ5Y2NmNGJhOWE2ODRhMjhlYzU0OTE5MDEyZDFiOTE4MzMyODRjIiwidGFnIjoiIn0=', '2026-12-16 17:41:26', '2026-12-16 17:41:39', 'aktif'),
(13, 2, 'eyJpdiI6InUvb3JaSWloOEZwa1NVVFJYcDZYZXc9PSIsInZhbHVlIjoiWUNZRkxhOHo4ZzZ1a3g1NnlrNVZHUT09IiwibWFjIjoiNDhiOWE0ZjlhOWYzOGI4YmNlYzU5ZWI5MGMwNzc1OWI0YTJhYmE1Y2EzMmMyNDAwODdiZjIzNmRiNjA5ZGQ1MSIsInRhZyI6IiJ9', '2026-12-20 14:43:03', '2026-12-20 14:43:24', 'aktif');

-- --------------------------------------------------------

--
-- Struktur dari tabel `forum_komentar`
--

CREATE TABLE `forum_komentar` (
  `id_komentar` bigint UNSIGNED NOT NULL,
  `id_postingan` bigint UNSIGNED NOT NULL,
  `id_user` bigint UNSIGNED NOT NULL,
  `isi` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `anonim` tinyint(1) NOT NULL DEFAULT '0',
  `status` enum('aktif','disembunyikan','dihapus') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'aktif',
  `tanggal` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `forum_komentar`
--

INSERT INTO `forum_komentar` (`id_komentar`, `id_postingan`, `id_user`, `isi`, `anonim`, `status`, `tanggal`) VALUES
(1, 1, 3, 'Saya biasa membuat daftar tiga prioritas.', 0, 'aktif', '2026-10-27 18:10:00'),
(2, 1, 4, 'Jadwalkan istirahat juga ya.', 0, 'aktif', '2026-10-27 18:15:00'),
(3, 2, 2, 'Terima kasih sudah berbagi.', 1, 'aktif', '2026-10-28 19:10:00'),
(6, 6, 2, 'shibaiiii', 0, 'aktif', '2026-12-13 11:45:44');

-- --------------------------------------------------------

--
-- Struktur dari tabel `forum_like`
--

CREATE TABLE `forum_like` (
  `id_like` bigint UNSIGNED NOT NULL,
  `id_user` bigint UNSIGNED NOT NULL,
  `id_postingan` bigint UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `forum_like`
--

INSERT INTO `forum_like` (`id_like`, `id_user`, `id_postingan`, `created_at`) VALUES
(1, 3, 1, '2026-10-30 13:44:09'),
(2, 4, 1, '2026-10-30 13:44:09'),
(3, 2, 2, '2026-10-30 13:44:09'),
(4, 2, 3, '2026-10-30 13:44:09'),
(7, 2, 6, '2026-12-13 04:45:35');

-- --------------------------------------------------------

--
-- Struktur dari tabel `forum_postingan`
--

CREATE TABLE `forum_postingan` (
  `id_postingan` bigint UNSIGNED NOT NULL,
  `id_user` bigint UNSIGNED NOT NULL,
  `judul` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `isi` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `anonim` tinyint(1) NOT NULL DEFAULT '0',
  `status` enum('aktif','disembunyikan','dihapus') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'aktif',
  `tanggal` datetime NOT NULL,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `forum_postingan`
--

INSERT INTO `forum_postingan` (`id_postingan`, `id_user`, `judul`, `isi`, `anonim`, `status`, `tanggal`, `updated_at`) VALUES
(1, 2, 'Cara membagi waktu', 'Bagaimana kalian mengatur kegiatan kuliah dan istirahat?', 0, 'aktif', '2026-10-27 18:00:00', '2026-10-30 13:44:09'),
(2, 3, 'Cerita hari ini', 'Hari ini saya mencoba latihan pernapasan.', 1, 'aktif', '2026-10-28 19:00:00', '2026-10-30 13:44:09'),
(3, 4, 'Rekomendasi aktivitas', 'Jalan santai sore membuat saya lebih rileks.', 0, 'aktif', '2026-10-29 17:00:00', '2026-10-30 13:44:09'),
(6, 2, 'aku merasa sangat capek hari ini', 'aku merasa sangat capek hari ini', 0, 'aktif', '2026-12-13 11:45:24', '2026-12-13 11:45:24');

-- --------------------------------------------------------

--
-- Struktur dari tabel `forum_repost`
--

CREATE TABLE `forum_repost` (
  `id_repost` bigint UNSIGNED NOT NULL,
  `id_user` bigint UNSIGNED NOT NULL,
  `id_postingan` bigint UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `forum_repost`
--

INSERT INTO `forum_repost` (`id_repost`, `id_user`, `id_postingan`, `created_at`) VALUES
(1, 4, 1, '2026-10-30 13:44:09'),
(2, 2, 3, '2026-10-30 13:44:09');

-- --------------------------------------------------------

--
-- Struktur dari tabel `hasil_asesmen`
--

CREATE TABLE `hasil_asesmen` (
  `id_hasil` bigint UNSIGNED NOT NULL,
  `id_user` bigint UNSIGNED NOT NULL,
  `id_asesmen` bigint UNSIGNED NOT NULL,
  `id_hasil_awal` bigint UNSIGNED DEFAULT NULL,
  `tanggal` datetime NOT NULL,
  `skor_stres` int UNSIGNED DEFAULT NULL,
  `skor_kecemasan` int UNSIGNED DEFAULT NULL,
  `skor_depresi` int UNSIGNED DEFAULT NULL,
  `skor_total` int UNSIGNED DEFAULT NULL,
  `interpretasi` text COLLATE utf8mb4_unicode_ci
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `hasil_asesmen`
--

INSERT INTO `hasil_asesmen` (`id_hasil`, `id_user`, `id_asesmen`, `id_hasil_awal`, `tanggal`, `skor_stres`, `skor_kecemasan`, `skor_depresi`, `skor_total`, `interpretasi`) VALUES
(1, 2, 1, NULL, '2026-10-27 10:00:00', 2, 3, 1, 6, 'Skor contoh, bukan interpretasi klinis'),
(2, 3, 1, NULL, '2026-10-27 11:00:00', 3, 1, 2, 6, 'Skor contoh, bukan interpretasi klinis'),
(3, 4, 1, NULL, '2026-10-28 09:00:00', 1, 1, 0, 2, 'Skor contoh, bukan interpretasi klinis'),
(4, 2, 2, 1, '2026-10-28 10:00:00', NULL, 4, NULL, 4, 'Tindak lanjut contoh'),
(5, 3, 3, 2, '2026-10-28 11:00:00', 4, NULL, NULL, 4, 'Tindak lanjut contoh'),
(6, 5, 1, NULL, '2026-11-05 21:54:15', 10, 8, 6, 24, NULL);

-- --------------------------------------------------------

--
-- Struktur dari tabel `jawaban_asesmen`
--

CREATE TABLE `jawaban_asesmen` (
  `id_jawaban` bigint UNSIGNED NOT NULL,
  `id_hasil` bigint UNSIGNED NOT NULL,
  `id_pertanyaan` bigint UNSIGNED NOT NULL,
  `nilai` tinyint UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `jawaban_asesmen`
--

INSERT INTO `jawaban_asesmen` (`id_jawaban`, `id_hasil`, `id_pertanyaan`, `nilai`) VALUES
(1, 1, 1, 2),
(2, 1, 2, 3),
(3, 1, 3, 1),
(4, 2, 1, 3),
(5, 2, 2, 1),
(6, 2, 3, 2),
(7, 3, 1, 1),
(8, 3, 2, 1),
(9, 3, 3, 0),
(10, 4, 4, 2),
(11, 4, 5, 2),
(12, 5, 6, 2),
(13, 5, 7, 2);

-- --------------------------------------------------------

--
-- Struktur dari tabel `jurnal`
--

CREATE TABLE `jurnal` (
  `id_jurnal` bigint UNSIGNED NOT NULL,
  `id_user` bigint UNSIGNED NOT NULL,
  `id_mood` bigint UNSIGNED DEFAULT NULL,
  `judul_encrypted` text COLLATE utf8mb4_general_ci NOT NULL,
  `isi_jurnal_encrypted` longtext COLLATE utf8mb4_general_ci NOT NULL,
  `jenis` enum('permanen','sementara') COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'permanen',
  `status` enum('aktif','sampah') COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'aktif',
  `tanggal` date NOT NULL,
  `expires_at` datetime DEFAULT NULL,
  `deleted_at` datetime DEFAULT NULL,
  `purge_at` datetime DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `jurnal`
--

INSERT INTO `jurnal` (`id_jurnal`, `id_user`, `id_mood`, `judul_encrypted`, `isi_jurnal_encrypted`, `jenis`, `status`, `tanggal`, `expires_at`, `deleted_at`, `purge_at`, `created_at`, `updated_at`) VALUES
(1, 2, 4, 'DEMO_ONLY_NOT_ENCRYPTED: Hari produktif', 'DEMO_ONLY_NOT_ENCRYPTED: Saya menyelesaikan beberapa tugas.', 'permanen', 'aktif', '2026-10-28', NULL, NULL, NULL, '2026-10-30 13:44:09', '2026-10-30 13:44:09'),
(2, 2, 3, 'DEMO_ONLY_NOT_ENCRYPTED: Catatan sementara', 'DEMO_ONLY_NOT_ENCRYPTED: Hari ini cukup tenang.', 'sementara', 'aktif', '2026-10-29', '2026-11-10 00:00:00', NULL, NULL, '2026-10-30 13:44:09', '2026-10-30 13:44:09'),
(3, 3, 2, 'DEMO_ONLY_NOT_ENCRYPTED: Banyak kegiatan', 'DEMO_ONLY_NOT_ENCRYPTED: Saya merasa lelah.', 'permanen', 'aktif', '2026-10-29', NULL, NULL, NULL, '2026-10-30 13:44:09', '2026-10-30 13:44:09'),
(4, 4, NULL, 'DEMO_ONLY_NOT_ENCRYPTED: Rencana besok', 'DEMO_ONLY_NOT_ENCRYPTED: Saya akan berjalan santai.', 'permanen', 'aktif', '2026-10-29', NULL, NULL, NULL, '2026-10-30 13:44:09', '2026-10-30 13:44:09'),
(5, 4, 5, 'DEMO_ONLY_NOT_ENCRYPTED: Momen menyenangkan', 'DEMO_ONLY_NOT_ENCRYPTED: Saya menikmati waktu bersama teman.', 'sementara', 'sampah', '2026-10-27', '2026-10-28 00:00:00', '2026-10-28 00:00:00', '2026-11-04 00:00:00', '2026-10-30 13:44:09', '2026-10-30 13:44:09'),
(6, 5, NULL, 'Coj1i3GLZPb7jnp11IV+YyTTe7VQIY1aywrC4+n3qNhzx9Sg4XQhQdptxSfeGApLue1Rd/GrQQ==', 'uRfleKZM7NxEQPYzYWSpWoRsfUQ1gGDgbj3nM+WX4QDXZ03ooYptL2HtpSCdiLl0VJYtHkvXLfNOiR51W7mcLL/ZEG0HygM9cJszb+SkwQ==', 'permanen', 'aktif', '2026-11-05', NULL, NULL, NULL, '2026-11-04 19:51:54', '2026-11-04 19:51:54');

-- --------------------------------------------------------

--
-- Struktur dari tabel `like_relaksasi`
--

CREATE TABLE `like_relaksasi` (
  `id_like` bigint UNSIGNED NOT NULL,
  `id_user` bigint UNSIGNED NOT NULL,
  `id_materi` bigint UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `like_relaksasi`
--

INSERT INTO `like_relaksasi` (`id_like`, `id_user`, `id_materi`, `created_at`) VALUES
(1, 2, 1, '2026-10-30 13:44:09'),
(2, 2, 4, '2026-10-30 13:44:09'),
(3, 3, 5, '2026-10-30 13:44:09'),
(4, 4, 3, '2026-10-30 13:44:09');

-- --------------------------------------------------------

--
-- Struktur dari tabel `materi_relaksasi`
--

CREATE TABLE `materi_relaksasi` (
  `id_materi` bigint UNSIGNED NOT NULL,
  `judul` varchar(150) COLLATE utf8mb4_general_ci NOT NULL,
  `deskripsi` text COLLATE utf8mb4_general_ci,
  `jenis` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `kategori` varchar(100) COLLATE utf8mb4_general_ci NOT NULL,
  `thumbnail` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `durasi_menit` int UNSIGNED DEFAULT NULL,
  `status` enum('aktif','nonaktif') COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'aktif',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `materi_relaksasi`
--

INSERT INTO `materi_relaksasi` (`id_materi`, `judul`, `deskripsi`, `jenis`, `kategori`, `thumbnail`, `durasi_menit`, `status`, `created_at`, `updated_at`) VALUES
(1, 'Suara Hujan', 'Audio hujan untuk relaksasi', 'audio', 'musik alam', 'demo/hujan.jpg', 10, 'aktif', '2026-10-30 13:44:09', '2026-10-30 13:44:09'),
(2, 'Musik Piano Tenang', 'Musik instrumental', 'audio', 'musik', 'demo/piano.jpg', 8, 'aktif', '2026-10-30 13:44:09', '2026-10-30 13:44:09'),
(3, 'Meditasi Pemandangan Laut', 'Video relaksasi visual', 'video', 'meditasi', 'demo/laut.jpg', 5, 'aktif', '2026-10-30 13:44:09', '2026-10-30 13:44:09'),
(4, 'Pernapasan 4-4-4', 'Latihan pernapasan berpola', 'timer', 'pernapasan', 'demo/napas.jpg', 3, 'aktif', '2026-10-30 13:44:09', '2026-10-30 13:44:09'),
(5, 'Grounding 5-4-3-2-1', 'Latihan perhatian pada lingkungan', 'timer', 'grounding', 'demo/grounding.jpg', 5, 'aktif', '2026-10-30 13:44:09', '2026-10-30 13:44:09');

-- --------------------------------------------------------

--
-- Struktur dari tabel `migrations`
--

CREATE TABLE `migrations` (
  `id` int UNSIGNED NOT NULL,
  `migration` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `batch` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '2026_10_31_112929_create_personal_access_tokens_table', 1),
(2, '2026_12_13_000001_create_sessions_table', 2),
(3, '2026_12_17_000001_add_kategori_audio_to_relaksasi_audio_table', 3);

-- --------------------------------------------------------

--
-- Struktur dari tabel `mood`
--

CREATE TABLE `mood` (
  `id_mood` bigint UNSIGNED NOT NULL,
  `nama_mood` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `ikon` varchar(100) COLLATE utf8mb4_general_ci NOT NULL,
  `nilai` tinyint UNSIGNED NOT NULL,
  `deskripsi` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `mood`
--

INSERT INTO `mood` (`id_mood`, `nama_mood`, `ikon`, `nilai`, `deskripsi`) VALUES
(1, 'Sangat Sedih', 'mood_1', 1, 'Mood sangat rendah'),
(2, 'Sedih', 'mood_2', 2, 'Mood rendah'),
(3, 'Biasa Saja', 'mood_3', 3, 'Mood netral'),
(4, 'Senang', 'mood_4', 4, 'Mood baik'),
(5, 'Sangat Senang', 'mood_5', 5, 'Mood sangat baik');

-- --------------------------------------------------------

--
-- Struktur dari tabel `notifications`
--

CREATE TABLE `notifications` (
  `id_notification` bigint UNSIGNED NOT NULL,
  `id_user` bigint UNSIGNED NOT NULL,
  `judul` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `pesan` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `tipe` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_read` tinyint(1) NOT NULL DEFAULT '0',
  `data_payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin,
  `scheduled_at` datetime DEFAULT NULL,
  `sent_at` datetime DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ;

--
-- Dumping data untuk tabel `notifications`
--

INSERT INTO `notifications` (`id_notification`, `id_user`, `judul`, `pesan`, `tipe`, `is_read`, `data_payload`, `scheduled_at`, `sent_at`, `created_at`) VALUES
(1, 2, 'Aktivitas harian', 'Ada kegiatan untukmu hari ini.', 'aktivitas', 1, '{\"screen\":\"aktivitas_harian\"}', '2026-10-29 07:00:00', '2026-10-29 07:00:05', '2026-10-30 13:44:10'),
(2, 2, 'Pengingat mood', 'Bagaimana perasaanmu hari ini?', 'mood', 0, '{\"screen\":\"mood_tracker\"}', '2026-10-30 20:00:00', NULL, '2026-10-30 13:44:10'),
(3, 3, 'Waktunya relaksasi', 'Coba luangkan waktu sejenak.', 'relaksasi', 0, '{\"screen\":\"pojok_relaksasi\",\"id_materi\":5}', '2026-10-29 18:00:00', '2026-10-29 18:00:05', '2026-10-30 13:44:10'),
(4, 4, 'Aktivitas selesai', 'Terima kasih sudah menyelesaikan kegiatan.', 'aktivitas', 1, '{\"screen\":\"aktivitas_harian\"}', NULL, '2026-10-29 19:05:05', '2026-10-30 13:44:10'),
(5, 5, 'Selamat datang', 'Mulai perjalanan harianmu bersama Curhatin.', 'sistem', 0, '{\"screen\":\"beranda\"}', NULL, NULL, '2026-10-30 13:44:10');

-- --------------------------------------------------------

--
-- Struktur dari tabel `notification_deliveries`
--

CREATE TABLE `notification_deliveries` (
  `id_delivery` bigint UNSIGNED NOT NULL,
  `id_notification` bigint UNSIGNED NOT NULL,
  `id_device` bigint UNSIGNED NOT NULL,
  `status` enum('pending','sent','failed') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `sent_at` datetime DEFAULT NULL,
  `error_message` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `notification_deliveries`
--

INSERT INTO `notification_deliveries` (`id_delivery`, `id_notification`, `id_device`, `status`, `sent_at`, `error_message`, `created_at`) VALUES
(1, 1, 2, 'sent', '2026-10-29 07:00:05', NULL, '2026-10-30 13:44:10'),
(2, 1, 3, 'sent', '2026-10-29 07:00:06', NULL, '2026-10-30 13:44:10'),
(3, 2, 2, 'pending', NULL, NULL, '2026-10-30 13:44:10'),
(4, 2, 3, 'pending', NULL, NULL, '2026-10-30 13:44:10'),
(5, 3, 4, 'sent', '2026-10-29 18:00:05', NULL, '2026-10-30 13:44:10'),
(6, 4, 5, 'sent', '2026-10-29 19:05:05', NULL, '2026-10-30 13:44:10'),
(7, 5, 6, 'failed', NULL, 'Perangkat tidak aktif (simulasi)', '2026-10-30 13:44:10');

-- --------------------------------------------------------

--
-- Struktur dari tabel `otp_verifications`
--

CREATE TABLE `otp_verifications` (
  `id_otp` bigint UNSIGNED NOT NULL,
  `no_telepon` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `otp_hash` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `expires_at` datetime NOT NULL,
  `attempt_count` tinyint UNSIGNED NOT NULL DEFAULT '0',
  `verified_at` datetime DEFAULT NULL,
  `consumed_at` datetime DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `penggunaan_relaksasi`
--

CREATE TABLE `penggunaan_relaksasi` (
  `id_penggunaan` bigint UNSIGNED NOT NULL,
  `id_user` bigint UNSIGNED NOT NULL,
  `id_materi` bigint UNSIGNED NOT NULL,
  `waktu_mulai` datetime NOT NULL,
  `waktu_selesai` datetime DEFAULT NULL,
  `durasi_penggunaan` int UNSIGNED NOT NULL DEFAULT '0',
  `status` enum('berlangsung','selesai','dibatalkan') COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'berlangsung'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `penggunaan_relaksasi`
--

INSERT INTO `penggunaan_relaksasi` (`id_penggunaan`, `id_user`, `id_materi`, `waktu_mulai`, `waktu_selesai`, `durasi_penggunaan`, `status`) VALUES
(1, 2, 4, '2026-10-28 07:00:00', '2026-10-28 07:03:00', 180, 'selesai'),
(2, 2, 1, '2026-10-29 20:00:00', '2026-10-29 20:10:00', 600, 'selesai'),
(3, 3, 5, '2026-10-29 18:00:00', NULL, 150, 'berlangsung'),
(4, 4, 3, '2026-10-30 08:00:00', '2026-10-30 08:05:00', 300, 'selesai');

-- --------------------------------------------------------

--
-- Struktur dari tabel `personal_access_tokens`
--

CREATE TABLE `personal_access_tokens` (
  `id` bigint UNSIGNED NOT NULL,
  `tokenable_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tokenable_id` bigint UNSIGNED NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `abilities` text COLLATE utf8mb4_unicode_ci,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `personal_access_tokens`
--

INSERT INTO `personal_access_tokens` (`id`, `tokenable_type`, `tokenable_id`, `name`, `token`, `abilities`, `last_used_at`, `expires_at`, `created_at`, `updated_at`) VALUES
(5, 'App\\Models\\User', 3, 'curhatin-mobile', '03411bd88235e0c1158dba5c5a1ba3cb1a457657a1aedb6a5dc9b26c53ecd1ae', '[\"*\"]', '2026-12-13 05:44:07', NULL, '2026-12-13 05:43:48', '2026-12-13 05:44:07'),
(9, 'App\\Models\\User', 2, 'curhatin-mobile', 'd8b52b253ce885dc205c960f8e1084ff4f34ad1755c7760da9d1a1fb5dad471b', '[\"*\"]', '2026-12-21 07:26:14', NULL, '2026-12-21 06:22:51', '2026-12-21 07:26:14');

-- --------------------------------------------------------

--
-- Struktur dari tabel `pertanyaan_asesmen`
--

CREATE TABLE `pertanyaan_asesmen` (
  `id_pertanyaan` bigint UNSIGNED NOT NULL,
  `id_asesmen` bigint UNSIGNED NOT NULL,
  `nomor` int UNSIGNED NOT NULL,
  `pertanyaan` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `kategori` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `pertanyaan_asesmen`
--

INSERT INTO `pertanyaan_asesmen` (`id_pertanyaan`, `id_asesmen`, `nomor`, `pertanyaan`, `kategori`) VALUES
(1, 1, 1, 'Saya sulit merasa tenang.', 'stres'),
(2, 1, 2, 'Saya merasa khawatir tanpa alasan yang jelas.', 'kecemasan'),
(3, 1, 3, 'Saya sulit menikmati kegiatan yang biasanya menyenangkan.', 'depresi'),
(4, 2, 1, 'Saya menghindari situasi yang membuat khawatir.', 'kecemasan'),
(5, 2, 2, 'Kekhawatiran mengganggu kegiatan sehari-hari.', 'kecemasan'),
(6, 3, 1, 'Saya merasa kewalahan dengan tugas harian.', 'stres'),
(7, 3, 2, 'Saya sulit beristirahat setelah beraktivitas.', 'stres');

-- --------------------------------------------------------

--
-- Struktur dari tabel `rekomendasi_aktivitas`
--

CREATE TABLE `rekomendasi_aktivitas` (
  `id_rekomendasi` bigint UNSIGNED NOT NULL,
  `id_user` bigint UNSIGNED NOT NULL,
  `id_aktivitas` bigint UNSIGNED NOT NULL,
  `id_hasil` bigint UNSIGNED DEFAULT NULL,
  `id_catatan_mood` bigint UNSIGNED DEFAULT NULL,
  `tanggal_rekomendasi` date NOT NULL,
  `progress_persen` tinyint UNSIGNED NOT NULL DEFAULT '0',
  `alasan` text COLLATE utf8mb4_general_ci,
  `status` enum('belum','berlangsung','selesai','dilewati') COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'belum',
  `waktu_mulai` datetime DEFAULT NULL,
  `waktu_selesai` datetime DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `rekomendasi_aktivitas`
--

INSERT INTO `rekomendasi_aktivitas` (`id_rekomendasi`, `id_user`, `id_aktivitas`, `id_hasil`, `id_catatan_mood`, `tanggal_rekomendasi`, `progress_persen`, `alasan`, `status`, `waktu_mulai`, `waktu_selesai`, `updated_at`) VALUES
(1, 2, 1, 1, 1, '2026-10-28', 100, 'Latihan singkat berdasarkan asesmen dan mood', 'selesai', '2026-10-28 07:00:00', '2026-10-28 07:03:00', '2026-10-30 13:44:10'),
(2, 2, 3, 1, 1, '2026-10-28', 100, 'Rutinitas hidrasi', 'selesai', '2026-10-28 08:00:00', '2026-10-28 08:02:00', '2026-10-30 13:44:10'),
(3, 2, 5, 1, 2, '2026-10-29', 50, 'Refleksi harian', 'berlangsung', '2026-10-29 20:00:00', NULL, '2026-10-30 13:44:10'),
(4, 2, 2, 1, 2, '2026-10-29', 0, 'Relaksasi sebelum istirahat', 'dilewati', NULL, NULL, '2026-10-30 13:44:10'),
(5, 2, 4, 4, 2, '2026-10-30', 0, 'Aktivitas ringan hari ini', 'belum', NULL, NULL, '2026-10-30 13:44:10'),
(6, 3, 6, 2, 3, '2026-10-29', 50, 'Latihan grounding', 'berlangsung', '2026-10-29 18:00:00', NULL, '2026-10-30 13:44:10'),
(7, 3, 3, 2, 3, '2026-10-29', 100, 'Pengingat hidrasi', 'selesai', '2026-10-29 09:00:00', '2026-10-29 09:02:00', '2026-10-30 13:44:10'),
(8, 3, 4, 5, 3, '2026-10-30', 0, 'Gerak fisik ringan', 'belum', NULL, NULL, '2026-10-30 13:44:10'),
(9, 4, 7, 3, 4, '2026-10-29', 100, 'Relaksasi visual', 'selesai', '2026-10-29 19:00:00', '2026-10-29 19:05:00', '2026-10-30 13:44:10'),
(10, 4, 4, 3, 5, '2026-10-30', 0, 'Jalan santai sesuai rutinitas', 'belum', NULL, NULL, '2026-10-30 13:44:10'),
(11, 4, 5, 3, 5, '2026-10-30', 30, 'Menulis refleksi', 'berlangsung', '2026-10-30 08:30:00', NULL, '2026-10-30 13:44:10'),
(12, 5, 3, NULL, NULL, '2026-10-30', 0, 'Rekomendasi umum untuk pengguna baru', 'belum', NULL, NULL, '2026-10-30 13:44:10');

-- --------------------------------------------------------

--
-- Struktur dari tabel `relaksasi_audio`
--

CREATE TABLE `relaksasi_audio` (
  `id_materi` bigint UNSIGNED NOT NULL,
  `file_audio` varchar(500) COLLATE utf8mb4_unicode_ci NOT NULL,
  `kategori_audio` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `durasi_detik` int UNSIGNED NOT NULL,
  `loop_audio` tinyint(1) NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `relaksasi_audio`
--

INSERT INTO `relaksasi_audio` (`id_materi`, `file_audio`, `kategori_audio`, `durasi_detik`, `loop_audio`) VALUES
(1, 'demo/audio/hujan.mp3', 'Tenang', 600, 1),
(2, 'demo/audio/piano.mp3', 'Tenang', 480, 0);

-- --------------------------------------------------------

--
-- Struktur dari tabel `relaksasi_timer`
--

CREATE TABLE `relaksasi_timer` (
  `id_materi` bigint UNSIGNED NOT NULL,
  `tipe_timer` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `durasi_total_detik` int UNSIGNED NOT NULL,
  `jumlah_pengulangan` int UNSIGNED NOT NULL DEFAULT '1',
  `suara_panduan` varchar(500) COLLATE utf8mb4_general_ci DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `relaksasi_timer`
--

INSERT INTO `relaksasi_timer` (`id_materi`, `tipe_timer`, `durasi_total_detik`, `jumlah_pengulangan`, `suara_panduan`) VALUES
(4, 'pernapasan', 180, 15, NULL),
(5, 'grounding', 300, 1, NULL);

-- --------------------------------------------------------

--
-- Struktur dari tabel `relaksasi_video`
--

CREATE TABLE `relaksasi_video` (
  `id_materi` bigint UNSIGNED NOT NULL,
  `file_video` varchar(500) COLLATE utf8mb4_unicode_ci NOT NULL,
  `durasi_detik` int UNSIGNED NOT NULL,
  `autoplay` tinyint(1) NOT NULL DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `relaksasi_video`
--

INSERT INTO `relaksasi_video` (`id_materi`, `file_video`, `durasi_detik`, `autoplay`) VALUES
(3, 'demo/video/laut.mp4', 300, 0);

-- --------------------------------------------------------

--
-- Struktur dari tabel `riwayat_login`
--

CREATE TABLE `riwayat_login` (
  `id_login` bigint UNSIGNED NOT NULL,
  `id_user` bigint UNSIGNED DEFAULT NULL,
  `metode_login` enum('google','phone_otp','password') COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `device_name` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `device_type` enum('android','ios','web') COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `os_version` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `browser` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ip_address` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `lokasi` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `waktu_login` datetime NOT NULL,
  `status_login` enum('berhasil','gagal') COLLATE utf8mb4_unicode_ci NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `riwayat_login`
--

INSERT INTO `riwayat_login` (`id_login`, `id_user`, `metode_login`, `device_name`, `device_type`, `os_version`, `browser`, `ip_address`, `lokasi`, `waktu_login`, `status_login`) VALUES
(1, 1, 'google', 'Laptop Admin', 'web', 'Windows 11', 'Chrome', '192.0.2.10', 'Batam', '2026-10-28 08:00:00', 'berhasil'),
(2, 2, 'google', 'Pixel Demo', 'android', 'Android 15', NULL, '192.0.2.11', 'Batam', '2026-10-28 09:00:00', 'berhasil'),
(3, 3, 'phone_otp', 'iPhone Demo', 'ios', 'iOS 18', NULL, '192.0.2.12', 'Batam', '2026-10-28 10:00:00', 'berhasil'),
(4, 4, 'google', 'Samsung Demo', 'android', 'Android 14', NULL, '192.0.2.13', 'Batam', '2026-10-29 09:00:00', 'berhasil'),
(5, NULL, 'phone_otp', NULL, 'web', NULL, 'Chrome', '192.0.2.99', NULL, '2026-10-29 10:00:00', 'gagal');

-- --------------------------------------------------------

--
-- Struktur dari tabel `sessions`
--

CREATE TABLE `sessions` (
  `id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_agent` text COLLATE utf8mb4_unicode_ci,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_activity` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `sessions`
--

INSERT INTO `sessions` (`id`, `user_id`, `ip_address`, `user_agent`, `payload`, `last_activity`) VALUES
('mDET6SfVJbc0GaS7QAzdRLffTYwF57ukVv65Q0cl', NULL, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36', 'eyJfdG9rZW4iOiJ3d0hORHd5RjY0cTRjcWt5eWhjbnZKdmZ1dU9mZTN5Ym03cHVUNUZwIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cL2Nsb3N1cmUtc3BvcnRzLXB1cmNoYXNpbmctY291cG9uLnRyeWNsb3VkZmxhcmUuY29tIiwicm91dGUiOm51bGx9LCJfZmxhc2giOnsib2xkIjpbXSwibmV3IjpbXX19', 1797170264);

-- --------------------------------------------------------

--
-- Struktur dari tabel `tahapan_timer`
--

CREATE TABLE `tahapan_timer` (
  `id_tahapan` bigint UNSIGNED NOT NULL,
  `id_materi` bigint UNSIGNED NOT NULL,
  `urutan` int UNSIGNED NOT NULL,
  `nama_tahapan` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `instruksi` text COLLATE utf8mb4_unicode_ci,
  `durasi_detik` int UNSIGNED NOT NULL,
  `tipe_animasi` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `tahapan_timer`
--

INSERT INTO `tahapan_timer` (`id_tahapan`, `id_materi`, `urutan`, `nama_tahapan`, `instruksi`, `durasi_detik`, `tipe_animasi`) VALUES
(1, 4, 1, 'Tarik napas', 'Tarik napas perlahan', 4, 'membesar'),
(2, 4, 2, 'Tahan napas', 'Tahan sebentar', 4, 'diam'),
(3, 4, 3, 'Hembuskan', 'Hembuskan perlahan', 4, 'mengecil'),
(4, 5, 1, 'Lihat', 'Sebutkan lima hal yang terlihat', 60, 'teks'),
(5, 5, 2, 'Sentuh', 'Sebutkan empat hal yang terasa', 60, 'teks'),
(6, 5, 3, 'Dengar', 'Sebutkan tiga suara', 60, 'teks'),
(7, 5, 4, 'Cium', 'Sebutkan dua aroma', 60, 'teks'),
(8, 5, 5, 'Rasakan', 'Sebutkan satu rasa', 60, 'teks');

-- --------------------------------------------------------

--
-- Struktur dari tabel `users`
--

CREATE TABLE `users` (
  `id_user` bigint UNSIGNED NOT NULL,
  `google_uid` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `password_hash` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `nama` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email_verified_at` datetime DEFAULT NULL,
  `no_telepon` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `no_telepon_verified_at` datetime DEFAULT NULL,
  `foto_profil` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `role` enum('user','admin') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'user',
  `status` enum('aktif','nonaktif') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'aktif',
  `streak` int UNSIGNED NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `users`
--

INSERT INTO `users` (`id_user`, `google_uid`, `password_hash`, `nama`, `email`, `email_verified_at`, `no_telepon`, `no_telepon_verified_at`, `foto_profil`, `role`, `status`, `streak`, `created_at`, `updated_at`) VALUES
(1, NULL, NULL, 'Admin Curhatin', 'admin.demo@curhatin.test', NULL, NULL, NULL, NULL, 'admin', 'aktif', 0, '2026-10-30 13:44:09', '2026-11-03 08:09:39'),
(2, NULL, '$2y$12$kPw6jX4hoVPESw7GoLsXDeMtjPAzHx2PB6uLSRH90LOF.3mqt94we', 'Nadia Putri', 'nadia.demo@curhatin.test', NULL, '+6281100000002', NULL, NULL, 'user', 'aktif', 5, '2026-10-30 13:44:09', '2026-12-13 04:33:03'),
(3, NULL, '$2y$12$79M8vbCUlxUY5gN6lcnlCu0.0QiwKw3UVIIcPIytiCNEWOdToRh8y', 'Raka Pratama', 'raka.demo@curhatin.test', NULL, '+6281100000003', NULL, NULL, 'user', 'aktif', 2, '2026-10-30 13:44:09', '2026-12-13 05:38:13'),
(4, NULL, NULL, 'Salsa Amalia', 'salsa.demo@curhatin.test', NULL, '+6281100000004', NULL, NULL, 'user', 'aktif', 7, '2026-10-30 13:44:09', '2026-11-03 08:09:39'),
(5, NULL, '$2y$10$GLsBsE4nV.IWN0zCC682d.T30qkc87xGzB1lUOCpZLqwEL1keACeC', 'Bima Saputra', 'bima.demo@curhatin.test', NULL, '+6281100000005', NULL, NULL, 'user', 'aktif', 1, '2026-10-30 13:44:09', '2026-11-04 19:39:25');

-- --------------------------------------------------------

--
-- Struktur dari tabel `user_devices`
--

CREATE TABLE `user_devices` (
  `id_device` bigint UNSIGNED NOT NULL,
  `id_user` bigint UNSIGNED NOT NULL,
  `device_id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `fcm_token` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `platform` enum('android','ios','web') COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `last_seen_at` datetime DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `user_devices`
--

INSERT INTO `user_devices` (`id_device`, `id_user`, `device_id`, `fcm_token`, `platform`, `is_active`, `last_seen_at`, `created_at`, `updated_at`) VALUES
(1, 1, 'dummy_admin_web_01', 'DUMMY_FCM_TOKEN_ADMIN_WEB_NOT_VALID', 'web', 1, '2026-10-30 08:00:00', '2026-10-30 13:44:10', '2026-10-30 13:44:10'),
(2, 2, 'dummy_nadia_android_01', 'DUMMY_FCM_TOKEN_NADIA_ANDROID_NOT_VALID', 'android', 1, '2026-10-30 09:00:00', '2026-10-30 13:44:10', '2026-10-30 13:44:10'),
(3, 2, 'dummy_nadia_web_01', 'DUMMY_FCM_TOKEN_NADIA_WEB_NOT_VALID', 'web', 1, '2026-10-29 20:00:00', '2026-10-30 13:44:10', '2026-10-30 13:44:10'),
(4, 3, 'dummy_raka_ios_01', 'DUMMY_FCM_TOKEN_RAKA_IOS_NOT_VALID', 'ios', 1, '2026-10-30 08:00:00', '2026-10-30 13:44:10', '2026-10-30 13:44:10'),
(5, 4, 'dummy_salsa_android_01', 'DUMMY_FCM_TOKEN_SALSA_ANDROID_NOT_VALID', 'android', 1, '2026-10-30 09:00:00', '2026-10-30 13:44:10', '2026-10-30 13:44:10'),
(6, 5, 'dummy_bima_android_01', 'DUMMY_FCM_TOKEN_BIMA_ANDROID_NOT_VALID', 'android', 0, '2026-10-28 09:00:00', '2026-10-30 13:44:10', '2026-10-30 13:44:10');

-- --------------------------------------------------------

--
-- Stand-in struktur untuk tampilan `v_admin_pengguna`
-- (Lihat di bawah untuk tampilan aktual)
--
CREATE TABLE `v_admin_pengguna` (
`id_user` bigint unsigned
,`nama` varchar(150)
,`role` enum('user','admin')
,`status` enum('aktif','nonaktif')
,`created_at` timestamp
);

-- --------------------------------------------------------

--
-- Stand-in struktur untuk tampilan `v_statistik_asesmen`
-- (Lihat di bawah untuk tampilan aktual)
--
CREATE TABLE `v_statistik_asesmen` (
`bulan` varchar(7)
,`id_asesmen` bigint unsigned
,`jumlah_asesmen` bigint
,`jumlah_pengguna` bigint
);

--
-- Indeks untuk tabel yang dibuang
--

--
-- Indeks untuk tabel `aktivitas`
--
ALTER TABLE `aktivitas`
  ADD PRIMARY KEY (`id_aktivitas`),
  ADD KEY `fk_aktivitas_materi` (`id_materi`);

--
-- Indeks untuk tabel `asesmen`
--
ALTER TABLE `asesmen`
  ADD PRIMARY KEY (`id_asesmen`);

--
-- Indeks untuk tabel `audit_log`
--
ALTER TABLE `audit_log`
  ADD PRIMARY KEY (`id_audit`),
  ADD KEY `idx_audit_user_waktu` (`id_user`,`waktu`),
  ADD KEY `idx_audit_target` (`nama_tabel`,`id_record`);

--
-- Indeks untuk tabel `catatan_mood`
--
ALTER TABLE `catatan_mood`
  ADD PRIMARY KEY (`id_catatan_mood`),
  ADD UNIQUE KEY `uq_mood_harian` (`id_user`,`tanggal`),
  ADD UNIQUE KEY `uq_mood_jurnal` (`id_jurnal`),
  ADD KEY `idx_catatan_mood_tanggal` (`tanggal`),
  ADD KEY `fk_catatan_mood` (`id_mood`);

--
-- Indeks untuk tabel `chatbot_message`
--
ALTER TABLE `chatbot_message`
  ADD PRIMARY KEY (`id_pesan`),
  ADD KEY `idx_chat_pesan_sesi` (`id_sesi`,`waktu_kirim`);

--
-- Indeks untuk tabel `chatbot_session`
--
ALTER TABLE `chatbot_session`
  ADD PRIMARY KEY (`id_sesi`),
  ADD KEY `idx_chat_sesi_user` (`id_user`,`waktu_terakhir`);

--
-- Indeks untuk tabel `forum_komentar`
--
ALTER TABLE `forum_komentar`
  ADD PRIMARY KEY (`id_komentar`),
  ADD KEY `idx_komentar_post_tanggal` (`id_postingan`,`tanggal`),
  ADD KEY `fk_komentar_user` (`id_user`);

--
-- Indeks untuk tabel `forum_like`
--
ALTER TABLE `forum_like`
  ADD PRIMARY KEY (`id_like`),
  ADD UNIQUE KEY `uq_forum_like` (`id_user`,`id_postingan`),
  ADD KEY `fk_forum_like_post` (`id_postingan`);

--
-- Indeks untuk tabel `forum_postingan`
--
ALTER TABLE `forum_postingan`
  ADD PRIMARY KEY (`id_postingan`),
  ADD KEY `idx_post_status_tanggal` (`status`,`tanggal`),
  ADD KEY `fk_post_user` (`id_user`);

--
-- Indeks untuk tabel `forum_repost`
--
ALTER TABLE `forum_repost`
  ADD PRIMARY KEY (`id_repost`),
  ADD UNIQUE KEY `uq_forum_repost` (`id_user`,`id_postingan`),
  ADD KEY `fk_forum_repost_post` (`id_postingan`);

--
-- Indeks untuk tabel `hasil_asesmen`
--
ALTER TABLE `hasil_asesmen`
  ADD PRIMARY KEY (`id_hasil`),
  ADD KEY `idx_hasil_user_tanggal` (`id_user`,`tanggal`),
  ADD KEY `fk_hasil_asesmen` (`id_asesmen`),
  ADD KEY `fk_hasil_awal` (`id_hasil_awal`);

--
-- Indeks untuk tabel `jawaban_asesmen`
--
ALTER TABLE `jawaban_asesmen`
  ADD PRIMARY KEY (`id_jawaban`),
  ADD UNIQUE KEY `uq_jawaban_hasil_pertanyaan` (`id_hasil`,`id_pertanyaan`),
  ADD KEY `fk_jawaban_pertanyaan` (`id_pertanyaan`);

--
-- Indeks untuk tabel `jurnal`
--
ALTER TABLE `jurnal`
  ADD PRIMARY KEY (`id_jurnal`),
  ADD KEY `idx_jurnal_user_status_tanggal` (`id_user`,`status`,`tanggal`),
  ADD KEY `idx_jurnal_expires` (`expires_at`),
  ADD KEY `idx_jurnal_purge` (`purge_at`),
  ADD KEY `fk_jurnal_mood` (`id_mood`);

--
-- Indeks untuk tabel `like_relaksasi`
--
ALTER TABLE `like_relaksasi`
  ADD PRIMARY KEY (`id_like`),
  ADD UNIQUE KEY `uq_like_relaksasi` (`id_user`,`id_materi`),
  ADD KEY `fk_like_relaksasi_materi` (`id_materi`);

--
-- Indeks untuk tabel `materi_relaksasi`
--
ALTER TABLE `materi_relaksasi`
  ADD PRIMARY KEY (`id_materi`);

--
-- Indeks untuk tabel `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `mood`
--
ALTER TABLE `mood`
  ADD PRIMARY KEY (`id_mood`);

--
-- Indeks untuk tabel `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`id_notification`),
  ADD KEY `idx_notif_user_created` (`id_user`,`created_at`),
  ADD KEY `idx_notif_scheduled` (`scheduled_at`,`sent_at`);

--
-- Indeks untuk tabel `notification_deliveries`
--
ALTER TABLE `notification_deliveries`
  ADD PRIMARY KEY (`id_delivery`),
  ADD UNIQUE KEY `uq_notif_delivery` (`id_notification`,`id_device`),
  ADD KEY `idx_delivery_device_status` (`id_device`,`status`),
  ADD KEY `idx_delivery_status_created` (`status`,`created_at`);

--
-- Indeks untuk tabel `otp_verifications`
--
ALTER TABLE `otp_verifications`
  ADD PRIMARY KEY (`id_otp`),
  ADD KEY `idx_otp_phone_created` (`no_telepon`,`created_at`),
  ADD KEY `idx_otp_expires` (`expires_at`);

--
-- Indeks untuk tabel `penggunaan_relaksasi`
--
ALTER TABLE `penggunaan_relaksasi`
  ADD PRIMARY KEY (`id_penggunaan`),
  ADD KEY `idx_penggunaan_user_waktu` (`id_user`,`waktu_mulai`),
  ADD KEY `idx_penggunaan_materi_waktu` (`id_materi`,`waktu_mulai`);

--
-- Indeks untuk tabel `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  ADD KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`),
  ADD KEY `personal_access_tokens_expires_at_index` (`expires_at`);

--
-- Indeks untuk tabel `pertanyaan_asesmen`
--
ALTER TABLE `pertanyaan_asesmen`
  ADD PRIMARY KEY (`id_pertanyaan`),
  ADD UNIQUE KEY `uq_pertanyaan_nomor` (`id_asesmen`,`nomor`);

--
-- Indeks untuk tabel `rekomendasi_aktivitas`
--
ALTER TABLE `rekomendasi_aktivitas`
  ADD PRIMARY KEY (`id_rekomendasi`),
  ADD UNIQUE KEY `uq_rekomendasi_harian` (`id_user`,`tanggal_rekomendasi`,`id_aktivitas`),
  ADD KEY `idx_rekomendasi_user_tgl_status` (`id_user`,`tanggal_rekomendasi`,`status`),
  ADD KEY `idx_rekomendasi_purge` (`tanggal_rekomendasi`),
  ADD KEY `fk_rekomendasi_aktivitas` (`id_aktivitas`),
  ADD KEY `fk_rekomendasi_hasil` (`id_hasil`),
  ADD KEY `fk_rekomendasi_catatan` (`id_catatan_mood`);

--
-- Indeks untuk tabel `relaksasi_audio`
--
ALTER TABLE `relaksasi_audio`
  ADD PRIMARY KEY (`id_materi`),
  ADD KEY `idx_relaksasi_audio_kategori` (`kategori_audio`);

--
-- Indeks untuk tabel `relaksasi_timer`
--
ALTER TABLE `relaksasi_timer`
  ADD PRIMARY KEY (`id_materi`);

--
-- Indeks untuk tabel `relaksasi_video`
--
ALTER TABLE `relaksasi_video`
  ADD PRIMARY KEY (`id_materi`);

--
-- Indeks untuk tabel `riwayat_login`
--
ALTER TABLE `riwayat_login`
  ADD PRIMARY KEY (`id_login`),
  ADD KEY `idx_login_user_waktu` (`id_user`,`waktu_login`);

--
-- Indeks untuk tabel `sessions`
--
ALTER TABLE `sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sessions_user_id_index` (`user_id`),
  ADD KEY `sessions_last_activity_index` (`last_activity`);

--
-- Indeks untuk tabel `tahapan_timer`
--
ALTER TABLE `tahapan_timer`
  ADD PRIMARY KEY (`id_tahapan`),
  ADD UNIQUE KEY `uq_tahapan_urutan` (`id_materi`,`urutan`);

--
-- Indeks untuk tabel `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id_user`),
  ADD UNIQUE KEY `firebase_uid` (`google_uid`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `no_telepon` (`no_telepon`);

--
-- Indeks untuk tabel `user_devices`
--
ALTER TABLE `user_devices`
  ADD PRIMARY KEY (`id_device`),
  ADD UNIQUE KEY `uq_user_device` (`id_user`,`device_id`),
  ADD KEY `idx_devices_user_active` (`id_user`,`is_active`);

--
-- AUTO_INCREMENT untuk tabel yang dibuang
--

--
-- AUTO_INCREMENT untuk tabel `aktivitas`
--
ALTER TABLE `aktivitas`
  MODIFY `id_aktivitas` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT untuk tabel `asesmen`
--
ALTER TABLE `asesmen`
  MODIFY `id_asesmen` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT untuk tabel `audit_log`
--
ALTER TABLE `audit_log`
  MODIFY `id_audit` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT untuk tabel `catatan_mood`
--
ALTER TABLE `catatan_mood`
  MODIFY `id_catatan_mood` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT untuk tabel `chatbot_message`
--
ALTER TABLE `chatbot_message`
  MODIFY `id_pesan` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=29;

--
-- AUTO_INCREMENT untuk tabel `chatbot_session`
--
ALTER TABLE `chatbot_session`
  MODIFY `id_sesi` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- AUTO_INCREMENT untuk tabel `forum_komentar`
--
ALTER TABLE `forum_komentar`
  MODIFY `id_komentar` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT untuk tabel `forum_like`
--
ALTER TABLE `forum_like`
  MODIFY `id_like` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT untuk tabel `forum_postingan`
--
ALTER TABLE `forum_postingan`
  MODIFY `id_postingan` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT untuk tabel `forum_repost`
--
ALTER TABLE `forum_repost`
  MODIFY `id_repost` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT untuk tabel `hasil_asesmen`
--
ALTER TABLE `hasil_asesmen`
  MODIFY `id_hasil` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT untuk tabel `jawaban_asesmen`
--
ALTER TABLE `jawaban_asesmen`
  MODIFY `id_jawaban` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- AUTO_INCREMENT untuk tabel `jurnal`
--
ALTER TABLE `jurnal`
  MODIFY `id_jurnal` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT untuk tabel `like_relaksasi`
--
ALTER TABLE `like_relaksasi`
  MODIFY `id_like` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT untuk tabel `materi_relaksasi`
--
ALTER TABLE `materi_relaksasi`
  MODIFY `id_materi` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT untuk tabel `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT untuk tabel `mood`
--
ALTER TABLE `mood`
  MODIFY `id_mood` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT untuk tabel `notifications`
--
ALTER TABLE `notifications`
  MODIFY `id_notification` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `notification_deliveries`
--
ALTER TABLE `notification_deliveries`
  MODIFY `id_delivery` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT untuk tabel `otp_verifications`
--
ALTER TABLE `otp_verifications`
  MODIFY `id_otp` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `penggunaan_relaksasi`
--
ALTER TABLE `penggunaan_relaksasi`
  MODIFY `id_penggunaan` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT untuk tabel `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT untuk tabel `pertanyaan_asesmen`
--
ALTER TABLE `pertanyaan_asesmen`
  MODIFY `id_pertanyaan` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT untuk tabel `rekomendasi_aktivitas`
--
ALTER TABLE `rekomendasi_aktivitas`
  MODIFY `id_rekomendasi` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT untuk tabel `riwayat_login`
--
ALTER TABLE `riwayat_login`
  MODIFY `id_login` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT untuk tabel `tahapan_timer`
--
ALTER TABLE `tahapan_timer`
  MODIFY `id_tahapan` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT untuk tabel `users`
--
ALTER TABLE `users`
  MODIFY `id_user` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT untuk tabel `user_devices`
--
ALTER TABLE `user_devices`
  MODIFY `id_device` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

-- --------------------------------------------------------

--
-- Struktur untuk view `v_admin_pengguna`
--
DROP TABLE IF EXISTS `v_admin_pengguna`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_admin_pengguna`  AS SELECT `users`.`id_user` AS `id_user`, `users`.`nama` AS `nama`, `users`.`role` AS `role`, `users`.`status` AS `status`, `users`.`created_at` AS `created_at` FROM `users` ;

-- --------------------------------------------------------

--
-- Struktur untuk view `v_statistik_asesmen`
--
DROP TABLE IF EXISTS `v_statistik_asesmen`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_statistik_asesmen`  AS SELECT date_format(`hasil_asesmen`.`tanggal`,'%Y-%m') AS `bulan`, `hasil_asesmen`.`id_asesmen` AS `id_asesmen`, count(0) AS `jumlah_asesmen`, count(distinct `hasil_asesmen`.`id_user`) AS `jumlah_pengguna` FROM `hasil_asesmen` GROUP BY date_format(`hasil_asesmen`.`tanggal`,'%Y-%m'), `hasil_asesmen`.`id_asesmen` ;

--
-- Ketidakleluasaan untuk tabel pelimpahan (Dumped Tables)
--

--
-- Ketidakleluasaan untuk tabel `aktivitas`
--
ALTER TABLE `aktivitas`
  ADD CONSTRAINT `fk_aktivitas_materi` FOREIGN KEY (`id_materi`) REFERENCES `materi_relaksasi` (`id_materi`) ON DELETE SET NULL;

--
-- Ketidakleluasaan untuk tabel `audit_log`
--
ALTER TABLE `audit_log`
  ADD CONSTRAINT `fk_audit_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE SET NULL;

--
-- Ketidakleluasaan untuk tabel `catatan_mood`
--
ALTER TABLE `catatan_mood`
  ADD CONSTRAINT `fk_catatan_jurnal` FOREIGN KEY (`id_jurnal`) REFERENCES `jurnal` (`id_jurnal`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_catatan_mood` FOREIGN KEY (`id_mood`) REFERENCES `mood` (`id_mood`),
  ADD CONSTRAINT `fk_catatan_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `chatbot_message`
--
ALTER TABLE `chatbot_message`
  ADD CONSTRAINT `fk_chat_pesan_sesi` FOREIGN KEY (`id_sesi`) REFERENCES `chatbot_session` (`id_sesi`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `chatbot_session`
--
ALTER TABLE `chatbot_session`
  ADD CONSTRAINT `fk_chat_sesi_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `forum_komentar`
--
ALTER TABLE `forum_komentar`
  ADD CONSTRAINT `fk_komentar_post` FOREIGN KEY (`id_postingan`) REFERENCES `forum_postingan` (`id_postingan`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_komentar_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `forum_like`
--
ALTER TABLE `forum_like`
  ADD CONSTRAINT `fk_forum_like_post` FOREIGN KEY (`id_postingan`) REFERENCES `forum_postingan` (`id_postingan`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_forum_like_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `forum_postingan`
--
ALTER TABLE `forum_postingan`
  ADD CONSTRAINT `fk_post_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `forum_repost`
--
ALTER TABLE `forum_repost`
  ADD CONSTRAINT `fk_forum_repost_post` FOREIGN KEY (`id_postingan`) REFERENCES `forum_postingan` (`id_postingan`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_forum_repost_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `hasil_asesmen`
--
ALTER TABLE `hasil_asesmen`
  ADD CONSTRAINT `fk_hasil_asesmen` FOREIGN KEY (`id_asesmen`) REFERENCES `asesmen` (`id_asesmen`),
  ADD CONSTRAINT `fk_hasil_awal` FOREIGN KEY (`id_hasil_awal`) REFERENCES `hasil_asesmen` (`id_hasil`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_hasil_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `jawaban_asesmen`
--
ALTER TABLE `jawaban_asesmen`
  ADD CONSTRAINT `fk_jawaban_hasil` FOREIGN KEY (`id_hasil`) REFERENCES `hasil_asesmen` (`id_hasil`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_jawaban_pertanyaan` FOREIGN KEY (`id_pertanyaan`) REFERENCES `pertanyaan_asesmen` (`id_pertanyaan`);

--
-- Ketidakleluasaan untuk tabel `jurnal`
--
ALTER TABLE `jurnal`
  ADD CONSTRAINT `fk_jurnal_mood` FOREIGN KEY (`id_mood`) REFERENCES `mood` (`id_mood`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_jurnal_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `like_relaksasi`
--
ALTER TABLE `like_relaksasi`
  ADD CONSTRAINT `fk_like_relaksasi_materi` FOREIGN KEY (`id_materi`) REFERENCES `materi_relaksasi` (`id_materi`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_like_relaksasi_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `notifications`
--
ALTER TABLE `notifications`
  ADD CONSTRAINT `fk_notif_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `notification_deliveries`
--
ALTER TABLE `notification_deliveries`
  ADD CONSTRAINT `fk_delivery_device` FOREIGN KEY (`id_device`) REFERENCES `user_devices` (`id_device`),
  ADD CONSTRAINT `fk_delivery_notification` FOREIGN KEY (`id_notification`) REFERENCES `notifications` (`id_notification`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `penggunaan_relaksasi`
--
ALTER TABLE `penggunaan_relaksasi`
  ADD CONSTRAINT `fk_penggunaan_materi` FOREIGN KEY (`id_materi`) REFERENCES `materi_relaksasi` (`id_materi`),
  ADD CONSTRAINT `fk_penggunaan_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `pertanyaan_asesmen`
--
ALTER TABLE `pertanyaan_asesmen`
  ADD CONSTRAINT `fk_pertanyaan_asesmen` FOREIGN KEY (`id_asesmen`) REFERENCES `asesmen` (`id_asesmen`);

--
-- Ketidakleluasaan untuk tabel `rekomendasi_aktivitas`
--
ALTER TABLE `rekomendasi_aktivitas`
  ADD CONSTRAINT `fk_rekomendasi_aktivitas` FOREIGN KEY (`id_aktivitas`) REFERENCES `aktivitas` (`id_aktivitas`),
  ADD CONSTRAINT `fk_rekomendasi_catatan` FOREIGN KEY (`id_catatan_mood`) REFERENCES `catatan_mood` (`id_catatan_mood`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_rekomendasi_hasil` FOREIGN KEY (`id_hasil`) REFERENCES `hasil_asesmen` (`id_hasil`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_rekomendasi_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `relaksasi_audio`
--
ALTER TABLE `relaksasi_audio`
  ADD CONSTRAINT `fk_audio_materi` FOREIGN KEY (`id_materi`) REFERENCES `materi_relaksasi` (`id_materi`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `relaksasi_timer`
--
ALTER TABLE `relaksasi_timer`
  ADD CONSTRAINT `fk_timer_materi` FOREIGN KEY (`id_materi`) REFERENCES `materi_relaksasi` (`id_materi`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `relaksasi_video`
--
ALTER TABLE `relaksasi_video`
  ADD CONSTRAINT `fk_video_materi` FOREIGN KEY (`id_materi`) REFERENCES `materi_relaksasi` (`id_materi`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `riwayat_login`
--
ALTER TABLE `riwayat_login`
  ADD CONSTRAINT `fk_login_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE SET NULL;

--
-- Ketidakleluasaan untuk tabel `tahapan_timer`
--
ALTER TABLE `tahapan_timer`
  ADD CONSTRAINT `fk_tahapan_timer` FOREIGN KEY (`id_materi`) REFERENCES `relaksasi_timer` (`id_materi`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `user_devices`
--
ALTER TABLE `user_devices`
  ADD CONSTRAINT `fk_device_user` FOREIGN KEY (`id_user`) REFERENCES `users` (`id_user`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
