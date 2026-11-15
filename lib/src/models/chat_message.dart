class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final List<String> relatedQuestions;
  final bool isError;
  final bool isDeleted;
  final String? originalPrompt;
  final bool isTopicPrompt;

  ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.relatedQuestions = const [],
    this.isError = false,
    this.isDeleted = false,
    this.originalPrompt,
    this.isTopicPrompt = false,
  });

  ChatMessage copyWith({
    String? id,
    String? text,
    bool? isUser,
    DateTime? timestamp,
    List<String>? relatedQuestions,
    bool? isError,
    bool? isDeleted,
    String? originalPrompt,
    bool? isTopicPrompt,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      text: text ?? this.text,
      isUser: isUser ?? this.isUser,
      timestamp: timestamp ?? this.timestamp,
      relatedQuestions: relatedQuestions ?? this.relatedQuestions,
      isError: isError ?? this.isError,
      isDeleted: isDeleted ?? this.isDeleted,
      originalPrompt: originalPrompt ?? this.originalPrompt,
      isTopicPrompt: isTopicPrompt ?? this.isTopicPrompt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'isUser': isUser,
      'timestamp': timestamp.toIso8601String(),
      'relatedQuestions': relatedQuestions,
      'isError': isError,
      'isDeleted': isDeleted,
      'originalPrompt': originalPrompt,
      'isTopicPrompt': isTopicPrompt,
    };
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] ?? '',
      text: json['text'] ?? '',
      isUser: json['isUser'] ?? false,
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp']) ?? DateTime.now()
          : DateTime.now(),
      relatedQuestions: List<String>.from(json['relatedQuestions'] ?? []),
      isError: json['isError'] ?? false,
      isDeleted: json['isDeleted'] ?? false,
      originalPrompt: json['originalPrompt'],
      isTopicPrompt: json['isTopicPrompt'] ?? false,
    );
  }
}
