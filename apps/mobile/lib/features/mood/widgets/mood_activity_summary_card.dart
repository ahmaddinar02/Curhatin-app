import 'package:flutter/material.dart';
import '../models/mood_entry_model.dart';
import '../theme/mood_theme.dart';

/// Kartu ringkasan "Aktivitas Mingguan" atau "Aktivitas Bulanan".
class MoodActivitySummaryCard extends StatelessWidget {
  final MoodFilterRange filterRange;
  final MoodPeriodStats stats;

  const MoodActivitySummaryCard({
    super.key,
    required this.filterRange,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    final isWeek = filterRange == MoodFilterRange.week;
    final title = isWeek ? 'Aktivitas Mingguan' : 'Aktivitas Bulanan';
    final consistencyTitle =
        isWeek ? 'Konsistensi Pekan Ini' : 'Konsistensi Bulan Ini';
    final progress = stats.targetDays == 0
        ? 0.0
        : (stats.loggedDays / stats.targetDays).clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [MoodColors.summaryTop, MoodColors.summaryBottom],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.9),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4A90D9).withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: MoodTextStyles.cardTitle),
          const SizedBox(height: 12),
          Row(
            children: [
              // Badge emote mood dominan
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: stats.dominantLevel.backgroundColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  stats.dominantLevel.icon,
                  color: stats.dominantLevel.color,
                  size: 30,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${stats.loggedDays} Hari Tercatat',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: MoodColors.navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      stats.loggedDays == 0
                          ? 'Belum ada catatan pada periode ini'
                          : 'Dominan ${stats.dominantLevel.label}',
                      style: MoodTextStyles.bodySmall.copyWith(fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: MoodColors.surfaceWhite,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${stats.consistencyPercent}%',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: MoodColors.navy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                consistencyTitle,
                style: MoodTextStyles.caption.copyWith(
                  fontSize: 11,
                  color: MoodColors.navy,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${stats.loggedDays} / ${stats.targetDays} target hari',
                style: MoodTextStyles.caption.copyWith(
                  fontSize: 11,
                  color: MoodColors.navy,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: Colors.white.withValues(alpha: 0.75),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(MoodColors.navy),
            ),
          ),
        ],
      ),
    );
  }
}
