import 'package:flutter/material.dart';

import '../core/admin_navigation.dart';
import '../core/admin_settings.dart';
import '../core/admin_theme.dart';

/// Sidebar navigasi Admin Web mengikuti hierarki:
/// 1. Dashboard (Ringkasan + 7 sub-modul dengan indikator `>`)
/// 2. Settings
/// 3. Logout
class AdminSidebar extends StatelessWidget {
  final AdminNavItem activeItem;
  final ValueChanged<AdminNavItem> onSelect;
  final VoidCallback onLogout;
  final bool isDrawer;

  const AdminSidebar({
    super.key,
    required this.activeItem,
    required this.onSelect,
    required this.onLogout,
    this.isDrawer = false,
  });

  static const List<AdminNavItem> _dashboardChildren = [
    AdminNavItem.users,
    AdminNavItem.assessment,
    AdminNavItem.journal,
    AdminNavItem.mood,
    AdminNavItem.forum,
    AdminNavItem.relaxation,
    AdminNavItem.athena,
  ];

  @override
  Widget build(BuildContext context) {
    final settings = AdminSettings.instance;
    final isDark = settings.isDark;
    final isEn = settings.isEnglish;
    final bgColor = isDark ? AdminColors.sidebarDark : AdminColors.sidebarLight;

    return Container(
      width: 272,
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(
          right: BorderSide(
            color: Colors.white.withValues(alpha: 0.08),
          ),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // ── BRAND HEADER ───────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Image.asset(
                  'assets/images/logo_curhatin_putih.png',
                  height: 52,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Text(
                    'Curhatin',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),

            Divider(color: Colors.white.withValues(alpha: 0.09), height: 1),

            // ── MENU LIST ──────────────────────────────────────────────
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
                children: [
                  _NavTile(
                    item: AdminNavItem.dashboard,
                    label: isEn ? 'Overview' : 'Ringkasan Dashboard',
                    isSelected: activeItem == AdminNavItem.dashboard,
                    onTap: () => _handleSelect(context, AdminNavItem.dashboard),
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(
                            color: Colors.white.withValues(alpha: 0.14),
                            width: 1.5,
                          ),
                        ),
                      ),
                      padding: const EdgeInsets.only(left: 8),
                      child: Column(
                        children: _dashboardChildren.map((item) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 2),
                            child: _NavTile(
                              item: item,
                              label: item.label(isEn),
                              isSubItem: true,
                              isSelected: activeItem == item,
                              onTap: () => _handleSelect(context, item),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),
                  Divider(color: Colors.white.withValues(alpha: 0.09), height: 1),
                  const SizedBox(height: 12),
                  _NavTile(
                    item: AdminNavItem.settings,
                    label: AdminNavItem.settings.label(isEn),
                    isSelected: activeItem == AdminNavItem.settings,
                    onTap: () => _handleSelect(context, AdminNavItem.settings),
                  ),
                ],
              ),
            ),

            // ── LOGOUT ─────────────────────────────────────────────────
            Divider(color: Colors.white.withValues(alpha: 0.09), height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
              child: Material(
                color: Colors.redAccent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: () {
                    if (isDrawer) Navigator.of(context).pop();
                    onLogout();
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.logout_rounded,
                          color: Color(0xFFFF8A8A),
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          isEn ? 'Logout' : 'Logout',
                          style: const TextStyle(
                            color: Color(0xFFFFB4B4),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleSelect(BuildContext context, AdminNavItem item) {
    if (isDrawer) Navigator.of(context).pop();
    onSelect(item);
  }
}

class _NavTile extends StatelessWidget {
  final AdminNavItem item;
  final String label;
  final bool isSelected;
  final bool isSubItem;
  final VoidCallback onTap;

  const _NavTile({
    required this.item,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.isSubItem = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? AdminColors.sidebarActiveBg
          : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        hoverColor: Colors.white.withValues(alpha: 0.08),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isSubItem ? 10 : 12,
            vertical: isSubItem ? 9.5 : 11,
          ),
          child: Row(
            children: [
              if (isSubItem) ...[
                Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: isSelected
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.45),
                ),
                const SizedBox(width: 4),
              ],
              Icon(
                isSelected ? item.activeIcon : item.icon,
                color: isSelected
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.78),
                size: isSubItem ? 18 : 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isSelected
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.84),
                    fontSize: isSubItem ? 13 : 13.5,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
