enum EntityRole {
  npc,
  player,
}

enum EntityType {
  character,
  location,
  object,
}

class DetectedEntity {
  final String name;
  final EntityType type;
  final EntityRole role;
  final double confidence;
  final String detectionSource;

  const DetectedEntity({
    required this.name,
    required this.type,
    this.role = EntityRole.npc,
    required this.confidence,
    this.detectionSource = 'Unknown',
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DetectedEntity &&
          runtimeType == other.runtimeType &&
          name.toLowerCase().trim() == other.name.toLowerCase().trim() &&
          type == other.type &&
          role == other.role;

  @override
  int get hashCode => name.toLowerCase().trim().hashCode ^ type.hashCode ^ role.hashCode;

  @override
  String toString() => 'DetectedEntity(name: $name, type: $type, role: $role, confidence: $confidence)';
}
