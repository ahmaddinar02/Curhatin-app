import 'package:flutter/material.dart';
import '../core/app_settings.dart';

/// Footer navigasi melayang yang digunakan bersama di Dashboard, Mood Tracker, dan Profile.
class CurhatinBottomNav extends StatelessWidget {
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
    final settings = AppSettings.instance;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final isDark = settings.isDark;
        final activeColor = CurhatinColors.accentBlue(isDark);
        final inactiveColor = CurhatinColors.textMuted(isDark);

        return SafeArea(
          top: false,
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: CurhatinColors.navBarBg(isDark),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: (isDark ? Colors.black : const Color(0xFF4A90D9))
                      .withValues(alpha: isDark ? 0.45 : 0.18),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _navItem(
                  Icons.home_rounded,
                  settings.tr('Beranda', 'Home'),
                  activeIndex == 0,
                  onHomeTap,
                  activeColor: activeColor,
                  inactiveColor: inactiveColor,
                  activeBg: CurhatinColors.navActiveBg(isDark),
                ),
                _navItem(
                  Icons.history_rounded,
                  settings.tr('Aktivitas', 'Activity'),
                  activeIndex == 1,
                  onActivityTap,
                  activeColor: activeColor,
                  inactiveColor: inactiveColor,
                  activeBg: CurhatinColors.navActiveBg(isDark),
                ),
                _navItem(
                  Icons.person_outline_rounded,
                  settings.tr('Profil', 'Profile'),
                  activeIndex == 2,
                  onProfileTap,
                  activeColor: activeColor,
                  inactiveColor: inactiveColor,
                  activeBg: CurhatinColors.navActiveBg(isDark),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _navItem(
    IconData icon,
    String label,
    bool active,
    VoidCallback onTap, {
    required Color activeColor,
    required Color inactiveColor,
    required Color activeBg,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: active ? 18 : 12, vertical: 8),
        decoration: BoxDecoration(
          color: active ? activeBg : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: active ? activeColor : inactiveColor, size: 22),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: active ? activeColor : inactiveColor,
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
