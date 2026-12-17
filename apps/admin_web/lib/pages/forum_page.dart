import 'package:flutter/material.dart';

import '../core/admin_settings.dart';
import '../core/admin_theme.dart';
import '../models/admin_models.dart';
import '../services/admin_store.dart';
import '../widgets/kpi_stat_card.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';

/// Halaman > Forum Diskusi: Moderasi postingan, komentar, dan status anonim komunitas.
class ForumPage extends StatefulWidget {
  final AdminStore store;

  const ForumPage({super.key, required this.store});

  @override
  State<ForumPage> createState() => _ForumPageState();
}

class _ForumPageState extends State<ForumPage> {
  String _statusFilter = 'semua';
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final settings = AdminSettings.instance;
    final isDark = settings.isDark;
    final isEn = settings.isEnglish;
    final store = widget.store;

    final totalLikes =
        store.forumPosts.fold<int>(0, (acc, p) => acc + p.likeCount);
    final anonPosts = store.forumPosts.where((p) => p.anonim).length;

    final filteredPosts = store.forumPosts.where((p) {
      final okStatus = _statusFilter == 'semua' || p.status == _statusFilter;
      final okSearch = _search.isEmpty ||
          p.judul.toLowerCase().contains(_search.toLowerCase()) ||
          p.isi.toLowerCase().contains(_search.toLowerCase()) ||
          p.authorName.toLowerCase().contains(_search.toLowerCase());
      return okStatus && okSearch;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: isEn ? 'Discussion Forum Moderation' : 'Forum Diskusi',
            subtitle: isEn
                ? 'Review posts, manage visibility (active/hidden/deleted), and moderate replies'
                : 'Moderasi postingan komunitas, pantau postingan anonim, dan kelola komentar',
          ),
          const SizedBox(height: 20),

          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 1000
                  ? 4
                  : constraints.maxWidth >= 600
                      ? 2
                      : 1;
              final kpis = [
                KpiStatCard(
                  title: isEn ? 'Active Posts' : 'Postingan Aktif',
                  value: '${store.activeForumPostsCount}',
                  subtitle: '$anonPosts ${isEn ? 'anonymous posts' : 'postingan anonim'}',
                  icon: Icons.forum_rounded,
                  accentColor: AdminColors.primary,
                ),
                KpiStatCard(
                  title: isEn ? 'Needs Review / Hidden' : 'Perlu Review / Disembunyikan',
                  value: '${store.hiddenForumPostsCount}',
                  subtitle: 'Status disembunyikan moderator',
                  icon: Icons.visibility_off_rounded,
                  accentColor: AdminColors.warning,
                ),
                KpiStatCard(
                  title: isEn ? 'Total Comments' : 'Total Komentar',
                  value: '${store.forumComments.length}',
                  subtitle: 'Komentar pada diskusi aktif',
                  icon: Icons.chat_bubble_outline_rounded,
                  accentColor: AdminColors.info,
                ),
                KpiStatCard(
                  title: isEn ? 'Community Likes' : 'Total Dukungan (Like)',
                  value: '$totalLikes',
                  subtitle: 'Interaksi positif antar pengguna',
                  icon: Icons.favorite_rounded,
                  accentColor: const Color(0xFFEC4899),
                ),
              ];
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: kpis.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  mainAxisExtent: 152,
                ),
                itemBuilder: (_, i) => kpis[i],
              );
            },
          ),

          const SizedBox(height: 20),

          // Filter & Search
          AdminCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 300,
                      child: TextField(
                        onChanged: (v) => setState(() => _search = v.trim()),
                        decoration: const InputDecoration(
                          hintText: 'Cari judul, isi, atau penulis...',
                          prefixIcon: Icon(Icons.search_rounded, size: 20),
                        ),
                      ),
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final st in ['semua', 'aktif', 'disembunyikan', 'dihapus'])
                          ChoiceChip(
                            label: Text(
                              st == 'semua'
                                  ? 'Semua (${store.forumPosts.length})'
                                  : st[0].toUpperCase() + st.substring(1),
                            ),
                            selected: _statusFilter == st,
                            onSelected: (_) => setState(() => _statusFilter = st),
                          ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...filteredPosts.map((post) => _buildPostItem(context, post, isDark)),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Comments Moderation
          AdminCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: isEn ? 'Latest Forum Comments' : 'Moderasi Komentar Terbaru',
                  subtitle: isEn
                      ? 'Audit or hide inappropriate comments from forum_komentar'
                      : 'Pantau dan moderasi komentar pada tabel forum_komentar',
                ),
                const SizedBox(height: 12),
                ...store.forumComments.map((c) {
                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: AdminColors.border(isDark)),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    c.anonim
                                        ? '${c.authorName} (Tampil Anonim)'
                                        : c.authorName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  StatusBadge.fromStatus(c.status),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Post #${c.postId} • ${formatAdminDateTime(c.tanggal)}',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: AdminColors.textMuted(isDark),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(c.isi, style: const TextStyle(fontSize: 13)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        PopupMenuButton<String>(
                          tooltip: 'Ubah status komentar',
                          onSelected: (next) =>
                              store.setForumCommentStatus(c.id, next),
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'aktif', child: Text('Aktifkan')),
                            PopupMenuItem(
                              value: 'disembunyikan',
                              child: Text('Sembunyikan'),
                            ),
                            PopupMenuItem(value: 'dihapus', child: Text('Hapus')),
                          ],
                          child: const Padding(
                            padding: EdgeInsets.all(6),
                            child: Icon(Icons.more_vert_rounded, size: 20),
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

  Widget _buildPostItem(
    BuildContext context,
    ForumPostRecord post,
    bool isDark,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.surfaceElevated(isDark),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: post.flagReason != null && post.status == 'disembunyikan'
              ? AdminColors.warning.withValues(alpha: 0.6)
              : AdminColors.border(isDark),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 15,
                    backgroundColor: AdminColors.primarySoft,
                    child: Text(
                      post.authorName[0],
                      style: const TextStyle(
                        color: AdminColors.primaryDark,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.anonim
                            ? '${post.authorName} (Mode Anonim di Mobile)'
                            : post.authorName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13.5,
                        ),
                      ),
                      Text(
                        '${post.kategori} • ${formatAdminDateTime(post.tanggal)}',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AdminColors.textMuted(isDark),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (post.anonim)
                    const Padding(
                      padding: EdgeInsets.only(right: 6),
                      child: StatusBadge(
                        label: 'Anonim',
                        color: AdminColors.purple,
                      ),
                    ),
                  StatusBadge.fromStatus(post.status),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            post.judul,
            style: TextStyle(
              color: AdminColors.heading(isDark),
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(post.isi, style: const TextStyle(fontSize: 13.5, height: 1.45)),
          if (post.flagReason != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: AdminColors.warningSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: Color(0xFFB45309),
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      post.flagReason!,
                      style: const TextStyle(
                        color: Color(0xFF92400E),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${post.likeCount} Suka  •  ${post.commentCount} Komentar  •  ${post.repostCount} Repost',
                style: TextStyle(
                  fontSize: 12,
                  color: AdminColors.textMuted(isDark),
                  fontWeight: FontWeight.w500,
                ),
              ),
              Wrap(
                spacing: 8,
                children: [
                  if (post.status != 'aktif')
                    OutlinedButton.icon(
                      onPressed: () =>
                          widget.store.setForumPostStatus(post.id, 'aktif'),
                      icon: const Icon(Icons.visibility_rounded, size: 16),
                      label: const Text('Tayangkan'),
                    ),
                  if (post.status != 'disembunyikan')
                    OutlinedButton.icon(
                      onPressed: () => widget.store
                          .setForumPostStatus(post.id, 'disembunyikan'),
                      icon: const Icon(Icons.visibility_off_rounded, size: 16),
                      label: const Text('Sembunyikan'),
                    ),
                  if (post.status != 'dihapus')
                    TextButton.icon(
                      onPressed: () =>
                          widget.store.setForumPostStatus(post.id, 'dihapus'),
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 16,
                        color: AdminColors.danger,
                      ),
                      label: const Text(
                        'Hapus',
                        style: TextStyle(color: AdminColors.danger),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
