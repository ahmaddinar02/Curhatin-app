import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../auth/login_page_screens.dart';
import '../core/app_settings.dart';
import '../features/assessment/assessment_intro_page.dart';
import '../features/journal/journal_page_screens.dart';
import '../features/mood/pages/mood_tracker_page.dart';
import '../services/api_service.dart';
import '../widgets/curhatin_bottom_nav.dart';

/// Halaman Profil pengguna dengan background langit, avatar inisial,
/// panel sheet melengkung, daftar riwayat akun, serta menu pengaturan.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const Color _navy = Color(0xFF0B256B);
  static const Color _avatarNavy = Color(0xFF0B1F4B);
  static const Color _blue = Color(0xFF2B6FDE);
  static const Color _heroTop = Color(0xFFB8D9FF);
  static const Color _heroBottom = Color(0xFFE8F3FF);

  final AppSettings _settings = AppSettings.instance;

  /// Data akun yang sedang login; kosong bila masuk tanpa akun.
  String _userField(String key, [String? altKey]) {
    final user = ApiService.currentUser;
    return (user?[key] ?? user?[altKey] ?? '').toString().trim();
  }

  bool get _isLoggedIn => ApiService.currentUser != null;

  String get _fullName {
    final name = _userField('name', 'nama');
    return name.isEmpty ? _settings.tr('Tamu', 'Guest') : name;
  }

  String get _email => _userField('email');
  String get _phone => _userField('phone', 'no_telepon');

  /// Email, atau nomor telepon bila akun belum memiliki email.
  String get _contactText {
    if (!_isLoggedIn) {
      return _settings.tr('Anda belum masuk ke akun', 'You are not logged in');
    }
    return _email.isEmpty ? _phone : _email;
  }

  bool _dailyReminderEnabled = true;
  String _reminderTime = '20:00';

  bool _defaultAnonymous = false;
  bool _appLockEnabled = false;

  @override
  void initState() {
    super.initState();
    _settings.addListener(_onSettingsChanged);
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    if (ApiService.token == null) return;
    await ApiService.getProfile();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _settings.removeListener(_onSettingsChanged);
    super.dispose();
  }

  void _onSettingsChanged() {
    if (mounted) setState(() {});
  }

  bool get _isDark => _settings.isDark;

  String get _initialLetter {
    final trimmed = _fullName.trim();
    if (trimmed.isEmpty) return 'U';
    return trimmed[0].toUpperCase();
  }

  void _openPage(Widget page) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => page),
    );
  }

  void _showSnackFeedback(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: _blue,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
  }

  Future<T?> _showStyledSheet<T>({
    required WidgetBuilder builder,
  }) {
    final isDark = _isDark;
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: CurhatinColors.surface(isDark),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: builder,
    );
  }

  /// Mengembalikan pesan kesalahan, atau null jika berhasil disimpan.
  Future<String?> _saveProfile(String name, String email, String phone) async {
    final res = await ApiService.updateProfile(
      name: name,
      email: email,
      phone: phone,
    );
    if (res['success'] == true) {
      if (mounted) setState(() {});
      return null;
    }
    if (res['unauthorized'] == true) {
      return _settings.tr(
        'Sesi Anda telah berakhir. Silakan masuk kembali.',
        'Your session has expired. Please log in again.',
      );
    }
    return res['message']?.toString() ??
        _settings.tr(
          'Gagal terhubung ke server. Coba lagi.',
          'Could not reach the server. Please try again.',
        );
  }

  void _showEditProfileSheet() {
    if (!_isLoggedIn) {
      _showSnackFeedback(
        _settings.tr(
          'Silakan masuk untuk mengubah profil',
          'Please log in to edit your profile',
        ),
      );
      return;
    }
    _showStyledSheet<void>(
      builder: (sheetContext) => _EditProfileSheet(
        initialName: _fullName,
        initialEmail: _email,
        initialPhone: _phone,
        isDark: _isDark,
        titleText: _settings.tr('Informasi Pribadi', 'Personal Information'),
        nameLabel: _settings.tr('Nama Lengkap', 'Full Name'),
        phoneLabel: _settings.tr('Nomor Telepon', 'Phone Number'),
        saveLabel: _settings.tr('Simpan Perubahan', 'Save Changes'),
        onSave: _saveProfile,
        onSaved: () {
          Navigator.of(sheetContext).pop();
          _showSnackFeedback(
            _settings.tr(
              'Profil berhasil diperbarui',
              'Profile updated successfully',
            ),
          );
        },
      ),
    );
  }

  void _showAssessmentHistorySheet() {
    final items = [
      (
        _settings.tr('DASS-21 Evaluasi Mingguan', 'DASS-21 Weekly Evaluation'),
        _settings.tr('18 Okt 2026', 'Oct 18, 2026'),
        _settings.tr('Stres Ringan • Stabil', 'Mild Stress • Stable'),
      ),
      (
        _settings.tr('DASS-21 Evaluasi Awal', 'DASS-21 Initial Evaluation'),
        _settings.tr('04 Okt 2026', 'Oct 04, 2026'),
        _settings.tr('Cemas Ringan • Terkendali', 'Mild Anxiety • Controlled'),
      ),
    ];

    final isDark = _isDark;
    _showStyledSheet<void>(
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SheetHandle(isDark: isDark),
                Text(
                  _settings.tr('Riwayat Asesmen', 'Assessment History'),
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: CurhatinColors.heading(isDark),
                  ),
                ),
                const SizedBox(height: 12),
                ...items.map(
                  (entry) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: CurhatinColors.surfaceElevated(isDark),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: CurhatinColors.divider(isDark)),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.assignment_turned_in_outlined,
                          color: CurhatinColors.accentBlue(isDark),
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.$1,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: CurhatinColors.textPrimary(isDark),
                                ),
                              ),
                              Text(
                                '${entry.$2} • ${entry.$3}',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 11,
                                  color: CurhatinColors.textMuted(isDark),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    _openPage(const AssessmentIntroPage());
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? _blue : _navy,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    _settings.tr('Mulai Asesmen Baru', 'Start New Assessment'),
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showReminderSheet() {
    const times = ['08:00', '12:00', '20:00'];
    final isDark = _isDark;

    _showStyledSheet<void>(
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (_, setModalState) {
            return SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SheetHandle(isDark: isDark),
                    Text(
                      _settings.tr('Pengaturan Pengingat', 'Reminder Settings'),
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: CurhatinColors.heading(isDark),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: CurhatinColors.accentBlue(isDark),
                      title: Text(
                        _settings.tr(
                          'Aktifkan Pengingat Harian',
                          'Enable Daily Reminder',
                        ),
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13.5,
                          color: CurhatinColors.textPrimary(isDark),
                        ),
                      ),
                      value: _dailyReminderEnabled,
                      onChanged: (val) {
                        setModalState(() => _dailyReminderEnabled = val);
                        setState(() => _dailyReminderEnabled = val);
                      },
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _settings.tr(
                        'Pilih Waktu Pengingat',
                        'Select Reminder Time',
                      ),
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: CurhatinColors.textMuted(isDark),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: times.map((time) {
                        final selected = _reminderTime == time;
                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: ChoiceChip(
                            label: Text(time),
                            selected: selected,
                            backgroundColor:
                                CurhatinColors.surfaceElevated(isDark),
                            selectedColor: CurhatinColors.navActiveBg(isDark),
                            labelStyle: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? CurhatinColors.heading(isDark)
                                  : CurhatinColors.textMuted(isDark),
                            ),
                            onSelected: (_) {
                              setModalState(() => _reminderTime = time);
                              setState(() => _reminderTime = time);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showAppearanceSheet() {
    final isDark = _isDark;
    const modes = AppAppearanceMode.values;

    _showStyledSheet<void>(
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SheetHandle(isDark: isDark),
                Text(
                  _settings.tr('Tampilan', 'Appearance'),
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: CurhatinColors.heading(isDark),
                  ),
                ),
                const SizedBox(height: 8),
                ...modes.map((mode) {
                  final selected = mode == _settings.appearanceMode;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      _settings.appearanceOptionLabel(mode),
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected
                            ? CurhatinColors.heading(isDark)
                            : CurhatinColors.textPrimary(isDark),
                      ),
                    ),
                    subtitle: Text(
                      _settings.appearanceOptionSubtitle(mode),
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11.5,
                        color: CurhatinColors.textMuted(isDark),
                      ),
                    ),
                    trailing: selected
                        ? Icon(
                            Icons.check_rounded,
                            color: CurhatinColors.accentBlue(isDark),
                          )
                        : null,
                    onTap: () {
                      _settings.setAppearanceMode(mode);
                      Navigator.of(sheetContext).pop();
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSelectionSheet({
    required String title,
    required List<String> options,
    required String currentValue,
    required ValueChanged<String> onSelected,
  }) {
    final isDark = _isDark;

    _showStyledSheet<void>(
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SheetHandle(isDark: isDark),
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: CurhatinColors.heading(isDark),
                  ),
                ),
                const SizedBox(height: 8),
                ...options.map((option) {
                  final selected = option == currentValue;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      option,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected
                            ? CurhatinColors.heading(isDark)
                            : CurhatinColors.textPrimary(isDark),
                      ),
                    ),
                    trailing: selected
                        ? Icon(
                            Icons.check_rounded,
                            color: CurhatinColors.accentBlue(isDark),
                          )
                        : null,
                    onTap: () {
                      onSelected(option);
                      Navigator.of(sheetContext).pop();
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showLogoutSheet() {
    final isDark = _isDark;

    _showStyledSheet<void>(
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SheetHandle(isDark: isDark),
                Text(
                  _settings.tr('Keluar', 'Logout'),
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: CurhatinColors.heading(isDark),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _settings.tr(
                    'Apakah Anda yakin ingin keluar dari akun ini?',
                    'Are you sure you want to log out of this account?',
                  ),
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    color: CurhatinColors.textMuted(isDark),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: CurhatinColors.heading(isDark),
                          side: BorderSide(color: CurhatinColors.divider(isDark)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          _settings.tr('Batal', 'Cancel'),
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        key: const Key('logout_confirm_button'),
                        onPressed: () async {
                          Navigator.of(sheetContext).pop();
                          await ApiService.logout();
                          if (!mounted) return;
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (_) => const LoginPage(),
                            ),
                            (route) => false,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFDC2626),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          _settings.tr('Keluar', 'Logout'),
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showPrivacySheet() {
    final isDark = _isDark;

    _showStyledSheet<void>(
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (_, setModalState) {
            return SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SheetHandle(isDark: isDark),
                    Text(
                      _settings.tr('Privasi & Keamanan', 'Privacy & Security'),
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: CurhatinColors.heading(isDark),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: CurhatinColors.accentBlue(isDark),
                      title: Text(
                        _settings.tr(
                          'Posting Anonim Secara Default',
                          'Post Anonymously by Default',
                        ),
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13.5,
                          color: CurhatinColors.textPrimary(isDark),
                        ),
                      ),
                      value: _defaultAnonymous,
                      onChanged: (val) {
                        setModalState(() => _defaultAnonymous = val);
                        setState(() => _defaultAnonymous = val);
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: CurhatinColors.accentBlue(isDark),
                      title: Text(
                        _settings.tr(
                          'Kunci Jurnal dengan PIN Aplikasi',
                          'Lock Journal with App PIN',
                        ),
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13.5,
                          color: CurhatinColors.textPrimary(isDark),
                        ),
                      ),
                      value: _appLockEnabled,
                      onChanged: (val) {
                        setModalState(() => _appLockEnabled = val);
                        setState(() => _appLockEnabled = val);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showInfoSheet({
    required String title,
    required String body,
  }) {
    final isDark = _isDark;

    _showStyledSheet<void>(
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SheetHandle(isDark: isDark),
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: CurhatinColors.heading(isDark),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  body,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    color: CurhatinColors.textMuted(isDark),
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? _blue : _navy,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    _settings.tr('Tutup', 'Close'),
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _isDark;
    final appearanceTrailing =
        _settings.appearanceShortLabel(_settings.appearanceMode);
    final languageTrailing = _settings.languageLabel(_settings.language);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: isDark ? CurhatinColors.scaffoldBg(true) : _heroTop,
        extendBody: true,
        body: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/image/Background_1.png',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [_heroTop, _heroBottom],
                    ),
                  ),
                ),
              ),
            ),
            CurhatinColors.darkSkyOverlay(isDark),
            SafeArea(
              bottom: false,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _buildTopBar(context, isDark)),
                  SliverToBoxAdapter(child: _buildProfileHeader(isDark)),
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: CurhatinColors.surface(isDark),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(32),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isDark
                                ? const Color(0x40000000)
                                : const Color(0x140B256B),
                            blurRadius: 18,
                            offset: const Offset(0, -4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 104),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _ProfileMenuItem(
                            icon: Icons.person_outline_rounded,
                            label: _settings.tr('Informasi Pribadi', 'Personal Information'),
                            isDark: isDark,
                            onTap: _showEditProfileSheet,
                          ),
                          _ProfileMenuItem(
                            icon: Icons.assignment_outlined,
                            label: _settings.tr('Riwayat Asesmen', 'Assessment History'),
                            isDark: isDark,
                            onTap: _showAssessmentHistorySheet,
                          ),
                          _ProfileMenuItem(
                            icon: Icons.favorite_border_rounded,
                            label: _settings.tr('Riwayat Mood', 'Mood History'),
                            isDark: isDark,
                            onTap: () => _openPage(const MoodTrackerPage()),
                          ),
                          _ProfileMenuItem(
                            icon: Icons.menu_book_outlined,
                            label: _settings.tr('Jurnal Saya', 'My Journals'),
                            isDark: isDark,
                            onTap: () => _openPage(const JournalPage()),
                          ),
                          Divider(
                            height: 28,
                            thickness: 1,
                            color: CurhatinColors.divider(isDark),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                _settings.tr('Pengaturan', 'Settings Page'),
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  color: CurhatinColors.heading(isDark),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: CurhatinColors.badgeBg(isDark),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  _settings.tr('Konfigurasi', 'Configuration'),
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? const Color(0xFF93C5FD)
                                        : const Color(0xFF1D6FD8),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _ProfileMenuItem(
                            icon: Icons.access_time_rounded,
                            label: _settings.tr('Pengaturan Pengingat', 'Reminder Settings'),
                            trailingText: _dailyReminderEnabled
                                ? _reminderTime
                                : _settings.tr('Nonaktif', 'Off'),
                            isDark: isDark,
                            onTap: _showReminderSheet,
                          ),
                          _ProfileMenuItem(
                            key: const Key('profile_appearance_item'),
                            icon: Icons.dark_mode_outlined,
                            label: _settings.tr('Tampilan', 'Appearance'),
                            trailingText: appearanceTrailing,
                            isDark: isDark,
                            onTap: _showAppearanceSheet,
                          ),
                          _ProfileMenuItem(
                            key: const Key('profile_language_item'),
                            icon: Icons.language_rounded,
                            label: _settings.tr('Bahasa', 'Language'),
                            trailingText: languageTrailing,
                            isDark: isDark,
                            onTap: () => _showSelectionSheet(
                              title: _settings.tr('Bahasa', 'Language'),
                              options: const ['Bahasa Indonesia', 'English'],
                              currentValue: languageTrailing,
                              onSelected: (val) => _settings.setLanguage(
                                val == 'English'
                                    ? AppLanguage.en
                                    : AppLanguage.id,
                              ),
                            ),
                          ),
                          _ProfileMenuItem(
                            icon: Icons.verified_user_outlined,
                            label: _settings.tr('Privasi & Keamanan', 'Privacy & Security'),
                            isDark: isDark,
                            onTap: _showPrivacySheet,
                          ),
                          _ProfileMenuItem(
                            icon: Icons.description_outlined,
                            label: _settings.tr('Syarat & Ketentuan', 'Terms & Conditions'),
                            isDark: isDark,
                            onTap: () => _showInfoSheet(
                              title: _settings.tr('Syarat & Ketentuan', 'Terms & Conditions'),
                              body: _settings.tr(
                                'Curhatin menyediakan ruang aman untuk mencatat suasana hati, menulis jurnal pribadi, melakukan asesmen DASS-21, dan mengakses konten relaksasi. Aplikasi ini bukan pengganti diagnosis atau penanganan medis profesional.',
                                'Curhatin provides a safe space to track your mood, write personal journals, take DASS-21 assessments, and access relaxation content. This app is not a substitute for professional medical diagnosis or treatment.',
                              ),
                            ),
                          ),
                          _ProfileMenuItem(
                            icon: Icons.info_outline_rounded,
                            label: _settings.tr('Tentang Curhatin', 'About Curhatin'),
                            isDark: isDark,
                            onTap: () => _showInfoSheet(
                              title: _settings.tr('Tentang Curhatin', 'About Curhatin'),
                              body: _settings.tr(
                                'Curhatin v1.0.0\nAplikasi kesehatan mental dan ruang aman untuk bercerita, memantau mood harian, menulis jurnal, serta menjaga ketenangan diri setiap hari.',
                                'Curhatin v1.0.0\nA mental health app and safe space to share stories, track daily moods, write journals, and maintain inner calm every day.',
                              ),
                            ),
                          ),
                          Divider(
                            height: 20,
                            thickness: 1,
                            color: CurhatinColors.divider(isDark),
                          ),
                          _ProfileMenuItem(
                            key: const Key('profile_logout_button'),
                            icon: Icons.logout_rounded,
                            label: _settings.tr('Keluar', 'Logout'),
                            iconColor: const Color(0xFFDC2626),
                            textColor: const Color(0xFFDC2626),
                            isDark: isDark,
                            onTap: _showLogoutSheet,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: CurhatinBottomNav(
          activeIndex: 2,
          onHomeTap: () => Navigator.maybePop(context),
          onActivityTap: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const MoodTrackerPage()),
          ),
          onProfileTap: () {},
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: CurhatinColors.circleBtnBg(isDark),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: CurhatinColors.heading(isDark),
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Text(
            _settings.tr('Profil', 'Profile'),
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: CurhatinColors.heading(isDark),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        children: [
          GestureDetector(
            key: const Key('profile_avatar_edit'),
            onTap: _showEditProfileSheet,
            child: SizedBox(
              width: 96,
              height: 96,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 92,
                    height: 92,
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF132038) : Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? const Color(0xFF60A5FA) : _avatarNavy,
                        width: 3,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        _initialLetter,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : _avatarNavy,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 2,
                    bottom: 2,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: isDark ? _blue : _avatarNavy,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.edit_rounded,
                        color: Colors.white,
                        size: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _fullName,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: CurhatinColors.heading(isDark),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _contactText,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isDark
                  ? const Color(0xFF93C5FD)
                  : const Color(0xFF476496),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? trailingText;
  final Color? iconColor;
  final Color? textColor;
  final bool isDark;
  final VoidCallback onTap;

  const _ProfileMenuItem({
    super.key,
    required this.icon,
    required this.label,
    this.trailingText,
    this.iconColor,
    this.textColor,
    this.isDark = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final defaultMuted = CurhatinColors.textMuted(isDark);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: iconColor ??
                  (isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: textColor ?? CurhatinColors.textPrimary(isDark),
                ),
              ),
            ),
            if (trailingText != null) ...[
              Text(
                trailingText!,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: defaultMuted,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: iconColor ?? defaultMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetHandle extends StatelessWidget {
  final bool isDark;

  const _SheetHandle({this.isDark = false});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFDCE2EC),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  final String initialName;
  final String initialEmail;
  final String initialPhone;
  final bool isDark;
  final String titleText;
  final String nameLabel;
  final String phoneLabel;
  final String saveLabel;
  final Future<String?> Function(String name, String email, String phone)
      onSave;
  final VoidCallback onSaved;

  const _EditProfileSheet({
    required this.initialName,
    required this.initialEmail,
    required this.initialPhone,
    required this.isDark,
    required this.titleText,
    required this.nameLabel,
    required this.phoneLabel,
    required this.saveLabel,
    required this.onSave,
    required this.onSaved,
  });

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  bool _saving = false;
  String? _error;

  Future<void> _submit() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await widget.onSave(
      _nameController.text.trim(),
      _emailController.text.trim(),
      _phoneController.text.trim(),
    );
    if (!mounted) return;
    if (error == null) {
      widget.onSaved();
      return;
    }
    setState(() {
      _saving = false;
      _error = error;
    });
  }

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _emailController = TextEditingController(text: widget.initialEmail);
    _phoneController = TextEditingController(text: widget.initialPhone);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SheetHandle(isDark: isDark),
              Text(
                widget.titleText,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: CurhatinColors.heading(isDark),
                ),
              ),
              const SizedBox(height: 14),
              _SheetInputField(
                key: const Key('edit_profile_name_field'),
                controller: _nameController,
                label: widget.nameLabel,
                icon: Icons.person_outline_rounded,
                isDark: isDark,
              ),
              const SizedBox(height: 12),
              _SheetInputField(
                key: const Key('edit_profile_email_field'),
                controller: _emailController,
                label: 'Email',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                isDark: isDark,
              ),
              const SizedBox(height: 12),
              _SheetInputField(
                key: const Key('edit_profile_phone_field'),
                controller: _phoneController,
                label: widget.phoneLabel,
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                isDark: isDark,
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: Color(0xFFDC2626),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              ElevatedButton(
                key: const Key('edit_profile_save_button'),
                onPressed: _saving ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark
                      ? _ProfilePageState._blue
                      : _ProfilePageState._navy,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  widget.saveLabel,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetInputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final bool isDark;

  const _SheetInputField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = CurhatinColors.divider(isDark);
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 13.5,
        color: CurhatinColors.textPrimary(isDark),
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12.5,
          color: CurhatinColors.textMuted(isDark),
        ),
        prefixIcon: Icon(
          icon,
          color: CurhatinColors.accentBlue(isDark),
          size: 20,
        ),
        filled: true,
        fillColor: CurhatinColors.surfaceElevated(isDark),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: CurhatinColors.accentBlue(isDark),
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
