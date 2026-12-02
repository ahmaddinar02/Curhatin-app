import 'package:flutter/material.dart';

/// Footer navigasi melayang yang digunakan bersama di Dashboard dan Mood Tracker.
class CurhatinBottomNav extends StatelessWidget {
  static const Color _blue = Color(0xFF2B6FDE);
  static const Color _grey = Color(0xFF808EAA);

  final int activeIndex;
  final VoidCallback onHomeTap;
  final VoidCallback onActivityTap;
  final VoidCallback onProfileTap;

  const CurhatinBottomNav({
    super.key,
    required this.activeIndex,
    required this.onHomeTap,
    required this.onActivityTap,
    required this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF4A90D9).withValues(alpha: 0.18),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(Icons.home_rounded, 'Beranda', activeIndex == 0, onHomeTap),
            _navItem(
              Icons.history_rounded,
              'Aktivitas',
              activeIndex == 1,
              onActivityTap,
            ),
            _navItem(
              Icons.person_outline_rounded,
              'Profil',
              activeIndex == 2,
              onProfileTap,
            ),
          ],
        ),
      ),
    );
  }

  Widget _navItem(
    IconData icon,
    String label,
    bool active,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: active ? 18 : 12, vertical: 8),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFE3EEFF) : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: active ? _blue : _grey, size: 22),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: active ? _blue : _grey,
                fontSize: 12,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
