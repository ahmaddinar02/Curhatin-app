import 'package:flutter/material.dart';

enum AppAppearanceMode { auto, light, dark }

enum AppLanguage { id, en }

/// Controller global untuk preferensi tampilan (Otomatis/Terang/Gelap)
/// dan bahasa aplikasi (Bahasa Indonesia/English) tanpa ketergantungan database.
class AppSettings extends ChangeNotifier {
  AppSettings._();

  static final AppSettings instance = AppSettings._();

  /// Dapat dioverride di unit test untuk menguji jadwal siang/malam deterministik.
  DateTime Function() nowProvider = DateTime.now;

  AppAppearanceMode _appearanceMode = AppAppearanceMode.light;
  AppLanguage _language = AppLanguage.id;
  bool? _lastResolvedDark;

  AppAppearanceMode get appearanceMode => _appearanceMode;
  AppLanguage get language => _language;

  /// Siang hari didefinisikan pukul 06:00 hingga sebelum 18:00.
  bool isDayTime([DateTime? time]) {
    final current = time ?? nowProvider();
    return current.hour >= 6 && current.hour < 18;
  }

  ThemeMode get themeMode {
    switch (_appearanceMode) {
      case AppAppearanceMode.light:
        return ThemeMode.light;
      case AppAppearanceMode.dark:
        return ThemeMode.dark;
      case AppAppearanceMode.auto:
        final dark = !isDayTime();
        _lastResolvedDark = dark;
        return dark ? ThemeMode.dark : ThemeMode.light;
    }
  }

  bool get isDark => themeMode == ThemeMode.dark;

  Locale get locale =>
      _language == AppLanguage.en ? const Locale('en') : const Locale('id');

  bool get isEnglish => _language == AppLanguage.en;

  String tr(String idText, String enText) => isEnglish ? enText : idText;

  String appearanceShortLabel(AppAppearanceMode mode) {
    switch (mode) {
      case AppAppearanceMode.auto:
        return tr('Otomatis', 'Auto');
      case AppAppearanceMode.light:
        return tr('Terang', 'Light');
      case AppAppearanceMode.dark:
        return tr('Gelap', 'Dark');
    }
  }

  String appearanceOptionLabel(AppAppearanceMode mode) {
    switch (mode) {
      case AppAppearanceMode.auto:
        return tr('Otomatis (06:00–18:00)', 'Auto (6 AM–6 PM)');
      case AppAppearanceMode.light:
        return tr('Terang', 'Light');
      case AppAppearanceMode.dark:
        return tr('Gelap', 'Dark');
    }
  }

  String appearanceOptionSubtitle(AppAppearanceMode mode) {
    switch (mode) {
      case AppAppearanceMode.auto:
        return tr(
          'Terang 06:00–18:00 • Gelap 18:00–06:00',
          'Light 6 AM–6 PM • Dark 6 PM–6 AM',
        );
      case AppAppearanceMode.light:
        return tr('Selalu gunakan tema terang', 'Always use light theme');
      case AppAppearanceMode.dark:
        return tr('Selalu gunakan tema gelap', 'Always use dark theme');
    }
  }

  String languageLabel(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.id:
        return 'Bahasa Indonesia';
      case AppLanguage.en:
        return 'English';
    }
  }

  void setAppearanceMode(AppAppearanceMode mode) {
    if (_appearanceMode == mode) return;
    _appearanceMode = mode;
    _lastResolvedDark = isDark;
    notifyListeners();
  }

  void setLanguage(AppLanguage lang) {
    if (_language == lang) return;
    _language = lang;
    notifyListeners();
  }

  /// Dipanggil saat aplikasi kembali aktif agar mode Otomatis mengikuti pergantian jam.
  void refreshAutoTheme() {
    if (_appearanceMode != AppAppearanceMode.auto) return;
    final resolvedDark = !isDayTime();
    if (_lastResolvedDark != resolvedDark) {
      _lastResolvedDark = resolvedDark;
      notifyListeners();
    }
  }

  /// Mengembalikan ke setelan awal (digunakan pada unit/widget test).
  void reset() {
    nowProvider = DateTime.now;
    _appearanceMode = AppAppearanceMode.light;
    _language = AppLanguage.id;
    _lastResolvedDark = null;
    notifyListeners();
  }
}

/// Palet warna adaptif Terang/Gelap untuk seluruh halaman utama Curhatin.
class CurhatinColors {
  static Color scaffoldBg(bool isDark) =>
      isDark ? const Color(0xFF0B1220) : const Color(0xFFD9EAFD);

  static Color surface(bool isDark) =>
      isDark ? const Color(0xFF132038) : Colors.white;

  static Color surfaceElevated(bool isDark) =>
      isDark ? const Color(0xFF1A2B48) : const Color(0xFFF4F8FF);

  static List<Color> cardGradient(bool isDark) => isDark
      ? const [Color(0xFF16243E), Color(0xFF1E3254)]
      : const [Colors.white, Color(0xFFEAF4FF)];

  static Color heading(bool isDark) =>
      isDark ? const Color(0xFFEFF6FF) : const Color(0xFF0B256B);

  static Color textPrimary(bool isDark) =>
      isDark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);

  static Color textMuted(bool isDark) =>
      isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);

  static Color accentBlue(bool isDark) =>
      isDark ? const Color(0xFF60A5FA) : const Color(0xFF2B6FDE);

  static Color divider(bool isDark) =>
      isDark ? const Color(0xFF263B5E) : const Color(0xFFE6ECF5);

  static Color navBarBg(bool isDark) =>
      isDark ? const Color(0xFF132038) : Colors.white;

  static Color navActiveBg(bool isDark) =>
      isDark ? const Color(0xFF1F365C) : const Color(0xFFE3EEFF);

  static Color circleBtnBg(bool isDark) =>
      isDark ? const Color(0xFF1A2B48) : Colors.white;

  static Color badgeBg(bool isDark) =>
      isDark ? const Color(0xFF1E3A66) : const Color(0xFFE3EEFF);

  /// Overlay langit malam di atas Background_1.png ketika tema gelap aktif.
  static Widget darkSkyOverlay(bool isDark) {
    if (!isDark) return const SizedBox.shrink();
    return const Positioned.fill(
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xD9081226),
                Color(0xEB0E1B36),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
