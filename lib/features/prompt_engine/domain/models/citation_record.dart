enum CitationStatus {
  verified,
  unverified,
  failed,
}

class CitationRecord {
  final String id;
  final String chatId;
  final String messageId;
  final String sourceId;
  final String sourceOrigin; // 'local' | 'web'
  final String title;
  final String? subtitle;
  final String? claimedText;
  final String? actualText;
  final CitationStatus status;
  final String? failureReason;
  final DateTime createdAt;

  const CitationRecord({
    required this.id,
    required this.chatId,
    required this.messageId,
    required this.sourceId,
    this.sourceOrigin = 'local',
    required this.title,
    this.subtitle,
    this.claimedText,
    this.actualText,
    this.status = CitationStatus.verified,
    this.failureReason,
    required this.createdAt,
  });

  bool get isVerified => status == CitationStatus.verified;

  Map<String, dynamic> toJson() => {
    'id': id,
    'chatId': chatId,
    'messageId': messageId,
    'sourceId': sourceId,
    'sourceOrigin': sourceOrigin,
    'title': title,
    'subtitle': subtitle,
    'claimedText': claimedText,
    'actualText': actualText,
    'status': status.name,
    'failureReason': failureReason,
    'createdAt': createdAt.toIso8601String(),
  };

  factory CitationRecord.fromJson(Map<String, dynamic> json) => CitationRecord(
    id: json['id'] as String,
    chatId: json['chatId'] as String,
    messageId: json['messageId'] as String,
    sourceId: json['sourceId'] as String,
    sourceOrigin: json['sourceOrigin'] as String? ?? 'local',
    title: json['title'] as String,
    subtitle: json['subtitle'] as String?,
    claimedText: json['claimedText'] as String?,
    actualText: json['actualText'] as String?,
    status: CitationStatus.values.firstWhere(
      (e) => e.name == json['status'],
      orElse: () => CitationStatus.unverified,
    ),
    failureReason: json['failureReason'] as String?,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}
