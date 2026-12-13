enum ChatSender { user, bot }

class ChatMessageModel {
  final String id;
  final String text;
  final ChatSender sender;
  final DateTime timestamp;

  const ChatMessageModel({
    required this.id,
    required this.text,
    required this.sender,
    required this.timestamp,
  });

  bool get isUser => sender == ChatSender.user;

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    final senderRaw = (json['sender'] ?? json['pengirim'] ?? 'user')
        .toString()
        .toLowerCase();
    final isBot = senderRaw == 'bot' || senderRaw == 'assistant';

    return ChatMessageModel(
      id: (json['id'] ?? '').toString(),
      text: (json['text'] ?? '').toString(),
      sender: isBot ? ChatSender.bot : ChatSender.user,
      timestamp: DateTime.tryParse((json['timestamp'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}

class ChatSessionModel {
  final String id;
  final String title;
  final DateTime updatedAt;
  final List<ChatMessageModel> messages;
  final bool messagesLoaded;

  const ChatSessionModel({
    required this.id,
    required this.title,
    required this.updatedAt,
    required this.messages,
    this.messagesLoaded = true,
  });

  factory ChatSessionModel.fromJson(Map<String, dynamic> json) {
    return ChatSessionModel(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Percakapan baru').toString(),
      updatedAt: DateTime.tryParse((json['updated_at'] ?? '').toString()) ??
          DateTime.now(),
      messages: const [],
      messagesLoaded: false,
    );
  }

  ChatSessionModel copyWith({
    String? title,
    DateTime? updatedAt,
    List<ChatMessageModel>? messages,
    bool? messagesLoaded,
  }) {
    return ChatSessionModel(
      id: id,
      title: title ?? this.title,
      updatedAt: updatedAt ?? this.updatedAt,
      messages: messages ?? this.messages,
      messagesLoaded: messagesLoaded ?? this.messagesLoaded,
    );
  }
}
