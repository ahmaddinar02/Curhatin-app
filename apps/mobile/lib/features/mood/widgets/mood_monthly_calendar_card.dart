import 'package:flutter/material.dart';
import '../models/mood_entry_model.dart';
import '../theme/mood_theme.dart';
import 'mood_legend_bar.dart';

/// Kartu grid kalender bulanan (mode 30 Hari) lengkap dengan dot indikator mood.
class MoodMonthlyCalendarCard extends StatelessWidget {
  final DateTime monthAnchor;
  final DateTime today;
  final DateTime selectedDate;
  final MoodEntryModel? Function(DateTime date) entryLookup;
  final ValueChanged<DateTime> onSelectDate;

  const MoodMonthlyCalendarCard({
    super.key,
    required this.monthAnchor,
    required this.today,
    required this.selectedDate,
    required this.entryLookup,
    required this.onSelectDate,
  });

  static const List<String> _weekdayHeaders = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(monthAnchor.year, monthAnchor.month, 1);
    final daysInMonth = DateTime(monthAnchor.year, monthAnchor.month + 1, 0).day;
    final leadingBlanks = firstDay.weekday - 1;
    final totalCells = leadingBlanks + daysInMonth;
    final rowCount = (totalCells / 7).ceil();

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
        children: [
          // Header hari Sen..Min
          Row(
            children: _weekdayHeaders
                .map(
                  (name) => Expanded(
                    child: Center(
                      child: Text(
                        name,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: MoodColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 10),

          // Grid minggu
          for (var row = 0; row < rowCount; row++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: List.generate(7, (col) {
                  final cellIndex = row * 7 + col;
                  final dayNumber = cellIndex - leadingBlanks + 1;
                  if (dayNumber < 1 || dayNumber > daysInMonth) {
                    return const Expanded(child: SizedBox(height: 44));
                  }

                  final date = DateTime(
                    monthAnchor.year,
                    monthAnchor.month,
                    dayNumber,
                  );
                  final entry = entryLookup(date);
                  final isSelected = _isSameDay(date, selectedDate);
                  final isToday = _isSameDay(date, today);
                  final dotColor = isSelected
                      ? Colors.white
                      : (entry?.level.color ?? MoodColors.emptyDot);

                  return Expanded(
                    child: GestureDetector(
                      onTap: () => onSelectDate(date),
                      behavior: HitTestBehavior.opaque,
                      child: Center(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          width: 40,
                          height: 44,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? MoodColors.navy
                                : Colors.transparent,
                            shape: BoxShape.circle,
                            border: !isSelected && isToday
                                ? Border.all(
                                    color: MoodColors.primary,
                                    width: 1.5,
                                  )
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$dayNumber',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                  fontWeight: isSelected || isToday
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : MoodColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: dotColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),

          const SizedBox(height: 6),
          const MoodLegendBar(),
        ],
      ),
    );
  }
}
