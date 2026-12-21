import 'package:flutter/material.dart';

import '../core/admin_navigation.dart';
import '../core/admin_settings.dart';
import '../core/admin_theme.dart';
import '../services/admin_store.dart';
import '../widgets/admin_sidebar.dart';
import '../widgets/admin_topbar.dart';
import 'assessment_page.dart';
import 'athena_ai_page.dart';
import 'dashboard_overview_page.dart';
import 'forum_page.dart';
import 'journal_page.dart';
import 'mood_tracker_page.dart';
import 'relaxation_page.dart';
import 'settings_page.dart';
import 'users_page.dart';

/// Kerangka utama Admin Panel (Sidebar persisten pada layar lebar, Drawer pada layar sempit).
class AdminShellPage extends StatefulWidget {
  final AdminStore store;

  const AdminShellPage({super.key, required this.store});

  @override
  State<AdminShellPage> createState() => _AdminShellPageState();
}

class _AdminShellPageState extends State<AdminShellPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  Future<void> _confirmLogout() async {
    final settings = AdminSettings.instance;
    final isEn = settings.isEnglish;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEn ? 'Confirm Logout' : 'Konfirmasi Logout'),
        content: Text(
          isEn
              ? 'Are you sure you want to end your admin session and return to the login screen?'
              : 'Apakah Anda yakin ingin keluar dari sesi admin dan kembali ke halaman login?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(isEn ? 'Cancel' : 'Batal'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminColors.danger,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await widget.store.logout();
    }
  }

  Widget _buildActivePage() {
    switch (widget.store.activeNav) {
      case AdminNavItem.dashboard:
        return DashboardOverviewPage(store: widget.store);
      case AdminNavItem.users:
        return UsersPage(store: widget.store);
      case AdminNavItem.assessment:
        return AssessmentPage(store: widget.store);
      case AdminNavItem.journal:
        return JournalPage(store: widget.store);
      case AdminNavItem.mood:
        return MoodTrackerPage(store: widget.store);
      case AdminNavItem.forum:
        return ForumPage(store: widget.store);
      case AdminNavItem.relaxation:
        return RelaxationPage(store: widget.store);
      case AdminNavItem.athena:
        return AthenaAiPage(store: widget.store);
      case AdminNavItem.settings:
        return SettingsPage(
          store: widget.store,
          onLogoutRequested: _confirmLogout,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AdminSettings.instance.isDark;
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 980;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AdminColors.scaffoldBg(isDark),
      drawer: isDesktop
          ? null
          : Drawer(
              child: AdminSidebar(
                activeItem: widget.store.activeNav,
                onSelect: widget.store.selectNav,
                onLogout: _confirmLogout,
                isDrawer: true,
              ),
            ),
      body: Row(
        children: [
          if (isDesktop)
            AdminSidebar(
              activeItem: widget.store.activeNav,
              onSelect: widget.store.selectNav,
              onLogout: _confirmLogout,
            ),
          Expanded(
            child: Column(
              children: [
                AdminTopBar(
                  store: widget.store,
                  showMenuButton: !isDesktop,
                  onOpenDrawer: () => _scaffoldKey.currentState?.openDrawer(),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: KeyedSubtree(
                      key: ValueKey(widget.store.activeNav),
                      child: _buildActivePage(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
