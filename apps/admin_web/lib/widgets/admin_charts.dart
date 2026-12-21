import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/admin_settings.dart';
import '../core/admin_theme.dart';

class ChartSeriesPoint {
  final String label;
  final double value;

  const ChartSeriesPoint(this.label, this.value);
}

class DonutSegment {
  final String label;
  final double value;
  final Color color;

  const DonutSegment({
    required this.label,
    required this.value,
    required this.color,
  });
}

/// Grafik garis dengan area gradasi ringan untuk tren mingguan.
class AdminLineAreaChart extends StatelessWidget {
  final List<ChartSeriesPoint> points;
  final Color lineColor;
  final double height;
  final double? maxY;

  const AdminLineAreaChart({
    super.key,
    required this.points,
    this.lineColor = AdminColors.primary,
    this.height = 190,
    this.maxY,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AdminSettings.instance.isDark;
    if (points.isEmpty) {
      return SizedBox(height: height);
    }

    return Column(
      children: [
        SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: _LineAreaPainter(
              points: points,
              lineColor: lineColor,
              gridColor: AdminColors.border(isDark),
              textColor: AdminColors.textMuted(isDark),
              maxY: maxY,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: points
              .map(
                (p) => Expanded(
                  child: Text(
                    p.label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: AdminColors.textMuted(isDark),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _LineAreaPainter extends CustomPainter {
  final List<ChartSeriesPoint> points;
  final Color lineColor;
  final Color gridColor;
  final Color textColor;
  final double? maxY;

  _LineAreaPainter({
    required this.points,
    required this.lineColor,
    required this.gridColor,
    required this.textColor,
    this.maxY,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const topPad = 14.0;
    const bottomPad = 10.0;
    const leftPad = 12.0;
    const rightPad = 12.0;

    final chartW = size.width - leftPad - rightPad;
    final chartH = size.height - topPad - bottomPad;
    final computedMax = maxY ??
        math.max(1.0, points.map((e) => e.value).reduce(math.max) * 1.15);

    // Grid horizontal lines
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (int i = 0; i <= 3; i++) {
      final y = topPad + (chartH / 3) * i;
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(size.width - rightPad, y),
        gridPaint,
      );
    }

    final offsets = <Offset>[];
    final divisor = points.length > 1 ? points.length - 1 : 1;
    for (int i = 0; i < points.length; i++) {
      final x = leftPad + (chartW * i / divisor);
      final normalized = (points[i].value / computedMax).clamp(0.0, 1.0);
      final y = topPad + chartH - (normalized * chartH);
      offsets.add(Offset(x, y));
    }

    if (offsets.length >= 2) {
      final linePath = Path()..moveTo(offsets.first.dx, offsets.first.dy);
      for (int i = 0; i < offsets.length - 1; i++) {
        final p0 = offsets[i];
        final p1 = offsets[i + 1];
        final midX = (p0.dx + p1.dx) / 2;
        linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
      }

      final areaPath = Path.from(linePath)
        ..lineTo(offsets.last.dx, topPad + chartH)
        ..lineTo(offsets.first.dx, topPad + chartH)
        ..close();

      final areaPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            lineColor.withValues(alpha: 0.28),
            lineColor.withValues(alpha: 0.02),
          ],
        ).createShader(Rect.fromLTWH(0, topPad, size.width, chartH));
      canvas.drawPath(areaPath, areaPaint);

      final strokePaint = Paint()
        ..color = lineColor
        ..strokeWidth = 2.8
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(linePath, strokePaint);
    }

    // Points & value labels
    for (int i = 0; i < offsets.length; i++) {
      final o = offsets[i];
      canvas.drawCircle(o, 5, Paint()..color = Colors.white);
      canvas.drawCircle(o, 3.6, Paint()..color = lineColor);
    }
  }

  @override
  bool shouldRepaint(covariant _LineAreaPainter oldDelegate) =>
      oldDelegate.points != points || oldDelegate.lineColor != lineColor;
}

/// Grafik Donut untuk komposisi kategori atau peran pengguna.
class AdminDonutChart extends StatelessWidget {
  final List<DonutSegment> segments;
  final String centerValue;
  final String centerLabel;
  final double size;

  const AdminDonutChart({
    super.key,
    required this.segments,
    required this.centerValue,
    required this.centerLabel,
    this.size = 160,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AdminSettings.instance.isDark;
    return Row(
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(size, size),
                painter: _DonutPainter(
                  segments: segments,
                  trackColor: AdminColors.border(isDark),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    centerValue,
                    style: TextStyle(
                      color: AdminColors.heading(isDark),
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    centerLabel,
                    style: TextStyle(
                      color: AdminColors.textMuted(isDark),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: segments.map((s) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: s.color,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AdminColors.textPrimary(isDark),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      s.value % 1 == 0
                          ? s.value.toInt().toString()
                          : s.value.toStringAsFixed(1),
                      style: TextStyle(
                        color: AdminColors.heading(isDark),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<DonutSegment> segments;
  final Color trackColor;

  _DonutPainter({required this.segments, required this.trackColor});

  @override
  void paint(Canvas canvas, Size size) {
    final total = segments.fold<double>(0, (acc, s) => acc + s.value);
    final strokeWidth = size.width * 0.14;
    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );

    if (total <= 0) {
      canvas.drawArc(
        rect,
        0,
        math.pi * 2,
        false,
        Paint()
          ..color = trackColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth,
      );
      return;
    }

    double startAngle = -math.pi / 2;
    for (final s in segments) {
      if (s.value <= 0) continue;
      final sweep = (s.value / total) * math.pi * 2;
      final paint = Paint()
        ..color = s.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.segments != segments;
}

/// Progress bar horizontal untuk distribusi data.
class AdminProgressRow extends StatelessWidget {
  final String label;
  final int count;
  final int total;
  final Color color;

  const AdminProgressRow({
    super.key,
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AdminSettings.instance.isDark;
    final ratio = total <= 0 ? 0.0 : (count / total).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: AdminColors.textPrimary(isDark),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                '$count (${(ratio * 100).round()}%)',
                style: TextStyle(
                  color: AdminColors.heading(isDark),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: AdminColors.border(isDark),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}
