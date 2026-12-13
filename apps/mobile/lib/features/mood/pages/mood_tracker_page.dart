import 'package:flutter/material.dart';
import '../../../core/app_settings.dart';
import '../data/mood_repository.dart';
import '../models/mood_entry_model.dart';
import '../theme/mood_theme.dart';
import '../widgets/mood_activity_summary_card.dart';
import '../widgets/mood_analytics_card.dart';
import '../widgets/mood_entry_sheet.dart';
import '../widgets/mood_monthly_calendar_card.dart';
import '../widgets/mood_period_navigator.dart';
import '../widgets/mood_weekly_calendar_card.dart';
import '../../../screens/profile.dart';
import '../../../widgets/curhatin_bottom_nav.dart';

/// Halaman Mood Tracker dengan filter 1 minggu (7 Hari) dan 1 bulan (30 Hari),
/// kalender interaktif, grafik ketenangan, serta pencatatan mood harian.
class MoodTrackerPage extends StatefulWidget {
  final MoodRepository? repository;
  final DateTime? initialDate;

  const MoodTrackerPage({
    super.key,
    this.repository,
    this.initialDate,
  });

  @override
  State<MoodTrackerPage> createState() => _MoodTrackerPageState();
}

class _MoodTrackerPageState extends State<MoodTrackerPage> {
  final AppSettings _settings = AppSettings.instance;
  late final MoodRepository _repo;
  late final DateTime _today;
  late DateTime _selectedDate;
  late DateTime _weekAnchor;
  late DateTime _monthAnchor;
  MoodFilterRange _filterRange = MoodFilterRange.week;

  @override
  void initState() {
    super.initState();
    _repo = widget.repository ?? MoodRepository.instance;
    final rawNow = widget.initialDate ?? DateTime.now();
    _today = DateTime(rawNow.year, rawNow.month, rawNow.day);
    _selectedDate = _today;
    _weekAnchor = _today;
    _monthAnchor = DateTime(_today.year, _today.month, 1);
    _repo.addListener(_onRepositoryChanged);
    _settings.addListener(_onRepositoryChanged);
  }

  @override
  void dispose() {
    _repo.removeListener(_onRepositoryChanged);
    _settings.removeListener(_onRepositoryChanged);
    super.dispose();
  }

  void _onRepositoryChanged() {
    if (mounted) setState(() {});
  }

  List<DateTime> get _activeDates {
    if (_filterRange == MoodFilterRange.week) {
      return _repo.daysInWeek(_weekAnchor);
    }
    return _repo.daysInMonth(_monthAnchor);
  }

  String get _periodLabel {
    if (_filterRange == MoodFilterRange.week) {
      final dates = _repo.daysInWeek(_weekAnchor);
      final start = dates.first;
      final end = dates.last;
      if (start.month == end.month && start.year == end.year) {
        return '${start.day} – ${end.day} '
            '${MoodRepository.shortMonthName(end.month)} ${end.year}';
      }
      return '${start.day} ${MoodRepository.shortMonthName(start.month)} – '
          '${end.day} ${MoodRepository.shortMonthName(end.month)} ${end.year}';
    }
    return '${MoodRepository.fullMonthName(_monthAnchor.month)} '
        '${_monthAnchor.year}';
  }

  void _shiftPeriod(int delta) {
    setState(() {
      if (_filterRange == MoodFilterRange.week) {
        _weekAnchor = _weekAnchor.add(Duration(days: 7 * delta));
        _selectedDate = _repo.daysInWeek(_weekAnchor).last;
      } else {
        _monthAnchor = DateTime(_monthAnchor.year, _monthAnchor.month + delta, 1);
        _selectedDate = _monthAnchor;
      }
    });
  }

  Future<void> _openMoodLogger(DateTime date) async {
    setState(() => _selectedDate = date);
    final existing = _repo.getEntry(date);
    final result = await showMoodEntrySheet(
      context: context,
      date: date,
      existingEntry: existing,
    );

    if (!mounted || result == null) return;

    if (result.deleted) {
      _repo.deleteEntry(date);
      _showFeedback('Catatan mood dihapus');
      return;
    }

    if (result.level != null) {
      _repo.saveEntry(
        date: date,
        level: result.level!,
        note: result.note,
      );
      _showFeedback('Mood "${result.level!.label}" tersimpan');
    }
  }

