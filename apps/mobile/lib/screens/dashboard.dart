import 'package:flutter/material.dart';

import '../features/assessment/assessment_intro_page.dart';
import '../features/chatbot/pages/chatbot_page.dart';
import '../features/forum/pages/create_discussion_page.dart';
import '../features/forum/pages/forum_page.dart';
import '../features/journal/journal_page_screens.dart';
import '../features/mood/data/mood_repository.dart';
import '../features/mood/models/mood_entry_model.dart';
import '../features/mood/pages/mood_tracker_page.dart';
import '../features/relaxation/pages/relaxation_page.dart';
import '../services/api_service.dart';
import '../widgets/curhatin_bottom_nav.dart';
import 'profile.dart';

/// Halaman Dashboard (Beranda) yang tampil setelah login.
class DashboardPage extends StatefulWidget {
  /// Parameter opsional untuk menonaktifkan Pojok Relaksasi bila diperlukan.
  final bool isRelaxationEnabled;

  const DashboardPage({
    super.key,
    this.isRelaxationEnabled = true,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  // Palet warna mengikuti halaman auth & jurnal.
  static const Color _blue = Color(0xFF2B6FDE);
  static const Color _navy = Color(0xFF061854);
  static const Color _grey = Color(0xFF808EAA);
  static const Color _bg = Color(0xFFD9EAFD);

  int? _selectedMood;

  @override
  void initState() {
    super.initState();
    _syncMoodFromRepo();
    MoodRepository.instance.addListener(_syncMoodFromRepo);
    MoodRepository.instance.syncFromBackend();
  }

  @override
  void dispose() {
    MoodRepository.instance.removeListener(_syncMoodFromRepo);
    super.dispose();
  }

  void _syncMoodFromRepo() {
    final entry = MoodRepository.instance.getEntry(DateTime.now());
    final nextMood = entry?.level.index;
    if (nextMood != _selectedMood && mounted) {
      setState(() => _selectedMood = nextMood);
    } else {
      _selectedMood = nextMood;
    }
  }

  static const List<_Mood> _moods = [
    _Mood('Sangat\nBuruk', Icons.sentiment_very_dissatisfied_rounded,
        Color(0xFFFFE0E0), Color(0xFFE53935)), // Merah
    _Mood('Buruk', Icons.sentiment_dissatisfied_rounded, Color(0xFFFFE8D1),
        Color(0xFFF57C00)), // Oranye
    _Mood('Biasa\nSaja', Icons.sentiment_neutral_rounded, Color(0xFFF7ECD8),
        Color(0xFFA9834F)), // Krem
    _Mood('Baik', Icons.sentiment_satisfied_rounded, Color(0xFFDBF2FF),
        Color(0xFF0EA5E9)), // Sky Blue
    _Mood('Sangat\nBaik', Icons.sentiment_very_satisfied_rounded,
        Color(0xFFDCFF7A), Color(0xFF3E9E00)), // Hijau Stabilo
  ];

  void _open(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  void _showSoon(String feature, {String? customMessage}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(customMessage ?? '$feature segera hadir'),
          backgroundColor: _blue,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
  }

  void _onRelaxationTap() {
    if (widget.isRelaxationEnabled) {
      _open(const RelaxationPage());
      return;
    }
    _showSoon(
      'Pojok Relaksasi',
      customMessage: 'Fitur akan tersedia segera',
    );
  }

  void _selectMood(int index) {
    MoodRepository.instance.saveEntry(
      date: DateTime.now(),
      level: MoodLevel.fromDashboardIndex(index),
    );
    setState(() => _selectedMood = index);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
              'Perasaanmu hari ini: ${_moods[index].label.replaceAll('\n', ' ')}'),
          backgroundColor: _blue,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/image/Background_2.png',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFCFE3FD), Color(0xFFEAF3FF)],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTopBar(),
                  const SizedBox(height: 10),
                  _buildGreeting(),
                  const SizedBox(height: 14),
                  _buildMoodCard(),
                  const SizedBox(height: 14),
                  _buildFeatureWideCard(
                    leading: const _AssessmentIcon(),
                    title: 'Asesmen Mandiri',
                    subtitle:
                        'Kenali kondisi mentalmu\nlebih dalam dengan DASS-21.',
                    actionLabel: 'Mulai',
                    onTap: () => _open(const AssessmentIntroPage()),
                  ),
                  const SizedBox(height: 12),
                  _buildFeatureWideCard(
                    leading: SizedBox(
                      width: 72,
                      height: 72,
                      child: Image.asset(
                        'assets/image/maskot 7.png',
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) =>
                            _iconBadge(Icons.self_improvement_rounded, 64),
                      ),
                    ),
                    title: 'Pojok Relaksasi',
                    subtitle: 'Luangkan waktu sejenak untuk\nmenenangkan diri',
                    actionLabel: 'Lihat Semua',
                    onTap: _onRelaxationTap,
                  ),
                  const SizedBox(height: 12),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 10,
                          child: _buildJournalCard(),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 11,
                          child: _buildAthenaCard(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildDiscussionCard(),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: CurhatinBottomNav(
        activeIndex: 0,
        onHomeTap: () {},
        onActivityTap: () => _open(const MoodTrackerPage()),
        onProfileTap: () => _open(const ProfilePage()),
      ),
    );
  }

  // ── TOP BAR ────────────────────────────────────────────────────────
  Widget _buildTopBar() {
    return Row(
      children: [
        const Text(
          'Curhatin',
          style: TextStyle(
            color: Color(0xFF1B6FD8),
            fontSize: 28,
            fontWeight: FontWeight.w900,
            letterSpacing: -1.0,
          ),
        ),
        const SizedBox(width: 4),
        Container(
          width: 20,
          height: 20,
          decoration: const BoxDecoration(
              color: Color(0xFF1B6FD8), shape: BoxShape.circle),
          child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 12),
        ),
        const Spacer(),
        _circleIconButton(
          Icons.notifications_none_rounded,
          () => _showSoon('Notifikasi'),
        ),
        const SizedBox(width: 8),
        _circleIconButton(
          Icons.settings_outlined,
          () => _open(const ProfilePage()),
        ),
      ],
    );
  }

