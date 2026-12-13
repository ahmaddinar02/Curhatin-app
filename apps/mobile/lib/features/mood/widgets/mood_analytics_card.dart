import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/mood_repository.dart';
import '../models/mood_entry_model.dart';
import '../theme/mood_theme.dart';

/// Kartu analitik berisi Rata-rata Skor, Indeks Tenang, Grafik Tingkat
/// Ketenangan (kurva halus), dan bar Komposisi Emosi.
class MoodAnalyticsCard extends StatelessWidget {
  final MoodFilterRange filterRange;
  final List<DateTime> dates;
  final MoodPeriodStats stats;
  final MoodEntryModel? Function(DateTime date) entryLookup;

  const MoodAnalyticsCard({
    super.key,
    required this.filterRange,
    required this.dates,
    required this.stats,
    required this.entryLookup,
  });

  @override
  Widget build(BuildContext context) {
    final isWeek = filterRange == MoodFilterRange.week;
    final compositionTitle =
        isWeek ? 'Komposisi Emosi Pekan Ini' : 'Komposisi Emosi Bulan Ini';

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
          // 2 kartu metrik ringkasan
          Row(
            children: [
              Expanded(
                child: _metricBox(
                  label: 'Rata-rata Skor',
                  value: stats.loggedDays == 0
                      ? '0.0'
                      : stats.averageScore.toStringAsFixed(1),
                  suffix: '/ 5 (${stats.scoreQualityLabel})',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _metricBox(
                  label: 'Indeks Tenang',
                  value: '${stats.calmIndexPercent}%',
                  suffix: 'Hari Positif',
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Header grafik
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tingkat Ketenangan',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: MoodColors.textSecondary,
                ),
              ),
              Text(
                'Puncak: ${stats.peakDayLabel}',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: MoodColors.emotionPositive,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Grafik kurva halus
          Container(
            height: 135,
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 14),
            decoration: BoxDecoration(
              color: MoodColors.surfaceMuted,
              borderRadius: BorderRadius.circular(16),
            ),
            child: _buildChart(),
          ),

          const SizedBox(height: 8),

          // Label sumbu X
          _buildXAxisLabels(),

          const SizedBox(height: 16),

          // Header komposisi emosi
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                compositionTitle,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: MoodColors.textSecondary,
                ),
              ),
              Text(
                'Total ${stats.loggedDays} Hari',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: MoodColors.navy,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Bar komposisi emosi
          _buildEmotionBar(),

          const SizedBox(height: 10),

          // Legenda persentase
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _emotionLegend(
                MoodColors.emotionPositive,
                '${stats.positivePercent}% Damai',
              ),
              _emotionLegend(
                MoodColors.emotionNeutral,
                '${stats.neutralPercent}% Netral',
              ),
              _emotionLegend(
                MoodColors.emotionAnxious,
                '${stats.anxiousPercent}% Cemas',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricBox({
    required String label,
    required String value,
    required String suffix,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: MoodColors.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: MoodColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: MoodColors.navy,
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  suffix,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: MoodColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChart() {
    final scores = <double?>[
      for (final d in dates) entryLookup(d)?.level.score.toDouble(),
    ];
    final hasAnyData = scores.any((s) => s != null);
    if (!hasAnyData) {
      return const Center(
        child: Text(
          'Belum ada data mood pada periode ini',
          style: MoodTextStyles.bodySmall,
        ),
      );
    }
    return CustomPaint(
      painter: _MoodCurvePainter(scores: scores),
      child: const SizedBox.expand(),
    );
  }

  Widget _buildXAxisLabels() {
    if (filterRange == MoodFilterRange.week) {
      return Row(
        children: dates.map((d) {
          return Expanded(
            child: Column(
              children: [
                Text(
                  MoodRepository.shortWeekdayName(d.weekday),
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: MoodColors.navy,
                  ),
                ),
                Text(
                  '${d.day}',
                  style: MoodTextStyles.caption.copyWith(fontSize: 9),
                ),
              ],
            ),
          );
        }).toList(),
      );
    }

    // Mode 30 Hari: tampilkan 5 titik tanggal merata agar tidak bertumpuk.
    final indices = <int>{
      0,
      (dates.length * 0.25).round(),
      (dates.length * 0.5).round(),
      (dates.length * 0.75).round(),
      dates.length - 1,
    }.toList()
      ..sort();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: indices.map((idx) {
        final d = dates[idx.clamp(0, dates.length - 1)];
        return Text(
          '${d.day} ${MoodRepository.shortMonthName(d.month)}',
          style: MoodTextStyles.caption.copyWith(
            fontSize: 10,
            color: MoodColors.navy,
            fontWeight: FontWeight.w600,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildEmotionBar() {
    if (stats.loggedDays == 0) {
      return Container(
        height: 9,
        decoration: BoxDecoration(
          color: MoodColors.emptyDot,
          borderRadius: BorderRadius.circular(8),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 9,
        child: Row(
          children: [
            if (stats.positivePercent > 0)
              Expanded(
                flex: stats.positivePercent,
                child: Container(color: MoodColors.emotionPositive),
              ),
            if (stats.neutralPercent > 0)
              Expanded(
                flex: stats.neutralPercent,
                child: Container(color: MoodColors.emotionNeutral),
              ),
            if (stats.anxiousPercent > 0)
              Expanded(
                flex: stats.anxiousPercent,
                child: Container(color: MoodColors.emotionAnxious),
              ),
          ],
        ),
      ),
    );
  }

  Widget _emotionLegend(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: MoodColors.textDark,
          ),
        ),
      ],
    );
  }
}

class _MoodCurvePainter extends CustomPainter {
  final List<double?> scores;

  _MoodCurvePainter({required this.scores});

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFD6E2F0)
      ..strokeWidth = 1;

    // 4 garis grid horizontal halus
    for (var i = 0; i < 4; i++) {
      final y = (size.height / 3) * i;
      const dashWidth = 4.0;
      const dashSpace = 4.0;
      var x = 0.0;
      while (x < size.width) {
        canvas.drawLine(
          Offset(x, y),
          Offset(math.min(x + dashWidth, size.width), y),
          gridPaint,
        );
        x += dashWidth + dashSpace;
      }
    }

    // Kumpulkan titik yang memiliki data
    final points = <Offset>[];
    final pointScores = <double>[];
    final count = scores.length;
    if (count == 0) return;

    for (var i = 0; i < count; i++) {
      final score = scores[i];
      if (score == null) continue;
      final dx = count == 1 ? size.width / 2 : (i / (count - 1)) * size.width;
      // Normalisasi skor 1..5 ke tinggi kanvas dengan padding vertikal sedikit
      final normalized = ((score - 1.0) / 4.0).clamp(0.0, 1.0);
      final dy = size.height - (normalized * (size.height - 12)) - 6;
      points.add(Offset(dx, dy));
      pointScores.add(score);
    }

    if (points.isEmpty) return;

    final maxScore = pointScores.reduce(math.max);

    if (points.length >= 2) {
      final linePath = Path()..moveTo(points.first.dx, points.first.dy);
      for (var i = 0; i < points.length - 1; i++) {
        final p0 = points[i];
        final p1 = points[i + 1];
        final midX = (p0.dx + p1.dx) / 2;
        linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
      }

      // Area gradasi di bawah kurva
      final fillPath = Path.from(linePath)
        ..lineTo(points.last.dx, size.height)
        ..lineTo(points.first.dx, size.height)
        ..close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            MoodColors.emotionPositive.withValues(alpha: 0.30),
            MoodColors.emotionPositive.withValues(alpha: 0.02),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

      canvas.drawPath(fillPath, fillPaint);

      final strokePaint = Paint()
        ..color = MoodColors.emotionPositive
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      canvas.drawPath(linePath, strokePaint);
    }

    // Titik data
    for (var i = 0; i < points.length; i++) {
      final p = points[i];
      final isPeak = pointScores[i] == maxScore;
      if (isPeak) {
        canvas.drawCircle(
          p,
          4.5,
          Paint()..color = MoodColors.navy,
        );
      } else {
        canvas.drawCircle(p, 3.8, Paint()..color = Colors.white);
        canvas.drawCircle(
          p,
          3.8,
          Paint()
            ..color = MoodColors.emotionPositive
            ..strokeWidth = 1.8
            ..style = PaintingStyle.stroke,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MoodCurvePainter oldDelegate) {
    if (oldDelegate.scores.length != scores.length) return true;
    for (var i = 0; i < scores.length; i++) {
      if (oldDelegate.scores[i] != scores[i]) return true;
    }
    return false;
  }
}
