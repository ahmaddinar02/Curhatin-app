import 'package:flutter/material.dart';
import '../data/mood_repository.dart';
import '../models/mood_entry_model.dart';
import '../theme/mood_theme.dart';
import 'mood_legend_bar.dart';

/// Kartu Kalender Minggu Ini (7 pill hari) sesuai referensi mode 7 Hari.
class MoodWeeklyCalendarCard extends StatelessWidget {
  final List<DateTime> weekDates;
  final DateTime today;
  final DateTime selectedDate;
  final MoodEntryModel? Function(DateTime date) entryLookup;
  final ValueChanged<DateTime> onSelectDate;

  const MoodWeeklyCalendarCard({
    super.key,
    required this.weekDates,
    required this.today,
    required this.selectedDate,
    required this.entryLookup,
    required this.onSelectDate,
  });

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MoodColors.surfaceWhite,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4A90D9).withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Kalender Minggu Ini',
                  style: MoodTextStyles.cardTitle,
                ),
              ),
              Text(
                'Ketuk hari untuk catat',
                style: MoodTextStyles.caption.copyWith(
                  color: MoodColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: List.generate(weekDates.length, (i) {
              final date = weekDates[i];
              final entry = entryLookup(date);
              final isToday = _isSameDay(date, today);
              final isSelected = _isSameDay(date, selectedDate);
              final highlight = isSelected;

              final dotColor = highlight
                  ? Colors.white
                  : (entry?.level.color ?? MoodColors.emptyDot);
              final bottomLabel = isToday
                  ? 'Hari Ini'
                  : (entry?.level.shortLabel ?? '-');

              return Expanded(
                child: GestureDetector(
                  onTap: () => onSelectDate(date),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: EdgeInsets.only(
                      right: i == weekDates.length - 1 ? 0 : 5,
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 2,
                    ),
                    decoration: BoxDecoration(
                      color: highlight
                          ? MoodColors.navy
                          : MoodColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(18),
                      border: !highlight && isToday
                          ? Border.all(color: MoodColors.primary, width: 1.5)
                          : null,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          MoodRepository.shortWeekdayName(date.weekday),
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: highlight
                                ? Colors.white.withValues(alpha: 0.85)
                                : MoodColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${date.day}',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: highlight
                                ? Colors.white
                                : MoodColors.navy,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: dotColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          bottomLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 9,
                            fontWeight: highlight
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: highlight
                                ? Colors.white
                                : MoodColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 14),
          const MoodLegendBar(),
        ],
      ),
    );
  }
}
