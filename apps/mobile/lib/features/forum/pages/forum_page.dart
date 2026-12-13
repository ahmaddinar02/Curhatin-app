import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/app_settings.dart';
import '../theme/forum_theme.dart';
import '../models/discussion_model.dart';
import '../models/comment_model.dart';
import '../data/dummy_forum_data.dart';
import '../widgets/discussion_card.dart';
import '../widgets/comment_bottom_sheet.dart';
import '../../../services/api_service.dart';
import 'create_discussion_page.dart';

class ForumPage extends StatefulWidget {
  const ForumPage({super.key});

  @override
  State<ForumPage> createState() => _ForumPageState();
}

class _ForumPageState extends State<ForumPage> {
  final AppSettings _settings = AppSettings.instance;
  late List<DiscussionModel> _discussions;
  late Map<String, List<CommentModel>> _commentsCache;

  @override
  void initState() {
    super.initState();
    _discussions = List<DiscussionModel>.from(DummyForumData.discussions);
    _commentsCache = {};
    _settings.addListener(_onSettingsChanged);
    _fetchDiscussionsFromBackend();
  }

  @override
  void dispose() {
    _settings.removeListener(_onSettingsChanged);
    super.dispose();
  }

  void _onSettingsChanged() {
    if (mounted) setState(() {});
  }

  void _showRoleError([String? customMessage]) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            customMessage ??
                'Fitur forum diskusi hanya tersedia untuk akun dengan role user.',
          ),
          backgroundColor: const Color(0xFFE53935),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
  }

  Future<void> _fetchDiscussionsFromBackend() async {
    if (!ApiService.isUserRole) return;
    final res = await ApiService.getForumPosts();
    if (!mounted) return;

    if (res['forbidden'] == true) {
      _showRoleError(res['message']?.toString());
      return;
    }

    if (res['success'] == true && res['data'] is List) {
      final list = res['data'] as List;
      final loaded = list.map((item) {
        final map = item as Map<String, dynamic>;
        return DiscussionModel(
          id: (map['id'] ?? '').toString(),
          userId: (map['user_id'] ?? '').toString(),
          userName: (map['user_name'] ?? 'Pengguna').toString(),
          userAvatar: (map['user_avatar'] ?? '').toString(),
          content: (map['content'] ?? map['isi'] ?? '').toString(),
          category: (map['category'] ?? 'Curhat').toString(),
          createdAt: DateTime.tryParse((map['created_at'] ?? '').toString()) ??
              DateTime.now(),
          likeCount: (map['like_count'] is int)
              ? map['like_count'] as int
              : int.tryParse('${map['like_count']}') ?? 0,
          commentCount: (map['comment_count'] is int)
              ? map['comment_count'] as int
              : int.tryParse('${map['comment_count']}') ?? 0,
          isLiked: map['is_liked'] == true,
        );
      }).toList();

      setState(() {
        _discussions = loaded;
      });
    }
  }

  List<CommentModel> _getComments(String discussionId) {
    if (!_commentsCache.containsKey(discussionId)) {
      _commentsCache[discussionId] =
          DummyForumData.getCommentsForDiscussion(discussionId);
    }
    return _commentsCache[discussionId]!;
  }

  Future<void> _toggleLike(String discussionId) async {
    if (!ApiService.isUserRole) {
      _showRoleError();
      return;
    }

    final idx = _discussions.indexWhere((d) => d.id == discussionId);
    if (idx == -1) return;

    setState(() {
      final d = _discussions[idx];
      d.isLiked = !d.isLiked;
      d.likeCount += d.isLiked ? 1 : -1;
    });

    if (int.tryParse(discussionId) != null) {
      final res = await ApiService.toggleForumLike(discussionId);
      if (!mounted) return;
      if (res['success'] == true && res['data'] is Map) {
        final data = res['data'] as Map<String, dynamic>;
        setState(() {
          final currentIdx =
              _discussions.indexWhere((d) => d.id == discussionId);
          if (currentIdx != -1) {
            _discussions[currentIdx].isLiked = data['is_liked'] == true;
            _discussions[currentIdx].likeCount = (data['like_count'] is int)
                ? data['like_count'] as int
                : int.tryParse('${data['like_count']}') ??
                    _discussions[currentIdx].likeCount;
          }
        });
      } else if (res['forbidden'] == true) {
        setState(() {
          final currentIdx =
              _discussions.indexWhere((d) => d.id == discussionId);
          if (currentIdx != -1) {
            final d = _discussions[currentIdx];
            d.isLiked = !d.isLiked;
            d.likeCount += d.isLiked ? 1 : -1;
          }
        });
        _showRoleError(res['message']?.toString());
      }
    }
  }

  Future<void> _openComments(DiscussionModel discussion) async {
    final comments = _getComments(discussion.id);
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CommentBottomSheet(
        discussionId: discussion.id,
        initialComments: comments,
        onCommentCountChanged: (newCount) {
          setState(() {
            final idx = _discussions.indexWhere((d) => d.id == discussion.id);
            if (idx != -1) {
              _discussions[idx].commentCount = newCount;
            }
          });
        },
      ),
    );
  }

  Future<void> _openCreateDiscussion() async {
    if (!ApiService.isUserRole) {
      _showRoleError();
      return;
    }

    final result = await Navigator.of(context).push<DiscussionModel>(
      MaterialPageRoute(
        builder: (context) => const CreateDiscussionPage(),
      ),
    );

    if (result != null) {
      setState(() {
        _discussions.insert(0, result);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _settings.isDark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: isDark
            ? CurhatinColors.scaffoldBg(true)
            : const Color(0xFFB8D9FF),
        body: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/image/Background_1.png',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFFB8D9FF),
                        Color(0xFFE8F3FF),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            CurhatinColors.darkSkyOverlay(isDark),
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  _buildTopBar(context, isDark),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _fetchDiscussionsFromBackend,
                      color: AppColors.primary,
                      child: _discussions.isEmpty
                          ? _buildEmptyState(isDark)
                          : ListView.builder(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding:
                                  const EdgeInsets.only(top: 6, bottom: 100),
                              itemCount: _discussions.length,
                              itemBuilder: (context, index) {
                                final discussion = _discussions[index];
                                return DiscussionCard(
                                  discussion: discussion,
                                  onLike: () => _toggleLike(discussion.id),
                                  onComment: () => _openComments(discussion),
                                );
                              },
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: _buildFAB(),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: CurhatinColors.circleBtnBg(isDark),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: CurhatinColors.heading(isDark),
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Text(
            _settings.tr('RUANG DISKUSI', 'DISCUSSION ROOM'),
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: CurhatinColors.heading(isDark),
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFAB() {
    return FloatingActionButton(
      onPressed: _openCreateDiscussion,
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 6,
      shape: const CircleBorder(),
      child: const Icon(Icons.add_rounded, size: 28),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.forum_outlined,
            size: 72,
            color: CurhatinColors.textMuted(isDark),
          ),
          const SizedBox(height: 16),
          Text(
            _settings.tr('Belum ada diskusi', 'No discussions yet'),
            style: AppTextStyles.heading3.copyWith(
              color: CurhatinColors.heading(isDark),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _settings.tr(
              'Jadilah yang pertama memulai diskusi!',
              'Be the first to start a discussion!',
            ),
            style: AppTextStyles.bodySmall.copyWith(
              color: CurhatinColors.textMuted(isDark),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _openCreateDiscussion,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.add_rounded),
            label: Text(_settings.tr('Mulai Diskusi', 'Start Discussion')),
          ),
        ],
      ),
    );
  }
}