  Widget _circleIconButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.85),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: _blue, size: 20),
      ),
    );
  }

  // ── GREETING ───────────────────────────────────────────────────────
  Widget _buildGreeting() {
    final userName = ApiService.currentUser?['name']?.toString().trim();
    final greetingText = (userName != null && userName.isNotEmpty)
        ? 'Hai, $userName !!'
        : 'Hai !!';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greetingText,
                style: const TextStyle(
                  color: _navy,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Semoga hari ini\nlebih baik dari kemarin.',
                style: TextStyle(color: _grey, fontSize: 12, height: 1.4),
              ),
            ],
          ),
        ),
        SizedBox(
          width: 110,
          height: 84,
          child: Image.asset(
            'assets/image/maskot.png',
            fit: BoxFit.contain,
            alignment: Alignment.bottomRight,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }

  // ── MOOD ───────────────────────────────────────────────────────────
  Widget _buildMoodCard() {
    return _card(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bagaimana perasaan anda hari ini?',
            style: TextStyle(
                color: _navy, fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(_moods.length, (i) {
              final mood = _moods[i];
              final selected = _selectedMood == i;
              return Expanded(
                child: GestureDetector(
                  onTap: () => _selectMood(i),
                  child: Padding(
                    padding: EdgeInsets.only(right: i == _moods.length - 1 ? 0 : 6),
                    child: Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          height: 46,
                          decoration: BoxDecoration(
                            color: mood.background,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected ? mood.foreground : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Icon(mood.icon,
                                color: mood.foreground, size: selected ? 30 : 26),
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          height: 24,
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: Text(
                              mood.label,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: selected ? _navy : _grey,
                                fontSize: 9,
                                height: 1.2,
                                fontWeight:
                                    selected ? FontWeight.w700 : FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () => _open(const MoodTrackerPage()),
              child: _actionLink('Selengkapnya'),
            ),
          ),
        ],
      ),
    );
  }

  // ── KARTU MENU ─────────────────────────────────────────────────────
  Widget _buildFeatureWideCard({
    required Widget leading,
    required String title,
    required String subtitle,
    required String actionLabel,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: _cloudCard(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            leading,
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: _navy,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: _grey,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: _actionLink(actionLabel, fontSize: 12.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJournalCard() {
    return GestureDetector(
      onTap: () => _open(const JournalPage()),
      child: _cloudCard(
        padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 142),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _JournalIcon(),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Jurnal Digital',
                          style: TextStyle(
                            color: _navy,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tulis apa yang kamu rasakan hari ini.',
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _grey,
                            fontSize: 10.5,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              _actionLink('Buka Jurnal', fontSize: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAthenaCard() {
    return GestureDetector(
      onTap: () => _open(const ChatbotPage()),
      child: _cloudCard(
        padding: EdgeInsets.zero,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 142),
          child: Stack(
            children: [
              Positioned(
                right: -8,
                bottom: -6,
                width: 102,
                height: 102,
                child: IgnorePointer(
                  child: Image.asset(
                    'assets/image/maskot 8.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomRight,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const _ChatBubbleIcon(),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Ngobrol dengan',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: _navy,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  height: 1.2,
                                ),
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: const [
                                  Text(
                                    'Athena',
                                    style: TextStyle(
                                      color: _navy,
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  SizedBox(width: 1),
                                  Text(
                                    'AI',
                                    style: TextStyle(
                                      color: _navy,
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.only(right: 62),
                      child: const Text(
                        'Ceritakan apa yang\nada di pikiranmu.',
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _grey,
                          fontSize: 10,
                          height: 1.35,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _actionLink('Mulai Chat', fontSize: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cloudCard({
    required Widget child,
    EdgeInsetsGeometry padding = EdgeInsets.zero,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4A90D9).withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.white, Color(0xFFEAF4FF)],
                  ),
                ),
              ),
            ),
            Positioned(
              left: -18,
              bottom: -24,
              child: IgnorePointer(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFD6E9FF).withValues(alpha: 0.45),
                  ),
                ),
              ),
            ),
            Positioned(
              right: 26,
              bottom: -28,
              child: IgnorePointer(
                child: Container(
                  width: 82,
                  height: 82,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.65),
                  ),
                ),
              ),
            ),
            Positioned(
              right: -20,
              bottom: -18,
              child: IgnorePointer(
                child: Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFD6E9FF).withValues(alpha: 0.55),
                  ),
                ),
              ),
            ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }

  // ── RUANG DISKUSI ──────────────────────────────────────────────────
  Widget _buildDiscussionCard() {
    return _card(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => _open(const ForumPage()),
            behavior: HitTestBehavior.opaque,
            child: Row(
              children: [
                _iconBadge(Icons.forum_outlined, 40),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Ruang Diskusi',
                          style: TextStyle(
                              color: _navy,
                              fontSize: 14,
                              fontWeight: FontWeight.w800)),
                      SizedBox(height: 2),
                      Text('Berbagi cerita, pengalaman dan dukungan dengan sesama.',
                          style: TextStyle(
                              color: _grey, fontSize: 11, height: 1.35)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: _blue),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _open(const CreateDiscussionPage()),
              icon: const Icon(Icons.add_rounded, size: 16),
              label: const Text('Buat Postingan'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _blue,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 10),
                textStyle: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w700),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── HELPERS ────────────────────────────────────────────────────────
  Widget _card({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(14),
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4A90D9).withValues(alpha: 0.10),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _iconBadge(IconData icon, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFE3EEFF),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(icon, color: _blue, size: size * 0.52),
    );
  }

  Widget _actionLink(String label, {double fontSize = 11}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            color: _blue,
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Icon(Icons.chevron_right_rounded, color: _blue, size: 16),
      ],
    );
  }
}

class _AssessmentIcon extends StatelessWidget {
  const _AssessmentIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: const BoxDecoration(
        color: Color(0xFFE7F2FF),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: SizedBox(
          width: 36,
          height: 42,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 5),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF8CC8FF), Color(0xFF4598F7)],
                  ),
                  borderRadius: BorderRadius.circular(7),
                ),
                padding: const EdgeInsets.fromLTRB(5, 7, 5, 5),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 3,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.favorite_rounded,
                            size: 6,
                            color: Color(0xFF4598F7),
                          ),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Container(
                              height: 2,
                              decoration: BoxDecoration(
                                color: const Color(0xFF4598F7),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2.5),
                      Container(
                        height: 2,
                        decoration: BoxDecoration(
                          color: const Color(0xFF4598F7),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 2.5),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          height: 2,
                          width: 11,
                          decoration: BoxDecoration(
                            color: const Color(0xFF9AC9FA),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 1,
                child: Container(
                  width: 14,
                  height: 7,
                  decoration: BoxDecoration(
                    color: const Color(0xFF3E8BF0),
                    borderRadius: BorderRadius.circular(4),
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

class _JournalIcon extends StatelessWidget {
  const _JournalIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 42,
      height: 42,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 2,
            top: 4,
            child: Container(
              width: 28,
              height: 34,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF6AB7FF), Color(0xFF2874E6)],
                ),
                borderRadius: BorderRadius.circular(7),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2874E6).withValues(alpha: 0.25),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              padding: const EdgeInsets.fromLTRB(7, 8, 7, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 2.5,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: 2.5,
                    width: 10,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 3,
            child: Transform.rotate(
              angle: 0.35,
              child: Container(
                width: 9,
                height: 26,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF79C4FF), Color(0xFF2B6FDE)],
                  ),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.white, width: 1),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatBubbleIcon extends StatelessWidget {
  const _ChatBubbleIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 34,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF77C3FF), Color(0xFF2676E8)],
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(18),
          bottomRight: Radius.circular(18),
          bottomLeft: Radius.circular(6),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2676E8).withValues(alpha: 0.22),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          3,
          (index) => Container(
            width: 4,
            height: 4,
            margin: EdgeInsets.only(right: index == 2 ? 0 : 3),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}

class _Mood {
  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;

  const _Mood(this.label, this.icon, this.background, this.foreground);
}
