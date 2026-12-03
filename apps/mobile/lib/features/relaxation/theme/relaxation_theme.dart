import 'package:flutter/material.dart';

/// Konstanta warna & teks khusus fitur Pojok Relaksasi.
class RelaxationColors {
  static const Color primary = Color(0xFF2B7AFC);
  static const Color primaryLight = Color(0xFF5B9FE8);
  static const Color primaryDark = Color(0xFF0B256B);
  static const Color navy = Color(0xFF0B256B);
  static const Color primarySurface = Color(0xFFE8F1FB);

  // Fallback gradient jika Background_1.png gagal dimuat
  static const Color heroGradientTop = Color(0xFFB8D9FF);
  static const Color heroGradientBottom = Color(0xFFE8F3FF);

  static const Color background = Color(0xFFF5F7FA);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color handleBar = Color(0xFFDCE2EC);
  static const Color divider = Color(0xFFE5E7EB);
  static const Color cardBorder = Color(0xFFE6ECF5);
  static const Color cardShadow = Color(0x140B256B);

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textTertiary = Color(0xFF9CA3AF);

  // Warna per kategori (untuk highlight sub-halaman)
  static const Color meditation = Color(0xFFDEEAFF);
  static const Color music = Color(0xFFEDE9FF);
  static const Color breathing = Color(0xFFD6F5EC);
  static const Color story = Color(0xFFFFF3DC);
  static const Color reading = Color(0xFFFFE8E8);
}

class RelaxationTextStyles {
  static const TextStyle appBarTitle = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 18,
    fontWeight: FontWeight.w800,
    color: RelaxationColors.navy,
    letterSpacing: 0.4,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: RelaxationColors.navy,
  );

  static const TextStyle cardTitle = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: RelaxationColors.textPrimary,
  );

  static const TextStyle cardDescription = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: RelaxationColors.textSecondary,
    height: 1.4,
  );

  static const TextStyle cardAction = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
    color: RelaxationColors.navy,
  );

  static const TextStyle bodyText = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: RelaxationColors.textPrimary,
    height: 1.6,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: 'Poppins',
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: RelaxationColors.textTertiary,
  );
}
