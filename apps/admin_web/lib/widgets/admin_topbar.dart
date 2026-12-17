import 'package:flutter/material.dart';

import '../core/admin_navigation.dart';
import '../core/admin_settings.dart';
import '../core/admin_theme.dart';
import '../services/admin_store.dart';

/// Bar atas Admin Web dengan breadcrumb modul, status backend, pengalih tema/bahasa, dan profil admin.
class AdminTopBar extends StatelessWidget {
  final AdminStore store;
  final bool showMenuButton;
  final VoidCallback? onOpenDrawer;

  const AdminTopBar({
    super.key,
    required this.store,
    required this.showMenuButton,
    this.onOpenDrawer,
  });

  @override
  Widget build(BuildContext context) {
    final settings = AdminSettings.instance;
    final isDark = settings.isDark;
    final isEn = settings.isEnglish;
    final active = store.activeNav;
    final admin = store.currentAdmin;
    final initials = (admin?.nama.trim().isNotEmpty ?? false)
        ? admin!.nama.trim()[0].toUpperCase()
        : 'A';

    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: AdminColors.surface(isDark),
        border: Border(
          bottom: BorderSide(color: AdminColors.border(isDark)),
        ),
      ),
      child: Row(
        children: [
          if (showMenuButton) ...[
            IconButton(
              onPressed: onOpenDrawer,
              icon: Icon(
                Icons.menu_rounded,
                color: AdminColors.heading(isDark),
              ),
              tooltip: 'Menu',
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      active.isDashboardSubModule
                          ? 'Dashboard  /  ${active.label(isEn)}'
                          : active.label(isEn),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AdminColors.heading(isDark),
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 1),
                Text(
                  active.subtitle(isEn),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AdminColors.textMuted(isDark),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Status Backend Pill
          Tooltip(
            message: settings.tr(
              'Klik untuk menguji koneksi ke Laravel API',
              'Click to test Laravel API connection',
            ),
            child: InkWell(
              onTap: store.isCheckingBackend
                  ? null
                  : () async {
                      final ok = await store.checkBackendConnection();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              ok
                                  ? settings.tr(
                                      'Terhubung ke backend Laravel.',
                                      'Connected to Laravel backend.',
                                    )
                                  : settings.tr(
                                      'Backend offline — berjalan dalam Mode Demo lokal.',
                                      'Backend offline — running in local Demo Mode.',
                                    ),
                            ),
                            backgroundColor:
                                ok ? AdminColors.success : AdminColors.primary,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                    },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: store.backendConnected
                      ? AdminColors.successSoft
                      : AdminColors.surfaceElevated(isDark),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: store.backendConnected
                        ? AdminColors.success.withValues(alpha: 0.4)
                        : AdminColors.border(isDark),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: store.backendConnected
                            ? AdminColors.success
                            : AdminColors.warning,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      store.isCheckingBackend
                          ? '...'
                          : store.backendConnected
                              ? 'API Online'
                              : (store.isDemoSession ? 'Demo Mode' : 'Local Data'),
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: store.backendConnected
                            ? const Color(0xFF047857)
                            : AdminColors.textPrimary(isDark),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          // Language Quick Toggle
          IconButton(
            onPressed: () {
              settings.setLanguage(
                isEn ? AdminLanguage.id : AdminLanguage.en,
              );
            },
            tooltip: isEn ? 'Ganti ke Bahasa Indonesia' : 'Switch to English',
            icon: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AdminColors.border(isDark)),
              ),
              child: Text(
                isEn ? 'EN' : 'ID',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AdminColors.accentBlue(isDark),
                ),
              ),
            ),
          ),

          // Theme Quick Toggle
          IconButton(
            onPressed: settings.toggleDarkQuick,
            tooltip: settings.tr('Ganti Tema Terang/Gelap', 'Toggle Theme'),
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_outlined,
              color: AdminColors.heading(isDark),
              size: 20,
            ),
          ),

          const SizedBox(width: 8),

          // Admin Profile Chip
          InkWell(
            onTap: () => store.selectNav(AdminNavItem.settings),
            borderRadius: BorderRadius.circular(24),
            child: Container(
              padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
              decoration: BoxDecoration(
                color: AdminColors.surfaceElevated(isDark),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AdminColors.border(isDark)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: AdminColors.primaryDark,
                    child: Text(
                      initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (!showMenuButton)
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          admin?.nama ?? 'Admin Curhatin',
                          style: TextStyle(
                            color: AdminColors.textPrimary(isDark),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          (admin?.role ?? 'admin').toUpperCase(),
                          style: TextStyle(
                            color: AdminColors.accentBlue(isDark),
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
