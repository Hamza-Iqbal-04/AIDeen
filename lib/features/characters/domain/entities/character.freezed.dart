// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'character.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

Character _$CharacterFromJson(Map<String, dynamic> json) {
  return _Character.fromJson(json);
}

/// @nodoc
mixin _$Character {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  String get personality => throw _privateConstructorUsedError;
  String get scenario => throw _privateConstructorUsedError;
  List<String> get greetings => throw _privateConstructorUsedError;
  String get exampleMessages => throw _privateConstructorUsedError;
  String get creatorNotes => throw _privateConstructorUsedError;
  String get systemPrompt => throw _privateConstructorUsedError;
  List<String> get tags => throw _privateConstructorUsedError;
  @JsonKey(includeFromJson: false, includeToJson: false)
  Uint8List? get avatarBytes => throw _privateConstructorUsedError;
  bool get enableOnlineImages => throw _privateConstructorUsedError;
  String get universe => throw _privateConstructorUsedError;
  String get mediaType => throw _privateConstructorUsedError;
  String? get fandomWiki => throw _privateConstructorUsedError;
  String? get voiceId => throw _privateConstructorUsedError;
  VoicePlaybackSettings? get voicePlaybackSettings =>
      throw _privateConstructorUsedError;
  String? get postHistoryInstructions => throw _privateConstructorUsedError;
  String? get depthPrompt => throw _privateConstructorUsedError;
  int get depthPromptDepth => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this Character to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Character
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CharacterCopyWith<Character> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CharacterCopyWith<$Res> {
  factory $CharacterCopyWith(Character value, $Res Function(Character) then) =
      _$CharacterCopyWithImpl<$Res, Character>;
  @useResult
  $Res call({
    String id,
    String name,
    String description,
    String personality,
    String scenario,
    List<String> greetings,
    String exampleMessages,
    String creatorNotes,
    String systemPrompt,
    List<String> tags,
    @JsonKey(includeFromJson: false, includeToJson: false)
    Uint8List? avatarBytes,
    bool enableOnlineImages,
    String universe,
    String mediaType,
    String? fandomWiki,
    String? voiceId,
    VoicePlaybackSettings? voicePlaybackSettings,
    String? postHistoryInstructions,
    String? depthPrompt,
    int depthPromptDepth,
    DateTime createdAt,
    DateTime updatedAt,
  });

  $VoicePlaybackSettingsCopyWith<$Res>? get voicePlaybackSettings;
}

/// @nodoc
class _$CharacterCopyWithImpl<$Res, $Val extends Character>
    implements $CharacterCopyWith<$Res> {
  _$CharacterCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Character
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? personality = null,
    Object? scenario = null,
    Object? greetings = null,
    Object? exampleMessages = null,
    Object? creatorNotes = null,
    Object? systemPrompt = null,
    Object? tags = null,
    Object? avatarBytes = freezed,
    Object? enableOnlineImages = null,
    Object? universe = null,
    Object? mediaType = null,
    Object? fandomWiki = freezed,
    Object? voiceId = freezed,
    Object? voicePlaybackSettings = freezed,
    Object? postHistoryInstructions = freezed,
    Object? depthPrompt = freezed,
    Object? depthPromptDepth = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            description: null == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String,
            personality: null == personality
                ? _value.personality
                : personality // ignore: cast_nullable_to_non_nullable
                      as String,
            scenario: null == scenario
                ? _value.scenario
                : scenario // ignore: cast_nullable_to_non_nullable
                      as String,
            greetings: null == greetings
                ? _value.greetings
                : greetings // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            exampleMessages: null == exampleMessages
                ? _value.exampleMessages
                : exampleMessages // ignore: cast_nullable_to_non_nullable
                      as String,
            creatorNotes: null == creatorNotes
                ? _value.creatorNotes
                : creatorNotes // ignore: cast_nullable_to_non_nullable
                      as String,
            systemPrompt: null == systemPrompt
                ? _value.systemPrompt
                : systemPrompt // ignore: cast_nullable_to_non_nullable
                      as String,
            tags: null == tags
                ? _value.tags
                : tags // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            avatarBytes: freezed == avatarBytes
                ? _value.avatarBytes
                : avatarBytes // ignore: cast_nullable_to_non_nullable
                      as Uint8List?,
            enableOnlineImages: null == enableOnlineImages
                ? _value.enableOnlineImages
                : enableOnlineImages // ignore: cast_nullable_to_non_nullable
                      as bool,
            universe: null == universe
                ? _value.universe
                : universe // ignore: cast_nullable_to_non_nullable
                      as String,
            mediaType: null == mediaType
                ? _value.mediaType
                : mediaType // ignore: cast_nullable_to_non_nullable
                      as String,
            fandomWiki: freezed == fandomWiki
                ? _value.fandomWiki
                : fandomWiki // ignore: cast_nullable_to_non_nullable
                      as String?,
            voiceId: freezed == voiceId
                ? _value.voiceId
                : voiceId // ignore: cast_nullable_to_non_nullable
                      as String?,
            voicePlaybackSettings: freezed == voicePlaybackSettings
                ? _value.voicePlaybackSettings
                : voicePlaybackSettings // ignore: cast_nullable_to_non_nullable
                      as VoicePlaybackSettings?,
            postHistoryInstructions: freezed == postHistoryInstructions
                ? _value.postHistoryInstructions
                : postHistoryInstructions // ignore: cast_nullable_to_non_nullable
                      as String?,
            depthPrompt: freezed == depthPrompt
                ? _value.depthPrompt
                : depthPrompt // ignore: cast_nullable_to_non_nullable
                      as String?,
            depthPromptDepth: null == depthPromptDepth
                ? _value.depthPromptDepth
                : depthPromptDepth // ignore: cast_nullable_to_non_nullable
                      as int,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            updatedAt: null == updatedAt
                ? _value.updatedAt
                : updatedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
          )
          as $Val,
    );
  }

  /// Create a copy of Character
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $VoicePlaybackSettingsCopyWith<$Res>? get voicePlaybackSettings {
    if (_value.voicePlaybackSettings == null) {
      return null;
    }

    return $VoicePlaybackSettingsCopyWith<$Res>(_value.voicePlaybackSettings!, (
      value,
    ) {
      return _then(_value.copyWith(voicePlaybackSettings: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$CharacterImplCopyWith<$Res>
    implements $CharacterCopyWith<$Res> {
  factory _$$CharacterImplCopyWith(
    _$CharacterImpl value,
    $Res Function(_$CharacterImpl) then,
  ) = __$$CharacterImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String name,
    String description,
    String personality,
    String scenario,
    List<String> greetings,
    String exampleMessages,
    String creatorNotes,
    String systemPrompt,
    List<String> tags,
    @JsonKey(includeFromJson: false, includeToJson: false)
    Uint8List? avatarBytes,
    bool enableOnlineImages,
    String universe,
    String mediaType,
    String? fandomWiki,
    String? voiceId,
    VoicePlaybackSettings? voicePlaybackSettings,
    String? postHistoryInstructions,
    String? depthPrompt,
    int depthPromptDepth,
    DateTime createdAt,
    DateTime updatedAt,
  });

  @override
  $VoicePlaybackSettingsCopyWith<$Res>? get voicePlaybackSettings;
}

/// @nodoc
class __$$CharacterImplCopyWithImpl<$Res>
    extends _$CharacterCopyWithImpl<$Res, _$CharacterImpl>
    implements _$$CharacterImplCopyWith<$Res> {
  __$$CharacterImplCopyWithImpl(
    _$CharacterImpl _value,
    $Res Function(_$CharacterImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Character
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? personality = null,
    Object? scenario = null,
    Object? greetings = null,
    Object? exampleMessages = null,
    Object? creatorNotes = null,
    Object? systemPrompt = null,
    Object? tags = null,
    Object? avatarBytes = freezed,
    Object? enableOnlineImages = null,
    Object? universe = null,
    Object? mediaType = null,
    Object? fandomWiki = freezed,
    Object? voiceId = freezed,
    Object? voicePlaybackSettings = freezed,
    Object? postHistoryInstructions = freezed,
    Object? depthPrompt = freezed,
    Object? depthPromptDepth = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _$CharacterImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        description: null == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String,
        personality: null == personality
            ? _value.personality
            : personality // ignore: cast_nullable_to_non_nullable
                  as String,
        scenario: null == scenario
            ? _value.scenario
            : scenario // ignore: cast_nullable_to_non_nullable
                  as String,
        greetings: null == greetings
            ? _value._greetings
            : greetings // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        exampleMessages: null == exampleMessages
            ? _value.exampleMessages
            : exampleMessages // ignore: cast_nullable_to_non_nullable
                  as String,
        creatorNotes: null == creatorNotes
            ? _value.creatorNotes
            : creatorNotes // ignore: cast_nullable_to_non_nullable
                  as String,
        systemPrompt: null == systemPrompt
            ? _value.systemPrompt
            : systemPrompt // ignore: cast_nullable_to_non_nullable
                  as String,
        tags: null == tags
            ? _value._tags
            : tags // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        avatarBytes: freezed == avatarBytes
            ? _value.avatarBytes
            : avatarBytes // ignore: cast_nullable_to_non_nullable
                  as Uint8List?,
        enableOnlineImages: null == enableOnlineImages
            ? _value.enableOnlineImages
            : enableOnlineImages // ignore: cast_nullable_to_non_nullable
                  as bool,
        universe: null == universe
            ? _value.universe
            : universe // ignore: cast_nullable_to_non_nullable
                  as String,
        mediaType: null == mediaType
            ? _value.mediaType
            : mediaType // ignore: cast_nullable_to_non_nullable
                  as String,
        fandomWiki: freezed == fandomWiki
            ? _value.fandomWiki
            : fandomWiki // ignore: cast_nullable_to_non_nullable
                  as String?,
        voiceId: freezed == voiceId
            ? _value.voiceId
            : voiceId // ignore: cast_nullable_to_non_nullable
                  as String?,
        voicePlaybackSettings: freezed == voicePlaybackSettings
            ? _value.voicePlaybackSettings
            : voicePlaybackSettings // ignore: cast_nullable_to_non_nullable
                  as VoicePlaybackSettings?,
        postHistoryInstructions: freezed == postHistoryInstructions
            ? _value.postHistoryInstructions
            : postHistoryInstructions // ignore: cast_nullable_to_non_nullable
                  as String?,
        depthPrompt: freezed == depthPrompt
            ? _value.depthPrompt
            : depthPrompt // ignore: cast_nullable_to_non_nullable
                  as String?,
        depthPromptDepth: null == depthPromptDepth
            ? _value.depthPromptDepth
            : depthPromptDepth // ignore: cast_nullable_to_non_nullable
                  as int,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        updatedAt: null == updatedAt
            ? _value.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$CharacterImpl implements _Character {
  const _$CharacterImpl({
    required this.id,
    required this.name,
    required this.description,
    required this.personality,
    required this.scenario,
    required final List<String> greetings,
    required this.exampleMessages,
    required this.creatorNotes,
    required this.systemPrompt,
    required final List<String> tags,
    @JsonKey(includeFromJson: false, includeToJson: false) this.avatarBytes,
    this.enableOnlineImages = false,
    this.universe = '',
    this.mediaType = 'Other',
    this.fandomWiki,
    this.voiceId,
    this.voicePlaybackSettings,
    this.postHistoryInstructions,
    this.depthPrompt,
    this.depthPromptDepth = 0,
    required this.createdAt,
    required this.updatedAt,
  }) : _greetings = greetings,
       _tags = tags;

  factory _$CharacterImpl.fromJson(Map<String, dynamic> json) =>
      _$$CharacterImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String description;
  @override
  final String personality;
  @override
  final String scenario;
  final List<String> _greetings;
  @override
  List<String> get greetings {
    if (_greetings is EqualUnmodifiableListView) return _greetings;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_greetings);
  }

  @override
  final String exampleMessages;
  @override
  final String creatorNotes;
  @override
  final String systemPrompt;
  final List<String> _tags;
  @override
  List<String> get tags {
    if (_tags is EqualUnmodifiableListView) return _tags;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_tags);
  }

  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  final Uint8List? avatarBytes;
  @override
  @JsonKey()
  final bool enableOnlineImages;
  @override
  @JsonKey()
  final String universe;
  @override
  @JsonKey()
  final String mediaType;
  @override
  final String? fandomWiki;
  @override
  final String? voiceId;
  @override
  final VoicePlaybackSettings? voicePlaybackSettings;
  @override
  final String? postHistoryInstructions;
  @override
  final String? depthPrompt;
  @override
  @JsonKey()
  final int depthPromptDepth;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  @override
  String toString() {
    return 'Character(id: $id, name: $name, description: $description, personality: $personality, scenario: $scenario, greetings: $greetings, exampleMessages: $exampleMessages, creatorNotes: $creatorNotes, systemPrompt: $systemPrompt, tags: $tags, avatarBytes: $avatarBytes, enableOnlineImages: $enableOnlineImages, universe: $universe, mediaType: $mediaType, fandomWiki: $fandomWiki, voiceId: $voiceId, voicePlaybackSettings: $voicePlaybackSettings, postHistoryInstructions: $postHistoryInstructions, depthPrompt: $depthPrompt, depthPromptDepth: $depthPromptDepth, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CharacterImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.personality, personality) ||
                other.personality == personality) &&
            (identical(other.scenario, scenario) ||
                other.scenario == scenario) &&
            const DeepCollectionEquality().equals(
              other._greetings,
              _greetings,
            ) &&
            (identical(other.exampleMessages, exampleMessages) ||
                other.exampleMessages == exampleMessages) &&
            (identical(other.creatorNotes, creatorNotes) ||
                other.creatorNotes == creatorNotes) &&
            (identical(other.systemPrompt, systemPrompt) ||
                other.systemPrompt == systemPrompt) &&
            const DeepCollectionEquality().equals(other._tags, _tags) &&
            const DeepCollectionEquality().equals(
              other.avatarBytes,
              avatarBytes,
            ) &&
            (identical(other.enableOnlineImages, enableOnlineImages) ||
                other.enableOnlineImages == enableOnlineImages) &&
            (identical(other.universe, universe) ||
                other.universe == universe) &&
            (identical(other.mediaType, mediaType) ||
                other.mediaType == mediaType) &&
            (identical(other.fandomWiki, fandomWiki) ||
                other.fandomWiki == fandomWiki) &&
            (identical(other.voiceId, voiceId) || other.voiceId == voiceId) &&
            (identical(other.voicePlaybackSettings, voicePlaybackSettings) ||
                other.voicePlaybackSettings == voicePlaybackSettings) &&
            (identical(
                  other.postHistoryInstructions,
                  postHistoryInstructions,
                ) ||
                other.postHistoryInstructions == postHistoryInstructions) &&
            (identical(other.depthPrompt, depthPrompt) ||
                other.depthPrompt == depthPrompt) &&
            (identical(other.depthPromptDepth, depthPromptDepth) ||
                other.depthPromptDepth == depthPromptDepth) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
    runtimeType,
    id,
    name,
    description,
    personality,
    scenario,
    const DeepCollectionEquality().hash(_greetings),
    exampleMessages,
    creatorNotes,
    systemPrompt,
    const DeepCollectionEquality().hash(_tags),
    const DeepCollectionEquality().hash(avatarBytes),
    enableOnlineImages,
    universe,
    mediaType,
    fandomWiki,
    voiceId,
    voicePlaybackSettings,
    postHistoryInstructions,
    depthPrompt,
    depthPromptDepth,
    createdAt,
    updatedAt,
  ]);

  /// Create a copy of Character
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CharacterImplCopyWith<_$CharacterImpl> get copyWith =>
      __$$CharacterImplCopyWithImpl<_$CharacterImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CharacterImplToJson(this);
  }
}

abstract class _Character implements Character {
  const factory _Character({
    required final String id,
    required final String name,
    required final String description,
    required final String personality,
    required final String scenario,
    required final List<String> greetings,
    required final String exampleMessages,
    required final String creatorNotes,
    required final String systemPrompt,
    required final List<String> tags,
    @JsonKey(includeFromJson: false, includeToJson: false)
    final Uint8List? avatarBytes,
    final bool enableOnlineImages,
    final String universe,
    final String mediaType,
    final String? fandomWiki,
    final String? voiceId,
    final VoicePlaybackSettings? voicePlaybackSettings,
    final String? postHistoryInstructions,
    final String? depthPrompt,
    final int depthPromptDepth,
    required final DateTime createdAt,
    required final DateTime updatedAt,
  }) = _$CharacterImpl;

  factory _Character.fromJson(Map<String, dynamic> json) =
      _$CharacterImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  String get description;
  @override
  String get personality;
  @override
  String get scenario;
  @override
  List<String> get greetings;
  @override
  String get exampleMessages;
  @override
  String get creatorNotes;
  @override
  String get systemPrompt;
  @override
  List<String> get tags;
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  Uint8List? get avatarBytes;
  @override
  bool get enableOnlineImages;
  @override
  String get universe;
  @override
  String get mediaType;
  @override
  String? get fandomWiki;
  @override
  String? get voiceId;
  @override
  VoicePlaybackSettings? get voicePlaybackSettings;
  @override
  String? get postHistoryInstructions;
  @override
  String? get depthPrompt;
  @override
  int get depthPromptDepth;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;

  /// Create a copy of Character
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CharacterImplCopyWith<_$CharacterImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
