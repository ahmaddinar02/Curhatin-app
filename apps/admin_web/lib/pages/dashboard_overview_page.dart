import 'package:flutter/material.dart';

import '../core/admin_navigation.dart';
import '../core/admin_settings.dart';
import '../core/admin_theme.dart';
import '../services/admin_store.dart';
import '../widgets/admin_charts.dart';
import '../widgets/kpi_stat_card.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';

/// Halaman 1. Dashboard (Ringkasan lintas seluruh 7 sub-modul Curhatin).
class DashboardOverviewPage extends StatelessWidget {
  final AdminStore store;

  const DashboardOverviewPage({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final settings = AdminSettings.instance;
    final isDark = settings.isDark;
    final isEn = settings.isEnglish;
    final adminName = store.currentAdmin?.nama ?? 'Admin Curhatin';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── HERO WELCOME BANNER ────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0B256B),
                  Color(0xFF1D4ED8),
                  Color(0xFF2B6FDE),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 700;
                return Flex(
                  direction: wide ? Axis.horizontal : Axis.vertical,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: wide
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: [
                    Flexible(
                      flex: wide ? 3 : 0,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEn
                                ? 'Welcome back, $adminName'
                                : 'Selamat datang kembali, $adminName',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            isEn
                                ? 'Monitor users, DASS-21 assessments, mood insights, forum safety, relaxation assets, and Athena AI in one control hub.'
                                : 'Pantau pengguna, asesmen mandiri DASS-21, jurnal, tren mood, moderasi forum, relaksasi, dan Athena AI dalam satu panel terpadu.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.86),
                              fontSize: 13,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              _BannerAlertChip(
                                icon: Icons.flag_outlined,
                                text:
                                    '${store.hiddenForumPostsCount} ${isEn ? 'forum post needs review' : 'postingan forum perlu review'}',
                                onTap: () => store.selectNav(AdminNavItem.forum),
                              ),
                              _BannerAlertChip(
                                icon: Icons.health_and_safety_outlined,
                                text:
                                    '${store.athenaCrisisFlagsCount} ${isEn ? 'Athena crisis guardrail active' : 'sesi Athena guardrail aktif'}',
                                onTap: () => store.selectNav(AdminNavItem.athena),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (wide) const SizedBox(width: 24),
                    if (wide)
                      SizedBox(
                        height: 92,
                        child: Image.asset(
                          'assets/images/maskot.png',
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),

          const SizedBox(height: 24),

          // ── KPI CARDS GRID ─────────────────────────────────────────
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final cols = w >= 1150
                  ? 4
                  : w >= 720
                      ? 2
                      : 1;
              final cards = [
                KpiStatCard(
                  title: isEn ? 'Total Users' : 'Total Pengguna',
                  value: '${store.totalUsers}',
                  subtitle:
                      '${store.activeUsersCount} ${isEn ? 'active' : 'aktif'} • ${store.adminUsersCount} admin',
                  icon: Icons.people_rounded,
                  accentColor: AdminColors.primary,
                  badgeText: 'Role & Log',
                  onTap: () => store.selectNav(AdminNavItem.users),
                ),
                KpiStatCard(
                  title: isEn ? 'Self Assessment' : 'Assesmen Mandiri',
                  value: '${store.assessmentResults.length}',
                  subtitle:
                      '${store.assessments.length} ${isEn ? 'instruments' : 'instrumen'} • ${store.questions.length} ${isEn ? 'items' : 'butir'}',
                  icon: Icons.assignment_turned_in_rounded,
                  accentColor: const Color(0xFF0EA5E9),
                  badgeText: 'DASS-21',
                  onTap: () => store.selectNav(AdminNavItem.assessment),
                ),
                KpiStatCard(
                  title: isEn ? 'Digital Journals' : 'Jurnal Digital',
                  value: '${store.activeJournalsCount}',
                  subtitle:
                      '${store.trashJournalsCount} ${isEn ? 'in trash' : 'di kotak sampah'} • AES-256',
                  icon: Icons.book_rounded,
                  accentColor: const Color(0xFF10B981),
                  badgeText: 'Encrypted',
                  onTap: () => store.selectNav(AdminNavItem.journal),
                ),
                KpiStatCard(
                  title: 'Mood Tracker',
                  value: store.averageMoodScore.toStringAsFixed(1),
                  subtitle:
                      '${store.moodLogs.length} ${isEn ? 'total mood entries' : 'catatan mood tercatat'}',
                  icon: Icons.mood_rounded,
                  accentColor: const Color(0xFFF59E0B),
                  badgeText: 'Skala 1–5',
                  onTap: () => store.selectNav(AdminNavItem.mood),
                ),
                KpiStatCard(
                  title: isEn ? 'Discussion Forum' : 'Forum Diskusi',
                  value: '${store.activeForumPostsCount}',
                  subtitle:
                      '${store.hiddenForumPostsCount} ${isEn ? 'hidden' : 'disembunyikan'} • ${store.forumComments.length} ${isEn ? 'comments' : 'komentar'}',
                  icon: Icons.forum_rounded,
                  accentColor: const Color(0xFFEC4899),
                  badgeText: 'Moderasi',
                  onTap: () => store.selectNav(AdminNavItem.forum),
                ),
                KpiStatCard(
                  title: isEn ? 'Relaxation Corner' : 'Pojok Relaksasi',
                  value: '${store.totalRelaxationPlays}',
                  subtitle:
                      '${store.relaxationMaterials.length} ${isEn ? 'curated contents' : 'materi relaksasi'}',
                  icon: Icons.spa_rounded,
                  accentColor: const Color(0xFF14B8A6),
                  badgeText: 'Pemutaran',
                  onTap: () => store.selectNav(AdminNavItem.relaxation),
                ),
                KpiStatCard(
                  title: 'Athena AI',
                  value: '${store.athenaSessions.length}',
                  subtitle:
                      '${store.activeAthenaSessionsCount} ${isEn ? 'active sessions' : 'sesi aktif'} • Gemini',
                  icon: Icons.auto_awesome_rounded,
                  accentColor: AdminColors.purple,
                  badgeText: settings.athenaModel,
                  onTap: () => store.selectNav(AdminNavItem.athena),
                ),
                KpiStatCard(
                  title: 'Activity Log',
                  value: '${store.auditLogs.length}',
                  subtitle:
                      '${store.loginHistory.length} ${isEn ? 'login records' : 'riwayat login tercatat'}',
                  icon: Icons.history_rounded,
                  accentColor: const Color(0xFF6366F1),
                  badgeText: 'Audit',
                  onTap: () => store.selectNav(AdminNavItem.users),
                ),
              ];

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: cards.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  mainAxisExtent: 158,
                ),
                itemBuilder: (_, i) => cards[i],
              );
            },
          ),

          const SizedBox(height: 24),

          // ── CHARTS ROW ─────────────────────────────────────────────
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 900;
              final trendCard = AdminCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: isEn
                          ? '7-Day Platform Engagement'
                          : 'Tren Aktivitas Platform (7 Hari Terakhir)',
                      subtitle: isEn
                          ? 'Combined mood logs, journal writes, and Athena chats'
                          : 'Gabungan entri mood, penulisan jurnal, sesi relaksasi, & Athena AI',
                    ),
                    const SizedBox(height: 16),
                    const AdminLineAreaChart(
                      points: [
                        ChartSeriesPoint('Sen', 24),
                        ChartSeriesPoint('Sel', 31),
                        ChartSeriesPoint('Rab', 28),
                        ChartSeriesPoint('Kam', 42),
                        ChartSeriesPoint('Jum', 39),
                        ChartSeriesPoint('Sab', 47),
                        ChartSeriesPoint('Min', 54),
                      ],
                    ),
                  ],
                ),
              );

              final distributionCard = AdminCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(
                      title: isEn ? 'Role & Platform Share' : 'Komposisi Pengguna & Platform',
                      subtitle: isEn
                          ? 'Active accounts by role & access device'
                          : 'Sebaran role Admin/User dan perangkat aktif',
                    ),
                    const SizedBox(height: 20),
                    AdminDonutChart(
                      centerValue: '${store.totalUsers}',
                      centerLabel: isEn ? 'Accounts' : 'Akun',
                      segments: [
                        DonutSegment(
                          label: 'User (Mobile)',
                          value: store.regularUsersCount.toDouble(),
                          color: AdminColors.primary,
                        ),
                        DonutSegment(
                          label: 'Admin (Web)',
                          value: store.adminUsersCount.toDouble(),
                          color: AdminColors.purple,
                        ),
                        DonutSegment(
                          label: isEn ? 'Inactive' : 'Nonaktif',
                          value: (store.totalUsers - store.activeUsersCount)
                              .toDouble(),
                          color: AdminColors.warning,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    AdminProgressRow(
                      label: 'Android',
                      count: store.users
                          .where((u) => u.devicePlatform == 'android')
                          .length,
                      total: store.totalUsers,
                      color: AdminColors.success,
                    ),
                    AdminProgressRow(
                      label: 'iOS',
                      count: store.users
                          .where((u) => u.devicePlatform == 'ios')
                          .length,
                      total: store.totalUsers,
                      color: AdminColors.info,
                    ),
                    AdminProgressRow(
                      label: 'Web Admin',
                      count: store.users
                          .where((u) => u.devicePlatform == 'web')
                          .length,
                      total: store.totalUsers,
                      color: AdminColors.purple,
                    ),
                  ],
                ),
              );

              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: trendCard),
                    const SizedBox(width: 16),
                    Expanded(flex: 5, child: distributionCard),
                  ],
                );
              }
              return Column(
                children: [
                  trendCard,
                  const SizedBox(height: 16),
                  distributionCard,
                ],
              );
            },
          ),

          const SizedBox(height: 24),

          // ── RECENT AUDIT LOG ───────────────────────────────────────
          AdminCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: isEn ? 'Recent Activity Log' : 'Activity Log Terbaru',
                  subtitle: isEn
                      ? 'Latest admin & moderation actions recorded in audit_log'
                      : 'Rekaman aksi admin dan moderasi terbaru pada tabel audit_log',
                  actions: [
                    OutlinedButton.icon(
                      onPressed: () => store.selectNav(AdminNavItem.users),
                      icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                      label: Text(isEn ? 'View All Logs' : 'Lihat Semua Log'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...store.auditLogs.take(5).map((log) {
                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: AdminColors.border(isDark)),
                      ),
                    ),
                    child: Row(
                      children: [
                        StatusBadge.fromStatus(log.aksi),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                log.detail,
                                style: TextStyle(
                                  color: AdminColors.textPrimary(isDark),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${log.actorName} • ${log.namaTabel}#${log.idRecord ?? '-'} • IP ${log.ipAddress}',
                                style: TextStyle(
                                  color: AdminColors.textMuted(isDark),
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          formatAdminDateTime(log.waktu),
                          style: TextStyle(
                            color: AdminColors.textMuted(isDark),
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerAlertChip extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;

  const _BannerAlertChip({
    required this.icon,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 15),
            const SizedBox(width: 7),
            Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
