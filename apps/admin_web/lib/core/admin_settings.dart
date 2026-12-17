import 'package:flutter/material.dart';

enum AdminAppearanceMode { light, dark, auto }

enum AdminLanguage { id, en }

/// Controller global untuk preferensi tampilan, bahasa, API backend, dan guardrails Athena AI.
class AdminSettings extends ChangeNotifier {
  AdminSettings._();

  static final AdminSettings instance = AdminSettings._();

  AdminAppearanceMode _appearanceMode = AdminAppearanceMode.light;
  AdminLanguage _language = AdminLanguage.id;
  String _backendBaseUrl = 'http://127.0.0.1:8000/api';
  bool _isRelaxationEnabled = true;
  bool _isForumAutoModerationEnabled = true;
  int _journalTrashRetentionDays = 30;

  // Konfigurasi Athena AI (selaras dengan backend/app/Services/GeminiService.php)
  String _athenaModel = 'gemini-3.5-flash-lite';
  double _athenaTemperature = 0.75;
  int _athenaMaxOutputTokens = 700;
  bool _athenaCrisisGuardEnabled = true;
  String _athenaSystemPrompt =
      'Kamu adalah Athena, teman cerita AI dan asisten pendamping kesehatan mental di aplikasi Curhatin. '
      'Dengarkan curhatan pengguna secara hangat, empatik, suportif, validasi perasaan terlebih dahulu, '
      'jangan memberikan diagnosis medis atau resep obat, dan arahkan ke layanan darurat Kemenkes RI (119 / Sejiwa) bila ada tanda krisis berat.';

  AdminAppearanceMode get appearanceMode => _appearanceMode;
  AdminLanguage get language => _language;
  String get backendBaseUrl => _backendBaseUrl;
  bool get isRelaxationEnabled => _isRelaxationEnabled;
  bool get isForumAutoModerationEnabled => _isForumAutoModerationEnabled;
  int get journalTrashRetentionDays => _journalTrashRetentionDays;

  String get athenaModel => _athenaModel;
  double get athenaTemperature => _athenaTemperature;
  int get athenaMaxOutputTokens => _athenaMaxOutputTokens;
  bool get athenaCrisisGuardEnabled => _athenaCrisisGuardEnabled;
  String get athenaSystemPrompt => _athenaSystemPrompt;

  bool get isEnglish => _language == AdminLanguage.en;

  String tr(String idText, String enText) => isEnglish ? enText : idText;

  ThemeMode get themeMode {
    switch (_appearanceMode) {
      case AdminAppearanceMode.light:
        return ThemeMode.light;
      case AdminAppearanceMode.dark:
        return ThemeMode.dark;
      case AdminAppearanceMode.auto:
        final hour = DateTime.now().hour;
        return (hour >= 6 && hour < 18) ? ThemeMode.light : ThemeMode.dark;
    }
  }

  bool get isDark => themeMode == ThemeMode.dark;

  void setAppearanceMode(AdminAppearanceMode mode) {
    if (_appearanceMode == mode) return;
    _appearanceMode = mode;
    notifyListeners();
  }

  void toggleDarkQuick() {
    setAppearanceMode(
      isDark ? AdminAppearanceMode.light : AdminAppearanceMode.dark,
    );
  }

  void setLanguage(AdminLanguage lang) {
    if (_language == lang) return;
    _language = lang;
    notifyListeners();
  }

  void updatePlatformConfig({
    String? backendBaseUrl,
    bool? isRelaxationEnabled,
    bool? isForumAutoModerationEnabled,
    int? journalTrashRetentionDays,
  }) {
    if (backendBaseUrl != null && backendBaseUrl.trim().isNotEmpty) {
      _backendBaseUrl = backendBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    }
    if (isRelaxationEnabled != null) {
      _isRelaxationEnabled = isRelaxationEnabled;
    }
    if (isForumAutoModerationEnabled != null) {
      _isForumAutoModerationEnabled = isForumAutoModerationEnabled;
    }
    if (journalTrashRetentionDays != null) {
      _journalTrashRetentionDays = journalTrashRetentionDays.clamp(7, 90);
    }
    notifyListeners();
  }

  void updateAthenaConfig({
    String? model,
    double? temperature,
    int? maxOutputTokens,
    bool? crisisGuardEnabled,
    String? systemPrompt,
  }) {
    if (model != null && model.trim().isNotEmpty) {
      _athenaModel = model.trim();
    }
    if (temperature != null) {
      _athenaTemperature = temperature.clamp(0.0, 1.5);
    }
    if (maxOutputTokens != null) {
      _athenaMaxOutputTokens = maxOutputTokens.clamp(128, 2048);
    }
    if (crisisGuardEnabled != null) {
      _athenaCrisisGuardEnabled = crisisGuardEnabled;
    }
    if (systemPrompt != null && systemPrompt.trim().isNotEmpty) {
      _athenaSystemPrompt = systemPrompt.trim();
    }
    notifyListeners();
  }
}
