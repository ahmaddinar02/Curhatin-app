import 'package:flutter/material.dart';

/// Palet warna dan tema untuk Curhatin Admin Web yang selaras dengan aplikasi mobile.
class AdminColors {
  // Brand & Accent
  static const Color primary = Color(0xFF2B6FDE);
  static const Color primaryBright = Color(0xFF2B7AFC);
  static const Color primaryDark = Color(0xFF0B256B);
  static const Color primarySoft = Color(0xFFE8F1FB);
  static const Color skyAccent = Color(0xFF64B5F6);

  // Sidebar
  static const Color sidebarLight = Color(0xFF0B1E52);
  static const Color sidebarDark = Color(0xFF071024);
  static const Color sidebarActiveBg = Color(0xFF2B6FDE);

  // Semantic
  static const Color success = Color(0xFF10B981);
  static const Color successSoft = Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color danger = Color(0xFFEF4444);
  static const Color dangerSoft = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF0EA5E9);
  static const Color infoSoft = Color(0xFFE0F2FE);
  static const Color purple = Color(0xFF7C3AED);
  static const Color purpleSoft = Color(0xFFEDE9FE);

  // Mood Colors (sesuai MoodLevel pada aplikasi mobile)
  static const Color mood1 = Color(0xFFE53935);
  static const Color mood2 = Color(0xFFF57C00);
  static const Color mood3 = Color(0xFFB78536);
  static const Color mood4 = Color(0xFF0EA5E9);
  static const Color mood5 = Color(0xFF3E9E00);

  static Color scaffoldBg(bool isDark) =>
      isDark ? const Color(0xFF0B1220) : const Color(0xFFF3F7FE);

  static Color surface(bool isDark) =>
      isDark ? const Color(0xFF132038) : Colors.white;

  static Color surfaceElevated(bool isDark) =>
      isDark ? const Color(0xFF1A2B48) : const Color(0xFFF4F8FF);

  static Color border(bool isDark) =>
      isDark ? const Color(0xFF263B5E) : const Color(0xFFE4ECF7);

  static Color heading(bool isDark) =>
      isDark ? const Color(0xFFEFF6FF) : const Color(0xFF0B256B);

  static Color textPrimary(bool isDark) =>
      isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);

  static Color textMuted(bool isDark) =>
      isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

  static Color accentBlue(bool isDark) =>
      isDark ? const Color(0xFF60A5FA) : primary;

  static Color moodColor(int score) {
    switch (score) {
      case 1:
        return mood1;
      case 2:
        return mood2;
      case 3:
        return mood3;
      case 4:
        return mood4;
      case 5:
      default:
        return mood5;
    }
  }
}

class AdminTheme {
  static ThemeData buildLight() {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AdminColors.primary,
        brightness: Brightness.light,
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: AdminColors.scaffoldBg(false),
      cardColor: Colors.white,
      dividerColor: AdminColors.border(false),
      textTheme: base.textTheme.apply(
        fontFamily: 'Poppins',
        bodyColor: AdminColors.textPrimary(false),
        displayColor: AdminColors.heading(false),
      ),
      primaryTextTheme: base.primaryTextTheme.apply(fontFamily: 'Poppins'),
      inputDecorationTheme: _inputTheme(false),
      elevatedButtonTheme: _elevatedBtnTheme(false),
      outlinedButtonTheme: _outlinedBtnTheme(false),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  static ThemeData buildDark() {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AdminColors.primary,
        brightness: Brightness.dark,
        surface: const Color(0xFF132038),
      ),
      scaffoldBackgroundColor: AdminColors.scaffoldBg(true),
      cardColor: AdminColors.surface(true),
      dividerColor: AdminColors.border(true),
      textTheme: base.textTheme.apply(
        fontFamily: 'Poppins',
        bodyColor: AdminColors.textPrimary(true),
        displayColor: AdminColors.heading(true),
      ),
      primaryTextTheme: base.primaryTextTheme.apply(fontFamily: 'Poppins'),
      inputDecorationTheme: _inputTheme(true),
      elevatedButtonTheme: _elevatedBtnTheme(true),
      outlinedButtonTheme: _outlinedBtnTheme(true),
      dialogTheme: DialogThemeData(
        backgroundColor: AdminColors.surface(true),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  static InputDecorationTheme _inputTheme(bool isDark) {
    return InputDecorationTheme(
      filled: true,
      fillColor: AdminColors.surfaceElevated(isDark),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AdminColors.border(isDark)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AdminColors.border(isDark)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: AdminColors.accentBlue(isDark),
          width: 1.5,
        ),
      ),
    );
  }

  static ElevatedButtonThemeData _elevatedBtnTheme(bool isDark) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AdminColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w600,
          fontSize: 13.5,
        ),
      ),
    );
  }

  static OutlinedButtonThemeData _outlinedBtnTheme(bool isDark) {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AdminColors.heading(isDark),
        side: BorderSide(color: AdminColors.border(isDark)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w600,
          fontSize: 13.5,
        ),
      ),
    );
  }
}
