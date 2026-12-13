import 'package:flutter/material.dart';

/// Filter rentang tampilan Mood Tracker: 1 minggu (7 Hari) atau 1 bulan (30 Hari).
enum MoodFilterRange { week, month }

/// Lima level mood harian yang selaras dengan Dashboard Curhatin.
enum MoodLevel {
  veryBad(
    score: 1,
    label: 'Sangat Buruk',
    shortLabel: 'S. Buruk',
    icon: Icons.sentiment_very_dissatisfied_rounded,
    color: Color(0xFFE53935),
    backgroundColor: Color(0xFFFFE0E0),
  ),
  bad(
    score: 2,
    label: 'Buruk',
    shortLabel: 'Buruk',
    icon: Icons.sentiment_dissatisfied_rounded,
    color: Color(0xFFF57C00),
    backgroundColor: Color(0xFFFFE8D1),
  ),
  neutral(
    score: 3,
    label: 'Biasa Saja',
    shortLabel: 'Netral',
    icon: Icons.sentiment_neutral_rounded,
    color: Color(0xFFB78536),
    backgroundColor: Color(0xFFF7ECD8),
  ),
  good(
    score: 4,
    label: 'Baik',
    shortLabel: 'Baik',
    icon: Icons.sentiment_satisfied_rounded,
    color: Color(0xFF0EA5E9),
    backgroundColor: Color(0xFFDBF2FF),
  ),
  veryGood(
    score: 5,
    label: 'Sangat Baik',
    shortLabel: 'S. Baik',
    icon: Icons.sentiment_very_satisfied_rounded,
    color: Color(0xFF3E9E00),
    backgroundColor: Color(0xFFDCFF7A),
  );

  final int score;
  final String label;
  final String shortLabel;
  final IconData icon;
  final Color color;
  final Color backgroundColor;

  const MoodLevel({
    required this.score,
    required this.label,
    required this.shortLabel,
    required this.icon,
    required this.color,
    required this.backgroundColor,
  });

  static MoodLevel fromDashboardIndex(int index) {
    final safeIndex = index.clamp(0, MoodLevel.values.length - 1);
    return MoodLevel.values[safeIndex];
  }

  static MoodLevel fromScore(int score) {
    final safeScore = score.clamp(1, MoodLevel.values.length);
    return MoodLevel.values[safeScore - 1];
  }
}

/// Catatan mood untuk satu hari kalender.
class MoodEntryModel {
  final DateTime date;
  final MoodLevel level;
  final String note;
  final DateTime updatedAt;

  MoodEntryModel({
    required DateTime date,
    required this.level,
    this.note = '',
    DateTime? updatedAt,
  })  : date = DateTime(date.year, date.month, date.day),
        updatedAt = updatedAt ?? DateTime.now();

  String get dateKey => toDateKey(date);

  static String toDateKey(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }
}

/// Ringkasan statistik mood pada suatu rentang (mingguan atau bulanan).
class MoodPeriodStats {
  final int loggedDays;
  final int targetDays;
  final int consistencyPercent;
  final double averageScore;
  final int calmIndexPercent;
  final MoodLevel dominantLevel;
  final String peakDayLabel;
  final int positivePercent;
  final int neutralPercent;
  final int anxiousPercent;

  const MoodPeriodStats({
    required this.loggedDays,
    required this.targetDays,
    required this.consistencyPercent,
    required this.averageScore,
    required this.calmIndexPercent,
    required this.dominantLevel,
    required this.peakDayLabel,
    required this.positivePercent,
    required this.neutralPercent,
    required this.anxiousPercent,
  });

  String get scoreQualityLabel {
    if (loggedDays == 0) return 'Kosong';
    if (averageScore >= 4.0) return 'Tinggi';
    if (averageScore >= 3.0) return 'Cukup';
    return 'Perlu Jeda';
  }
}
