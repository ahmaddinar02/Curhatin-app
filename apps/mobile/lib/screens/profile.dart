import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../features/assessment/assessment_intro_page.dart';
import '../features/journal/journal_page_screens.dart';
import '../features/mood/pages/mood_tracker_page.dart';
import '../services/api_service.dart';
import '../widgets/curhatin_bottom_nav.dart';

/// Halaman Profil pengguna dengan background langit, avatar inisial,
/// panel sheet putih melengkung, daftar riwayat akun, serta menu pengaturan.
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
  static const Color _textPrimary = Color(0xFF0F172A);
  static const Color _textMuted = Color(0xFF64748B);

  String _fullName = 'Naufal Ahmad Dinar';
  String _email = 'dinar@example.com';
  String _phone = '+62 812-3456-7890';

  @override
  void initState() {
    super.initState();
    _applyCurrentUser(ApiService.currentUser);
    if (ApiService.token != null) {
      _loadProfileFromBackend();
    }
  }

  void _applyCurrentUser(Map<String, dynamic>? user) {
    if (user == null) return;
    final name = user['name']?.toString().trim();
    final email = user['email']?.toString().trim();
    final phone = user['phone']?.toString().trim();
    if (name != null && name.isNotEmpty) _fullName = name;
    if (email != null && email.isNotEmpty) {
      _email = email;
    } else if (phone != null && phone.isNotEmpty) {
      _email = phone;
    }
    if (phone != null && phone.isNotEmpty) _phone = phone;
  }

  Future<void> _loadProfileFromBackend() async {
    final res = await ApiService.getProfile();
    if (res['success'] == true && mounted) {
      setState(() {
        _applyCurrentUser(res['user'] as Map<String, dynamic>?);
      });
    }
  }

  bool _dailyMoodNotif = true;
  bool _relaxTipsNotif = true;
  bool _communityNotif = false;

  bool _dailyReminderEnabled = true;
  String _reminderTime = '20:00';

  String _appearanceMode = 'Terang';
  String _language = 'Bahasa Indonesia';

  bool _defaultAnonymous = false;
  bool _appLockEnabled = false;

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
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: builder,
    );
  }

  void _showEditProfileSheet() {
    _showStyledSheet<void>(
      builder: (sheetContext) => _EditProfileSheet(
        initialName: _fullName,
        initialEmail: _email,
        initialPhone: _phone,
        onSave: (name, email, phone) {
          setState(() {
            if (name.isNotEmpty) _fullName = name;
            if (email.isNotEmpty) _email = email;
            if (phone.isNotEmpty) _phone = phone;
          });
          Navigator.of(sheetContext).pop();
          _showSnackFeedback('Profil berhasil diperbarui');
          if (ApiService.currentUser != null || ApiService.token != null) {
            ApiService.updateProfile(
              name: name.isNotEmpty ? name : null,
              email: email.contains('@') ? email : null,
              phone: phone.isNotEmpty ? phone : null,
            );
          }
        },
      ),
    );
  }

  void _showAssessmentHistorySheet() {
    const fallbackItems = [
      ('DASS-21 Evaluasi Mingguan', '18 Okt 2026', 'Stres Ringan • Stabil'),
      ('DASS-21 Evaluasi Awal', '04 Okt 2026', 'Cemas Ringan • Terkendali'),
    ];

    _showStyledSheet<void>(
      builder: (sheetContext) {
        return FutureBuilder<Map<String, dynamic>>(
          future: ApiService.getAssessmentHistory(),
          builder: (_, snapshot) {
            final rawList = (snapshot.data?['success'] == true &&
                    snapshot.data?['data'] is List)
                ? snapshot.data!['data'] as List
                : const [];
            final items = rawList.isNotEmpty
                ? rawList.whereType<Map>().map((e) {
                    return (
                      e['title']?.toString() ?? 'Asesmen Mandiri DASS-21',
                      e['date']?.toString() ?? '-',
                      e['summary']?.toString() ?? '',
                    );
                  }).toList()
                : fallbackItems;

            return SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _SheetHandle(),
                    const Text(
                      'Assessment History',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _navy,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...items.take(5).map(
                      (entry) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F8FF),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE2ECF9)),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.assignment_turned_in_outlined,
                              color: _blue,
                              size: 22,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry.$1,
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: _textPrimary,
                                    ),
                                  ),
                                  Text(
                                    '${entry.$2} • ${entry.$3}',
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 11,
                                      color: _textMuted,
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
                        backgroundColor: _navy,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Mulai Asesmen Baru',
                        style: TextStyle(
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
      },
    );
  }

  void _showNotificationsSheet() {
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
                    const _SheetHandle(),
                    const Text(
                      'Notifications',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _navy,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: _blue,
                      title: const Text(
                        'Pengingat Mood Harian',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 13.5),
                      ),
                      value: _dailyMoodNotif,
                      onChanged: (val) {
                        setModalState(() => _dailyMoodNotif = val);
                        setState(() => _dailyMoodNotif = val);
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: _blue,
                      title: const Text(
                        'Tips & Konten Relaksasi',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 13.5),
                      ),
                      value: _relaxTipsNotif,
                      onChanged: (val) {
                        setModalState(() => _relaxTipsNotif = val);
                        setState(() => _relaxTipsNotif = val);
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: _blue,
                      title: const Text(
                        'Aktivitas Ruang Diskusi',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 13.5),
                      ),
                      value: _communityNotif,
                      onChanged: (val) {
                        setModalState(() => _communityNotif = val);
                        setState(() => _communityNotif = val);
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

  void _showReminderSheet() {
    const times = ['08:00', '12:00', '20:00'];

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
                    const _SheetHandle(),
                    const Text(
                      'Reminder Settings',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _navy,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: _blue,
                      title: const Text(
                        'Aktifkan Pengingat Harian',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 13.5),
                      ),
                      value: _dailyReminderEnabled,
                      onChanged: (val) {
                        setModalState(() => _dailyReminderEnabled = val);
                        setState(() => _dailyReminderEnabled = val);
                      },
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Pilih Waktu Pengingat',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _textMuted,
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
                            selectedColor: const Color(0xFFD9EEFF),
                            labelStyle: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: selected ? _navy : _textMuted,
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

  void _showSelectionSheet({
    required String title,
    required List<String> options,
    required String currentValue,
    required ValueChanged<String> onSelected,
  }) {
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
                const _SheetHandle(),
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _navy,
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
                        color: selected ? _navy : _textPrimary,
                      ),
                    ),
                    trailing: selected
                        ? const Icon(Icons.check_rounded, color: _blue)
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

  void _showChangePasswordSheet() {
    _showStyledSheet<void>(
      builder: (sheetContext) => _ChangePasswordSheet(
        onSuccess: () {
          Navigator.of(sheetContext).pop();
          _showSnackFeedback('Kata sandi berhasil diperbarui');
        },
      ),
    );
  }

  void _showPrivacySheet() {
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
                    const _SheetHandle(),
                    const Text(
                      'Privacy & Security',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _navy,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: _blue,
                      title: const Text(
                        'Posting Anonim Secara Default',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 13.5),
                      ),
                      value: _defaultAnonymous,
                      onChanged: (val) {
                        setModalState(() => _defaultAnonymous = val);
                        setState(() => _defaultAnonymous = val);
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeThumbColor: _blue,
                      title: const Text(
                        'Kunci Jurnal dengan PIN Aplikasi',
                        style: TextStyle(fontFamily: 'Poppins', fontSize: 13.5),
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
                const _SheetHandle(),
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _navy,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  body,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    color: Color(0xFF475569),
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _navy,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Tutup',
                    style: TextStyle(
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
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: _heroTop,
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
            SafeArea(
              bottom: false,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _buildTopBar(context)),
                  SliverToBoxAdapter(child: _buildProfileHeader()),
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(32),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x140B256B),
                            blurRadius: 18,
                            offset: Offset(0, -4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 104),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _ProfileMenuItem(
                            icon: Icons.person_outline_rounded,
                            label: 'Personal Information',
                            onTap: _showEditProfileSheet,
                          ),
                          _ProfileMenuItem(
                            icon: Icons.assignment_outlined,
                            label: 'Assessment History',
                            onTap: _showAssessmentHistorySheet,
                          ),
                          _ProfileMenuItem(
                            icon: Icons.favorite_border_rounded,
                            label: 'Mood History',
                            onTap: () => _openPage(const MoodTrackerPage()),
                          ),
                          _ProfileMenuItem(
                            icon: Icons.menu_book_outlined,
                            label: 'My Journals',
                            onTap: () => _openPage(const JournalPage()),
                          ),
                          const Divider(
                            height: 28,
                            thickness: 1,
                            color: Color(0xFFE6ECF5),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const Text(
                                'Settings Page',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  color: _navy,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFD9EEFF),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Text(
                                  'Configuration',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1D6FD8),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _ProfileMenuItem(
                            icon: Icons.notifications_none_rounded,
                            label: 'Notifications',
                            onTap: _showNotificationsSheet,
                          ),
                          _ProfileMenuItem(
                            icon: Icons.access_time_rounded,
                            label: 'Reminder Settings',
                            trailingText: _dailyReminderEnabled
                                ? _reminderTime
                                : 'Nonaktif',
                            onTap: _showReminderSheet,
                          ),
                          _ProfileMenuItem(
                            icon: Icons.dark_mode_outlined,
                            label: 'Appearance',
                            trailingText: _appearanceMode,
                            onTap: () => _showSelectionSheet(
                              title: 'Appearance',
                              options: const ['Terang', 'Gelap', 'Sistem'],
                              currentValue: _appearanceMode,
                              onSelected: (val) =>
                                  setState(() => _appearanceMode = val),
                            ),
                          ),
                          _ProfileMenuItem(
                            icon: Icons.language_rounded,
                            label: 'Language',
                            trailingText: _language,
                            onTap: () => _showSelectionSheet(
                              title: 'Language',
                              options: const ['Bahasa Indonesia', 'English'],
                              currentValue: _language,
                              onSelected: (val) =>
                                  setState(() => _language = val),
                            ),
                          ),
                          _ProfileMenuItem(
                            icon: Icons.lock_outline_rounded,
                            label: 'Change Password',
                            onTap: _showChangePasswordSheet,
                          ),
                          _ProfileMenuItem(
                            icon: Icons.verified_user_outlined,
                            label: 'Privacy & Security',
                            onTap: _showPrivacySheet,
                          ),
                          _ProfileMenuItem(
                            icon: Icons.description_outlined,
                            label: 'Terms & Conditions',
                            onTap: () => _showInfoSheet(
                              title: 'Terms & Conditions',
                              body:
                                  'Curhatin menyediakan ruang aman untuk mencatat suasana hati, menulis jurnal pribadi, melakukan asesmen DASS-21, dan mengakses konten relaksasi. Aplikasi ini bukan pengganti diagnosis atau penanganan medis profesional.',
                            ),
                          ),
                          _ProfileMenuItem(
                            icon: Icons.info_outline_rounded,
                            label: 'About Curhatin',
                            onTap: () => _showInfoSheet(
                              title: 'About Curhatin',
                              body:
                                  'Curhatin v1.0.0\nAplikasi kesehatan mental dan ruang aman untuk bercerita, memantau mood harian, menulis jurnal, serta menjaga ketenangan diri setiap hari.',
                            ),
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

  Widget _buildTopBar(BuildContext context) {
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
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: _navy,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 14),
          const Text(
            'Profile',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _navy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader() {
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
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: _avatarNavy, width: 3),
                    ),
                    child: Center(
                      child: Text(
                        _initialLetter,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                          color: _avatarNavy,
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
                        color: _avatarNavy,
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
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: _navy,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _email,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF476496),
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
  final VoidCallback onTap;

  const _ProfileMenuItem({
    required this.icon,
    required this.label,
    this.trailingText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(
          children: [
            Icon(icon, size: 20, color: const Color(0xFF475569)),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF0F172A),
                ),
              ),
            ),
            if (trailingText != null) ...[
              Text(
                trailingText!,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(width: 6),
            ],
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: Color(0xFF64748B),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFDCE2EC),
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
  final void Function(String name, String email, String phone) onSave;

  const _EditProfileSheet({
    required this.initialName,
    required this.initialEmail,
    required this.initialPhone,
    required this.onSave,
  });

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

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
              const _SheetHandle(),
              const Text(
                'Personal Information',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _ProfilePageState._navy,
                ),
              ),
              const SizedBox(height: 14),
              _SheetInputField(
                key: const Key('edit_profile_name_field'),
                controller: _nameController,
                label: 'Nama Lengkap',
                icon: Icons.person_outline_rounded,
              ),
              const SizedBox(height: 12),
              _SheetInputField(
                key: const Key('edit_profile_email_field'),
                controller: _emailController,
                label: 'Email',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),
              _SheetInputField(
                key: const Key('edit_profile_phone_field'),
                controller: _phoneController,
                label: 'Nomor Telepon',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                key: const Key('edit_profile_save_button'),
                onPressed: () => widget.onSave(
                  _nameController.text.trim(),
                  _emailController.text.trim(),
                  _phoneController.text.trim(),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _ProfilePageState._navy,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Simpan Perubahan',
                  style: TextStyle(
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

class _ChangePasswordSheet extends StatefulWidget {
  final VoidCallback onSuccess;

  const _ChangePasswordSheet({required this.onSuccess});

  @override
  State<_ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<_ChangePasswordSheet> {
  final TextEditingController _currentController = TextEditingController();
  final TextEditingController _newController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
              const _SheetHandle(),
              const Text(
                'Change Password',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _ProfilePageState._navy,
                ),
              ),
              const SizedBox(height: 14),
              _SheetInputField(
                controller: _currentController,
                label: 'Kata Sandi Saat Ini',
                icon: Icons.lock_outline_rounded,
                obscureText: true,
              ),
              const SizedBox(height: 12),
              _SheetInputField(
                controller: _newController,
                label: 'Kata Sandi Baru',
                icon: Icons.lock_reset_rounded,
                obscureText: true,
              ),
              const SizedBox(height: 12),
              _SheetInputField(
                controller: _confirmController,
                label: 'Konfirmasi Kata Sandi Baru',
                icon: Icons.check_circle_outline_rounded,
                obscureText: true,
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 10),
                Text(
                  _errorText!,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: Color(0xFFDC2626),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  final current = _currentController.text;
                  final next = _newController.text;
                  final confirm = _confirmController.text;
                  if (current.isEmpty || next.length < 6) {
                    setState(() {
                      _errorText =
                          'Isi kata sandi lama dan sandi baru minimal 6 karakter.';
                    });
                    return;
                  }
                  if (next != confirm) {
                    setState(() {
                      _errorText = 'Konfirmasi kata sandi tidak cocok.';
                    });
                    return;
                  }
                  if (ApiService.currentUser != null || ApiService.token != null) {
                    final res = await ApiService.changePassword(
                      currentPassword: current,
                      newPassword: next,
                    );
                    if (!mounted) return;
                    if (res['success'] != true) {
                      setState(() {
                        _errorText = res['message']?.toString() ??
                            'Gagal mengubah kata sandi.';
                      });
                      return;
                    }
                  }
                  widget.onSuccess();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _ProfilePageState._navy,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Simpan Kata Sandi',
                  style: TextStyle(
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
  final bool obscureText;

  const _SheetInputField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.obscureText = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      style: const TextStyle(fontFamily: 'Poppins', fontSize: 13.5),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12.5,
          color: _ProfilePageState._textMuted,
        ),
        prefixIcon: Icon(icon, color: _ProfilePageState._blue, size: 20),
        filled: true,
        fillColor: const Color(0xFFF6F9FF),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFDCE6F5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFDCE6F5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: _ProfilePageState._blue,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
