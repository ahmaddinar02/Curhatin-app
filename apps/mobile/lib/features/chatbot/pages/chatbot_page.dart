import 'dart:async';

import 'package:flutter/material.dart';
import '../../../services/api_service.dart';
import '../data/athena_responder.dart';
import '../data/dummy_chat_history.dart';
import '../models/chat_message_model.dart';
import '../theme/chatbot_theme.dart';
import '../widgets/chat_history_dialog.dart';
import '../widgets/chat_message_bubble.dart';
import '../widgets/chatbot_background.dart';
import '../widgets/chatbot_input_bar.dart';
import '../widgets/chatbot_welcome_view.dart';

/// Halaman utama fitur Chatbot Athena.
class ChatbotPage extends StatefulWidget {
  const ChatbotPage({super.key});

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  final TextEditingController _inputController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  late List<ChatSessionModel> _sessions;
  String? _activeSessionId;
  List<ChatMessageModel> _messages = [];
  bool _isBotTyping = false;
  bool _isLoadingMessages = false;
  Timer? _replyTimer;

  @override
  void initState() {
    super.initState();
    _sessions = DummyChatHistory.createInitialSessions();
    _fetchSessionsFromBackend();
  }

  void _showErrorSnack(String message, {bool isError = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor:
              isError ? const Color(0xFFE53935) : ChatbotColors.primary,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 84),
        ),
      );
  }

  Future<void> _fetchSessionsFromBackend() async {
    if (!ApiService.isUserRole) return;
    final res = await ApiService.getChatSessions(limit: 10);
    if (!mounted) return;

    if (res['forbidden'] == true) {
      _showErrorSnack(
        res['message']?.toString() ??
            'Fitur chatbot hanya tersedia untuk akun role user.',
      );
      return;
    }

    if (res['success'] == true && res['data'] is List) {
      final list = res['data'] as List;
      final loaded = list
          .whereType<Map<String, dynamic>>()
          .map(ChatSessionModel.fromJson)
          .toList();
      setState(() {
        _sessions = loaded;
      });
    }
  }

  @override
  void dispose() {
    _replyTimer?.cancel();
    _inputController.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage([String? presetText]) async {
    final text = (presetText ?? _inputController.text).trim();
    if (text.isEmpty || _isBotTyping || _isLoadingMessages) return;

    if (!ApiService.isUserRole) {
      _showErrorSnack(
        'Fitur chatbot hanya tersedia untuk akun dengan role user.',
      );
      return;
    }

    if (presetText == null) {
      _inputController.clear();
    }

    final now = DateTime.now();
    final userMsg = ChatMessageModel(
      id: 'u_${now.microsecondsSinceEpoch}',
      text: text,
      sender: ChatSender.user,
      timestamp: now,
    );

    setState(() {
      _messages = [..._messages, userMsg];
      _isBotTyping = true;
    });

    _scrollToBottom();

    final res = await ApiService.sendChatMessage(
      message: text,
      sessionId: _activeSessionId,
    );
    if (!mounted) return;

    if (res['success'] == true &&
        res['session'] is Map<String, dynamic> &&
        res['user_message'] is Map<String, dynamic> &&
        res['bot_message'] is Map<String, dynamic>) {
      final serverSession = ChatSessionModel.fromJson(
        res['session'] as Map<String, dynamic>,
      );
      final serverUserMsg = ChatMessageModel.fromJson(
        res['user_message'] as Map<String, dynamic>,
      );
      final serverBotMsg = ChatMessageModel.fromJson(
        res['bot_message'] as Map<String, dynamic>,
      );

      setState(() {
        final nextMessages = List<ChatMessageModel>.from(_messages);
        if (nextMessages.isNotEmpty && nextMessages.last.id == userMsg.id) {
          nextMessages[nextMessages.length - 1] = serverUserMsg;
        } else {
          nextMessages.add(serverUserMsg);
        }
        nextMessages.add(serverBotMsg);

        _messages = nextMessages;
        _activeSessionId = serverSession.id;
        _isBotTyping = false;

        _sessions.removeWhere((s) => s.id == serverSession.id);
        _sessions.insert(
          0,
          serverSession.copyWith(
            messages: List<ChatMessageModel>.from(nextMessages),
            messagesLoaded: true,
          ),
        );
      });
      _scrollToBottom();
      return;
    }

    if (res['forbidden'] == true) {
      setState(() {
        _messages = _messages.where((m) => m.id != userMsg.id).toList();
        _isBotTyping = false;
      });
      _showErrorSnack(
        res['message']?.toString() ??
            'Fitur chatbot hanya tersedia untuk akun role user.',
      );
      return;
    }

    if (res['backend_error'] == true) {
      setState(() {
        _messages = _messages.where((m) => m.id != userMsg.id).toList();
        _isBotTyping = false;
      });
      if (_inputController.text.isEmpty) {
        _inputController.text = text;
      }
      _showErrorSnack(
        res['message']?.toString() ??
            'Maaf, Athena mengalami kendala koneksi AI.',
      );
      return;
    }

    // Fallback lokal saat server backend offline (mode demo & widget test)
    setState(() {
      _upsertActiveSession(firstUserText: text, updatedAt: now);
    });

    _replyTimer?.cancel();
    _replyTimer = Timer(const Duration(milliseconds: 550), () {
      if (!mounted) return;
      final replyTime = DateTime.now();
      final reply = AthenaResponder.replyTo(text);
      final botMsg = ChatMessageModel(
        id: 'b_${replyTime.microsecondsSinceEpoch}',
        text: reply,
        sender: ChatSender.bot,
        timestamp: replyTime,
      );

      setState(() {
        _isBotTyping = false;
        _messages = [..._messages, botMsg];
        _upsertActiveSession(updatedAt: replyTime);
      });
      _scrollToBottom();
    });
  }

  void _upsertActiveSession({
    String? firstUserText,
    required DateTime updatedAt,
  }) {
    if (_activeSessionId == null) {
      final newId = 's_${updatedAt.microsecondsSinceEpoch}';
      final title = _buildSessionTitle(firstUserText ?? 'Percakapan baru');
      _activeSessionId = newId;
      _sessions.insert(
        0,
        ChatSessionModel(
          id: newId,
          title: title,
          updatedAt: updatedAt,
          messages: List<ChatMessageModel>.from(_messages),
        ),
      );
      return;
    }

    final index = _sessions.indexWhere((s) => s.id == _activeSessionId);
    if (index != -1) {
      final updated = _sessions[index].copyWith(
        updatedAt: updatedAt,
        messages: List<ChatMessageModel>.from(_messages),
      );
      _sessions.removeAt(index);
      _sessions.insert(0, updated);
    }
  }

  String _buildSessionTitle(String text) {
    final cleaned = text.replaceAll('\n', ' ').trim();
    if (cleaned.length <= 32) return cleaned;
    return '${cleaned.substring(0, 32).trimRight()}...';
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  void _startNewConversation() {
    _replyTimer?.cancel();
    setState(() {
      _activeSessionId = null;
      _messages = [];
      _isBotTyping = false;
      _isLoadingMessages = false;
    });
  }

  Future<void> _deleteCurrentConversation() async {
    _replyTimer?.cancel();
    final removedId = _activeSessionId;

    if (removedId != null && int.tryParse(removedId) != null) {
      final res = await ApiService.deleteChatSession(removedId);
      if (!mounted) return;
      if (res['forbidden'] == true) {
        _showErrorSnack(
          res['message']?.toString() ??
              'Fitur chatbot hanya tersedia untuk akun role user.',
        );
        return;
      }
    }

    setState(() {
      if (removedId != null) {
        _sessions.removeWhere((s) => s.id == removedId);
      }
      _activeSessionId = null;
      _messages = [];
      _isBotTyping = false;
      _isLoadingMessages = false;
    });

    _showErrorSnack('Percakapan dihapus', isError: false);
  }

  Future<void> _selectHistorySession(ChatSessionModel session) async {
    _replyTimer?.cancel();

    if (session.messagesLoaded) {
      setState(() {
        _activeSessionId = session.id;
        _messages = List<ChatMessageModel>.from(session.messages);
        _isBotTyping = false;
        _isLoadingMessages = false;
      });
      _scrollToBottom();
      return;
    }

    setState(() {
      _activeSessionId = session.id;
      _messages = [];
      _isBotTyping = false;
      _isLoadingMessages = true;
    });

    final res = await ApiService.getChatMessages(session.id);
    if (!mounted) return;

    if (res['forbidden'] == true) {
      setState(() => _isLoadingMessages = false);
      _showErrorSnack(
        res['message']?.toString() ??
            'Fitur chatbot hanya tersedia untuk akun role user.',
      );
      return;
    }

    if (res['success'] == true && res['data'] is List) {
      final loaded = (res['data'] as List)
          .whereType<Map<String, dynamic>>()
          .map(ChatMessageModel.fromJson)
          .toList();
      setState(() {
        _isLoadingMessages = false;
        _messages = loaded;
        final idx = _sessions.indexWhere((s) => s.id == session.id);
        if (idx != -1) {
          _sessions[idx] = _sessions[idx].copyWith(
            messages: List<ChatMessageModel>.from(loaded),
            messagesLoaded: true,
          );
        }
      });
      _scrollToBottom();
      return;
    }

    setState(() => _isLoadingMessages = false);
    _showErrorSnack(
      res['message']?.toString() ?? 'Gagal memuat isi percakapan.',
    );
  }

  void _openHistoryPopup() {
    _focusNode.unfocus();
    showChatHistoryPopup(
      context: context,
      sessions: _sessions,
      activeSessionId: _activeSessionId,
      onNewConversation: _startNewConversation,
      onSelectSession: _selectHistorySession,
    );
  }

  void _onMicTap() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Input suara akan tersedia segera'),
          backgroundColor: ChatbotColors.primary,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 84),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final lastBotIndex = _messages.lastIndexWhere((m) => !m.isUser);

    return Scaffold(
      backgroundColor: ChatbotColors.backgroundBottom,
      body: ChatbotBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildTopBar(context),
              Expanded(
                child: GestureDetector(
                  onTap: () => _focusNode.unfocus(),
                  behavior: HitTestBehavior.translucent,
                  child: _isLoadingMessages
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: ChatbotColors.primary,
                          ),
                        )
                      : _messages.isEmpty
                      ? const ChatbotWelcomeView()
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          itemCount: _messages.length + (_isBotTyping ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (_isBotTyping && index == _messages.length) {
                              return const BotTypingIndicator();
                            }
                            final message = _messages[index];
                            final showMascot = !_isBotTyping &&
                                !message.isUser &&
                                index == lastBotIndex;
                            return ChatMessageBubble(
                              message: message,
                              showMascot: showMascot,
                            );
                          },
                        ),
                ),
              ),
              ChatbotInputBar(
                controller: _inputController,
                focusNode: _focusNode,
                onSend: _sendMessage,
                onMenuTap: _openHistoryPopup,
                onMicTap: _onMicTap,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: ChatbotColors.surfaceWhite,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: ChatbotColors.primaryDark,
                size: 18,
              ),
            ),
          ),
          const Spacer(),
          if (_messages.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: ChatbotColors.primary,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: ChatbotColors.primary.withValues(alpha: 0.28),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: _startNewConversation,
                    child: const Tooltip(
                      message: 'Percakapan baru',
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(
                          Icons.edit_square,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: _deleteCurrentConversation,
                    child: const Tooltip(
                      message: 'Hapus percakapan',
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          color: Colors.white,
                          size: 21,
                        ),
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
