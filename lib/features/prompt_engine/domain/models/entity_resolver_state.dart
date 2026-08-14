class EntityResolverState {
  final String? primaryEntity;
  final int turnsSincePrimaryMention;
  final List<String> recentlyMentioned;
  final List<String> recentlyRetrieved;

  const EntityResolverState({
    this.primaryEntity,
    this.turnsSincePrimaryMention = 0,
    this.recentlyMentioned = const [],
    this.recentlyRetrieved = const [],
  });

  EntityResolverState copyWith({
    String? primaryEntity,
    bool clearPrimary = false,
    int? turnsSincePrimaryMention,
    List<String>? recentlyMentioned,
    List<String>? recentlyRetrieved,
  }) {
    return EntityResolverState(
      primaryEntity: clearPrimary ? null : (primaryEntity ?? this.primaryEntity),
      turnsSincePrimaryMention: turnsSincePrimaryMention ?? this.turnsSincePrimaryMention,
      recentlyMentioned: recentlyMentioned ?? this.recentlyMentioned,
      recentlyRetrieved: recentlyRetrieved ?? this.recentlyRetrieved,
    );
  }
}