  void _showFeedback(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: MoodColors.primary,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final dates = _activeDates;
    final stats = _repo.calculateStats(dates);
    final isDark = _settings.isDark;

    return Scaffold(
      backgroundColor: CurhatinColors.scaffoldBg(isDark),
      extendBody: true,
      body: Stack(
        children: [
          // Background sesuai instruksi: assets/image/Background_1.png
          Positioned.fill(
            child: Image.asset(
              'assets/image/Background_1.png',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      MoodColors.backgroundFallbackTop,
                      MoodColors.backgroundFallbackBottom,
                    ],
                  ),
                ),
              ),
            ),
          ),
          CurhatinColors.darkSkyOverlay(isDark),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 96),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTopBar(context, isDark),
                  const SizedBox(height: 14),
                  Text(
                    _settings.tr(
                      'Kalender Mood &\nAktivitas',
                      'Mood & Activity\nCalendar',
                    ),
                    style: MoodTextStyles.pageHeading.copyWith(
                      color: CurhatinColors.heading(isDark),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _settings.tr(
                      'Jejak ketenangan dan kebiasaan baikmu setiap hari',
                      'Track your calm and daily positive habits',
                    ),
                    style: MoodTextStyles.pageSubtitle.copyWith(
                      color: CurhatinColors.textMuted(isDark),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Bar filter: tombol catat cepat + switch 7 Hari / 30 Hari
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildQuickLogButton(),
                      _buildFilterSwitch(),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Kartu Aktivitas Mingguan / Bulanan
                  MoodActivitySummaryCard(
                    filterRange: _filterRange,
                    stats: stats,
                  ),

                  const SizedBox(height: 12),

                  // Navigasi periode (< ... >)
                  MoodPeriodNavigator(
                    label: _periodLabel,
                    onPrevious: () => _shiftPeriod(-1),
                    onNext: () => _shiftPeriod(1),
                  ),

                  const SizedBox(height: 12),

                  // Kalender 7 Hari atau 30 Hari
                  if (_filterRange == MoodFilterRange.week)
                    MoodWeeklyCalendarCard(
                      weekDates: dates,
                      today: _today,
                      selectedDate: _selectedDate,
                      entryLookup: _repo.getEntry,
                      onSelectDate: _openMoodLogger,
                    )
                  else
                    MoodMonthlyCalendarCard(
                      monthAnchor: _monthAnchor,
                      today: _today,
                      selectedDate: _selectedDate,
                      entryLookup: _repo.getEntry,
                      onSelectDate: _openMoodLogger,
                    ),

                  const SizedBox(height: 14),

                  // Statistik & Grafik Tingkat Ketenangan
                  MoodAnalyticsCard(
                    filterRange: _filterRange,
                    dates: dates,
                    stats: stats,
                    entryLookup: _repo.getEntry,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: CurhatinBottomNav(
        activeIndex: 1,
        onHomeTap: () => Navigator.maybePop(context),
        onActivityTap: () {},
        onProfileTap: () => Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const ProfilePage()),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, bool isDark) {
    return Row(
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
        const SizedBox(width: 16),
        Text(
          'Mood Tracker',
          style: MoodTextStyles.appBarTitle.copyWith(
            color: CurhatinColors.heading(isDark),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickLogButton() {
    final todayLogged = _repo.getEntry(_today) != null;
    return GestureDetector(
      onTap: () => _openMoodLogger(_today),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: MoodColors.primary,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: MoodColors.primary.withValues(alpha: 0.25),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              todayLogged ? Icons.edit_rounded : Icons.add_rounded,
              color: Colors.white,
              size: 15,
            ),
            const SizedBox(width: 4),
            Text(
              todayLogged
                  ? _settings.tr('Ubah Mood Hari Ini', 'Edit Today Mood')
                  : _settings.tr('Catat Mood Hari Ini', 'Log Today Mood'),
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSwitch() {
    final isDark = _settings.isDark;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: isDark
            ? CurhatinColors.surface(true)
            : MoodColors.surfaceWhite.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _filterChip(_settings.tr('7 Hari', '7 Days'), MoodFilterRange.week),
          _filterChip(_settings.tr('30 Hari', '30 Days'), MoodFilterRange.month),
        ],
      ),
    );
  }

  Widget _filterChip(String label, MoodFilterRange range) {
    final isSelected = _filterRange == range;
    final isDark = _settings.isDark;
    return GestureDetector(
      onTap: () => setState(() => _filterRange = range),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? CurhatinColors.navActiveBg(true) : MoodColors.summaryTop)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? CurhatinColors.heading(isDark)
                : CurhatinColors.textMuted(isDark),
          ),
        ),
      ),
    );
  }
}
