import 'package:flutter/material.dart';
import '../models/mood_entry_model.dart';
import '../theme/mood_theme.dart';

/// Legenda warna indikator 5 level mood dan status kosong.
class MoodLegendBar extends StatelessWidget {
  const MoodLegendBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: MoodColors.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceEvenly,
        spacing: 8,
        runSpacing: 6,
        children: [
          ...MoodLevel.values.map(
            (level) => _legendItem(level.color, level.shortLabel),
          ),
          _legendItem(MoodColors.emptyDot, 'Kosong'),
        ],
      ),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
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
