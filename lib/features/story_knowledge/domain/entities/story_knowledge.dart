enum Importance { low, medium, high, critical }

extension ImportanceExtension on Importance {
  String toValue() => name;

  static Importance fromValue(String v) => Importance.values.firstWhere(
        (e) => e.name == v,
        orElse: () => Importance.medium,
      );
}

class StoryKnowledge {
  final String id;
  final String chatId;
  final String category;
  final String title;
  final String content;
  final List<String> keywords;
  final Importance importance;
  final bool pinned;
  final String source;
  final double confidence;
  final int lastChunkIndex;
  final DateTime createdAt;
  final DateTime updatedAt;

  const StoryKnowledge({
    required this.id,
    required this.chatId,
    required this.category,
    required this.title,
    required this.content,
    required this.keywords,
    required this.importance,
    required this.pinned,
    required this.source,
    required this.confidence,
    required this.lastChunkIndex,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isUserAuthored => source == 'user' || source == 'manual';
  bool get canAIModify => !pinned && !isUserAuthored;

  StoryKnowledge copyWith({
    String? id,
    String? chatId,
    String? category,
    String? title,
    String? content,
    List<String>? keywords,
    Importance? importance,
    bool? pinned,
    String? source,
    double? confidence,
    int? lastChunkIndex,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return StoryKnowledge(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      category: category ?? this.category,
      title: title ?? this.title,
      content: content ?? this.content,
      keywords: keywords ?? this.keywords,
      importance: importance ?? this.importance,
      pinned: pinned ?? this.pinned,
      source: source ?? this.source,
      confidence: confidence ?? this.confidence,
      lastChunkIndex: lastChunkIndex ?? this.lastChunkIndex,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
