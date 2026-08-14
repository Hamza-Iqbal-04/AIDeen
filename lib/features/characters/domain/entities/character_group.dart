class CharacterGroup {
  final String id;
  final String name;
  final List<String> characterIds;

  CharacterGroup({
    required this.id,
    required this.name,
    required this.characterIds,
  });

  factory CharacterGroup.fromJson(Map<String, dynamic> json) {
    return CharacterGroup(
      id: json['id'] as String,
      name: json['name'] as String,
      characterIds: List<String>.from(json['characterIds'] ?? []),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'characterIds': characterIds,
      };

  CharacterGroup copyWith({
    String? name,
    List<String>? characterIds,
  }) {
    return CharacterGroup(
      id: id,
      name: name ?? this.name,
      characterIds: characterIds ?? this.characterIds,
    );
  }
}
