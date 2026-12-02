import 'package:flutter/material.dart';
import '../theme/mood_theme.dart';

/// Navigasi periode (< 18 - 24 Okt 2026 > atau < Oktober 2026 >).
class MoodPeriodNavigator extends StatelessWidget {
  final String label;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const MoodPeriodNavigator({
    super.key,
    required this.label,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: MoodColors.surfaceWhite,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4A90D9).withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _navArrow(
            icon: Icons.chevron_left_rounded,
            tooltip: 'Periode sebelumnya',
            onTap: onPrevious,
          ),
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: MoodColors.navy,
              ),
            ),
          ),
          _navArrow(
            icon: Icons.chevron_right_rounded,
            tooltip: 'Periode berikutnya',
            onTap: onNext,
          ),
        ],
      ),
    );
  }

  Widget _navArrow({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            color: MoodColors.surfaceMuted,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: MoodColors.navy, size: 20),
        ),
      ),
    );
  }
}
