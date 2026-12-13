import 'package:flutter/material.dart';
import '../theme/relaxation_theme.dart';

/// Tampilan selesai sesi latihan pernapasan di dalam sheet putih.
class BreathingCompleteView extends StatelessWidget {
  static const Color _navyDeep = Color(0xFF002677);
  static const Color _cardBgTop = Color(0xFFDCF2FF);
  static const Color _cardBgBottom = Color(0xFFEAF7FF);
  static const Color _statIconBg = Color(0xFFEAF3FF);

  final int elapsedSeconds;
  final int completedCycles;
  final int streakDays;
  final VoidCallback onOpenStoryRoom;
  final VoidCallback onFinish;

  const BreathingCompleteView({
    super.key,
    required this.elapsedSeconds,
    required this.completedCycles,
    this.streakDays = 4,
    required this.onOpenStoryRoom,
    required this.onFinish,
  });

  String _formatDuration(int totalSeconds) {
    final safe = totalSeconds < 0 ? 0 : totalSeconds;
    final minutes = (safe ~/ 60).toString().padLeft(2, '0');
    final seconds = (safe % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeroCongratsCard(),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.timer_outlined,
                  value: _formatDuration(elapsedSeconds),
                  label: 'Menit Sesi',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  icon: Icons.air_rounded,
                  value: '$completedCycles',
                  label: 'Siklus Napas',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  icon: Icons.local_fire_department_rounded,
                  value: '$streakDays Hari',
                  label: 'Beruntun 🔥',
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const Text(
            'Pojok Relaksasi Lainnya',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: RelaxationColors.navy,
            ),
          ),
          const SizedBox(height: 10),
          _buildStorySuggestionCard(),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: onFinish,
              style: ElevatedButton.styleFrom(
                backgroundColor: _navyDeep,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              icon: const Icon(Icons.check_circle_outline_rounded, size: 20),
              label: const Text(
                'Selesai',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCongratsCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_cardBgTop, _cardBgBottom],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Container(
            width: 78,
            height: 78,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0x180B256B),
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Center(
              child: Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: _navyDeep,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.auto_awesome, size: 13, color: _navyDeep),
                SizedBox(width: 6),
                Text(
                  'PIKIRAN TENANG, JIWA SEHAT',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: _navyDeep,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Luar Biasa, Kamu Berhasil!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: _navyDeep,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Napasmu kini lebih teratur, detak jantungmu melambat tenang. '
            'Kamu telah meluangkan momen paling berharga untuk memeluk dirimu sendiri hari ini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12.5,
              color: Color(0xFF475569),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStorySuggestionCard() {
    return GestureDetector(
      onTap: onOpenStoryRoom,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: RelaxationColors.surfaceWhite,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: RelaxationColors.cardBorder, width: 1),
          boxShadow: const [
            BoxShadow(
              color: RelaxationColors.cardShadow,
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            SizedBox(
              width: 64,
              height: 64,
              child: Image.asset(
                'assets/image/maskot cerita.png',
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.menu_book_rounded,
                  color: RelaxationColors.navy,
                  size: 32,
                ),
              ),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ruang Cerita',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: RelaxationColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Menemukan makna melalui cerita',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  SizedBox(height: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Lanjutkan',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: _navyDeep,
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 15,
                        color: _navyDeep,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      decoration: BoxDecoration(
        color: RelaxationColors.surfaceWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: RelaxationColors.cardBorder, width: 1),
        boxShadow: const [
          BoxShadow(
            color: RelaxationColors.cardShadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: BreathingCompleteView._statIconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 18,
              color: BreathingCompleteView._navyDeep,
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: BreathingCompleteView._navyDeep,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10.5,
              color: Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }
}
