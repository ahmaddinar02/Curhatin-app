import 'package:flutter/material.dart';

/// Menu navigasi utama Admin Panel sesuai struktur:
/// 1. Dashboard (Ringkasan + 7 sub-modul: Pengguna, Assesmen Mandiri, Jurnal Digital,
///    Mood Tracker, Forum Diskusi, Pojok Relaksasi, Athena AI)
/// 2. Settings
/// 3. Logout (ditangani sebagai aksi di sidebar)
enum AdminNavItem {
  dashboard,
  users,
  assessment,
  journal,
  mood,
  forum,
  relaxation,
  athena,
  settings,
}

extension AdminNavItemMeta on AdminNavItem {
  bool get isDashboardSubModule =>
      this != AdminNavItem.dashboard && this != AdminNavItem.settings;

  IconData get icon {
    switch (this) {
      case AdminNavItem.dashboard:
        return Icons.dashboard_outlined;
      case AdminNavItem.users:
        return Icons.people_outline_rounded;
      case AdminNavItem.assessment:
        return Icons.assignment_outlined;
      case AdminNavItem.journal:
        return Icons.book_outlined;
      case AdminNavItem.mood:
        return Icons.mood_outlined;
      case AdminNavItem.forum:
        return Icons.forum_outlined;
      case AdminNavItem.relaxation:
        return Icons.spa_outlined;
      case AdminNavItem.athena:
        return Icons.auto_awesome_outlined;
      case AdminNavItem.settings:
        return Icons.settings_outlined;
    }
  }

  IconData get activeIcon {
    switch (this) {
      case AdminNavItem.dashboard:
        return Icons.dashboard_rounded;
      case AdminNavItem.users:
        return Icons.people_rounded;
      case AdminNavItem.assessment:
        return Icons.assignment_rounded;
      case AdminNavItem.journal:
        return Icons.book_rounded;
      case AdminNavItem.mood:
        return Icons.mood_rounded;
      case AdminNavItem.forum:
        return Icons.forum_rounded;
      case AdminNavItem.relaxation:
        return Icons.spa_rounded;
      case AdminNavItem.athena:
        return Icons.auto_awesome_rounded;
      case AdminNavItem.settings:
        return Icons.settings_rounded;
    }
  }

  String label(bool isEn) {
    switch (this) {
      case AdminNavItem.dashboard:
        return 'Dashboard';
      case AdminNavItem.users:
        return isEn ? 'Users' : 'Pengguna';
      case AdminNavItem.assessment:
        return isEn ? 'Self Assessment' : 'Assesmen Mandiri';
      case AdminNavItem.journal:
        return isEn ? 'Digital Journal' : 'Jurnal Digital';
      case AdminNavItem.mood:
        return 'Mood Tracker';
      case AdminNavItem.forum:
        return isEn ? 'Discussion Forum' : 'Forum Diskusi';
      case AdminNavItem.relaxation:
        return isEn ? 'Relaxation Corner' : 'Pojok Relaksasi';
      case AdminNavItem.athena:
        return 'Athena AI';
      case AdminNavItem.settings:
        return 'Settings';
    }
  }

  String subtitle(bool isEn) {
    switch (this) {
      case AdminNavItem.dashboard:
        return isEn
            ? 'Cross-module metrics, user growth, and platform pulse'
            : 'Ringkasan performa seluruh modul dan aktivitas platform Curhatin';
      case AdminNavItem.users:
        return isEn
            ? 'Total accounts, role access control, audit & login activity logs'
            : 'Total pengguna, manajemen role (Admin/User), dan log aktivitas login & audit';
      case AdminNavItem.assessment:
        return isEn
            ? 'Manage DASS-21 instruments, questions, and user evaluation analytics'
            : 'Kelola instrumen DASS-21, butir pertanyaan, dan hasil asesmen pengguna';
      case AdminNavItem.journal:
        return isEn
            ? 'Privacy-first monitoring for active, temporary, and trashed journals'
            : 'Monitoring statistik jurnal aktif, sementara, kotak sampah & kebijakan enkripsi';
      case AdminNavItem.mood:
        return isEn
            ? 'Aggregate mood trends, emotion balance, and mood scale definitions'
            : 'Analitik tren mood global, distribusi emosi, dan master skala mood';
      case AdminNavItem.forum:
        return isEn
            ? 'Moderate community threads, anonymous posts, and discussion comments'
            : 'Moderasi postingan, status visibilitas, laporan, dan komentar komunitas';
      case AdminNavItem.relaxation:
        return isEn
            ? 'Curate meditation, audio, video, breathing timers, and daily activities'
            : 'Kelola materi relaksasi (Audio, Video, Timer, Cerita) dan aktivitas harian';
      case AdminNavItem.athena:
        return isEn
            ? 'Monitor Athena AI sessions, Gemini model config, and safety guardrails'
            : 'Pantau sesi chatbot, konfigurasi model Gemini, dan pagar keamanan krisis';
      case AdminNavItem.settings:
        return isEn
            ? 'Appearance, language, admin profile, backend API & platform policies'
            : 'Preferensi tampilan, bahasa, profil admin, koneksi API, dan kebijakan modul';
    }
  }
}
