import 'dart:convert';
import 'dart:io';

class ChatDetectedEntity {
  final String id;
  final String chatId;
  final String characterName;
  final String normalizedName;
  final String? universe;
  final String? currentImageUrl;
  final String? localImagePath;
  final String? imageSource;
  final int firstSeen;
  final int lastSeen;
  final bool isLocked;
  final String searchStatus;
  final int lastSearchTime;
  final List<String> aliases;
  final Map<String, dynamic> extensions;

  // V11 Diagnostics & Provider Fields
  final String? mediaType;
  final String? fandomWiki;
  final String? detectedName;
  final String? resolvedPageTitle;
  final String? imageProvider;
  final String? imageUrl;
  final String? failureReason;

  const ChatDetectedEntity({
    required this.id,
    required this.chatId,
    required this.characterName,
    required this.normalizedName,
    this.universe,
    this.currentImageUrl,
    this.localImagePath,
    this.imageSource,
    required this.firstSeen,
    required this.lastSeen,
    this.isLocked = false,
    this.searchStatus = 'none',
    this.lastSearchTime = 0,
    this.aliases = const [],
    this.extensions = const {},
    this.mediaType,
    this.fandomWiki,
    this.detectedName,
    this.resolvedPageTitle,
    this.imageProvider,
    this.imageUrl,
    this.failureReason,
  });

  /// Returns the File object if localImagePath is set and exists on disk.
  File? get localImageFile {
    if (localImagePath == null || localImagePath!.isEmpty) return null;
    final file = File(localImagePath!);
    if (file.existsSync()) return file;
    return null;
  }

  /// Checks if a given name matches this character's normalized name or any alias (case-insensitive).
  bool matchesName(String name) {
    final clean = name.trim().toLowerCase();
    if (clean == normalizedName) return true;
    for (final alias in aliases) {
      if (alias.trim().toLowerCase() == clean) return true;
    }
    return false;
  }

  ChatDetectedEntity copyWith({
    String? id,
    String? chatId,
    String? characterName,
    String? normalizedName,
    String? universe,
    String? currentImageUrl,
    String? localImagePath,
    String? imageSource,
    int? firstSeen,
    int? lastSeen,
    bool? isLocked,
    String? searchStatus,
    int? lastSearchTime,
    List<String>? aliases,
    Map<String, dynamic>? extensions,
    String? mediaType,
    String? fandomWiki,
    String? detectedName,
    String? resolvedPageTitle,
    String? imageProvider,
    String? imageUrl,
    String? failureReason,
  }) {
    return ChatDetectedEntity(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      characterName: characterName ?? this.characterName,
      normalizedName: normalizedName ?? this.normalizedName,
      universe: universe ?? this.universe,
      currentImageUrl: currentImageUrl ?? this.currentImageUrl,
      localImagePath: localImagePath ?? this.localImagePath,
      imageSource: imageSource ?? this.imageSource,
      firstSeen: firstSeen ?? this.firstSeen,
      lastSeen: lastSeen ?? this.lastSeen,
      isLocked: isLocked ?? this.isLocked,
      searchStatus: searchStatus ?? this.searchStatus,
      lastSearchTime: lastSearchTime ?? this.lastSearchTime,
      aliases: aliases ?? this.aliases,
      extensions: extensions ?? this.extensions,
      mediaType: mediaType ?? this.mediaType,
      fandomWiki: fandomWiki ?? this.fandomWiki,
      detectedName: detectedName ?? this.detectedName,
      resolvedPageTitle: resolvedPageTitle ?? this.resolvedPageTitle,
      imageProvider: imageProvider ?? this.imageProvider,
      imageUrl: imageUrl ?? this.imageUrl,
      failureReason: failureReason ?? this.failureReason,
    );
  }

  String get aliasesJson => jsonEncode(aliases);
  String get extensionsJson => jsonEncode(extensions);

  static List<String> parseAliases(String? json) {
    if (json == null || json.isEmpty) return [];
    try {
      final decoded = jsonDecode(json);
      if (decoded is List) {
        return decoded.map((e) => e.toString()).toList();
      }
    } catch (_) {}
    return [];
  }

  static Map<String, dynamic> parseExtensions(String? json) {
    if (json == null || json.isEmpty) return {};
    try {
      final decoded = jsonDecode(json);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {}
    return {};
  }
}
