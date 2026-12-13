import 'package:flutter/material.dart';

/// Palet warna dan tipografi khusus fitur Mood Tracker.
class MoodColors {
  static const Color primary = Color(0xFF2B7AFC);
  static const Color navy = Color(0xFF0B256B);
  static const Color navySoft = Color(0xFF1E3A8A);
  static const Color backgroundFallbackTop = Color(0xFFCFE4FF);
  static const Color backgroundFallbackBottom = Color(0xFFF3F8FF);

  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF4F7FB);
  static const Color summaryTop = Color(0xFFDCEBFF);
  static const Color summaryBottom = Color(0xFFF3F8FF);
  static const Color cardBorder = Color(0xFFE8EEF7);

  static const Color textPrimary = Color(0xFF0B256B);
  static const Color textDark = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textTertiary = Color(0xFF94A3B8);

  // Warna kategori emosi pada grafik & bar komposisi
  static const Color emotionPositive = Color(0xFF3E6478);
  static const Color emotionNeutral = Color(0xFF0B256B);
  static const Color emotionAnxious = Color(0xFFCC1D1D);
  static const Color emptyDot = Color(0xFFE2E8F0);
}

class MoodTextStyles {
  static const TextStyle appBarTitle = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: MoodColors.navy,
  );

  static const TextStyle pageHeading = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: MoodColors.navy,
    height: 1.25,
  );

  static const TextStyle pageSubtitle = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: MoodColors.textSecondary,
    height: 1.4,
  );

  static const TextStyle cardTitle = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: MoodColors.navy,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: MoodColors.textSecondary,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: MoodColors.textSecondary,
  );
}
