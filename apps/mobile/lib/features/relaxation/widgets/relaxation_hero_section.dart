import 'package:flutter/material.dart';
import '../theme/relaxation_theme.dart';

/// Ilustrasi hero Pojok Relaksasi (Athena & maskot sedang bermeditasi).
class RelaxationHeroSection extends StatelessWidget {
  const RelaxationHeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
      child: Center(
        child: SizedBox(
          height: 180,
          child: Image.asset(
            'assets/image/maskot 10.png',
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.45),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(
                  Icons.self_improvement_rounded,
                  size: 56,
                  color: RelaxationColors.navy,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
