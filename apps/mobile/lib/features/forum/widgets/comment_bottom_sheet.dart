import 'package:flutter/material.dart';
import '../models/comment_model.dart';
import '../theme/forum_theme.dart';
import '../../../services/api_service.dart';
import 'comment_item.dart';
import 'comment_input.dart';

class CommentBottomSheet extends StatefulWidget {
  final String discussionId;
  final List<CommentModel> initialComments;
  final Function(int newCount) onCommentCountChanged;

  const CommentBottomSheet({
    super.key,
    required this.discussionId,
    required this.initialComments,
    required this.onCommentCountChanged,
  });

  @override
  State<CommentBottomSheet> createState() => _CommentBottomSheetState();
}

class _CommentBottomSheetState extends State<CommentBottomSheet> {
  late List<CommentModel> _comments;
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  String? _replyingToCommentId;
  String? _replyingToName;

  @override
  void initState() {
    super.initState();
    // Deep copy comments so mutations don't affect original list
    _comments = widget.initialComments
        .map((c) => CommentModel(
              id: c.id,
              discussionId: c.discussionId,
              userId: c.userId,
              userName: c.userName,
              userAvatar: c.userAvatar,
              content: c.content,
              createdAt: c.createdAt,
              likeCount: c.likeCount,
              isLiked: c.isLiked,
              showReplies: c.showReplies,
              replies: List<ReplyModel>.from(c.replies),
            ))
        .toList();

    if (int.tryParse(widget.discussionId) != null) {
      _fetchCommentsFromBackend();
    }
  }

  Future<void> _fetchCommentsFromBackend() async {
    if (!ApiService.isUserRole) return;
    final res = await ApiService.getForumComments(widget.discussionId);
    if (!mounted) return;
    if (res['success'] == true && res['data'] is List) {
      final list = res['data'] as List;
      final loaded = list.map((item) {
        final map = item as Map<String, dynamic>;
        return CommentModel(
          id: (map['id'] ?? '').toString(),
          discussionId: (map['discussion_id'] ?? widget.discussionId).toString(),
          userId: (map['user_id'] ?? '').toString(),
          userName: (map['user_name'] ?? 'Pengguna').toString(),
          userAvatar: (map['user_avatar'] ?? '').toString(),
          content: (map['content'] ?? '').toString(),
          createdAt: DateTime.tryParse((map['created_at'] ?? '').toString()) ??
              DateTime.now(),
          likeCount: 0,
          isLiked: false,
          replies: [],
          showReplies: false,
        );
      }).toList();
      setState(() {
        _comments = loaded;
      });
      widget.onCommentCountChanged(_comments.length);
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _toggleLikeComment(String commentId) {
    setState(() {
      final idx = _comments.indexWhere((c) => c.id == commentId);
      if (idx != -1) {
        final c = _comments[idx];
        c.isLiked = !c.isLiked;
        c.likeCount += c.isLiked ? 1 : -1;
      }
    });
  }

  void _toggleLikeReply(String commentId, String replyId) {
    setState(() {
      final cIdx = _comments.indexWhere((c) => c.id == commentId);
      if (cIdx != -1) {
        final rIdx =
            _comments[cIdx].replies.indexWhere((r) => r.id == replyId);
        if (rIdx != -1) {
          final r = _comments[cIdx].replies[rIdx];
          r.isLiked = !r.isLiked;
          r.likeCount += r.isLiked ? 1 : -1;
        }
      }
    });
  }

  void _toggleReplies(String commentId) {
    setState(() {
      final idx = _comments.indexWhere((c) => c.id == commentId);
      if (idx != -1) {
        _comments[idx].showReplies = !_comments[idx].showReplies;
      }
    });
  }

  void _setReplyingTo(String commentId, String userName) {
    setState(() {
      _replyingToCommentId = commentId;
      _replyingToName = userName;
    });
    _focusNode.requestFocus();
  }

  void _cancelReply() {
    setState(() {
      _replyingToCommentId = null;
      _replyingToName = null;
    });
  }

  Future<void> _sendComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    if (!ApiService.isUserRole) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Fitur forum diskusi hanya tersedia untuk akun dengan role user.',
            ),
            backgroundColor: Color(0xFFE53935),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }

    final userName = ApiService.currentUserName;
    final userId = (ApiService.currentUser?['id'] ?? 'current_user').toString();
    final isReply = _replyingToCommentId != null;
    final payloadText = isReply ? '@$_replyingToName $text' : text;

    setState(() {
      if (isReply) {
        final idx =
            _comments.indexWhere((c) => c.id == _replyingToCommentId);
        if (idx != -1) {
          final newReply = ReplyModel(
            id: 'r_${DateTime.now().millisecondsSinceEpoch}',
            commentId: _replyingToCommentId!,
            userId: userId,
            userName: userName,
            userAvatar: 'https://i.pravatar.cc/150?img=1',
            content: text,
            createdAt: DateTime.now(),
            likeCount: 0,
            isLiked: false,
          );
          _comments[idx].replies.insert(0, newReply);
          _comments[idx].showReplies = true;
        }
        _replyingToCommentId = null;
        _replyingToName = null;
      } else {
        final newComment = CommentModel(
          id: 'c_${DateTime.now().millisecondsSinceEpoch}',
          discussionId: widget.discussionId,
          userId: userId,
          userName: userName,
          userAvatar: 'https://i.pravatar.cc/150?img=1',
          content: text,
          createdAt: DateTime.now(),
          likeCount: 0,
          isLiked: false,
          replies: [],
          showReplies: false,
        );
        _comments.insert(0, newComment);
        widget.onCommentCountChanged(_comments.length);
      }
    });

    _commentController.clear();
    _focusNode.unfocus();

    if (int.tryParse(widget.discussionId) != null) {
      final res = await ApiService.createForumComment(
        postId: widget.discussionId,
        content: payloadText,
      );
      if (!mounted) return;
      if (res['success'] == true && res['comment_count'] is int) {
        widget.onCommentCountChanged(res['comment_count'] as int);
      } else if (res['forbidden'] == true) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                (res['message'] ?? 'Akses ditolak untuk role ini.').toString(),
              ),
              backgroundColor: const Color(0xFFE53935),
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surfaceWhite,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 10, bottom: 4),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    Text(
                      'Komentar',
                      style: AppTextStyles.heading2,
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${_comments.length}',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceGrey,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Divider(height: 1, color: AppColors.divider),

              // Comment list
              Expanded(
                child: _comments.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.only(top: 8, bottom: 12),
                        itemCount: _comments.length,
                        itemBuilder: (context, index) {
                          final comment = _comments[index];
                          return CommentItem(
                            comment: comment,
                            onLike: () => _toggleLikeComment(comment.id),
                            onReply: () =>
                                _setReplyingTo(comment.id, comment.userName),
                            onToggleReplies: () =>
                                _toggleReplies(comment.id),
                            onLikeReply: _toggleLikeReply,
                          );
                        },
                      ),
              ),

              // Input
              CommentInputField(
                controller: _commentController,
                focusNode: _focusNode,
                replyingToName: _replyingToName,
                onCancelReply: _cancelReply,
                onSend: _sendComment,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline_rounded,
            size: 56,
            color: AppColors.textTertiary,
          ),
          const SizedBox(height: 12),
          Text(
            'Belum ada komentar',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Jadilah yang pertama memberikan komentar!',
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }
}
