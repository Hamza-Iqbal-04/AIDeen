// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $VoiceLibraryTableTable extends VoiceLibraryTable
    with TableInfo<$VoiceLibraryTableTable, VoiceLibraryTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VoiceLibraryTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 255,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _previewAudioPathMeta = const VerificationMeta(
    'previewAudioPath',
  );
  @override
  late final GeneratedColumn<String> previewAudioPath = GeneratedColumn<String>(
    'preview_audio_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _referenceAudioPathMeta =
      const VerificationMeta('referenceAudioPath');
  @override
  late final GeneratedColumn<String> referenceAudioPath =
      GeneratedColumn<String>(
        'reference_audio_path',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _referenceTranscriptMeta =
      const VerificationMeta('referenceTranscript');
  @override
  late final GeneratedColumn<String> referenceTranscript =
      GeneratedColumn<String>(
        'reference_transcript',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _preferredEngineIdMeta = const VerificationMeta(
    'preferredEngineId',
  );
  @override
  late final GeneratedColumn<String> preferredEngineId =
      GeneratedColumn<String>(
        'preferred_engine_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('pocket_tts'),
      );
  static const VerificationMeta _preferredEngineVersionMeta =
      const VerificationMeta('preferredEngineVersion');
  @override
  late final GeneratedColumn<String> preferredEngineVersion =
      GeneratedColumn<String>(
        'preferred_engine_version',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('q4'),
      );
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  @override
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
    'gender',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ageGroupMeta = const VerificationMeta(
    'ageGroup',
  );
  @override
  late final GeneratedColumn<String> ageGroup = GeneratedColumn<String>(
    'age_group',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accentMeta = const VerificationMeta('accent');
  @override
  late final GeneratedColumn<String> accent = GeneratedColumn<String>(
    'accent',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagsJsonMeta = const VerificationMeta(
    'tagsJson',
  );
  @override
  late final GeneratedColumn<String> tagsJson = GeneratedColumn<String>(
    'tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<double> durationSeconds = GeneratedColumn<double>(
    'duration_seconds',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    previewAudioPath,
    referenceAudioPath,
    referenceTranscript,
    preferredEngineId,
    preferredEngineVersion,
    gender,
    ageGroup,
    language,
    accent,
    tagsJson,
    durationSeconds,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'voice_library_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<VoiceLibraryTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('preview_audio_path')) {
      context.handle(
        _previewAudioPathMeta,
        previewAudioPath.isAcceptableOrUnknown(
          data['preview_audio_path']!,
          _previewAudioPathMeta,
        ),
      );
    }
    if (data.containsKey('reference_audio_path')) {
      context.handle(
        _referenceAudioPathMeta,
        referenceAudioPath.isAcceptableOrUnknown(
          data['reference_audio_path']!,
          _referenceAudioPathMeta,
        ),
      );
    }
    if (data.containsKey('reference_transcript')) {
      context.handle(
        _referenceTranscriptMeta,
        referenceTranscript.isAcceptableOrUnknown(
          data['reference_transcript']!,
          _referenceTranscriptMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_referenceTranscriptMeta);
    }
    if (data.containsKey('preferred_engine_id')) {
      context.handle(
        _preferredEngineIdMeta,
        preferredEngineId.isAcceptableOrUnknown(
          data['preferred_engine_id']!,
          _preferredEngineIdMeta,
        ),
      );
    }
    if (data.containsKey('preferred_engine_version')) {
      context.handle(
        _preferredEngineVersionMeta,
        preferredEngineVersion.isAcceptableOrUnknown(
          data['preferred_engine_version']!,
          _preferredEngineVersionMeta,
        ),
      );
    }
    if (data.containsKey('gender')) {
      context.handle(
        _genderMeta,
        gender.isAcceptableOrUnknown(data['gender']!, _genderMeta),
      );
    }
    if (data.containsKey('age_group')) {
      context.handle(
        _ageGroupMeta,
        ageGroup.isAcceptableOrUnknown(data['age_group']!, _ageGroupMeta),
      );
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('accent')) {
      context.handle(
        _accentMeta,
        accent.isAcceptableOrUnknown(data['accent']!, _accentMeta),
      );
    }
    if (data.containsKey('tags_json')) {
      context.handle(
        _tagsJsonMeta,
        tagsJson.isAcceptableOrUnknown(data['tags_json']!, _tagsJsonMeta),
      );
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VoiceLibraryTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VoiceLibraryTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      previewAudioPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preview_audio_path'],
      ),
      referenceAudioPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_audio_path'],
      ),
      referenceTranscript: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference_transcript'],
      )!,
      preferredEngineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preferred_engine_id'],
      )!,
      preferredEngineVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preferred_engine_version'],
      )!,
      gender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gender'],
      ),
      ageGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}age_group'],
      ),
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      ),
      accent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}accent'],
      ),
      tagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags_json'],
      )!,
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}duration_seconds'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $VoiceLibraryTableTable createAlias(String alias) {
    return $VoiceLibraryTableTable(attachedDatabase, alias);
  }
}

class VoiceLibraryTableData extends DataClass
    implements Insertable<VoiceLibraryTableData> {
  final String id;
  final String name;
  final String? previewAudioPath;
  final String? referenceAudioPath;
  final String referenceTranscript;
  final String preferredEngineId;
  final String preferredEngineVersion;
  final String? gender;
  final String? ageGroup;
  final String? language;
  final String? accent;
  final String tagsJson;
  final double? durationSeconds;
  final DateTime createdAt;
  final DateTime updatedAt;
  const VoiceLibraryTableData({
    required this.id,
    required this.name,
    this.previewAudioPath,
    this.referenceAudioPath,
    required this.referenceTranscript,
    required this.preferredEngineId,
    required this.preferredEngineVersion,
    this.gender,
    this.ageGroup,
    this.language,
    this.accent,
    required this.tagsJson,
    this.durationSeconds,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || previewAudioPath != null) {
      map['preview_audio_path'] = Variable<String>(previewAudioPath);
    }
    if (!nullToAbsent || referenceAudioPath != null) {
      map['reference_audio_path'] = Variable<String>(referenceAudioPath);
    }
    map['reference_transcript'] = Variable<String>(referenceTranscript);
    map['preferred_engine_id'] = Variable<String>(preferredEngineId);
    map['preferred_engine_version'] = Variable<String>(preferredEngineVersion);
    if (!nullToAbsent || gender != null) {
      map['gender'] = Variable<String>(gender);
    }
    if (!nullToAbsent || ageGroup != null) {
      map['age_group'] = Variable<String>(ageGroup);
    }
    if (!nullToAbsent || language != null) {
      map['language'] = Variable<String>(language);
    }
    if (!nullToAbsent || accent != null) {
      map['accent'] = Variable<String>(accent);
    }
    map['tags_json'] = Variable<String>(tagsJson);
    if (!nullToAbsent || durationSeconds != null) {
      map['duration_seconds'] = Variable<double>(durationSeconds);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  VoiceLibraryTableCompanion toCompanion(bool nullToAbsent) {
    return VoiceLibraryTableCompanion(
      id: Value(id),
      name: Value(name),
      previewAudioPath: previewAudioPath == null && nullToAbsent
          ? const Value.absent()
          : Value(previewAudioPath),
      referenceAudioPath: referenceAudioPath == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceAudioPath),
      referenceTranscript: Value(referenceTranscript),
      preferredEngineId: Value(preferredEngineId),
      preferredEngineVersion: Value(preferredEngineVersion),
      gender: gender == null && nullToAbsent
          ? const Value.absent()
          : Value(gender),
      ageGroup: ageGroup == null && nullToAbsent
          ? const Value.absent()
          : Value(ageGroup),
      language: language == null && nullToAbsent
          ? const Value.absent()
          : Value(language),
      accent: accent == null && nullToAbsent
          ? const Value.absent()
          : Value(accent),
      tagsJson: Value(tagsJson),
      durationSeconds: durationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSeconds),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory VoiceLibraryTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VoiceLibraryTableData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      previewAudioPath: serializer.fromJson<String?>(json['previewAudioPath']),
      referenceAudioPath: serializer.fromJson<String?>(
        json['referenceAudioPath'],
      ),
      referenceTranscript: serializer.fromJson<String>(
        json['referenceTranscript'],
      ),
      preferredEngineId: serializer.fromJson<String>(json['preferredEngineId']),
      preferredEngineVersion: serializer.fromJson<String>(
        json['preferredEngineVersion'],
      ),
      gender: serializer.fromJson<String?>(json['gender']),
      ageGroup: serializer.fromJson<String?>(json['ageGroup']),
      language: serializer.fromJson<String?>(json['language']),
      accent: serializer.fromJson<String?>(json['accent']),
      tagsJson: serializer.fromJson<String>(json['tagsJson']),
      durationSeconds: serializer.fromJson<double?>(json['durationSeconds']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'previewAudioPath': serializer.toJson<String?>(previewAudioPath),
      'referenceAudioPath': serializer.toJson<String?>(referenceAudioPath),
      'referenceTranscript': serializer.toJson<String>(referenceTranscript),
      'preferredEngineId': serializer.toJson<String>(preferredEngineId),
      'preferredEngineVersion': serializer.toJson<String>(
        preferredEngineVersion,
      ),
      'gender': serializer.toJson<String?>(gender),
      'ageGroup': serializer.toJson<String?>(ageGroup),
      'language': serializer.toJson<String?>(language),
      'accent': serializer.toJson<String?>(accent),
      'tagsJson': serializer.toJson<String>(tagsJson),
      'durationSeconds': serializer.toJson<double?>(durationSeconds),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  VoiceLibraryTableData copyWith({
    String? id,
    String? name,
    Value<String?> previewAudioPath = const Value.absent(),
    Value<String?> referenceAudioPath = const Value.absent(),
    String? referenceTranscript,
    String? preferredEngineId,
    String? preferredEngineVersion,
    Value<String?> gender = const Value.absent(),
    Value<String?> ageGroup = const Value.absent(),
    Value<String?> language = const Value.absent(),
    Value<String?> accent = const Value.absent(),
    String? tagsJson,
    Value<double?> durationSeconds = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => VoiceLibraryTableData(
    id: id ?? this.id,
    name: name ?? this.name,
    previewAudioPath: previewAudioPath.present
        ? previewAudioPath.value
        : this.previewAudioPath,
    referenceAudioPath: referenceAudioPath.present
        ? referenceAudioPath.value
        : this.referenceAudioPath,
    referenceTranscript: referenceTranscript ?? this.referenceTranscript,
    preferredEngineId: preferredEngineId ?? this.preferredEngineId,
    preferredEngineVersion:
        preferredEngineVersion ?? this.preferredEngineVersion,
    gender: gender.present ? gender.value : this.gender,
    ageGroup: ageGroup.present ? ageGroup.value : this.ageGroup,
    language: language.present ? language.value : this.language,
    accent: accent.present ? accent.value : this.accent,
    tagsJson: tagsJson ?? this.tagsJson,
    durationSeconds: durationSeconds.present
        ? durationSeconds.value
        : this.durationSeconds,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  VoiceLibraryTableData copyWithCompanion(VoiceLibraryTableCompanion data) {
    return VoiceLibraryTableData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      previewAudioPath: data.previewAudioPath.present
          ? data.previewAudioPath.value
          : this.previewAudioPath,
      referenceAudioPath: data.referenceAudioPath.present
          ? data.referenceAudioPath.value
          : this.referenceAudioPath,
      referenceTranscript: data.referenceTranscript.present
          ? data.referenceTranscript.value
          : this.referenceTranscript,
      preferredEngineId: data.preferredEngineId.present
          ? data.preferredEngineId.value
          : this.preferredEngineId,
      preferredEngineVersion: data.preferredEngineVersion.present
          ? data.preferredEngineVersion.value
          : this.preferredEngineVersion,
      gender: data.gender.present ? data.gender.value : this.gender,
      ageGroup: data.ageGroup.present ? data.ageGroup.value : this.ageGroup,
      language: data.language.present ? data.language.value : this.language,
      accent: data.accent.present ? data.accent.value : this.accent,
      tagsJson: data.tagsJson.present ? data.tagsJson.value : this.tagsJson,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VoiceLibraryTableData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('previewAudioPath: $previewAudioPath, ')
          ..write('referenceAudioPath: $referenceAudioPath, ')
          ..write('referenceTranscript: $referenceTranscript, ')
          ..write('preferredEngineId: $preferredEngineId, ')
          ..write('preferredEngineVersion: $preferredEngineVersion, ')
          ..write('gender: $gender, ')
          ..write('ageGroup: $ageGroup, ')
          ..write('language: $language, ')
          ..write('accent: $accent, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    previewAudioPath,
    referenceAudioPath,
    referenceTranscript,
    preferredEngineId,
    preferredEngineVersion,
    gender,
    ageGroup,
    language,
    accent,
    tagsJson,
    durationSeconds,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VoiceLibraryTableData &&
          other.id == this.id &&
          other.name == this.name &&
          other.previewAudioPath == this.previewAudioPath &&
          other.referenceAudioPath == this.referenceAudioPath &&
          other.referenceTranscript == this.referenceTranscript &&
          other.preferredEngineId == this.preferredEngineId &&
          other.preferredEngineVersion == this.preferredEngineVersion &&
          other.gender == this.gender &&
          other.ageGroup == this.ageGroup &&
          other.language == this.language &&
          other.accent == this.accent &&
          other.tagsJson == this.tagsJson &&
          other.durationSeconds == this.durationSeconds &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class VoiceLibraryTableCompanion
    extends UpdateCompanion<VoiceLibraryTableData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> previewAudioPath;
  final Value<String?> referenceAudioPath;
  final Value<String> referenceTranscript;
  final Value<String> preferredEngineId;
  final Value<String> preferredEngineVersion;
  final Value<String?> gender;
  final Value<String?> ageGroup;
  final Value<String?> language;
  final Value<String?> accent;
  final Value<String> tagsJson;
  final Value<double?> durationSeconds;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const VoiceLibraryTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.previewAudioPath = const Value.absent(),
    this.referenceAudioPath = const Value.absent(),
    this.referenceTranscript = const Value.absent(),
    this.preferredEngineId = const Value.absent(),
    this.preferredEngineVersion = const Value.absent(),
    this.gender = const Value.absent(),
    this.ageGroup = const Value.absent(),
    this.language = const Value.absent(),
    this.accent = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VoiceLibraryTableCompanion.insert({
    required String id,
    required String name,
    this.previewAudioPath = const Value.absent(),
    this.referenceAudioPath = const Value.absent(),
    required String referenceTranscript,
    this.preferredEngineId = const Value.absent(),
    this.preferredEngineVersion = const Value.absent(),
    this.gender = const Value.absent(),
    this.ageGroup = const Value.absent(),
    this.language = const Value.absent(),
    this.accent = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       referenceTranscript = Value(referenceTranscript),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<VoiceLibraryTableData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? previewAudioPath,
    Expression<String>? referenceAudioPath,
    Expression<String>? referenceTranscript,
    Expression<String>? preferredEngineId,
    Expression<String>? preferredEngineVersion,
    Expression<String>? gender,
    Expression<String>? ageGroup,
    Expression<String>? language,
    Expression<String>? accent,
    Expression<String>? tagsJson,
    Expression<double>? durationSeconds,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (previewAudioPath != null) 'preview_audio_path': previewAudioPath,
      if (referenceAudioPath != null)
        'reference_audio_path': referenceAudioPath,
      if (referenceTranscript != null)
        'reference_transcript': referenceTranscript,
      if (preferredEngineId != null) 'preferred_engine_id': preferredEngineId,
      if (preferredEngineVersion != null)
        'preferred_engine_version': preferredEngineVersion,
      if (gender != null) 'gender': gender,
      if (ageGroup != null) 'age_group': ageGroup,
      if (language != null) 'language': language,
      if (accent != null) 'accent': accent,
      if (tagsJson != null) 'tags_json': tagsJson,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VoiceLibraryTableCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? previewAudioPath,
    Value<String?>? referenceAudioPath,
    Value<String>? referenceTranscript,
    Value<String>? preferredEngineId,
    Value<String>? preferredEngineVersion,
    Value<String?>? gender,
    Value<String?>? ageGroup,
    Value<String?>? language,
    Value<String?>? accent,
    Value<String>? tagsJson,
    Value<double?>? durationSeconds,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return VoiceLibraryTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      previewAudioPath: previewAudioPath ?? this.previewAudioPath,
      referenceAudioPath: referenceAudioPath ?? this.referenceAudioPath,
      referenceTranscript: referenceTranscript ?? this.referenceTranscript,
      preferredEngineId: preferredEngineId ?? this.preferredEngineId,
      preferredEngineVersion:
          preferredEngineVersion ?? this.preferredEngineVersion,
      gender: gender ?? this.gender,
      ageGroup: ageGroup ?? this.ageGroup,
      language: language ?? this.language,
      accent: accent ?? this.accent,
      tagsJson: tagsJson ?? this.tagsJson,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (previewAudioPath.present) {
      map['preview_audio_path'] = Variable<String>(previewAudioPath.value);
    }
    if (referenceAudioPath.present) {
      map['reference_audio_path'] = Variable<String>(referenceAudioPath.value);
    }
    if (referenceTranscript.present) {
      map['reference_transcript'] = Variable<String>(referenceTranscript.value);
    }
    if (preferredEngineId.present) {
      map['preferred_engine_id'] = Variable<String>(preferredEngineId.value);
    }
    if (preferredEngineVersion.present) {
      map['preferred_engine_version'] = Variable<String>(
        preferredEngineVersion.value,
      );
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (ageGroup.present) {
      map['age_group'] = Variable<String>(ageGroup.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (accent.present) {
      map['accent'] = Variable<String>(accent.value);
    }
    if (tagsJson.present) {
      map['tags_json'] = Variable<String>(tagsJson.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<double>(durationSeconds.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VoiceLibraryTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('previewAudioPath: $previewAudioPath, ')
          ..write('referenceAudioPath: $referenceAudioPath, ')
          ..write('referenceTranscript: $referenceTranscript, ')
          ..write('preferredEngineId: $preferredEngineId, ')
          ..write('preferredEngineVersion: $preferredEngineVersion, ')
          ..write('gender: $gender, ')
          ..write('ageGroup: $ageGroup, ')
          ..write('language: $language, ')
          ..write('accent: $accent, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CharactersTableTable extends CharactersTable
    with TableInfo<$CharactersTableTable, CharactersTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CharactersTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 255,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personalityMeta = const VerificationMeta(
    'personality',
  );
  @override
  late final GeneratedColumn<String> personality = GeneratedColumn<String>(
    'personality',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scenarioMeta = const VerificationMeta(
    'scenario',
  );
  @override
  late final GeneratedColumn<String> scenario = GeneratedColumn<String>(
    'scenario',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _greetingsJsonMeta = const VerificationMeta(
    'greetingsJson',
  );
  @override
  late final GeneratedColumn<String> greetingsJson = GeneratedColumn<String>(
    'greetings_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exampleMessagesMeta = const VerificationMeta(
    'exampleMessages',
  );
  @override
  late final GeneratedColumn<String> exampleMessages = GeneratedColumn<String>(
    'example_messages',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creatorNotesMeta = const VerificationMeta(
    'creatorNotes',
  );
  @override
  late final GeneratedColumn<String> creatorNotes = GeneratedColumn<String>(
    'creator_notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _systemPromptMeta = const VerificationMeta(
    'systemPrompt',
  );
  @override
  late final GeneratedColumn<String> systemPrompt = GeneratedColumn<String>(
    'system_prompt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tagsJsonMeta = const VerificationMeta(
    'tagsJson',
  );
  @override
  late final GeneratedColumn<String> tagsJson = GeneratedColumn<String>(
    'tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avatarMeta = const VerificationMeta('avatar');
  @override
  late final GeneratedColumn<Uint8List> avatar = GeneratedColumn<Uint8List>(
    'avatar',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _enableOnlineImagesMeta =
      const VerificationMeta('enableOnlineImages');
  @override
  late final GeneratedColumn<bool> enableOnlineImages = GeneratedColumn<bool>(
    'enable_online_images',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enable_online_images" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _universeMeta = const VerificationMeta(
    'universe',
  );
  @override
  late final GeneratedColumn<String> universe = GeneratedColumn<String>(
    'universe',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _mediaTypeMeta = const VerificationMeta(
    'mediaType',
  );
  @override
  late final GeneratedColumn<String> mediaType = GeneratedColumn<String>(
    'media_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Other'),
  );
  static const VerificationMeta _fandomWikiMeta = const VerificationMeta(
    'fandomWiki',
  );
  @override
  late final GeneratedColumn<String> fandomWiki = GeneratedColumn<String>(
    'fandom_wiki',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _voiceIdMeta = const VerificationMeta(
    'voiceId',
  );
  @override
  late final GeneratedColumn<String> voiceId = GeneratedColumn<String>(
    'voice_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES voice_library_table (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _voicePlaybackSettingsJsonMeta =
      const VerificationMeta('voicePlaybackSettingsJson');
  @override
  late final GeneratedColumn<String> voicePlaybackSettingsJson =
      GeneratedColumn<String>(
        'voice_playback_settings_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _postHistoryInstructionsMeta =
      const VerificationMeta('postHistoryInstructions');
  @override
  late final GeneratedColumn<String> postHistoryInstructions =
      GeneratedColumn<String>(
        'post_history_instructions',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _depthPromptMeta = const VerificationMeta(
    'depthPrompt',
  );
  @override
  late final GeneratedColumn<String> depthPrompt = GeneratedColumn<String>(
    'depth_prompt',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _depthPromptDepthMeta = const VerificationMeta(
    'depthPromptDepth',
  );
  @override
  late final GeneratedColumn<int> depthPromptDepth = GeneratedColumn<int>(
    'depth_prompt_depth',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    personality,
    scenario,
    greetingsJson,
    exampleMessages,
    creatorNotes,
    systemPrompt,
    tagsJson,
    avatar,
    enableOnlineImages,
    universe,
    mediaType,
    fandomWiki,
    voiceId,
    voicePlaybackSettingsJson,
    postHistoryInstructions,
    depthPrompt,
    depthPromptDepth,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'characters_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<CharactersTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('personality')) {
      context.handle(
        _personalityMeta,
        personality.isAcceptableOrUnknown(
          data['personality']!,
          _personalityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_personalityMeta);
    }
    if (data.containsKey('scenario')) {
      context.handle(
        _scenarioMeta,
        scenario.isAcceptableOrUnknown(data['scenario']!, _scenarioMeta),
      );
    } else if (isInserting) {
      context.missing(_scenarioMeta);
    }
    if (data.containsKey('greetings_json')) {
      context.handle(
        _greetingsJsonMeta,
        greetingsJson.isAcceptableOrUnknown(
          data['greetings_json']!,
          _greetingsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_greetingsJsonMeta);
    }
    if (data.containsKey('example_messages')) {
      context.handle(
        _exampleMessagesMeta,
        exampleMessages.isAcceptableOrUnknown(
          data['example_messages']!,
          _exampleMessagesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_exampleMessagesMeta);
    }
    if (data.containsKey('creator_notes')) {
      context.handle(
        _creatorNotesMeta,
        creatorNotes.isAcceptableOrUnknown(
          data['creator_notes']!,
          _creatorNotesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_creatorNotesMeta);
    }
    if (data.containsKey('system_prompt')) {
      context.handle(
        _systemPromptMeta,
        systemPrompt.isAcceptableOrUnknown(
          data['system_prompt']!,
          _systemPromptMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_systemPromptMeta);
    }
    if (data.containsKey('tags_json')) {
      context.handle(
        _tagsJsonMeta,
        tagsJson.isAcceptableOrUnknown(data['tags_json']!, _tagsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_tagsJsonMeta);
    }
    if (data.containsKey('avatar')) {
      context.handle(
        _avatarMeta,
        avatar.isAcceptableOrUnknown(data['avatar']!, _avatarMeta),
      );
    }
    if (data.containsKey('enable_online_images')) {
      context.handle(
        _enableOnlineImagesMeta,
        enableOnlineImages.isAcceptableOrUnknown(
          data['enable_online_images']!,
          _enableOnlineImagesMeta,
        ),
      );
    }
    if (data.containsKey('universe')) {
      context.handle(
        _universeMeta,
        universe.isAcceptableOrUnknown(data['universe']!, _universeMeta),
      );
    }
    if (data.containsKey('media_type')) {
      context.handle(
        _mediaTypeMeta,
        mediaType.isAcceptableOrUnknown(data['media_type']!, _mediaTypeMeta),
      );
    }
    if (data.containsKey('fandom_wiki')) {
      context.handle(
        _fandomWikiMeta,
        fandomWiki.isAcceptableOrUnknown(data['fandom_wiki']!, _fandomWikiMeta),
      );
    }
    if (data.containsKey('voice_id')) {
      context.handle(
        _voiceIdMeta,
        voiceId.isAcceptableOrUnknown(data['voice_id']!, _voiceIdMeta),
      );
    }
    if (data.containsKey('voice_playback_settings_json')) {
      context.handle(
        _voicePlaybackSettingsJsonMeta,
        voicePlaybackSettingsJson.isAcceptableOrUnknown(
          data['voice_playback_settings_json']!,
          _voicePlaybackSettingsJsonMeta,
        ),
      );
    }
    if (data.containsKey('post_history_instructions')) {
      context.handle(
        _postHistoryInstructionsMeta,
        postHistoryInstructions.isAcceptableOrUnknown(
          data['post_history_instructions']!,
          _postHistoryInstructionsMeta,
        ),
      );
    }
    if (data.containsKey('depth_prompt')) {
      context.handle(
        _depthPromptMeta,
        depthPrompt.isAcceptableOrUnknown(
          data['depth_prompt']!,
          _depthPromptMeta,
        ),
      );
    }
    if (data.containsKey('depth_prompt_depth')) {
      context.handle(
        _depthPromptDepthMeta,
        depthPromptDepth.isAcceptableOrUnknown(
          data['depth_prompt_depth']!,
          _depthPromptDepthMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CharactersTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CharactersTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      personality: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}personality'],
      )!,
      scenario: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scenario'],
      )!,
      greetingsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}greetings_json'],
      )!,
      exampleMessages: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_messages'],
      )!,
      creatorNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}creator_notes'],
      )!,
      systemPrompt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}system_prompt'],
      )!,
      tagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags_json'],
      )!,
      avatar: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}avatar'],
      ),
      enableOnlineImages: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enable_online_images'],
      )!,
      universe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}universe'],
      )!,
      mediaType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_type'],
      )!,
      fandomWiki: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fandom_wiki'],
      ),
      voiceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}voice_id'],
      ),
      voicePlaybackSettingsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}voice_playback_settings_json'],
      ),
      postHistoryInstructions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}post_history_instructions'],
      ),
      depthPrompt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}depth_prompt'],
      ),
      depthPromptDepth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}depth_prompt_depth'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CharactersTableTable createAlias(String alias) {
    return $CharactersTableTable(attachedDatabase, alias);
  }
}

class CharactersTableData extends DataClass
    implements Insertable<CharactersTableData> {
  final String id;
  final String name;
  final String description;
  final String personality;
  final String scenario;
  final String greetingsJson;
  final String exampleMessages;
  final String creatorNotes;
  final String systemPrompt;
  final String tagsJson;
  final Uint8List? avatar;
  final bool enableOnlineImages;
  final String universe;
  final String mediaType;
  final String? fandomWiki;
  final String? voiceId;
  final String? voicePlaybackSettingsJson;
  final String? postHistoryInstructions;
  final String? depthPrompt;
  final int? depthPromptDepth;
  final DateTime createdAt;
  final DateTime updatedAt;
  const CharactersTableData({
    required this.id,
    required this.name,
    required this.description,
    required this.personality,
    required this.scenario,
    required this.greetingsJson,
    required this.exampleMessages,
    required this.creatorNotes,
    required this.systemPrompt,
    required this.tagsJson,
    this.avatar,
    required this.enableOnlineImages,
    required this.universe,
    required this.mediaType,
    this.fandomWiki,
    this.voiceId,
    this.voicePlaybackSettingsJson,
    this.postHistoryInstructions,
    this.depthPrompt,
    this.depthPromptDepth,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['personality'] = Variable<String>(personality);
    map['scenario'] = Variable<String>(scenario);
    map['greetings_json'] = Variable<String>(greetingsJson);
    map['example_messages'] = Variable<String>(exampleMessages);
    map['creator_notes'] = Variable<String>(creatorNotes);
    map['system_prompt'] = Variable<String>(systemPrompt);
    map['tags_json'] = Variable<String>(tagsJson);
    if (!nullToAbsent || avatar != null) {
      map['avatar'] = Variable<Uint8List>(avatar);
    }
    map['enable_online_images'] = Variable<bool>(enableOnlineImages);
    map['universe'] = Variable<String>(universe);
    map['media_type'] = Variable<String>(mediaType);
    if (!nullToAbsent || fandomWiki != null) {
      map['fandom_wiki'] = Variable<String>(fandomWiki);
    }
    if (!nullToAbsent || voiceId != null) {
      map['voice_id'] = Variable<String>(voiceId);
    }
    if (!nullToAbsent || voicePlaybackSettingsJson != null) {
      map['voice_playback_settings_json'] = Variable<String>(
        voicePlaybackSettingsJson,
      );
    }
    if (!nullToAbsent || postHistoryInstructions != null) {
      map['post_history_instructions'] = Variable<String>(
        postHistoryInstructions,
      );
    }
    if (!nullToAbsent || depthPrompt != null) {
      map['depth_prompt'] = Variable<String>(depthPrompt);
    }
    if (!nullToAbsent || depthPromptDepth != null) {
      map['depth_prompt_depth'] = Variable<int>(depthPromptDepth);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CharactersTableCompanion toCompanion(bool nullToAbsent) {
    return CharactersTableCompanion(
      id: Value(id),
      name: Value(name),
      description: Value(description),
      personality: Value(personality),
      scenario: Value(scenario),
      greetingsJson: Value(greetingsJson),
      exampleMessages: Value(exampleMessages),
      creatorNotes: Value(creatorNotes),
      systemPrompt: Value(systemPrompt),
      tagsJson: Value(tagsJson),
      avatar: avatar == null && nullToAbsent
          ? const Value.absent()
          : Value(avatar),
      enableOnlineImages: Value(enableOnlineImages),
      universe: Value(universe),
      mediaType: Value(mediaType),
      fandomWiki: fandomWiki == null && nullToAbsent
          ? const Value.absent()
          : Value(fandomWiki),
      voiceId: voiceId == null && nullToAbsent
          ? const Value.absent()
          : Value(voiceId),
      voicePlaybackSettingsJson:
          voicePlaybackSettingsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(voicePlaybackSettingsJson),
      postHistoryInstructions: postHistoryInstructions == null && nullToAbsent
          ? const Value.absent()
          : Value(postHistoryInstructions),
      depthPrompt: depthPrompt == null && nullToAbsent
          ? const Value.absent()
          : Value(depthPrompt),
      depthPromptDepth: depthPromptDepth == null && nullToAbsent
          ? const Value.absent()
          : Value(depthPromptDepth),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CharactersTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CharactersTableData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      personality: serializer.fromJson<String>(json['personality']),
      scenario: serializer.fromJson<String>(json['scenario']),
      greetingsJson: serializer.fromJson<String>(json['greetingsJson']),
      exampleMessages: serializer.fromJson<String>(json['exampleMessages']),
      creatorNotes: serializer.fromJson<String>(json['creatorNotes']),
      systemPrompt: serializer.fromJson<String>(json['systemPrompt']),
      tagsJson: serializer.fromJson<String>(json['tagsJson']),
      avatar: serializer.fromJson<Uint8List?>(json['avatar']),
      enableOnlineImages: serializer.fromJson<bool>(json['enableOnlineImages']),
      universe: serializer.fromJson<String>(json['universe']),
      mediaType: serializer.fromJson<String>(json['mediaType']),
      fandomWiki: serializer.fromJson<String?>(json['fandomWiki']),
      voiceId: serializer.fromJson<String?>(json['voiceId']),
      voicePlaybackSettingsJson: serializer.fromJson<String?>(
        json['voicePlaybackSettingsJson'],
      ),
      postHistoryInstructions: serializer.fromJson<String?>(
        json['postHistoryInstructions'],
      ),
      depthPrompt: serializer.fromJson<String?>(json['depthPrompt']),
      depthPromptDepth: serializer.fromJson<int?>(json['depthPromptDepth']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'personality': serializer.toJson<String>(personality),
      'scenario': serializer.toJson<String>(scenario),
      'greetingsJson': serializer.toJson<String>(greetingsJson),
      'exampleMessages': serializer.toJson<String>(exampleMessages),
      'creatorNotes': serializer.toJson<String>(creatorNotes),
      'systemPrompt': serializer.toJson<String>(systemPrompt),
      'tagsJson': serializer.toJson<String>(tagsJson),
      'avatar': serializer.toJson<Uint8List?>(avatar),
      'enableOnlineImages': serializer.toJson<bool>(enableOnlineImages),
      'universe': serializer.toJson<String>(universe),
      'mediaType': serializer.toJson<String>(mediaType),
      'fandomWiki': serializer.toJson<String?>(fandomWiki),
      'voiceId': serializer.toJson<String?>(voiceId),
      'voicePlaybackSettingsJson': serializer.toJson<String?>(
        voicePlaybackSettingsJson,
      ),
      'postHistoryInstructions': serializer.toJson<String?>(
        postHistoryInstructions,
      ),
      'depthPrompt': serializer.toJson<String?>(depthPrompt),
      'depthPromptDepth': serializer.toJson<int?>(depthPromptDepth),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CharactersTableData copyWith({
    String? id,
    String? name,
    String? description,
    String? personality,
    String? scenario,
    String? greetingsJson,
    String? exampleMessages,
    String? creatorNotes,
    String? systemPrompt,
    String? tagsJson,
    Value<Uint8List?> avatar = const Value.absent(),
    bool? enableOnlineImages,
    String? universe,
    String? mediaType,
    Value<String?> fandomWiki = const Value.absent(),
    Value<String?> voiceId = const Value.absent(),
    Value<String?> voicePlaybackSettingsJson = const Value.absent(),
    Value<String?> postHistoryInstructions = const Value.absent(),
    Value<String?> depthPrompt = const Value.absent(),
    Value<int?> depthPromptDepth = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => CharactersTableData(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    personality: personality ?? this.personality,
    scenario: scenario ?? this.scenario,
    greetingsJson: greetingsJson ?? this.greetingsJson,
    exampleMessages: exampleMessages ?? this.exampleMessages,
    creatorNotes: creatorNotes ?? this.creatorNotes,
    systemPrompt: systemPrompt ?? this.systemPrompt,
    tagsJson: tagsJson ?? this.tagsJson,
    avatar: avatar.present ? avatar.value : this.avatar,
    enableOnlineImages: enableOnlineImages ?? this.enableOnlineImages,
    universe: universe ?? this.universe,
    mediaType: mediaType ?? this.mediaType,
    fandomWiki: fandomWiki.present ? fandomWiki.value : this.fandomWiki,
    voiceId: voiceId.present ? voiceId.value : this.voiceId,
    voicePlaybackSettingsJson: voicePlaybackSettingsJson.present
        ? voicePlaybackSettingsJson.value
        : this.voicePlaybackSettingsJson,
    postHistoryInstructions: postHistoryInstructions.present
        ? postHistoryInstructions.value
        : this.postHistoryInstructions,
    depthPrompt: depthPrompt.present ? depthPrompt.value : this.depthPrompt,
    depthPromptDepth: depthPromptDepth.present
        ? depthPromptDepth.value
        : this.depthPromptDepth,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CharactersTableData copyWithCompanion(CharactersTableCompanion data) {
    return CharactersTableData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      personality: data.personality.present
          ? data.personality.value
          : this.personality,
      scenario: data.scenario.present ? data.scenario.value : this.scenario,
      greetingsJson: data.greetingsJson.present
          ? data.greetingsJson.value
          : this.greetingsJson,
      exampleMessages: data.exampleMessages.present
          ? data.exampleMessages.value
          : this.exampleMessages,
      creatorNotes: data.creatorNotes.present
          ? data.creatorNotes.value
          : this.creatorNotes,
      systemPrompt: data.systemPrompt.present
          ? data.systemPrompt.value
          : this.systemPrompt,
      tagsJson: data.tagsJson.present ? data.tagsJson.value : this.tagsJson,
      avatar: data.avatar.present ? data.avatar.value : this.avatar,
      enableOnlineImages: data.enableOnlineImages.present
          ? data.enableOnlineImages.value
          : this.enableOnlineImages,
      universe: data.universe.present ? data.universe.value : this.universe,
      mediaType: data.mediaType.present ? data.mediaType.value : this.mediaType,
      fandomWiki: data.fandomWiki.present
          ? data.fandomWiki.value
          : this.fandomWiki,
      voiceId: data.voiceId.present ? data.voiceId.value : this.voiceId,
      voicePlaybackSettingsJson: data.voicePlaybackSettingsJson.present
          ? data.voicePlaybackSettingsJson.value
          : this.voicePlaybackSettingsJson,
      postHistoryInstructions: data.postHistoryInstructions.present
          ? data.postHistoryInstructions.value
          : this.postHistoryInstructions,
      depthPrompt: data.depthPrompt.present
          ? data.depthPrompt.value
          : this.depthPrompt,
      depthPromptDepth: data.depthPromptDepth.present
          ? data.depthPromptDepth.value
          : this.depthPromptDepth,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CharactersTableData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('personality: $personality, ')
          ..write('scenario: $scenario, ')
          ..write('greetingsJson: $greetingsJson, ')
          ..write('exampleMessages: $exampleMessages, ')
          ..write('creatorNotes: $creatorNotes, ')
          ..write('systemPrompt: $systemPrompt, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('avatar: $avatar, ')
          ..write('enableOnlineImages: $enableOnlineImages, ')
          ..write('universe: $universe, ')
          ..write('mediaType: $mediaType, ')
          ..write('fandomWiki: $fandomWiki, ')
          ..write('voiceId: $voiceId, ')
          ..write('voicePlaybackSettingsJson: $voicePlaybackSettingsJson, ')
          ..write('postHistoryInstructions: $postHistoryInstructions, ')
          ..write('depthPrompt: $depthPrompt, ')
          ..write('depthPromptDepth: $depthPromptDepth, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    name,
    description,
    personality,
    scenario,
    greetingsJson,
    exampleMessages,
    creatorNotes,
    systemPrompt,
    tagsJson,
    $driftBlobEquality.hash(avatar),
    enableOnlineImages,
    universe,
    mediaType,
    fandomWiki,
    voiceId,
    voicePlaybackSettingsJson,
    postHistoryInstructions,
    depthPrompt,
    depthPromptDepth,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CharactersTableData &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.personality == this.personality &&
          other.scenario == this.scenario &&
          other.greetingsJson == this.greetingsJson &&
          other.exampleMessages == this.exampleMessages &&
          other.creatorNotes == this.creatorNotes &&
          other.systemPrompt == this.systemPrompt &&
          other.tagsJson == this.tagsJson &&
          $driftBlobEquality.equals(other.avatar, this.avatar) &&
          other.enableOnlineImages == this.enableOnlineImages &&
          other.universe == this.universe &&
          other.mediaType == this.mediaType &&
          other.fandomWiki == this.fandomWiki &&
          other.voiceId == this.voiceId &&
          other.voicePlaybackSettingsJson == this.voicePlaybackSettingsJson &&
          other.postHistoryInstructions == this.postHistoryInstructions &&
          other.depthPrompt == this.depthPrompt &&
          other.depthPromptDepth == this.depthPromptDepth &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CharactersTableCompanion extends UpdateCompanion<CharactersTableData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> description;
  final Value<String> personality;
  final Value<String> scenario;
  final Value<String> greetingsJson;
  final Value<String> exampleMessages;
  final Value<String> creatorNotes;
  final Value<String> systemPrompt;
  final Value<String> tagsJson;
  final Value<Uint8List?> avatar;
  final Value<bool> enableOnlineImages;
  final Value<String> universe;
  final Value<String> mediaType;
  final Value<String?> fandomWiki;
  final Value<String?> voiceId;
  final Value<String?> voicePlaybackSettingsJson;
  final Value<String?> postHistoryInstructions;
  final Value<String?> depthPrompt;
  final Value<int?> depthPromptDepth;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CharactersTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.personality = const Value.absent(),
    this.scenario = const Value.absent(),
    this.greetingsJson = const Value.absent(),
    this.exampleMessages = const Value.absent(),
    this.creatorNotes = const Value.absent(),
    this.systemPrompt = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.avatar = const Value.absent(),
    this.enableOnlineImages = const Value.absent(),
    this.universe = const Value.absent(),
    this.mediaType = const Value.absent(),
    this.fandomWiki = const Value.absent(),
    this.voiceId = const Value.absent(),
    this.voicePlaybackSettingsJson = const Value.absent(),
    this.postHistoryInstructions = const Value.absent(),
    this.depthPrompt = const Value.absent(),
    this.depthPromptDepth = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CharactersTableCompanion.insert({
    required String id,
    required String name,
    required String description,
    required String personality,
    required String scenario,
    required String greetingsJson,
    required String exampleMessages,
    required String creatorNotes,
    required String systemPrompt,
    required String tagsJson,
    this.avatar = const Value.absent(),
    this.enableOnlineImages = const Value.absent(),
    this.universe = const Value.absent(),
    this.mediaType = const Value.absent(),
    this.fandomWiki = const Value.absent(),
    this.voiceId = const Value.absent(),
    this.voicePlaybackSettingsJson = const Value.absent(),
    this.postHistoryInstructions = const Value.absent(),
    this.depthPrompt = const Value.absent(),
    this.depthPromptDepth = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       description = Value(description),
       personality = Value(personality),
       scenario = Value(scenario),
       greetingsJson = Value(greetingsJson),
       exampleMessages = Value(exampleMessages),
       creatorNotes = Value(creatorNotes),
       systemPrompt = Value(systemPrompt),
       tagsJson = Value(tagsJson),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CharactersTableData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? personality,
    Expression<String>? scenario,
    Expression<String>? greetingsJson,
    Expression<String>? exampleMessages,
    Expression<String>? creatorNotes,
    Expression<String>? systemPrompt,
    Expression<String>? tagsJson,
    Expression<Uint8List>? avatar,
    Expression<bool>? enableOnlineImages,
    Expression<String>? universe,
    Expression<String>? mediaType,
    Expression<String>? fandomWiki,
    Expression<String>? voiceId,
    Expression<String>? voicePlaybackSettingsJson,
    Expression<String>? postHistoryInstructions,
    Expression<String>? depthPrompt,
    Expression<int>? depthPromptDepth,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (personality != null) 'personality': personality,
      if (scenario != null) 'scenario': scenario,
      if (greetingsJson != null) 'greetings_json': greetingsJson,
      if (exampleMessages != null) 'example_messages': exampleMessages,
      if (creatorNotes != null) 'creator_notes': creatorNotes,
      if (systemPrompt != null) 'system_prompt': systemPrompt,
      if (tagsJson != null) 'tags_json': tagsJson,
      if (avatar != null) 'avatar': avatar,
      if (enableOnlineImages != null)
        'enable_online_images': enableOnlineImages,
      if (universe != null) 'universe': universe,
      if (mediaType != null) 'media_type': mediaType,
      if (fandomWiki != null) 'fandom_wiki': fandomWiki,
      if (voiceId != null) 'voice_id': voiceId,
      if (voicePlaybackSettingsJson != null)
        'voice_playback_settings_json': voicePlaybackSettingsJson,
      if (postHistoryInstructions != null)
        'post_history_instructions': postHistoryInstructions,
      if (depthPrompt != null) 'depth_prompt': depthPrompt,
      if (depthPromptDepth != null) 'depth_prompt_depth': depthPromptDepth,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CharactersTableCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? description,
    Value<String>? personality,
    Value<String>? scenario,
    Value<String>? greetingsJson,
    Value<String>? exampleMessages,
    Value<String>? creatorNotes,
    Value<String>? systemPrompt,
    Value<String>? tagsJson,
    Value<Uint8List?>? avatar,
    Value<bool>? enableOnlineImages,
    Value<String>? universe,
    Value<String>? mediaType,
    Value<String?>? fandomWiki,
    Value<String?>? voiceId,
    Value<String?>? voicePlaybackSettingsJson,
    Value<String?>? postHistoryInstructions,
    Value<String?>? depthPrompt,
    Value<int?>? depthPromptDepth,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CharactersTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      personality: personality ?? this.personality,
      scenario: scenario ?? this.scenario,
      greetingsJson: greetingsJson ?? this.greetingsJson,
      exampleMessages: exampleMessages ?? this.exampleMessages,
      creatorNotes: creatorNotes ?? this.creatorNotes,
      systemPrompt: systemPrompt ?? this.systemPrompt,
      tagsJson: tagsJson ?? this.tagsJson,
      avatar: avatar ?? this.avatar,
      enableOnlineImages: enableOnlineImages ?? this.enableOnlineImages,
      universe: universe ?? this.universe,
      mediaType: mediaType ?? this.mediaType,
      fandomWiki: fandomWiki ?? this.fandomWiki,
      voiceId: voiceId ?? this.voiceId,
      voicePlaybackSettingsJson:
          voicePlaybackSettingsJson ?? this.voicePlaybackSettingsJson,
      postHistoryInstructions:
          postHistoryInstructions ?? this.postHistoryInstructions,
      depthPrompt: depthPrompt ?? this.depthPrompt,
      depthPromptDepth: depthPromptDepth ?? this.depthPromptDepth,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (personality.present) {
      map['personality'] = Variable<String>(personality.value);
    }
    if (scenario.present) {
      map['scenario'] = Variable<String>(scenario.value);
    }
    if (greetingsJson.present) {
      map['greetings_json'] = Variable<String>(greetingsJson.value);
    }
    if (exampleMessages.present) {
      map['example_messages'] = Variable<String>(exampleMessages.value);
    }
    if (creatorNotes.present) {
      map['creator_notes'] = Variable<String>(creatorNotes.value);
    }
    if (systemPrompt.present) {
      map['system_prompt'] = Variable<String>(systemPrompt.value);
    }
    if (tagsJson.present) {
      map['tags_json'] = Variable<String>(tagsJson.value);
    }
    if (avatar.present) {
      map['avatar'] = Variable<Uint8List>(avatar.value);
    }
    if (enableOnlineImages.present) {
      map['enable_online_images'] = Variable<bool>(enableOnlineImages.value);
    }
    if (universe.present) {
      map['universe'] = Variable<String>(universe.value);
    }
    if (mediaType.present) {
      map['media_type'] = Variable<String>(mediaType.value);
    }
    if (fandomWiki.present) {
      map['fandom_wiki'] = Variable<String>(fandomWiki.value);
    }
    if (voiceId.present) {
      map['voice_id'] = Variable<String>(voiceId.value);
    }
    if (voicePlaybackSettingsJson.present) {
      map['voice_playback_settings_json'] = Variable<String>(
        voicePlaybackSettingsJson.value,
      );
    }
    if (postHistoryInstructions.present) {
      map['post_history_instructions'] = Variable<String>(
        postHistoryInstructions.value,
      );
    }
    if (depthPrompt.present) {
      map['depth_prompt'] = Variable<String>(depthPrompt.value);
    }
    if (depthPromptDepth.present) {
      map['depth_prompt_depth'] = Variable<int>(depthPromptDepth.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CharactersTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('personality: $personality, ')
          ..write('scenario: $scenario, ')
          ..write('greetingsJson: $greetingsJson, ')
          ..write('exampleMessages: $exampleMessages, ')
          ..write('creatorNotes: $creatorNotes, ')
          ..write('systemPrompt: $systemPrompt, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('avatar: $avatar, ')
          ..write('enableOnlineImages: $enableOnlineImages, ')
          ..write('universe: $universe, ')
          ..write('mediaType: $mediaType, ')
          ..write('fandomWiki: $fandomWiki, ')
          ..write('voiceId: $voiceId, ')
          ..write('voicePlaybackSettingsJson: $voicePlaybackSettingsJson, ')
          ..write('postHistoryInstructions: $postHistoryInstructions, ')
          ..write('depthPrompt: $depthPrompt, ')
          ..write('depthPromptDepth: $depthPromptDepth, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChatsTableTable extends ChatsTable
    with TableInfo<$ChatsTableTable, ChatsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChatsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _characterIdMeta = const VerificationMeta(
    'characterId',
  );
  @override
  late final GeneratedColumn<String> characterId = GeneratedColumn<String>(
    'character_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES characters_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 255,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userNameMeta = const VerificationMeta(
    'userName',
  );
  @override
  late final GeneratedColumn<String> userName = GeneratedColumn<String>(
    'user_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('User'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    characterId,
    title,
    userName,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chats_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChatsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('character_id')) {
      context.handle(
        _characterIdMeta,
        characterId.isAcceptableOrUnknown(
          data['character_id']!,
          _characterIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_characterIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('user_name')) {
      context.handle(
        _userNameMeta,
        userName.isAcceptableOrUnknown(data['user_name']!, _userNameMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChatsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChatsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      characterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}character_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      userName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ChatsTableTable createAlias(String alias) {
    return $ChatsTableTable(attachedDatabase, alias);
  }
}

class ChatsTableData extends DataClass implements Insertable<ChatsTableData> {
  final String id;
  final String characterId;
  final String title;
  final String userName;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ChatsTableData({
    required this.id,
    required this.characterId,
    required this.title,
    required this.userName,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['character_id'] = Variable<String>(characterId);
    map['title'] = Variable<String>(title);
    map['user_name'] = Variable<String>(userName);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ChatsTableCompanion toCompanion(bool nullToAbsent) {
    return ChatsTableCompanion(
      id: Value(id),
      characterId: Value(characterId),
      title: Value(title),
      userName: Value(userName),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ChatsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChatsTableData(
      id: serializer.fromJson<String>(json['id']),
      characterId: serializer.fromJson<String>(json['characterId']),
      title: serializer.fromJson<String>(json['title']),
      userName: serializer.fromJson<String>(json['userName']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'characterId': serializer.toJson<String>(characterId),
      'title': serializer.toJson<String>(title),
      'userName': serializer.toJson<String>(userName),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ChatsTableData copyWith({
    String? id,
    String? characterId,
    String? title,
    String? userName,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ChatsTableData(
    id: id ?? this.id,
    characterId: characterId ?? this.characterId,
    title: title ?? this.title,
    userName: userName ?? this.userName,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ChatsTableData copyWithCompanion(ChatsTableCompanion data) {
    return ChatsTableData(
      id: data.id.present ? data.id.value : this.id,
      characterId: data.characterId.present
          ? data.characterId.value
          : this.characterId,
      title: data.title.present ? data.title.value : this.title,
      userName: data.userName.present ? data.userName.value : this.userName,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChatsTableData(')
          ..write('id: $id, ')
          ..write('characterId: $characterId, ')
          ..write('title: $title, ')
          ..write('userName: $userName, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, characterId, title, userName, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChatsTableData &&
          other.id == this.id &&
          other.characterId == this.characterId &&
          other.title == this.title &&
          other.userName == this.userName &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ChatsTableCompanion extends UpdateCompanion<ChatsTableData> {
  final Value<String> id;
  final Value<String> characterId;
  final Value<String> title;
  final Value<String> userName;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ChatsTableCompanion({
    this.id = const Value.absent(),
    this.characterId = const Value.absent(),
    this.title = const Value.absent(),
    this.userName = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChatsTableCompanion.insert({
    required String id,
    required String characterId,
    required String title,
    this.userName = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       characterId = Value(characterId),
       title = Value(title),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ChatsTableData> custom({
    Expression<String>? id,
    Expression<String>? characterId,
    Expression<String>? title,
    Expression<String>? userName,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (characterId != null) 'character_id': characterId,
      if (title != null) 'title': title,
      if (userName != null) 'user_name': userName,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChatsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? characterId,
    Value<String>? title,
    Value<String>? userName,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ChatsTableCompanion(
      id: id ?? this.id,
      characterId: characterId ?? this.characterId,
      title: title ?? this.title,
      userName: userName ?? this.userName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (characterId.present) {
      map['character_id'] = Variable<String>(characterId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (userName.present) {
      map['user_name'] = Variable<String>(userName.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChatsTableCompanion(')
          ..write('id: $id, ')
          ..write('characterId: $characterId, ')
          ..write('title: $title, ')
          ..write('userName: $userName, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MessagesTableTable extends MessagesTable
    with TableInfo<$MessagesTableTable, MessagesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MessagesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chatIdMeta = const VerificationMeta('chatId');
  @override
  late final GeneratedColumn<String> chatId = GeneratedColumn<String>(
    'chat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES chats_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tokenCountMeta = const VerificationMeta(
    'tokenCount',
  );
  @override
  late final GeneratedColumn<int> tokenCount = GeneratedColumn<int>(
    'token_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isSummaryMeta = const VerificationMeta(
    'isSummary',
  );
  @override
  late final GeneratedColumn<bool> isSummary = GeneratedColumn<bool>(
    'is_summary',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_summary" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _storyKnowledgeProcessedMeta =
      const VerificationMeta('storyKnowledgeProcessed');
  @override
  late final GeneratedColumn<bool> storyKnowledgeProcessed =
      GeneratedColumn<bool>(
        'story_knowledge_processed',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("story_knowledge_processed" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    chatId,
    role,
    content,
    tokenCount,
    isSummary,
    storyKnowledgeProcessed,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'messages_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<MessagesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('chat_id')) {
      context.handle(
        _chatIdMeta,
        chatId.isAcceptableOrUnknown(data['chat_id']!, _chatIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chatIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('token_count')) {
      context.handle(
        _tokenCountMeta,
        tokenCount.isAcceptableOrUnknown(data['token_count']!, _tokenCountMeta),
      );
    } else if (isInserting) {
      context.missing(_tokenCountMeta);
    }
    if (data.containsKey('is_summary')) {
      context.handle(
        _isSummaryMeta,
        isSummary.isAcceptableOrUnknown(data['is_summary']!, _isSummaryMeta),
      );
    }
    if (data.containsKey('story_knowledge_processed')) {
      context.handle(
        _storyKnowledgeProcessedMeta,
        storyKnowledgeProcessed.isAcceptableOrUnknown(
          data['story_knowledge_processed']!,
          _storyKnowledgeProcessedMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MessagesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MessagesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      chatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chat_id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      tokenCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}token_count'],
      )!,
      isSummary: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_summary'],
      )!,
      storyKnowledgeProcessed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}story_knowledge_processed'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MessagesTableTable createAlias(String alias) {
    return $MessagesTableTable(attachedDatabase, alias);
  }
}

class MessagesTableData extends DataClass
    implements Insertable<MessagesTableData> {
  final String id;
  final String chatId;
  final String role;
  final String content;
  final int tokenCount;
  final bool isSummary;
  final bool storyKnowledgeProcessed;
  final DateTime createdAt;
  const MessagesTableData({
    required this.id,
    required this.chatId,
    required this.role,
    required this.content,
    required this.tokenCount,
    required this.isSummary,
    required this.storyKnowledgeProcessed,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['chat_id'] = Variable<String>(chatId);
    map['role'] = Variable<String>(role);
    map['content'] = Variable<String>(content);
    map['token_count'] = Variable<int>(tokenCount);
    map['is_summary'] = Variable<bool>(isSummary);
    map['story_knowledge_processed'] = Variable<bool>(storyKnowledgeProcessed);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MessagesTableCompanion toCompanion(bool nullToAbsent) {
    return MessagesTableCompanion(
      id: Value(id),
      chatId: Value(chatId),
      role: Value(role),
      content: Value(content),
      tokenCount: Value(tokenCount),
      isSummary: Value(isSummary),
      storyKnowledgeProcessed: Value(storyKnowledgeProcessed),
      createdAt: Value(createdAt),
    );
  }

  factory MessagesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MessagesTableData(
      id: serializer.fromJson<String>(json['id']),
      chatId: serializer.fromJson<String>(json['chatId']),
      role: serializer.fromJson<String>(json['role']),
      content: serializer.fromJson<String>(json['content']),
      tokenCount: serializer.fromJson<int>(json['tokenCount']),
      isSummary: serializer.fromJson<bool>(json['isSummary']),
      storyKnowledgeProcessed: serializer.fromJson<bool>(
        json['storyKnowledgeProcessed'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'chatId': serializer.toJson<String>(chatId),
      'role': serializer.toJson<String>(role),
      'content': serializer.toJson<String>(content),
      'tokenCount': serializer.toJson<int>(tokenCount),
      'isSummary': serializer.toJson<bool>(isSummary),
      'storyKnowledgeProcessed': serializer.toJson<bool>(
        storyKnowledgeProcessed,
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  MessagesTableData copyWith({
    String? id,
    String? chatId,
    String? role,
    String? content,
    int? tokenCount,
    bool? isSummary,
    bool? storyKnowledgeProcessed,
    DateTime? createdAt,
  }) => MessagesTableData(
    id: id ?? this.id,
    chatId: chatId ?? this.chatId,
    role: role ?? this.role,
    content: content ?? this.content,
    tokenCount: tokenCount ?? this.tokenCount,
    isSummary: isSummary ?? this.isSummary,
    storyKnowledgeProcessed:
        storyKnowledgeProcessed ?? this.storyKnowledgeProcessed,
    createdAt: createdAt ?? this.createdAt,
  );
  MessagesTableData copyWithCompanion(MessagesTableCompanion data) {
    return MessagesTableData(
      id: data.id.present ? data.id.value : this.id,
      chatId: data.chatId.present ? data.chatId.value : this.chatId,
      role: data.role.present ? data.role.value : this.role,
      content: data.content.present ? data.content.value : this.content,
      tokenCount: data.tokenCount.present
          ? data.tokenCount.value
          : this.tokenCount,
      isSummary: data.isSummary.present ? data.isSummary.value : this.isSummary,
      storyKnowledgeProcessed: data.storyKnowledgeProcessed.present
          ? data.storyKnowledgeProcessed.value
          : this.storyKnowledgeProcessed,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MessagesTableData(')
          ..write('id: $id, ')
          ..write('chatId: $chatId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('tokenCount: $tokenCount, ')
          ..write('isSummary: $isSummary, ')
          ..write('storyKnowledgeProcessed: $storyKnowledgeProcessed, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    chatId,
    role,
    content,
    tokenCount,
    isSummary,
    storyKnowledgeProcessed,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MessagesTableData &&
          other.id == this.id &&
          other.chatId == this.chatId &&
          other.role == this.role &&
          other.content == this.content &&
          other.tokenCount == this.tokenCount &&
          other.isSummary == this.isSummary &&
          other.storyKnowledgeProcessed == this.storyKnowledgeProcessed &&
          other.createdAt == this.createdAt);
}

class MessagesTableCompanion extends UpdateCompanion<MessagesTableData> {
  final Value<String> id;
  final Value<String> chatId;
  final Value<String> role;
  final Value<String> content;
  final Value<int> tokenCount;
  final Value<bool> isSummary;
  final Value<bool> storyKnowledgeProcessed;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const MessagesTableCompanion({
    this.id = const Value.absent(),
    this.chatId = const Value.absent(),
    this.role = const Value.absent(),
    this.content = const Value.absent(),
    this.tokenCount = const Value.absent(),
    this.isSummary = const Value.absent(),
    this.storyKnowledgeProcessed = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MessagesTableCompanion.insert({
    required String id,
    required String chatId,
    required String role,
    required String content,
    required int tokenCount,
    this.isSummary = const Value.absent(),
    this.storyKnowledgeProcessed = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       chatId = Value(chatId),
       role = Value(role),
       content = Value(content),
       tokenCount = Value(tokenCount),
       createdAt = Value(createdAt);
  static Insertable<MessagesTableData> custom({
    Expression<String>? id,
    Expression<String>? chatId,
    Expression<String>? role,
    Expression<String>? content,
    Expression<int>? tokenCount,
    Expression<bool>? isSummary,
    Expression<bool>? storyKnowledgeProcessed,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (chatId != null) 'chat_id': chatId,
      if (role != null) 'role': role,
      if (content != null) 'content': content,
      if (tokenCount != null) 'token_count': tokenCount,
      if (isSummary != null) 'is_summary': isSummary,
      if (storyKnowledgeProcessed != null)
        'story_knowledge_processed': storyKnowledgeProcessed,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MessagesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? chatId,
    Value<String>? role,
    Value<String>? content,
    Value<int>? tokenCount,
    Value<bool>? isSummary,
    Value<bool>? storyKnowledgeProcessed,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return MessagesTableCompanion(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      role: role ?? this.role,
      content: content ?? this.content,
      tokenCount: tokenCount ?? this.tokenCount,
      isSummary: isSummary ?? this.isSummary,
      storyKnowledgeProcessed:
          storyKnowledgeProcessed ?? this.storyKnowledgeProcessed,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (chatId.present) {
      map['chat_id'] = Variable<String>(chatId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (tokenCount.present) {
      map['token_count'] = Variable<int>(tokenCount.value);
    }
    if (isSummary.present) {
      map['is_summary'] = Variable<bool>(isSummary.value);
    }
    if (storyKnowledgeProcessed.present) {
      map['story_knowledge_processed'] = Variable<bool>(
        storyKnowledgeProcessed.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MessagesTableCompanion(')
          ..write('id: $id, ')
          ..write('chatId: $chatId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('tokenCount: $tokenCount, ')
          ..write('isSummary: $isSummary, ')
          ..write('storyKnowledgeProcessed: $storyKnowledgeProcessed, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HistorySummariesTableTable extends HistorySummariesTable
    with TableInfo<$HistorySummariesTableTable, HistorySummariesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HistorySummariesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chatIdMeta = const VerificationMeta('chatId');
  @override
  late final GeneratedColumn<String> chatId = GeneratedColumn<String>(
    'chat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES chats_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tokenCountMeta = const VerificationMeta(
    'tokenCount',
  );
  @override
  late final GeneratedColumn<int> tokenCount = GeneratedColumn<int>(
    'token_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messagesCompressedMeta =
      const VerificationMeta('messagesCompressed');
  @override
  late final GeneratedColumn<int> messagesCompressed = GeneratedColumn<int>(
    'messages_compressed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isManuallyEditedMeta = const VerificationMeta(
    'isManuallyEdited',
  );
  @override
  late final GeneratedColumn<bool> isManuallyEdited = GeneratedColumn<bool>(
    'is_manually_edited',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_manually_edited" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _generatedAtMeta = const VerificationMeta(
    'generatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> generatedAt = GeneratedColumn<DateTime>(
    'generated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    chatId,
    content,
    tokenCount,
    messagesCompressed,
    isManuallyEdited,
    generatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'history_summaries_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<HistorySummariesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('chat_id')) {
      context.handle(
        _chatIdMeta,
        chatId.isAcceptableOrUnknown(data['chat_id']!, _chatIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chatIdMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('token_count')) {
      context.handle(
        _tokenCountMeta,
        tokenCount.isAcceptableOrUnknown(data['token_count']!, _tokenCountMeta),
      );
    } else if (isInserting) {
      context.missing(_tokenCountMeta);
    }
    if (data.containsKey('messages_compressed')) {
      context.handle(
        _messagesCompressedMeta,
        messagesCompressed.isAcceptableOrUnknown(
          data['messages_compressed']!,
          _messagesCompressedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_messagesCompressedMeta);
    }
    if (data.containsKey('is_manually_edited')) {
      context.handle(
        _isManuallyEditedMeta,
        isManuallyEdited.isAcceptableOrUnknown(
          data['is_manually_edited']!,
          _isManuallyEditedMeta,
        ),
      );
    }
    if (data.containsKey('generated_at')) {
      context.handle(
        _generatedAtMeta,
        generatedAt.isAcceptableOrUnknown(
          data['generated_at']!,
          _generatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_generatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HistorySummariesTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HistorySummariesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      chatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chat_id'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      tokenCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}token_count'],
      )!,
      messagesCompressed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}messages_compressed'],
      )!,
      isManuallyEdited: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_manually_edited'],
      )!,
      generatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}generated_at'],
      )!,
    );
  }

  @override
  $HistorySummariesTableTable createAlias(String alias) {
    return $HistorySummariesTableTable(attachedDatabase, alias);
  }
}

class HistorySummariesTableData extends DataClass
    implements Insertable<HistorySummariesTableData> {
  final String id;
  final String chatId;
  final String content;
  final int tokenCount;
  final int messagesCompressed;
  final bool isManuallyEdited;
  final DateTime generatedAt;
  const HistorySummariesTableData({
    required this.id,
    required this.chatId,
    required this.content,
    required this.tokenCount,
    required this.messagesCompressed,
    required this.isManuallyEdited,
    required this.generatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['chat_id'] = Variable<String>(chatId);
    map['content'] = Variable<String>(content);
    map['token_count'] = Variable<int>(tokenCount);
    map['messages_compressed'] = Variable<int>(messagesCompressed);
    map['is_manually_edited'] = Variable<bool>(isManuallyEdited);
    map['generated_at'] = Variable<DateTime>(generatedAt);
    return map;
  }

  HistorySummariesTableCompanion toCompanion(bool nullToAbsent) {
    return HistorySummariesTableCompanion(
      id: Value(id),
      chatId: Value(chatId),
      content: Value(content),
      tokenCount: Value(tokenCount),
      messagesCompressed: Value(messagesCompressed),
      isManuallyEdited: Value(isManuallyEdited),
      generatedAt: Value(generatedAt),
    );
  }

  factory HistorySummariesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HistorySummariesTableData(
      id: serializer.fromJson<String>(json['id']),
      chatId: serializer.fromJson<String>(json['chatId']),
      content: serializer.fromJson<String>(json['content']),
      tokenCount: serializer.fromJson<int>(json['tokenCount']),
      messagesCompressed: serializer.fromJson<int>(json['messagesCompressed']),
      isManuallyEdited: serializer.fromJson<bool>(json['isManuallyEdited']),
      generatedAt: serializer.fromJson<DateTime>(json['generatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'chatId': serializer.toJson<String>(chatId),
      'content': serializer.toJson<String>(content),
      'tokenCount': serializer.toJson<int>(tokenCount),
      'messagesCompressed': serializer.toJson<int>(messagesCompressed),
      'isManuallyEdited': serializer.toJson<bool>(isManuallyEdited),
      'generatedAt': serializer.toJson<DateTime>(generatedAt),
    };
  }

  HistorySummariesTableData copyWith({
    String? id,
    String? chatId,
    String? content,
    int? tokenCount,
    int? messagesCompressed,
    bool? isManuallyEdited,
    DateTime? generatedAt,
  }) => HistorySummariesTableData(
    id: id ?? this.id,
    chatId: chatId ?? this.chatId,
    content: content ?? this.content,
    tokenCount: tokenCount ?? this.tokenCount,
    messagesCompressed: messagesCompressed ?? this.messagesCompressed,
    isManuallyEdited: isManuallyEdited ?? this.isManuallyEdited,
    generatedAt: generatedAt ?? this.generatedAt,
  );
  HistorySummariesTableData copyWithCompanion(
    HistorySummariesTableCompanion data,
  ) {
    return HistorySummariesTableData(
      id: data.id.present ? data.id.value : this.id,
      chatId: data.chatId.present ? data.chatId.value : this.chatId,
      content: data.content.present ? data.content.value : this.content,
      tokenCount: data.tokenCount.present
          ? data.tokenCount.value
          : this.tokenCount,
      messagesCompressed: data.messagesCompressed.present
          ? data.messagesCompressed.value
          : this.messagesCompressed,
      isManuallyEdited: data.isManuallyEdited.present
          ? data.isManuallyEdited.value
          : this.isManuallyEdited,
      generatedAt: data.generatedAt.present
          ? data.generatedAt.value
          : this.generatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HistorySummariesTableData(')
          ..write('id: $id, ')
          ..write('chatId: $chatId, ')
          ..write('content: $content, ')
          ..write('tokenCount: $tokenCount, ')
          ..write('messagesCompressed: $messagesCompressed, ')
          ..write('isManuallyEdited: $isManuallyEdited, ')
          ..write('generatedAt: $generatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    chatId,
    content,
    tokenCount,
    messagesCompressed,
    isManuallyEdited,
    generatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HistorySummariesTableData &&
          other.id == this.id &&
          other.chatId == this.chatId &&
          other.content == this.content &&
          other.tokenCount == this.tokenCount &&
          other.messagesCompressed == this.messagesCompressed &&
          other.isManuallyEdited == this.isManuallyEdited &&
          other.generatedAt == this.generatedAt);
}

class HistorySummariesTableCompanion
    extends UpdateCompanion<HistorySummariesTableData> {
  final Value<String> id;
  final Value<String> chatId;
  final Value<String> content;
  final Value<int> tokenCount;
  final Value<int> messagesCompressed;
  final Value<bool> isManuallyEdited;
  final Value<DateTime> generatedAt;
  final Value<int> rowid;
  const HistorySummariesTableCompanion({
    this.id = const Value.absent(),
    this.chatId = const Value.absent(),
    this.content = const Value.absent(),
    this.tokenCount = const Value.absent(),
    this.messagesCompressed = const Value.absent(),
    this.isManuallyEdited = const Value.absent(),
    this.generatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HistorySummariesTableCompanion.insert({
    required String id,
    required String chatId,
    required String content,
    required int tokenCount,
    required int messagesCompressed,
    this.isManuallyEdited = const Value.absent(),
    required DateTime generatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       chatId = Value(chatId),
       content = Value(content),
       tokenCount = Value(tokenCount),
       messagesCompressed = Value(messagesCompressed),
       generatedAt = Value(generatedAt);
  static Insertable<HistorySummariesTableData> custom({
    Expression<String>? id,
    Expression<String>? chatId,
    Expression<String>? content,
    Expression<int>? tokenCount,
    Expression<int>? messagesCompressed,
    Expression<bool>? isManuallyEdited,
    Expression<DateTime>? generatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (chatId != null) 'chat_id': chatId,
      if (content != null) 'content': content,
      if (tokenCount != null) 'token_count': tokenCount,
      if (messagesCompressed != null) 'messages_compressed': messagesCompressed,
      if (isManuallyEdited != null) 'is_manually_edited': isManuallyEdited,
      if (generatedAt != null) 'generated_at': generatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HistorySummariesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? chatId,
    Value<String>? content,
    Value<int>? tokenCount,
    Value<int>? messagesCompressed,
    Value<bool>? isManuallyEdited,
    Value<DateTime>? generatedAt,
    Value<int>? rowid,
  }) {
    return HistorySummariesTableCompanion(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      content: content ?? this.content,
      tokenCount: tokenCount ?? this.tokenCount,
      messagesCompressed: messagesCompressed ?? this.messagesCompressed,
      isManuallyEdited: isManuallyEdited ?? this.isManuallyEdited,
      generatedAt: generatedAt ?? this.generatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (chatId.present) {
      map['chat_id'] = Variable<String>(chatId.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (tokenCount.present) {
      map['token_count'] = Variable<int>(tokenCount.value);
    }
    if (messagesCompressed.present) {
      map['messages_compressed'] = Variable<int>(messagesCompressed.value);
    }
    if (isManuallyEdited.present) {
      map['is_manually_edited'] = Variable<bool>(isManuallyEdited.value);
    }
    if (generatedAt.present) {
      map['generated_at'] = Variable<DateTime>(generatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HistorySummariesTableCompanion(')
          ..write('id: $id, ')
          ..write('chatId: $chatId, ')
          ..write('content: $content, ')
          ..write('tokenCount: $tokenCount, ')
          ..write('messagesCompressed: $messagesCompressed, ')
          ..write('isManuallyEdited: $isManuallyEdited, ')
          ..write('generatedAt: $generatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MemoriesTableTable extends MemoriesTable
    with TableInfo<$MemoriesTableTable, MemoriesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MemoriesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chatIdMeta = const VerificationMeta('chatId');
  @override
  late final GeneratedColumn<String> chatId = GeneratedColumn<String>(
    'chat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES chats_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinnedMeta = const VerificationMeta('pinned');
  @override
  late final GeneratedColumn<bool> pinned = GeneratedColumn<bool>(
    'pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _tokenCountMeta = const VerificationMeta(
    'tokenCount',
  );
  @override
  late final GeneratedColumn<int> tokenCount = GeneratedColumn<int>(
    'token_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    chatId,
    content,
    pinned,
    tokenCount,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'memories_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<MemoriesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('chat_id')) {
      context.handle(
        _chatIdMeta,
        chatId.isAcceptableOrUnknown(data['chat_id']!, _chatIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chatIdMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('pinned')) {
      context.handle(
        _pinnedMeta,
        pinned.isAcceptableOrUnknown(data['pinned']!, _pinnedMeta),
      );
    }
    if (data.containsKey('token_count')) {
      context.handle(
        _tokenCountMeta,
        tokenCount.isAcceptableOrUnknown(data['token_count']!, _tokenCountMeta),
      );
    } else if (isInserting) {
      context.missing(_tokenCountMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MemoriesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MemoriesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      chatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chat_id'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      pinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pinned'],
      )!,
      tokenCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}token_count'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MemoriesTableTable createAlias(String alias) {
    return $MemoriesTableTable(attachedDatabase, alias);
  }
}

class MemoriesTableData extends DataClass
    implements Insertable<MemoriesTableData> {
  final String id;
  final String chatId;
  final String content;
  final bool pinned;
  final int tokenCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  const MemoriesTableData({
    required this.id,
    required this.chatId,
    required this.content,
    required this.pinned,
    required this.tokenCount,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['chat_id'] = Variable<String>(chatId);
    map['content'] = Variable<String>(content);
    map['pinned'] = Variable<bool>(pinned);
    map['token_count'] = Variable<int>(tokenCount);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MemoriesTableCompanion toCompanion(bool nullToAbsent) {
    return MemoriesTableCompanion(
      id: Value(id),
      chatId: Value(chatId),
      content: Value(content),
      pinned: Value(pinned),
      tokenCount: Value(tokenCount),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory MemoriesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MemoriesTableData(
      id: serializer.fromJson<String>(json['id']),
      chatId: serializer.fromJson<String>(json['chatId']),
      content: serializer.fromJson<String>(json['content']),
      pinned: serializer.fromJson<bool>(json['pinned']),
      tokenCount: serializer.fromJson<int>(json['tokenCount']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'chatId': serializer.toJson<String>(chatId),
      'content': serializer.toJson<String>(content),
      'pinned': serializer.toJson<bool>(pinned),
      'tokenCount': serializer.toJson<int>(tokenCount),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MemoriesTableData copyWith({
    String? id,
    String? chatId,
    String? content,
    bool? pinned,
    int? tokenCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => MemoriesTableData(
    id: id ?? this.id,
    chatId: chatId ?? this.chatId,
    content: content ?? this.content,
    pinned: pinned ?? this.pinned,
    tokenCount: tokenCount ?? this.tokenCount,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MemoriesTableData copyWithCompanion(MemoriesTableCompanion data) {
    return MemoriesTableData(
      id: data.id.present ? data.id.value : this.id,
      chatId: data.chatId.present ? data.chatId.value : this.chatId,
      content: data.content.present ? data.content.value : this.content,
      pinned: data.pinned.present ? data.pinned.value : this.pinned,
      tokenCount: data.tokenCount.present
          ? data.tokenCount.value
          : this.tokenCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MemoriesTableData(')
          ..write('id: $id, ')
          ..write('chatId: $chatId, ')
          ..write('content: $content, ')
          ..write('pinned: $pinned, ')
          ..write('tokenCount: $tokenCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    chatId,
    content,
    pinned,
    tokenCount,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MemoriesTableData &&
          other.id == this.id &&
          other.chatId == this.chatId &&
          other.content == this.content &&
          other.pinned == this.pinned &&
          other.tokenCount == this.tokenCount &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class MemoriesTableCompanion extends UpdateCompanion<MemoriesTableData> {
  final Value<String> id;
  final Value<String> chatId;
  final Value<String> content;
  final Value<bool> pinned;
  final Value<int> tokenCount;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const MemoriesTableCompanion({
    this.id = const Value.absent(),
    this.chatId = const Value.absent(),
    this.content = const Value.absent(),
    this.pinned = const Value.absent(),
    this.tokenCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MemoriesTableCompanion.insert({
    required String id,
    required String chatId,
    required String content,
    this.pinned = const Value.absent(),
    required int tokenCount,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       chatId = Value(chatId),
       content = Value(content),
       tokenCount = Value(tokenCount),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<MemoriesTableData> custom({
    Expression<String>? id,
    Expression<String>? chatId,
    Expression<String>? content,
    Expression<bool>? pinned,
    Expression<int>? tokenCount,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (chatId != null) 'chat_id': chatId,
      if (content != null) 'content': content,
      if (pinned != null) 'pinned': pinned,
      if (tokenCount != null) 'token_count': tokenCount,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MemoriesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? chatId,
    Value<String>? content,
    Value<bool>? pinned,
    Value<int>? tokenCount,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return MemoriesTableCompanion(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      content: content ?? this.content,
      pinned: pinned ?? this.pinned,
      tokenCount: tokenCount ?? this.tokenCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (chatId.present) {
      map['chat_id'] = Variable<String>(chatId.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (pinned.present) {
      map['pinned'] = Variable<bool>(pinned.value);
    }
    if (tokenCount.present) {
      map['token_count'] = Variable<int>(tokenCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MemoriesTableCompanion(')
          ..write('id: $id, ')
          ..write('chatId: $chatId, ')
          ..write('content: $content, ')
          ..write('pinned: $pinned, ')
          ..write('tokenCount: $tokenCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LoreBooksTableTable extends LoreBooksTable
    with TableInfo<$LoreBooksTableTable, LoreBooksTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LoreBooksTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 255,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _characterIdMeta = const VerificationMeta(
    'characterId',
  );
  @override
  late final GeneratedColumn<String> characterId = GeneratedColumn<String>(
    'character_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES characters_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    characterId,
    enabled,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lore_books_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<LoreBooksTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('character_id')) {
      context.handle(
        _characterIdMeta,
        characterId.isAcceptableOrUnknown(
          data['character_id']!,
          _characterIdMeta,
        ),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LoreBooksTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LoreBooksTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      characterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}character_id'],
      ),
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $LoreBooksTableTable createAlias(String alias) {
    return $LoreBooksTableTable(attachedDatabase, alias);
  }
}

class LoreBooksTableData extends DataClass
    implements Insertable<LoreBooksTableData> {
  final String id;
  final String name;
  final String description;
  final String? characterId;
  final bool enabled;
  final DateTime createdAt;
  const LoreBooksTableData({
    required this.id,
    required this.name,
    required this.description,
    this.characterId,
    required this.enabled,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || characterId != null) {
      map['character_id'] = Variable<String>(characterId);
    }
    map['enabled'] = Variable<bool>(enabled);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  LoreBooksTableCompanion toCompanion(bool nullToAbsent) {
    return LoreBooksTableCompanion(
      id: Value(id),
      name: Value(name),
      description: Value(description),
      characterId: characterId == null && nullToAbsent
          ? const Value.absent()
          : Value(characterId),
      enabled: Value(enabled),
      createdAt: Value(createdAt),
    );
  }

  factory LoreBooksTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LoreBooksTableData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      characterId: serializer.fromJson<String?>(json['characterId']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'characterId': serializer.toJson<String?>(characterId),
      'enabled': serializer.toJson<bool>(enabled),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  LoreBooksTableData copyWith({
    String? id,
    String? name,
    String? description,
    Value<String?> characterId = const Value.absent(),
    bool? enabled,
    DateTime? createdAt,
  }) => LoreBooksTableData(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    characterId: characterId.present ? characterId.value : this.characterId,
    enabled: enabled ?? this.enabled,
    createdAt: createdAt ?? this.createdAt,
  );
  LoreBooksTableData copyWithCompanion(LoreBooksTableCompanion data) {
    return LoreBooksTableData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      characterId: data.characterId.present
          ? data.characterId.value
          : this.characterId,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LoreBooksTableData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('characterId: $characterId, ')
          ..write('enabled: $enabled, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, description, characterId, enabled, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LoreBooksTableData &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.characterId == this.characterId &&
          other.enabled == this.enabled &&
          other.createdAt == this.createdAt);
}

class LoreBooksTableCompanion extends UpdateCompanion<LoreBooksTableData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> description;
  final Value<String?> characterId;
  final Value<bool> enabled;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const LoreBooksTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.characterId = const Value.absent(),
    this.enabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LoreBooksTableCompanion.insert({
    required String id,
    required String name,
    required String description,
    this.characterId = const Value.absent(),
    this.enabled = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       description = Value(description),
       createdAt = Value(createdAt);
  static Insertable<LoreBooksTableData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? characterId,
    Expression<bool>? enabled,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (characterId != null) 'character_id': characterId,
      if (enabled != null) 'enabled': enabled,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LoreBooksTableCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? description,
    Value<String?>? characterId,
    Value<bool>? enabled,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return LoreBooksTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      characterId: characterId ?? this.characterId,
      enabled: enabled ?? this.enabled,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (characterId.present) {
      map['character_id'] = Variable<String>(characterId.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LoreBooksTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('characterId: $characterId, ')
          ..write('enabled: $enabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LoreEntriesTableTable extends LoreEntriesTable
    with TableInfo<$LoreEntriesTableTable, LoreEntriesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LoreEntriesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lore_books_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 255,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keywordsJsonMeta = const VerificationMeta(
    'keywordsJson',
  );
  @override
  late final GeneratedColumn<String> keywordsJson = GeneratedColumn<String>(
    'keywords_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _secondaryKeywordsJsonMeta =
      const VerificationMeta('secondaryKeywordsJson');
  @override
  late final GeneratedColumn<String> secondaryKeywordsJson =
      GeneratedColumn<String>(
        'secondary_keywords_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(10),
  );
  static const VerificationMeta _insertionOrderMeta = const VerificationMeta(
    'insertionOrder',
  );
  @override
  late final GeneratedColumn<int> insertionOrder = GeneratedColumn<int>(
    'insertion_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _tokenCountMeta = const VerificationMeta(
    'tokenCount',
  );
  @override
  late final GeneratedColumn<int> tokenCount = GeneratedColumn<int>(
    'token_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _isConstantMeta = const VerificationMeta(
    'isConstant',
  );
  @override
  late final GeneratedColumn<bool> isConstant = GeneratedColumn<bool>(
    'is_constant',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_constant" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _caseSensitiveMeta = const VerificationMeta(
    'caseSensitive',
  );
  @override
  late final GeneratedColumn<bool> caseSensitive = GeneratedColumn<bool>(
    'case_sensitive',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("case_sensitive" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _wholeWordMeta = const VerificationMeta(
    'wholeWord',
  );
  @override
  late final GeneratedColumn<bool> wholeWord = GeneratedColumn<bool>(
    'whole_word',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("whole_word" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _useRegexMeta = const VerificationMeta(
    'useRegex',
  );
  @override
  late final GeneratedColumn<bool> useRegex = GeneratedColumn<bool>(
    'use_regex',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("use_regex" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _recursiveMeta = const VerificationMeta(
    'recursive',
  );
  @override
  late final GeneratedColumn<bool> recursive = GeneratedColumn<bool>(
    'recursive',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("recursive" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _characterIdMeta = const VerificationMeta(
    'characterId',
  );
  @override
  late final GeneratedColumn<String> characterId = GeneratedColumn<String>(
    'character_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES characters_table (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bookId,
    title,
    content,
    keywordsJson,
    secondaryKeywordsJson,
    priority,
    insertionOrder,
    tokenCount,
    enabled,
    isConstant,
    caseSensitive,
    wholeWord,
    useRegex,
    recursive,
    characterId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lore_entries_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<LoreEntriesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('keywords_json')) {
      context.handle(
        _keywordsJsonMeta,
        keywordsJson.isAcceptableOrUnknown(
          data['keywords_json']!,
          _keywordsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_keywordsJsonMeta);
    }
    if (data.containsKey('secondary_keywords_json')) {
      context.handle(
        _secondaryKeywordsJsonMeta,
        secondaryKeywordsJson.isAcceptableOrUnknown(
          data['secondary_keywords_json']!,
          _secondaryKeywordsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_secondaryKeywordsJsonMeta);
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('insertion_order')) {
      context.handle(
        _insertionOrderMeta,
        insertionOrder.isAcceptableOrUnknown(
          data['insertion_order']!,
          _insertionOrderMeta,
        ),
      );
    }
    if (data.containsKey('token_count')) {
      context.handle(
        _tokenCountMeta,
        tokenCount.isAcceptableOrUnknown(data['token_count']!, _tokenCountMeta),
      );
    } else if (isInserting) {
      context.missing(_tokenCountMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('is_constant')) {
      context.handle(
        _isConstantMeta,
        isConstant.isAcceptableOrUnknown(data['is_constant']!, _isConstantMeta),
      );
    }
    if (data.containsKey('case_sensitive')) {
      context.handle(
        _caseSensitiveMeta,
        caseSensitive.isAcceptableOrUnknown(
          data['case_sensitive']!,
          _caseSensitiveMeta,
        ),
      );
    }
    if (data.containsKey('whole_word')) {
      context.handle(
        _wholeWordMeta,
        wholeWord.isAcceptableOrUnknown(data['whole_word']!, _wholeWordMeta),
      );
    }
    if (data.containsKey('use_regex')) {
      context.handle(
        _useRegexMeta,
        useRegex.isAcceptableOrUnknown(data['use_regex']!, _useRegexMeta),
      );
    }
    if (data.containsKey('recursive')) {
      context.handle(
        _recursiveMeta,
        recursive.isAcceptableOrUnknown(data['recursive']!, _recursiveMeta),
      );
    }
    if (data.containsKey('character_id')) {
      context.handle(
        _characterIdMeta,
        characterId.isAcceptableOrUnknown(
          data['character_id']!,
          _characterIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LoreEntriesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LoreEntriesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      keywordsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}keywords_json'],
      )!,
      secondaryKeywordsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}secondary_keywords_json'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      )!,
      insertionOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}insertion_order'],
      )!,
      tokenCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}token_count'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      isConstant: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_constant'],
      )!,
      caseSensitive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}case_sensitive'],
      )!,
      wholeWord: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}whole_word'],
      )!,
      useRegex: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}use_regex'],
      )!,
      recursive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}recursive'],
      )!,
      characterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}character_id'],
      ),
    );
  }

  @override
  $LoreEntriesTableTable createAlias(String alias) {
    return $LoreEntriesTableTable(attachedDatabase, alias);
  }
}

class LoreEntriesTableData extends DataClass
    implements Insertable<LoreEntriesTableData> {
  final String id;
  final String bookId;
  final String title;
  final String content;
  final String keywordsJson;
  final String secondaryKeywordsJson;
  final int priority;
  final int insertionOrder;
  final int tokenCount;
  final bool enabled;
  final bool isConstant;
  final bool caseSensitive;
  final bool wholeWord;
  final bool useRegex;
  final bool recursive;
  final String? characterId;
  const LoreEntriesTableData({
    required this.id,
    required this.bookId,
    required this.title,
    required this.content,
    required this.keywordsJson,
    required this.secondaryKeywordsJson,
    required this.priority,
    required this.insertionOrder,
    required this.tokenCount,
    required this.enabled,
    required this.isConstant,
    required this.caseSensitive,
    required this.wholeWord,
    required this.useRegex,
    required this.recursive,
    this.characterId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['book_id'] = Variable<String>(bookId);
    map['title'] = Variable<String>(title);
    map['content'] = Variable<String>(content);
    map['keywords_json'] = Variable<String>(keywordsJson);
    map['secondary_keywords_json'] = Variable<String>(secondaryKeywordsJson);
    map['priority'] = Variable<int>(priority);
    map['insertion_order'] = Variable<int>(insertionOrder);
    map['token_count'] = Variable<int>(tokenCount);
    map['enabled'] = Variable<bool>(enabled);
    map['is_constant'] = Variable<bool>(isConstant);
    map['case_sensitive'] = Variable<bool>(caseSensitive);
    map['whole_word'] = Variable<bool>(wholeWord);
    map['use_regex'] = Variable<bool>(useRegex);
    map['recursive'] = Variable<bool>(recursive);
    if (!nullToAbsent || characterId != null) {
      map['character_id'] = Variable<String>(characterId);
    }
    return map;
  }

  LoreEntriesTableCompanion toCompanion(bool nullToAbsent) {
    return LoreEntriesTableCompanion(
      id: Value(id),
      bookId: Value(bookId),
      title: Value(title),
      content: Value(content),
      keywordsJson: Value(keywordsJson),
      secondaryKeywordsJson: Value(secondaryKeywordsJson),
      priority: Value(priority),
      insertionOrder: Value(insertionOrder),
      tokenCount: Value(tokenCount),
      enabled: Value(enabled),
      isConstant: Value(isConstant),
      caseSensitive: Value(caseSensitive),
      wholeWord: Value(wholeWord),
      useRegex: Value(useRegex),
      recursive: Value(recursive),
      characterId: characterId == null && nullToAbsent
          ? const Value.absent()
          : Value(characterId),
    );
  }

  factory LoreEntriesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LoreEntriesTableData(
      id: serializer.fromJson<String>(json['id']),
      bookId: serializer.fromJson<String>(json['bookId']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String>(json['content']),
      keywordsJson: serializer.fromJson<String>(json['keywordsJson']),
      secondaryKeywordsJson: serializer.fromJson<String>(
        json['secondaryKeywordsJson'],
      ),
      priority: serializer.fromJson<int>(json['priority']),
      insertionOrder: serializer.fromJson<int>(json['insertionOrder']),
      tokenCount: serializer.fromJson<int>(json['tokenCount']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      isConstant: serializer.fromJson<bool>(json['isConstant']),
      caseSensitive: serializer.fromJson<bool>(json['caseSensitive']),
      wholeWord: serializer.fromJson<bool>(json['wholeWord']),
      useRegex: serializer.fromJson<bool>(json['useRegex']),
      recursive: serializer.fromJson<bool>(json['recursive']),
      characterId: serializer.fromJson<String?>(json['characterId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'bookId': serializer.toJson<String>(bookId),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String>(content),
      'keywordsJson': serializer.toJson<String>(keywordsJson),
      'secondaryKeywordsJson': serializer.toJson<String>(secondaryKeywordsJson),
      'priority': serializer.toJson<int>(priority),
      'insertionOrder': serializer.toJson<int>(insertionOrder),
      'tokenCount': serializer.toJson<int>(tokenCount),
      'enabled': serializer.toJson<bool>(enabled),
      'isConstant': serializer.toJson<bool>(isConstant),
      'caseSensitive': serializer.toJson<bool>(caseSensitive),
      'wholeWord': serializer.toJson<bool>(wholeWord),
      'useRegex': serializer.toJson<bool>(useRegex),
      'recursive': serializer.toJson<bool>(recursive),
      'characterId': serializer.toJson<String?>(characterId),
    };
  }

  LoreEntriesTableData copyWith({
    String? id,
    String? bookId,
    String? title,
    String? content,
    String? keywordsJson,
    String? secondaryKeywordsJson,
    int? priority,
    int? insertionOrder,
    int? tokenCount,
    bool? enabled,
    bool? isConstant,
    bool? caseSensitive,
    bool? wholeWord,
    bool? useRegex,
    bool? recursive,
    Value<String?> characterId = const Value.absent(),
  }) => LoreEntriesTableData(
    id: id ?? this.id,
    bookId: bookId ?? this.bookId,
    title: title ?? this.title,
    content: content ?? this.content,
    keywordsJson: keywordsJson ?? this.keywordsJson,
    secondaryKeywordsJson: secondaryKeywordsJson ?? this.secondaryKeywordsJson,
    priority: priority ?? this.priority,
    insertionOrder: insertionOrder ?? this.insertionOrder,
    tokenCount: tokenCount ?? this.tokenCount,
    enabled: enabled ?? this.enabled,
    isConstant: isConstant ?? this.isConstant,
    caseSensitive: caseSensitive ?? this.caseSensitive,
    wholeWord: wholeWord ?? this.wholeWord,
    useRegex: useRegex ?? this.useRegex,
    recursive: recursive ?? this.recursive,
    characterId: characterId.present ? characterId.value : this.characterId,
  );
  LoreEntriesTableData copyWithCompanion(LoreEntriesTableCompanion data) {
    return LoreEntriesTableData(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      keywordsJson: data.keywordsJson.present
          ? data.keywordsJson.value
          : this.keywordsJson,
      secondaryKeywordsJson: data.secondaryKeywordsJson.present
          ? data.secondaryKeywordsJson.value
          : this.secondaryKeywordsJson,
      priority: data.priority.present ? data.priority.value : this.priority,
      insertionOrder: data.insertionOrder.present
          ? data.insertionOrder.value
          : this.insertionOrder,
      tokenCount: data.tokenCount.present
          ? data.tokenCount.value
          : this.tokenCount,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      isConstant: data.isConstant.present
          ? data.isConstant.value
          : this.isConstant,
      caseSensitive: data.caseSensitive.present
          ? data.caseSensitive.value
          : this.caseSensitive,
      wholeWord: data.wholeWord.present ? data.wholeWord.value : this.wholeWord,
      useRegex: data.useRegex.present ? data.useRegex.value : this.useRegex,
      recursive: data.recursive.present ? data.recursive.value : this.recursive,
      characterId: data.characterId.present
          ? data.characterId.value
          : this.characterId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LoreEntriesTableData(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('keywordsJson: $keywordsJson, ')
          ..write('secondaryKeywordsJson: $secondaryKeywordsJson, ')
          ..write('priority: $priority, ')
          ..write('insertionOrder: $insertionOrder, ')
          ..write('tokenCount: $tokenCount, ')
          ..write('enabled: $enabled, ')
          ..write('isConstant: $isConstant, ')
          ..write('caseSensitive: $caseSensitive, ')
          ..write('wholeWord: $wholeWord, ')
          ..write('useRegex: $useRegex, ')
          ..write('recursive: $recursive, ')
          ..write('characterId: $characterId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bookId,
    title,
    content,
    keywordsJson,
    secondaryKeywordsJson,
    priority,
    insertionOrder,
    tokenCount,
    enabled,
    isConstant,
    caseSensitive,
    wholeWord,
    useRegex,
    recursive,
    characterId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LoreEntriesTableData &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.title == this.title &&
          other.content == this.content &&
          other.keywordsJson == this.keywordsJson &&
          other.secondaryKeywordsJson == this.secondaryKeywordsJson &&
          other.priority == this.priority &&
          other.insertionOrder == this.insertionOrder &&
          other.tokenCount == this.tokenCount &&
          other.enabled == this.enabled &&
          other.isConstant == this.isConstant &&
          other.caseSensitive == this.caseSensitive &&
          other.wholeWord == this.wholeWord &&
          other.useRegex == this.useRegex &&
          other.recursive == this.recursive &&
          other.characterId == this.characterId);
}

class LoreEntriesTableCompanion extends UpdateCompanion<LoreEntriesTableData> {
  final Value<String> id;
  final Value<String> bookId;
  final Value<String> title;
  final Value<String> content;
  final Value<String> keywordsJson;
  final Value<String> secondaryKeywordsJson;
  final Value<int> priority;
  final Value<int> insertionOrder;
  final Value<int> tokenCount;
  final Value<bool> enabled;
  final Value<bool> isConstant;
  final Value<bool> caseSensitive;
  final Value<bool> wholeWord;
  final Value<bool> useRegex;
  final Value<bool> recursive;
  final Value<String?> characterId;
  final Value<int> rowid;
  const LoreEntriesTableCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.keywordsJson = const Value.absent(),
    this.secondaryKeywordsJson = const Value.absent(),
    this.priority = const Value.absent(),
    this.insertionOrder = const Value.absent(),
    this.tokenCount = const Value.absent(),
    this.enabled = const Value.absent(),
    this.isConstant = const Value.absent(),
    this.caseSensitive = const Value.absent(),
    this.wholeWord = const Value.absent(),
    this.useRegex = const Value.absent(),
    this.recursive = const Value.absent(),
    this.characterId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LoreEntriesTableCompanion.insert({
    required String id,
    required String bookId,
    required String title,
    required String content,
    required String keywordsJson,
    required String secondaryKeywordsJson,
    this.priority = const Value.absent(),
    this.insertionOrder = const Value.absent(),
    required int tokenCount,
    this.enabled = const Value.absent(),
    this.isConstant = const Value.absent(),
    this.caseSensitive = const Value.absent(),
    this.wholeWord = const Value.absent(),
    this.useRegex = const Value.absent(),
    this.recursive = const Value.absent(),
    this.characterId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       bookId = Value(bookId),
       title = Value(title),
       content = Value(content),
       keywordsJson = Value(keywordsJson),
       secondaryKeywordsJson = Value(secondaryKeywordsJson),
       tokenCount = Value(tokenCount);
  static Insertable<LoreEntriesTableData> custom({
    Expression<String>? id,
    Expression<String>? bookId,
    Expression<String>? title,
    Expression<String>? content,
    Expression<String>? keywordsJson,
    Expression<String>? secondaryKeywordsJson,
    Expression<int>? priority,
    Expression<int>? insertionOrder,
    Expression<int>? tokenCount,
    Expression<bool>? enabled,
    Expression<bool>? isConstant,
    Expression<bool>? caseSensitive,
    Expression<bool>? wholeWord,
    Expression<bool>? useRegex,
    Expression<bool>? recursive,
    Expression<String>? characterId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (keywordsJson != null) 'keywords_json': keywordsJson,
      if (secondaryKeywordsJson != null)
        'secondary_keywords_json': secondaryKeywordsJson,
      if (priority != null) 'priority': priority,
      if (insertionOrder != null) 'insertion_order': insertionOrder,
      if (tokenCount != null) 'token_count': tokenCount,
      if (enabled != null) 'enabled': enabled,
      if (isConstant != null) 'is_constant': isConstant,
      if (caseSensitive != null) 'case_sensitive': caseSensitive,
      if (wholeWord != null) 'whole_word': wholeWord,
      if (useRegex != null) 'use_regex': useRegex,
      if (recursive != null) 'recursive': recursive,
      if (characterId != null) 'character_id': characterId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LoreEntriesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? bookId,
    Value<String>? title,
    Value<String>? content,
    Value<String>? keywordsJson,
    Value<String>? secondaryKeywordsJson,
    Value<int>? priority,
    Value<int>? insertionOrder,
    Value<int>? tokenCount,
    Value<bool>? enabled,
    Value<bool>? isConstant,
    Value<bool>? caseSensitive,
    Value<bool>? wholeWord,
    Value<bool>? useRegex,
    Value<bool>? recursive,
    Value<String?>? characterId,
    Value<int>? rowid,
  }) {
    return LoreEntriesTableCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      title: title ?? this.title,
      content: content ?? this.content,
      keywordsJson: keywordsJson ?? this.keywordsJson,
      secondaryKeywordsJson:
          secondaryKeywordsJson ?? this.secondaryKeywordsJson,
      priority: priority ?? this.priority,
      insertionOrder: insertionOrder ?? this.insertionOrder,
      tokenCount: tokenCount ?? this.tokenCount,
      enabled: enabled ?? this.enabled,
      isConstant: isConstant ?? this.isConstant,
      caseSensitive: caseSensitive ?? this.caseSensitive,
      wholeWord: wholeWord ?? this.wholeWord,
      useRegex: useRegex ?? this.useRegex,
      recursive: recursive ?? this.recursive,
      characterId: characterId ?? this.characterId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (keywordsJson.present) {
      map['keywords_json'] = Variable<String>(keywordsJson.value);
    }
    if (secondaryKeywordsJson.present) {
      map['secondary_keywords_json'] = Variable<String>(
        secondaryKeywordsJson.value,
      );
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (insertionOrder.present) {
      map['insertion_order'] = Variable<int>(insertionOrder.value);
    }
    if (tokenCount.present) {
      map['token_count'] = Variable<int>(tokenCount.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (isConstant.present) {
      map['is_constant'] = Variable<bool>(isConstant.value);
    }
    if (caseSensitive.present) {
      map['case_sensitive'] = Variable<bool>(caseSensitive.value);
    }
    if (wholeWord.present) {
      map['whole_word'] = Variable<bool>(wholeWord.value);
    }
    if (useRegex.present) {
      map['use_regex'] = Variable<bool>(useRegex.value);
    }
    if (recursive.present) {
      map['recursive'] = Variable<bool>(recursive.value);
    }
    if (characterId.present) {
      map['character_id'] = Variable<String>(characterId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LoreEntriesTableCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('keywordsJson: $keywordsJson, ')
          ..write('secondaryKeywordsJson: $secondaryKeywordsJson, ')
          ..write('priority: $priority, ')
          ..write('insertionOrder: $insertionOrder, ')
          ..write('tokenCount: $tokenCount, ')
          ..write('enabled: $enabled, ')
          ..write('isConstant: $isConstant, ')
          ..write('caseSensitive: $caseSensitive, ')
          ..write('wholeWord: $wholeWord, ')
          ..write('useRegex: $useRegex, ')
          ..write('recursive: $recursive, ')
          ..write('characterId: $characterId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ModelConfigsTableTable extends ModelConfigsTable
    with TableInfo<$ModelConfigsTableTable, ModelConfigsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ModelConfigsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelPathMeta = const VerificationMeta(
    'modelPath',
  );
  @override
  late final GeneratedColumn<String> modelPath = GeneratedColumn<String>(
    'model_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contextSizeMeta = const VerificationMeta(
    'contextSize',
  );
  @override
  late final GeneratedColumn<int> contextSize = GeneratedColumn<int>(
    'context_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _threadsMeta = const VerificationMeta(
    'threads',
  );
  @override
  late final GeneratedColumn<int> threads = GeneratedColumn<int>(
    'threads',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _batchSizeMeta = const VerificationMeta(
    'batchSize',
  );
  @override
  late final GeneratedColumn<int> batchSize = GeneratedColumn<int>(
    'batch_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gpuLayersMeta = const VerificationMeta(
    'gpuLayers',
  );
  @override
  late final GeneratedColumn<int> gpuLayers = GeneratedColumn<int>(
    'gpu_layers',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _samplingJsonMeta = const VerificationMeta(
    'samplingJson',
  );
  @override
  late final GeneratedColumn<String> samplingJson = GeneratedColumn<String>(
    'sampling_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _promptFormatOverrideMeta =
      const VerificationMeta('promptFormatOverride');
  @override
  late final GeneratedColumn<String> promptFormatOverride =
      GeneratedColumn<String>(
        'prompt_format_override',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _customPromptTemplateMeta =
      const VerificationMeta('customPromptTemplate');
  @override
  late final GeneratedColumn<String> customPromptTemplate =
      GeneratedColumn<String>(
        'custom_prompt_template',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    modelPath,
    contextSize,
    threads,
    batchSize,
    gpuLayers,
    samplingJson,
    promptFormatOverride,
    customPromptTemplate,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'model_configs_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<ModelConfigsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('model_path')) {
      context.handle(
        _modelPathMeta,
        modelPath.isAcceptableOrUnknown(data['model_path']!, _modelPathMeta),
      );
    } else if (isInserting) {
      context.missing(_modelPathMeta);
    }
    if (data.containsKey('context_size')) {
      context.handle(
        _contextSizeMeta,
        contextSize.isAcceptableOrUnknown(
          data['context_size']!,
          _contextSizeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contextSizeMeta);
    }
    if (data.containsKey('threads')) {
      context.handle(
        _threadsMeta,
        threads.isAcceptableOrUnknown(data['threads']!, _threadsMeta),
      );
    } else if (isInserting) {
      context.missing(_threadsMeta);
    }
    if (data.containsKey('batch_size')) {
      context.handle(
        _batchSizeMeta,
        batchSize.isAcceptableOrUnknown(data['batch_size']!, _batchSizeMeta),
      );
    } else if (isInserting) {
      context.missing(_batchSizeMeta);
    }
    if (data.containsKey('gpu_layers')) {
      context.handle(
        _gpuLayersMeta,
        gpuLayers.isAcceptableOrUnknown(data['gpu_layers']!, _gpuLayersMeta),
      );
    } else if (isInserting) {
      context.missing(_gpuLayersMeta);
    }
    if (data.containsKey('sampling_json')) {
      context.handle(
        _samplingJsonMeta,
        samplingJson.isAcceptableOrUnknown(
          data['sampling_json']!,
          _samplingJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_samplingJsonMeta);
    }
    if (data.containsKey('prompt_format_override')) {
      context.handle(
        _promptFormatOverrideMeta,
        promptFormatOverride.isAcceptableOrUnknown(
          data['prompt_format_override']!,
          _promptFormatOverrideMeta,
        ),
      );
    }
    if (data.containsKey('custom_prompt_template')) {
      context.handle(
        _customPromptTemplateMeta,
        customPromptTemplate.isAcceptableOrUnknown(
          data['custom_prompt_template']!,
          _customPromptTemplateMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ModelConfigsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ModelConfigsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      modelPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_path'],
      )!,
      contextSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}context_size'],
      )!,
      threads: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}threads'],
      )!,
      batchSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}batch_size'],
      )!,
      gpuLayers: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gpu_layers'],
      )!,
      samplingJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sampling_json'],
      )!,
      promptFormatOverride: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prompt_format_override'],
      ),
      customPromptTemplate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_prompt_template'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ModelConfigsTableTable createAlias(String alias) {
    return $ModelConfigsTableTable(attachedDatabase, alias);
  }
}

class ModelConfigsTableData extends DataClass
    implements Insertable<ModelConfigsTableData> {
  final String id;
  final String modelPath;
  final int contextSize;
  final int threads;
  final int batchSize;
  final int gpuLayers;
  final String samplingJson;
  final String? promptFormatOverride;
  final String? customPromptTemplate;
  final DateTime updatedAt;
  const ModelConfigsTableData({
    required this.id,
    required this.modelPath,
    required this.contextSize,
    required this.threads,
    required this.batchSize,
    required this.gpuLayers,
    required this.samplingJson,
    this.promptFormatOverride,
    this.customPromptTemplate,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['model_path'] = Variable<String>(modelPath);
    map['context_size'] = Variable<int>(contextSize);
    map['threads'] = Variable<int>(threads);
    map['batch_size'] = Variable<int>(batchSize);
    map['gpu_layers'] = Variable<int>(gpuLayers);
    map['sampling_json'] = Variable<String>(samplingJson);
    if (!nullToAbsent || promptFormatOverride != null) {
      map['prompt_format_override'] = Variable<String>(promptFormatOverride);
    }
    if (!nullToAbsent || customPromptTemplate != null) {
      map['custom_prompt_template'] = Variable<String>(customPromptTemplate);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ModelConfigsTableCompanion toCompanion(bool nullToAbsent) {
    return ModelConfigsTableCompanion(
      id: Value(id),
      modelPath: Value(modelPath),
      contextSize: Value(contextSize),
      threads: Value(threads),
      batchSize: Value(batchSize),
      gpuLayers: Value(gpuLayers),
      samplingJson: Value(samplingJson),
      promptFormatOverride: promptFormatOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(promptFormatOverride),
      customPromptTemplate: customPromptTemplate == null && nullToAbsent
          ? const Value.absent()
          : Value(customPromptTemplate),
      updatedAt: Value(updatedAt),
    );
  }

  factory ModelConfigsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ModelConfigsTableData(
      id: serializer.fromJson<String>(json['id']),
      modelPath: serializer.fromJson<String>(json['modelPath']),
      contextSize: serializer.fromJson<int>(json['contextSize']),
      threads: serializer.fromJson<int>(json['threads']),
      batchSize: serializer.fromJson<int>(json['batchSize']),
      gpuLayers: serializer.fromJson<int>(json['gpuLayers']),
      samplingJson: serializer.fromJson<String>(json['samplingJson']),
      promptFormatOverride: serializer.fromJson<String?>(
        json['promptFormatOverride'],
      ),
      customPromptTemplate: serializer.fromJson<String?>(
        json['customPromptTemplate'],
      ),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'modelPath': serializer.toJson<String>(modelPath),
      'contextSize': serializer.toJson<int>(contextSize),
      'threads': serializer.toJson<int>(threads),
      'batchSize': serializer.toJson<int>(batchSize),
      'gpuLayers': serializer.toJson<int>(gpuLayers),
      'samplingJson': serializer.toJson<String>(samplingJson),
      'promptFormatOverride': serializer.toJson<String?>(promptFormatOverride),
      'customPromptTemplate': serializer.toJson<String?>(customPromptTemplate),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ModelConfigsTableData copyWith({
    String? id,
    String? modelPath,
    int? contextSize,
    int? threads,
    int? batchSize,
    int? gpuLayers,
    String? samplingJson,
    Value<String?> promptFormatOverride = const Value.absent(),
    Value<String?> customPromptTemplate = const Value.absent(),
    DateTime? updatedAt,
  }) => ModelConfigsTableData(
    id: id ?? this.id,
    modelPath: modelPath ?? this.modelPath,
    contextSize: contextSize ?? this.contextSize,
    threads: threads ?? this.threads,
    batchSize: batchSize ?? this.batchSize,
    gpuLayers: gpuLayers ?? this.gpuLayers,
    samplingJson: samplingJson ?? this.samplingJson,
    promptFormatOverride: promptFormatOverride.present
        ? promptFormatOverride.value
        : this.promptFormatOverride,
    customPromptTemplate: customPromptTemplate.present
        ? customPromptTemplate.value
        : this.customPromptTemplate,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ModelConfigsTableData copyWithCompanion(ModelConfigsTableCompanion data) {
    return ModelConfigsTableData(
      id: data.id.present ? data.id.value : this.id,
      modelPath: data.modelPath.present ? data.modelPath.value : this.modelPath,
      contextSize: data.contextSize.present
          ? data.contextSize.value
          : this.contextSize,
      threads: data.threads.present ? data.threads.value : this.threads,
      batchSize: data.batchSize.present ? data.batchSize.value : this.batchSize,
      gpuLayers: data.gpuLayers.present ? data.gpuLayers.value : this.gpuLayers,
      samplingJson: data.samplingJson.present
          ? data.samplingJson.value
          : this.samplingJson,
      promptFormatOverride: data.promptFormatOverride.present
          ? data.promptFormatOverride.value
          : this.promptFormatOverride,
      customPromptTemplate: data.customPromptTemplate.present
          ? data.customPromptTemplate.value
          : this.customPromptTemplate,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ModelConfigsTableData(')
          ..write('id: $id, ')
          ..write('modelPath: $modelPath, ')
          ..write('contextSize: $contextSize, ')
          ..write('threads: $threads, ')
          ..write('batchSize: $batchSize, ')
          ..write('gpuLayers: $gpuLayers, ')
          ..write('samplingJson: $samplingJson, ')
          ..write('promptFormatOverride: $promptFormatOverride, ')
          ..write('customPromptTemplate: $customPromptTemplate, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    modelPath,
    contextSize,
    threads,
    batchSize,
    gpuLayers,
    samplingJson,
    promptFormatOverride,
    customPromptTemplate,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ModelConfigsTableData &&
          other.id == this.id &&
          other.modelPath == this.modelPath &&
          other.contextSize == this.contextSize &&
          other.threads == this.threads &&
          other.batchSize == this.batchSize &&
          other.gpuLayers == this.gpuLayers &&
          other.samplingJson == this.samplingJson &&
          other.promptFormatOverride == this.promptFormatOverride &&
          other.customPromptTemplate == this.customPromptTemplate &&
          other.updatedAt == this.updatedAt);
}

class ModelConfigsTableCompanion
    extends UpdateCompanion<ModelConfigsTableData> {
  final Value<String> id;
  final Value<String> modelPath;
  final Value<int> contextSize;
  final Value<int> threads;
  final Value<int> batchSize;
  final Value<int> gpuLayers;
  final Value<String> samplingJson;
  final Value<String?> promptFormatOverride;
  final Value<String?> customPromptTemplate;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ModelConfigsTableCompanion({
    this.id = const Value.absent(),
    this.modelPath = const Value.absent(),
    this.contextSize = const Value.absent(),
    this.threads = const Value.absent(),
    this.batchSize = const Value.absent(),
    this.gpuLayers = const Value.absent(),
    this.samplingJson = const Value.absent(),
    this.promptFormatOverride = const Value.absent(),
    this.customPromptTemplate = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ModelConfigsTableCompanion.insert({
    required String id,
    required String modelPath,
    required int contextSize,
    required int threads,
    required int batchSize,
    required int gpuLayers,
    required String samplingJson,
    this.promptFormatOverride = const Value.absent(),
    this.customPromptTemplate = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       modelPath = Value(modelPath),
       contextSize = Value(contextSize),
       threads = Value(threads),
       batchSize = Value(batchSize),
       gpuLayers = Value(gpuLayers),
       samplingJson = Value(samplingJson),
       updatedAt = Value(updatedAt);
  static Insertable<ModelConfigsTableData> custom({
    Expression<String>? id,
    Expression<String>? modelPath,
    Expression<int>? contextSize,
    Expression<int>? threads,
    Expression<int>? batchSize,
    Expression<int>? gpuLayers,
    Expression<String>? samplingJson,
    Expression<String>? promptFormatOverride,
    Expression<String>? customPromptTemplate,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (modelPath != null) 'model_path': modelPath,
      if (contextSize != null) 'context_size': contextSize,
      if (threads != null) 'threads': threads,
      if (batchSize != null) 'batch_size': batchSize,
      if (gpuLayers != null) 'gpu_layers': gpuLayers,
      if (samplingJson != null) 'sampling_json': samplingJson,
      if (promptFormatOverride != null)
        'prompt_format_override': promptFormatOverride,
      if (customPromptTemplate != null)
        'custom_prompt_template': customPromptTemplate,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ModelConfigsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? modelPath,
    Value<int>? contextSize,
    Value<int>? threads,
    Value<int>? batchSize,
    Value<int>? gpuLayers,
    Value<String>? samplingJson,
    Value<String?>? promptFormatOverride,
    Value<String?>? customPromptTemplate,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ModelConfigsTableCompanion(
      id: id ?? this.id,
      modelPath: modelPath ?? this.modelPath,
      contextSize: contextSize ?? this.contextSize,
      threads: threads ?? this.threads,
      batchSize: batchSize ?? this.batchSize,
      gpuLayers: gpuLayers ?? this.gpuLayers,
      samplingJson: samplingJson ?? this.samplingJson,
      promptFormatOverride: promptFormatOverride ?? this.promptFormatOverride,
      customPromptTemplate: customPromptTemplate ?? this.customPromptTemplate,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (modelPath.present) {
      map['model_path'] = Variable<String>(modelPath.value);
    }
    if (contextSize.present) {
      map['context_size'] = Variable<int>(contextSize.value);
    }
    if (threads.present) {
      map['threads'] = Variable<int>(threads.value);
    }
    if (batchSize.present) {
      map['batch_size'] = Variable<int>(batchSize.value);
    }
    if (gpuLayers.present) {
      map['gpu_layers'] = Variable<int>(gpuLayers.value);
    }
    if (samplingJson.present) {
      map['sampling_json'] = Variable<String>(samplingJson.value);
    }
    if (promptFormatOverride.present) {
      map['prompt_format_override'] = Variable<String>(
        promptFormatOverride.value,
      );
    }
    if (customPromptTemplate.present) {
      map['custom_prompt_template'] = Variable<String>(
        customPromptTemplate.value,
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ModelConfigsTableCompanion(')
          ..write('id: $id, ')
          ..write('modelPath: $modelPath, ')
          ..write('contextSize: $contextSize, ')
          ..write('threads: $threads, ')
          ..write('batchSize: $batchSize, ')
          ..write('gpuLayers: $gpuLayers, ')
          ..write('samplingJson: $samplingJson, ')
          ..write('promptFormatOverride: $promptFormatOverride, ')
          ..write('customPromptTemplate: $customPromptTemplate, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTableTable extends AppSettingsTable
    with TableInfo<$AppSettingsTableTable, AppSettingsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSettingsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsTableData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsTableTable createAlias(String alias) {
    return $AppSettingsTableTable(attachedDatabase, alias);
  }
}

class AppSettingsTableData extends DataClass
    implements Insertable<AppSettingsTableData> {
  final String key;
  final String value;
  const AppSettingsTableData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsTableCompanion(key: Value(key), value: Value(value));
  }

  factory AppSettingsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsTableData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppSettingsTableData copyWith({String? key, String? value}) =>
      AppSettingsTableData(key: key ?? this.key, value: value ?? this.value);
  AppSettingsTableData copyWithCompanion(AppSettingsTableCompanion data) {
    return AppSettingsTableData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsTableData(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsTableData &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsTableCompanion extends UpdateCompanion<AppSettingsTableData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsTableCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsTableCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSettingsTableData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsTableCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsTableCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsTableCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StoryKnowledgeTableTable extends StoryKnowledgeTable
    with TableInfo<$StoryKnowledgeTableTable, StoryKnowledgeTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoryKnowledgeTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chatIdMeta = const VerificationMeta('chatId');
  @override
  late final GeneratedColumn<String> chatId = GeneratedColumn<String>(
    'chat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES chats_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keywordsJsonMeta = const VerificationMeta(
    'keywordsJson',
  );
  @override
  late final GeneratedColumn<String> keywordsJson = GeneratedColumn<String>(
    'keywords_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _importanceMeta = const VerificationMeta(
    'importance',
  );
  @override
  late final GeneratedColumn<String> importance = GeneratedColumn<String>(
    'importance',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('medium'),
  );
  static const VerificationMeta _pinnedMeta = const VerificationMeta('pinned');
  @override
  late final GeneratedColumn<bool> pinned = GeneratedColumn<bool>(
    'pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.8),
  );
  static const VerificationMeta _lastChunkIndexMeta = const VerificationMeta(
    'lastChunkIndex',
  );
  @override
  late final GeneratedColumn<int> lastChunkIndex = GeneratedColumn<int>(
    'last_chunk_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    chatId,
    category,
    title,
    content,
    keywordsJson,
    importance,
    pinned,
    source,
    confidence,
    lastChunkIndex,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'story_knowledge_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoryKnowledgeTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('chat_id')) {
      context.handle(
        _chatIdMeta,
        chatId.isAcceptableOrUnknown(data['chat_id']!, _chatIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chatIdMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('keywords_json')) {
      context.handle(
        _keywordsJsonMeta,
        keywordsJson.isAcceptableOrUnknown(
          data['keywords_json']!,
          _keywordsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_keywordsJsonMeta);
    }
    if (data.containsKey('importance')) {
      context.handle(
        _importanceMeta,
        importance.isAcceptableOrUnknown(data['importance']!, _importanceMeta),
      );
    }
    if (data.containsKey('pinned')) {
      context.handle(
        _pinnedMeta,
        pinned.isAcceptableOrUnknown(data['pinned']!, _pinnedMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    }
    if (data.containsKey('last_chunk_index')) {
      context.handle(
        _lastChunkIndexMeta,
        lastChunkIndex.isAcceptableOrUnknown(
          data['last_chunk_index']!,
          _lastChunkIndexMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {chatId, category, title},
  ];
  @override
  StoryKnowledgeTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoryKnowledgeTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      chatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chat_id'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      keywordsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}keywords_json'],
      )!,
      importance: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}importance'],
      )!,
      pinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pinned'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      )!,
      lastChunkIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_chunk_index'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $StoryKnowledgeTableTable createAlias(String alias) {
    return $StoryKnowledgeTableTable(attachedDatabase, alias);
  }
}

class StoryKnowledgeTableData extends DataClass
    implements Insertable<StoryKnowledgeTableData> {
  final String id;
  final String chatId;
  final String category;
  final String title;
  final String content;
  final String keywordsJson;
  final String importance;
  final bool pinned;
  final String source;
  final double confidence;
  final int lastChunkIndex;
  final DateTime createdAt;
  final DateTime updatedAt;
  const StoryKnowledgeTableData({
    required this.id,
    required this.chatId,
    required this.category,
    required this.title,
    required this.content,
    required this.keywordsJson,
    required this.importance,
    required this.pinned,
    required this.source,
    required this.confidence,
    required this.lastChunkIndex,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['chat_id'] = Variable<String>(chatId);
    map['category'] = Variable<String>(category);
    map['title'] = Variable<String>(title);
    map['content'] = Variable<String>(content);
    map['keywords_json'] = Variable<String>(keywordsJson);
    map['importance'] = Variable<String>(importance);
    map['pinned'] = Variable<bool>(pinned);
    map['source'] = Variable<String>(source);
    map['confidence'] = Variable<double>(confidence);
    map['last_chunk_index'] = Variable<int>(lastChunkIndex);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  StoryKnowledgeTableCompanion toCompanion(bool nullToAbsent) {
    return StoryKnowledgeTableCompanion(
      id: Value(id),
      chatId: Value(chatId),
      category: Value(category),
      title: Value(title),
      content: Value(content),
      keywordsJson: Value(keywordsJson),
      importance: Value(importance),
      pinned: Value(pinned),
      source: Value(source),
      confidence: Value(confidence),
      lastChunkIndex: Value(lastChunkIndex),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory StoryKnowledgeTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoryKnowledgeTableData(
      id: serializer.fromJson<String>(json['id']),
      chatId: serializer.fromJson<String>(json['chatId']),
      category: serializer.fromJson<String>(json['category']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String>(json['content']),
      keywordsJson: serializer.fromJson<String>(json['keywordsJson']),
      importance: serializer.fromJson<String>(json['importance']),
      pinned: serializer.fromJson<bool>(json['pinned']),
      source: serializer.fromJson<String>(json['source']),
      confidence: serializer.fromJson<double>(json['confidence']),
      lastChunkIndex: serializer.fromJson<int>(json['lastChunkIndex']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'chatId': serializer.toJson<String>(chatId),
      'category': serializer.toJson<String>(category),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String>(content),
      'keywordsJson': serializer.toJson<String>(keywordsJson),
      'importance': serializer.toJson<String>(importance),
      'pinned': serializer.toJson<bool>(pinned),
      'source': serializer.toJson<String>(source),
      'confidence': serializer.toJson<double>(confidence),
      'lastChunkIndex': serializer.toJson<int>(lastChunkIndex),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  StoryKnowledgeTableData copyWith({
    String? id,
    String? chatId,
    String? category,
    String? title,
    String? content,
    String? keywordsJson,
    String? importance,
    bool? pinned,
    String? source,
    double? confidence,
    int? lastChunkIndex,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => StoryKnowledgeTableData(
    id: id ?? this.id,
    chatId: chatId ?? this.chatId,
    category: category ?? this.category,
    title: title ?? this.title,
    content: content ?? this.content,
    keywordsJson: keywordsJson ?? this.keywordsJson,
    importance: importance ?? this.importance,
    pinned: pinned ?? this.pinned,
    source: source ?? this.source,
    confidence: confidence ?? this.confidence,
    lastChunkIndex: lastChunkIndex ?? this.lastChunkIndex,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  StoryKnowledgeTableData copyWithCompanion(StoryKnowledgeTableCompanion data) {
    return StoryKnowledgeTableData(
      id: data.id.present ? data.id.value : this.id,
      chatId: data.chatId.present ? data.chatId.value : this.chatId,
      category: data.category.present ? data.category.value : this.category,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      keywordsJson: data.keywordsJson.present
          ? data.keywordsJson.value
          : this.keywordsJson,
      importance: data.importance.present
          ? data.importance.value
          : this.importance,
      pinned: data.pinned.present ? data.pinned.value : this.pinned,
      source: data.source.present ? data.source.value : this.source,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      lastChunkIndex: data.lastChunkIndex.present
          ? data.lastChunkIndex.value
          : this.lastChunkIndex,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoryKnowledgeTableData(')
          ..write('id: $id, ')
          ..write('chatId: $chatId, ')
          ..write('category: $category, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('keywordsJson: $keywordsJson, ')
          ..write('importance: $importance, ')
          ..write('pinned: $pinned, ')
          ..write('source: $source, ')
          ..write('confidence: $confidence, ')
          ..write('lastChunkIndex: $lastChunkIndex, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    chatId,
    category,
    title,
    content,
    keywordsJson,
    importance,
    pinned,
    source,
    confidence,
    lastChunkIndex,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoryKnowledgeTableData &&
          other.id == this.id &&
          other.chatId == this.chatId &&
          other.category == this.category &&
          other.title == this.title &&
          other.content == this.content &&
          other.keywordsJson == this.keywordsJson &&
          other.importance == this.importance &&
          other.pinned == this.pinned &&
          other.source == this.source &&
          other.confidence == this.confidence &&
          other.lastChunkIndex == this.lastChunkIndex &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class StoryKnowledgeTableCompanion
    extends UpdateCompanion<StoryKnowledgeTableData> {
  final Value<String> id;
  final Value<String> chatId;
  final Value<String> category;
  final Value<String> title;
  final Value<String> content;
  final Value<String> keywordsJson;
  final Value<String> importance;
  final Value<bool> pinned;
  final Value<String> source;
  final Value<double> confidence;
  final Value<int> lastChunkIndex;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const StoryKnowledgeTableCompanion({
    this.id = const Value.absent(),
    this.chatId = const Value.absent(),
    this.category = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.keywordsJson = const Value.absent(),
    this.importance = const Value.absent(),
    this.pinned = const Value.absent(),
    this.source = const Value.absent(),
    this.confidence = const Value.absent(),
    this.lastChunkIndex = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoryKnowledgeTableCompanion.insert({
    required String id,
    required String chatId,
    required String category,
    required String title,
    required String content,
    required String keywordsJson,
    this.importance = const Value.absent(),
    this.pinned = const Value.absent(),
    required String source,
    this.confidence = const Value.absent(),
    this.lastChunkIndex = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       chatId = Value(chatId),
       category = Value(category),
       title = Value(title),
       content = Value(content),
       keywordsJson = Value(keywordsJson),
       source = Value(source),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<StoryKnowledgeTableData> custom({
    Expression<String>? id,
    Expression<String>? chatId,
    Expression<String>? category,
    Expression<String>? title,
    Expression<String>? content,
    Expression<String>? keywordsJson,
    Expression<String>? importance,
    Expression<bool>? pinned,
    Expression<String>? source,
    Expression<double>? confidence,
    Expression<int>? lastChunkIndex,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (chatId != null) 'chat_id': chatId,
      if (category != null) 'category': category,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (keywordsJson != null) 'keywords_json': keywordsJson,
      if (importance != null) 'importance': importance,
      if (pinned != null) 'pinned': pinned,
      if (source != null) 'source': source,
      if (confidence != null) 'confidence': confidence,
      if (lastChunkIndex != null) 'last_chunk_index': lastChunkIndex,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoryKnowledgeTableCompanion copyWith({
    Value<String>? id,
    Value<String>? chatId,
    Value<String>? category,
    Value<String>? title,
    Value<String>? content,
    Value<String>? keywordsJson,
    Value<String>? importance,
    Value<bool>? pinned,
    Value<String>? source,
    Value<double>? confidence,
    Value<int>? lastChunkIndex,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return StoryKnowledgeTableCompanion(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      category: category ?? this.category,
      title: title ?? this.title,
      content: content ?? this.content,
      keywordsJson: keywordsJson ?? this.keywordsJson,
      importance: importance ?? this.importance,
      pinned: pinned ?? this.pinned,
      source: source ?? this.source,
      confidence: confidence ?? this.confidence,
      lastChunkIndex: lastChunkIndex ?? this.lastChunkIndex,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (chatId.present) {
      map['chat_id'] = Variable<String>(chatId.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (keywordsJson.present) {
      map['keywords_json'] = Variable<String>(keywordsJson.value);
    }
    if (importance.present) {
      map['importance'] = Variable<String>(importance.value);
    }
    if (pinned.present) {
      map['pinned'] = Variable<bool>(pinned.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (lastChunkIndex.present) {
      map['last_chunk_index'] = Variable<int>(lastChunkIndex.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoryKnowledgeTableCompanion(')
          ..write('id: $id, ')
          ..write('chatId: $chatId, ')
          ..write('category: $category, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('keywordsJson: $keywordsJson, ')
          ..write('importance: $importance, ')
          ..write('pinned: $pinned, ')
          ..write('source: $source, ')
          ..write('confidence: $confidence, ')
          ..write('lastChunkIndex: $lastChunkIndex, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChatDetectedEntitiesTableTable extends ChatDetectedEntitiesTable
    with
        TableInfo<
          $ChatDetectedEntitiesTableTable,
          ChatDetectedEntitiesTableData
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChatDetectedEntitiesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chatIdMeta = const VerificationMeta('chatId');
  @override
  late final GeneratedColumn<String> chatId = GeneratedColumn<String>(
    'chat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES chats_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _characterNameMeta = const VerificationMeta(
    'characterName',
  );
  @override
  late final GeneratedColumn<String> characterName = GeneratedColumn<String>(
    'character_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedNameMeta = const VerificationMeta(
    'normalizedName',
  );
  @override
  late final GeneratedColumn<String> normalizedName = GeneratedColumn<String>(
    'normalized_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _universeMeta = const VerificationMeta(
    'universe',
  );
  @override
  late final GeneratedColumn<String> universe = GeneratedColumn<String>(
    'universe',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currentImageUrlMeta = const VerificationMeta(
    'currentImageUrl',
  );
  @override
  late final GeneratedColumn<String> currentImageUrl = GeneratedColumn<String>(
    'current_image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localImagePathMeta = const VerificationMeta(
    'localImagePath',
  );
  @override
  late final GeneratedColumn<String> localImagePath = GeneratedColumn<String>(
    'local_image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageSourceMeta = const VerificationMeta(
    'imageSource',
  );
  @override
  late final GeneratedColumn<String> imageSource = GeneratedColumn<String>(
    'image_source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _firstSeenMeta = const VerificationMeta(
    'firstSeen',
  );
  @override
  late final GeneratedColumn<int> firstSeen = GeneratedColumn<int>(
    'first_seen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSeenMeta = const VerificationMeta(
    'lastSeen',
  );
  @override
  late final GeneratedColumn<int> lastSeen = GeneratedColumn<int>(
    'last_seen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isLockedMeta = const VerificationMeta(
    'isLocked',
  );
  @override
  late final GeneratedColumn<bool> isLocked = GeneratedColumn<bool>(
    'is_locked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_locked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _searchStatusMeta = const VerificationMeta(
    'searchStatus',
  );
  @override
  late final GeneratedColumn<String> searchStatus = GeneratedColumn<String>(
    'search_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _lastSearchTimeMeta = const VerificationMeta(
    'lastSearchTime',
  );
  @override
  late final GeneratedColumn<int> lastSearchTime = GeneratedColumn<int>(
    'last_search_time',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _mediaTypeMeta = const VerificationMeta(
    'mediaType',
  );
  @override
  late final GeneratedColumn<String> mediaType = GeneratedColumn<String>(
    'media_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fandomWikiMeta = const VerificationMeta(
    'fandomWiki',
  );
  @override
  late final GeneratedColumn<String> fandomWiki = GeneratedColumn<String>(
    'fandom_wiki',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _detectedNameMeta = const VerificationMeta(
    'detectedName',
  );
  @override
  late final GeneratedColumn<String> detectedName = GeneratedColumn<String>(
    'detected_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _resolvedPageTitleMeta = const VerificationMeta(
    'resolvedPageTitle',
  );
  @override
  late final GeneratedColumn<String> resolvedPageTitle =
      GeneratedColumn<String>(
        'resolved_page_title',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _imageProviderMeta = const VerificationMeta(
    'imageProvider',
  );
  @override
  late final GeneratedColumn<String> imageProvider = GeneratedColumn<String>(
    'image_provider',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _failureReasonMeta = const VerificationMeta(
    'failureReason',
  );
  @override
  late final GeneratedColumn<String> failureReason = GeneratedColumn<String>(
    'failure_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aliasesJsonMeta = const VerificationMeta(
    'aliasesJson',
  );
  @override
  late final GeneratedColumn<String> aliasesJson = GeneratedColumn<String>(
    'aliases_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _extensionsJsonMeta = const VerificationMeta(
    'extensionsJson',
  );
  @override
  late final GeneratedColumn<String> extensionsJson = GeneratedColumn<String>(
    'extensions_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    chatId,
    characterName,
    normalizedName,
    universe,
    currentImageUrl,
    localImagePath,
    imageSource,
    firstSeen,
    lastSeen,
    isLocked,
    searchStatus,
    lastSearchTime,
    mediaType,
    fandomWiki,
    detectedName,
    resolvedPageTitle,
    imageProvider,
    imageUrl,
    failureReason,
    aliasesJson,
    extensionsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chat_detected_entities_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChatDetectedEntitiesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('chat_id')) {
      context.handle(
        _chatIdMeta,
        chatId.isAcceptableOrUnknown(data['chat_id']!, _chatIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chatIdMeta);
    }
    if (data.containsKey('character_name')) {
      context.handle(
        _characterNameMeta,
        characterName.isAcceptableOrUnknown(
          data['character_name']!,
          _characterNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_characterNameMeta);
    }
    if (data.containsKey('normalized_name')) {
      context.handle(
        _normalizedNameMeta,
        normalizedName.isAcceptableOrUnknown(
          data['normalized_name']!,
          _normalizedNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedNameMeta);
    }
    if (data.containsKey('universe')) {
      context.handle(
        _universeMeta,
        universe.isAcceptableOrUnknown(data['universe']!, _universeMeta),
      );
    }
    if (data.containsKey('current_image_url')) {
      context.handle(
        _currentImageUrlMeta,
        currentImageUrl.isAcceptableOrUnknown(
          data['current_image_url']!,
          _currentImageUrlMeta,
        ),
      );
    }
    if (data.containsKey('local_image_path')) {
      context.handle(
        _localImagePathMeta,
        localImagePath.isAcceptableOrUnknown(
          data['local_image_path']!,
          _localImagePathMeta,
        ),
      );
    }
    if (data.containsKey('image_source')) {
      context.handle(
        _imageSourceMeta,
        imageSource.isAcceptableOrUnknown(
          data['image_source']!,
          _imageSourceMeta,
        ),
      );
    }
    if (data.containsKey('first_seen')) {
      context.handle(
        _firstSeenMeta,
        firstSeen.isAcceptableOrUnknown(data['first_seen']!, _firstSeenMeta),
      );
    } else if (isInserting) {
      context.missing(_firstSeenMeta);
    }
    if (data.containsKey('last_seen')) {
      context.handle(
        _lastSeenMeta,
        lastSeen.isAcceptableOrUnknown(data['last_seen']!, _lastSeenMeta),
      );
    } else if (isInserting) {
      context.missing(_lastSeenMeta);
    }
    if (data.containsKey('is_locked')) {
      context.handle(
        _isLockedMeta,
        isLocked.isAcceptableOrUnknown(data['is_locked']!, _isLockedMeta),
      );
    }
    if (data.containsKey('search_status')) {
      context.handle(
        _searchStatusMeta,
        searchStatus.isAcceptableOrUnknown(
          data['search_status']!,
          _searchStatusMeta,
        ),
      );
    }
    if (data.containsKey('last_search_time')) {
      context.handle(
        _lastSearchTimeMeta,
        lastSearchTime.isAcceptableOrUnknown(
          data['last_search_time']!,
          _lastSearchTimeMeta,
        ),
      );
    }
    if (data.containsKey('media_type')) {
      context.handle(
        _mediaTypeMeta,
        mediaType.isAcceptableOrUnknown(data['media_type']!, _mediaTypeMeta),
      );
    }
    if (data.containsKey('fandom_wiki')) {
      context.handle(
        _fandomWikiMeta,
        fandomWiki.isAcceptableOrUnknown(data['fandom_wiki']!, _fandomWikiMeta),
      );
    }
    if (data.containsKey('detected_name')) {
      context.handle(
        _detectedNameMeta,
        detectedName.isAcceptableOrUnknown(
          data['detected_name']!,
          _detectedNameMeta,
        ),
      );
    }
    if (data.containsKey('resolved_page_title')) {
      context.handle(
        _resolvedPageTitleMeta,
        resolvedPageTitle.isAcceptableOrUnknown(
          data['resolved_page_title']!,
          _resolvedPageTitleMeta,
        ),
      );
    }
    if (data.containsKey('image_provider')) {
      context.handle(
        _imageProviderMeta,
        imageProvider.isAcceptableOrUnknown(
          data['image_provider']!,
          _imageProviderMeta,
        ),
      );
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('failure_reason')) {
      context.handle(
        _failureReasonMeta,
        failureReason.isAcceptableOrUnknown(
          data['failure_reason']!,
          _failureReasonMeta,
        ),
      );
    }
    if (data.containsKey('aliases_json')) {
      context.handle(
        _aliasesJsonMeta,
        aliasesJson.isAcceptableOrUnknown(
          data['aliases_json']!,
          _aliasesJsonMeta,
        ),
      );
    }
    if (data.containsKey('extensions_json')) {
      context.handle(
        _extensionsJsonMeta,
        extensionsJson.isAcceptableOrUnknown(
          data['extensions_json']!,
          _extensionsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {chatId, normalizedName},
  ];
  @override
  ChatDetectedEntitiesTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChatDetectedEntitiesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      chatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chat_id'],
      )!,
      characterName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}character_name'],
      )!,
      normalizedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_name'],
      )!,
      universe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}universe'],
      ),
      currentImageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}current_image_url'],
      ),
      localImagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_image_path'],
      ),
      imageSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_source'],
      ),
      firstSeen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_seen'],
      )!,
      lastSeen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_seen'],
      )!,
      isLocked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_locked'],
      )!,
      searchStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}search_status'],
      )!,
      lastSearchTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_search_time'],
      )!,
      mediaType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_type'],
      ),
      fandomWiki: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fandom_wiki'],
      ),
      detectedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detected_name'],
      ),
      resolvedPageTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resolved_page_title'],
      ),
      imageProvider: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_provider'],
      ),
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      failureReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}failure_reason'],
      ),
      aliasesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aliases_json'],
      ),
      extensionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extensions_json'],
      ),
    );
  }

  @override
  $ChatDetectedEntitiesTableTable createAlias(String alias) {
    return $ChatDetectedEntitiesTableTable(attachedDatabase, alias);
  }
}

class ChatDetectedEntitiesTableData extends DataClass
    implements Insertable<ChatDetectedEntitiesTableData> {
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
  final String? mediaType;
  final String? fandomWiki;
  final String? detectedName;
  final String? resolvedPageTitle;
  final String? imageProvider;
  final String? imageUrl;
  final String? failureReason;
  final String? aliasesJson;
  final String? extensionsJson;
  const ChatDetectedEntitiesTableData({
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
    required this.isLocked,
    required this.searchStatus,
    required this.lastSearchTime,
    this.mediaType,
    this.fandomWiki,
    this.detectedName,
    this.resolvedPageTitle,
    this.imageProvider,
    this.imageUrl,
    this.failureReason,
    this.aliasesJson,
    this.extensionsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['chat_id'] = Variable<String>(chatId);
    map['character_name'] = Variable<String>(characterName);
    map['normalized_name'] = Variable<String>(normalizedName);
    if (!nullToAbsent || universe != null) {
      map['universe'] = Variable<String>(universe);
    }
    if (!nullToAbsent || currentImageUrl != null) {
      map['current_image_url'] = Variable<String>(currentImageUrl);
    }
    if (!nullToAbsent || localImagePath != null) {
      map['local_image_path'] = Variable<String>(localImagePath);
    }
    if (!nullToAbsent || imageSource != null) {
      map['image_source'] = Variable<String>(imageSource);
    }
    map['first_seen'] = Variable<int>(firstSeen);
    map['last_seen'] = Variable<int>(lastSeen);
    map['is_locked'] = Variable<bool>(isLocked);
    map['search_status'] = Variable<String>(searchStatus);
    map['last_search_time'] = Variable<int>(lastSearchTime);
    if (!nullToAbsent || mediaType != null) {
      map['media_type'] = Variable<String>(mediaType);
    }
    if (!nullToAbsent || fandomWiki != null) {
      map['fandom_wiki'] = Variable<String>(fandomWiki);
    }
    if (!nullToAbsent || detectedName != null) {
      map['detected_name'] = Variable<String>(detectedName);
    }
    if (!nullToAbsent || resolvedPageTitle != null) {
      map['resolved_page_title'] = Variable<String>(resolvedPageTitle);
    }
    if (!nullToAbsent || imageProvider != null) {
      map['image_provider'] = Variable<String>(imageProvider);
    }
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    if (!nullToAbsent || failureReason != null) {
      map['failure_reason'] = Variable<String>(failureReason);
    }
    if (!nullToAbsent || aliasesJson != null) {
      map['aliases_json'] = Variable<String>(aliasesJson);
    }
    if (!nullToAbsent || extensionsJson != null) {
      map['extensions_json'] = Variable<String>(extensionsJson);
    }
    return map;
  }

  ChatDetectedEntitiesTableCompanion toCompanion(bool nullToAbsent) {
    return ChatDetectedEntitiesTableCompanion(
      id: Value(id),
      chatId: Value(chatId),
      characterName: Value(characterName),
      normalizedName: Value(normalizedName),
      universe: universe == null && nullToAbsent
          ? const Value.absent()
          : Value(universe),
      currentImageUrl: currentImageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(currentImageUrl),
      localImagePath: localImagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(localImagePath),
      imageSource: imageSource == null && nullToAbsent
          ? const Value.absent()
          : Value(imageSource),
      firstSeen: Value(firstSeen),
      lastSeen: Value(lastSeen),
      isLocked: Value(isLocked),
      searchStatus: Value(searchStatus),
      lastSearchTime: Value(lastSearchTime),
      mediaType: mediaType == null && nullToAbsent
          ? const Value.absent()
          : Value(mediaType),
      fandomWiki: fandomWiki == null && nullToAbsent
          ? const Value.absent()
          : Value(fandomWiki),
      detectedName: detectedName == null && nullToAbsent
          ? const Value.absent()
          : Value(detectedName),
      resolvedPageTitle: resolvedPageTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(resolvedPageTitle),
      imageProvider: imageProvider == null && nullToAbsent
          ? const Value.absent()
          : Value(imageProvider),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      failureReason: failureReason == null && nullToAbsent
          ? const Value.absent()
          : Value(failureReason),
      aliasesJson: aliasesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(aliasesJson),
      extensionsJson: extensionsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(extensionsJson),
    );
  }

  factory ChatDetectedEntitiesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChatDetectedEntitiesTableData(
      id: serializer.fromJson<String>(json['id']),
      chatId: serializer.fromJson<String>(json['chatId']),
      characterName: serializer.fromJson<String>(json['characterName']),
      normalizedName: serializer.fromJson<String>(json['normalizedName']),
      universe: serializer.fromJson<String?>(json['universe']),
      currentImageUrl: serializer.fromJson<String?>(json['currentImageUrl']),
      localImagePath: serializer.fromJson<String?>(json['localImagePath']),
      imageSource: serializer.fromJson<String?>(json['imageSource']),
      firstSeen: serializer.fromJson<int>(json['firstSeen']),
      lastSeen: serializer.fromJson<int>(json['lastSeen']),
      isLocked: serializer.fromJson<bool>(json['isLocked']),
      searchStatus: serializer.fromJson<String>(json['searchStatus']),
      lastSearchTime: serializer.fromJson<int>(json['lastSearchTime']),
      mediaType: serializer.fromJson<String?>(json['mediaType']),
      fandomWiki: serializer.fromJson<String?>(json['fandomWiki']),
      detectedName: serializer.fromJson<String?>(json['detectedName']),
      resolvedPageTitle: serializer.fromJson<String?>(
        json['resolvedPageTitle'],
      ),
      imageProvider: serializer.fromJson<String?>(json['imageProvider']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      failureReason: serializer.fromJson<String?>(json['failureReason']),
      aliasesJson: serializer.fromJson<String?>(json['aliasesJson']),
      extensionsJson: serializer.fromJson<String?>(json['extensionsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'chatId': serializer.toJson<String>(chatId),
      'characterName': serializer.toJson<String>(characterName),
      'normalizedName': serializer.toJson<String>(normalizedName),
      'universe': serializer.toJson<String?>(universe),
      'currentImageUrl': serializer.toJson<String?>(currentImageUrl),
      'localImagePath': serializer.toJson<String?>(localImagePath),
      'imageSource': serializer.toJson<String?>(imageSource),
      'firstSeen': serializer.toJson<int>(firstSeen),
      'lastSeen': serializer.toJson<int>(lastSeen),
      'isLocked': serializer.toJson<bool>(isLocked),
      'searchStatus': serializer.toJson<String>(searchStatus),
      'lastSearchTime': serializer.toJson<int>(lastSearchTime),
      'mediaType': serializer.toJson<String?>(mediaType),
      'fandomWiki': serializer.toJson<String?>(fandomWiki),
      'detectedName': serializer.toJson<String?>(detectedName),
      'resolvedPageTitle': serializer.toJson<String?>(resolvedPageTitle),
      'imageProvider': serializer.toJson<String?>(imageProvider),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'failureReason': serializer.toJson<String?>(failureReason),
      'aliasesJson': serializer.toJson<String?>(aliasesJson),
      'extensionsJson': serializer.toJson<String?>(extensionsJson),
    };
  }

  ChatDetectedEntitiesTableData copyWith({
    String? id,
    String? chatId,
    String? characterName,
    String? normalizedName,
    Value<String?> universe = const Value.absent(),
    Value<String?> currentImageUrl = const Value.absent(),
    Value<String?> localImagePath = const Value.absent(),
    Value<String?> imageSource = const Value.absent(),
    int? firstSeen,
    int? lastSeen,
    bool? isLocked,
    String? searchStatus,
    int? lastSearchTime,
    Value<String?> mediaType = const Value.absent(),
    Value<String?> fandomWiki = const Value.absent(),
    Value<String?> detectedName = const Value.absent(),
    Value<String?> resolvedPageTitle = const Value.absent(),
    Value<String?> imageProvider = const Value.absent(),
    Value<String?> imageUrl = const Value.absent(),
    Value<String?> failureReason = const Value.absent(),
    Value<String?> aliasesJson = const Value.absent(),
    Value<String?> extensionsJson = const Value.absent(),
  }) => ChatDetectedEntitiesTableData(
    id: id ?? this.id,
    chatId: chatId ?? this.chatId,
    characterName: characterName ?? this.characterName,
    normalizedName: normalizedName ?? this.normalizedName,
    universe: universe.present ? universe.value : this.universe,
    currentImageUrl: currentImageUrl.present
        ? currentImageUrl.value
        : this.currentImageUrl,
    localImagePath: localImagePath.present
        ? localImagePath.value
        : this.localImagePath,
    imageSource: imageSource.present ? imageSource.value : this.imageSource,
    firstSeen: firstSeen ?? this.firstSeen,
    lastSeen: lastSeen ?? this.lastSeen,
    isLocked: isLocked ?? this.isLocked,
    searchStatus: searchStatus ?? this.searchStatus,
    lastSearchTime: lastSearchTime ?? this.lastSearchTime,
    mediaType: mediaType.present ? mediaType.value : this.mediaType,
    fandomWiki: fandomWiki.present ? fandomWiki.value : this.fandomWiki,
    detectedName: detectedName.present ? detectedName.value : this.detectedName,
    resolvedPageTitle: resolvedPageTitle.present
        ? resolvedPageTitle.value
        : this.resolvedPageTitle,
    imageProvider: imageProvider.present
        ? imageProvider.value
        : this.imageProvider,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    failureReason: failureReason.present
        ? failureReason.value
        : this.failureReason,
    aliasesJson: aliasesJson.present ? aliasesJson.value : this.aliasesJson,
    extensionsJson: extensionsJson.present
        ? extensionsJson.value
        : this.extensionsJson,
  );
  ChatDetectedEntitiesTableData copyWithCompanion(
    ChatDetectedEntitiesTableCompanion data,
  ) {
    return ChatDetectedEntitiesTableData(
      id: data.id.present ? data.id.value : this.id,
      chatId: data.chatId.present ? data.chatId.value : this.chatId,
      characterName: data.characterName.present
          ? data.characterName.value
          : this.characterName,
      normalizedName: data.normalizedName.present
          ? data.normalizedName.value
          : this.normalizedName,
      universe: data.universe.present ? data.universe.value : this.universe,
      currentImageUrl: data.currentImageUrl.present
          ? data.currentImageUrl.value
          : this.currentImageUrl,
      localImagePath: data.localImagePath.present
          ? data.localImagePath.value
          : this.localImagePath,
      imageSource: data.imageSource.present
          ? data.imageSource.value
          : this.imageSource,
      firstSeen: data.firstSeen.present ? data.firstSeen.value : this.firstSeen,
      lastSeen: data.lastSeen.present ? data.lastSeen.value : this.lastSeen,
      isLocked: data.isLocked.present ? data.isLocked.value : this.isLocked,
      searchStatus: data.searchStatus.present
          ? data.searchStatus.value
          : this.searchStatus,
      lastSearchTime: data.lastSearchTime.present
          ? data.lastSearchTime.value
          : this.lastSearchTime,
      mediaType: data.mediaType.present ? data.mediaType.value : this.mediaType,
      fandomWiki: data.fandomWiki.present
          ? data.fandomWiki.value
          : this.fandomWiki,
      detectedName: data.detectedName.present
          ? data.detectedName.value
          : this.detectedName,
      resolvedPageTitle: data.resolvedPageTitle.present
          ? data.resolvedPageTitle.value
          : this.resolvedPageTitle,
      imageProvider: data.imageProvider.present
          ? data.imageProvider.value
          : this.imageProvider,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      failureReason: data.failureReason.present
          ? data.failureReason.value
          : this.failureReason,
      aliasesJson: data.aliasesJson.present
          ? data.aliasesJson.value
          : this.aliasesJson,
      extensionsJson: data.extensionsJson.present
          ? data.extensionsJson.value
          : this.extensionsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChatDetectedEntitiesTableData(')
          ..write('id: $id, ')
          ..write('chatId: $chatId, ')
          ..write('characterName: $characterName, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('universe: $universe, ')
          ..write('currentImageUrl: $currentImageUrl, ')
          ..write('localImagePath: $localImagePath, ')
          ..write('imageSource: $imageSource, ')
          ..write('firstSeen: $firstSeen, ')
          ..write('lastSeen: $lastSeen, ')
          ..write('isLocked: $isLocked, ')
          ..write('searchStatus: $searchStatus, ')
          ..write('lastSearchTime: $lastSearchTime, ')
          ..write('mediaType: $mediaType, ')
          ..write('fandomWiki: $fandomWiki, ')
          ..write('detectedName: $detectedName, ')
          ..write('resolvedPageTitle: $resolvedPageTitle, ')
          ..write('imageProvider: $imageProvider, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('failureReason: $failureReason, ')
          ..write('aliasesJson: $aliasesJson, ')
          ..write('extensionsJson: $extensionsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    chatId,
    characterName,
    normalizedName,
    universe,
    currentImageUrl,
    localImagePath,
    imageSource,
    firstSeen,
    lastSeen,
    isLocked,
    searchStatus,
    lastSearchTime,
    mediaType,
    fandomWiki,
    detectedName,
    resolvedPageTitle,
    imageProvider,
    imageUrl,
    failureReason,
    aliasesJson,
    extensionsJson,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChatDetectedEntitiesTableData &&
          other.id == this.id &&
          other.chatId == this.chatId &&
          other.characterName == this.characterName &&
          other.normalizedName == this.normalizedName &&
          other.universe == this.universe &&
          other.currentImageUrl == this.currentImageUrl &&
          other.localImagePath == this.localImagePath &&
          other.imageSource == this.imageSource &&
          other.firstSeen == this.firstSeen &&
          other.lastSeen == this.lastSeen &&
          other.isLocked == this.isLocked &&
          other.searchStatus == this.searchStatus &&
          other.lastSearchTime == this.lastSearchTime &&
          other.mediaType == this.mediaType &&
          other.fandomWiki == this.fandomWiki &&
          other.detectedName == this.detectedName &&
          other.resolvedPageTitle == this.resolvedPageTitle &&
          other.imageProvider == this.imageProvider &&
          other.imageUrl == this.imageUrl &&
          other.failureReason == this.failureReason &&
          other.aliasesJson == this.aliasesJson &&
          other.extensionsJson == this.extensionsJson);
}

class ChatDetectedEntitiesTableCompanion
    extends UpdateCompanion<ChatDetectedEntitiesTableData> {
  final Value<String> id;
  final Value<String> chatId;
  final Value<String> characterName;
  final Value<String> normalizedName;
  final Value<String?> universe;
  final Value<String?> currentImageUrl;
  final Value<String?> localImagePath;
  final Value<String?> imageSource;
  final Value<int> firstSeen;
  final Value<int> lastSeen;
  final Value<bool> isLocked;
  final Value<String> searchStatus;
  final Value<int> lastSearchTime;
  final Value<String?> mediaType;
  final Value<String?> fandomWiki;
  final Value<String?> detectedName;
  final Value<String?> resolvedPageTitle;
  final Value<String?> imageProvider;
  final Value<String?> imageUrl;
  final Value<String?> failureReason;
  final Value<String?> aliasesJson;
  final Value<String?> extensionsJson;
  final Value<int> rowid;
  const ChatDetectedEntitiesTableCompanion({
    this.id = const Value.absent(),
    this.chatId = const Value.absent(),
    this.characterName = const Value.absent(),
    this.normalizedName = const Value.absent(),
    this.universe = const Value.absent(),
    this.currentImageUrl = const Value.absent(),
    this.localImagePath = const Value.absent(),
    this.imageSource = const Value.absent(),
    this.firstSeen = const Value.absent(),
    this.lastSeen = const Value.absent(),
    this.isLocked = const Value.absent(),
    this.searchStatus = const Value.absent(),
    this.lastSearchTime = const Value.absent(),
    this.mediaType = const Value.absent(),
    this.fandomWiki = const Value.absent(),
    this.detectedName = const Value.absent(),
    this.resolvedPageTitle = const Value.absent(),
    this.imageProvider = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.failureReason = const Value.absent(),
    this.aliasesJson = const Value.absent(),
    this.extensionsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChatDetectedEntitiesTableCompanion.insert({
    required String id,
    required String chatId,
    required String characterName,
    required String normalizedName,
    this.universe = const Value.absent(),
    this.currentImageUrl = const Value.absent(),
    this.localImagePath = const Value.absent(),
    this.imageSource = const Value.absent(),
    required int firstSeen,
    required int lastSeen,
    this.isLocked = const Value.absent(),
    this.searchStatus = const Value.absent(),
    this.lastSearchTime = const Value.absent(),
    this.mediaType = const Value.absent(),
    this.fandomWiki = const Value.absent(),
    this.detectedName = const Value.absent(),
    this.resolvedPageTitle = const Value.absent(),
    this.imageProvider = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.failureReason = const Value.absent(),
    this.aliasesJson = const Value.absent(),
    this.extensionsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       chatId = Value(chatId),
       characterName = Value(characterName),
       normalizedName = Value(normalizedName),
       firstSeen = Value(firstSeen),
       lastSeen = Value(lastSeen);
  static Insertable<ChatDetectedEntitiesTableData> custom({
    Expression<String>? id,
    Expression<String>? chatId,
    Expression<String>? characterName,
    Expression<String>? normalizedName,
    Expression<String>? universe,
    Expression<String>? currentImageUrl,
    Expression<String>? localImagePath,
    Expression<String>? imageSource,
    Expression<int>? firstSeen,
    Expression<int>? lastSeen,
    Expression<bool>? isLocked,
    Expression<String>? searchStatus,
    Expression<int>? lastSearchTime,
    Expression<String>? mediaType,
    Expression<String>? fandomWiki,
    Expression<String>? detectedName,
    Expression<String>? resolvedPageTitle,
    Expression<String>? imageProvider,
    Expression<String>? imageUrl,
    Expression<String>? failureReason,
    Expression<String>? aliasesJson,
    Expression<String>? extensionsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (chatId != null) 'chat_id': chatId,
      if (characterName != null) 'character_name': characterName,
      if (normalizedName != null) 'normalized_name': normalizedName,
      if (universe != null) 'universe': universe,
      if (currentImageUrl != null) 'current_image_url': currentImageUrl,
      if (localImagePath != null) 'local_image_path': localImagePath,
      if (imageSource != null) 'image_source': imageSource,
      if (firstSeen != null) 'first_seen': firstSeen,
      if (lastSeen != null) 'last_seen': lastSeen,
      if (isLocked != null) 'is_locked': isLocked,
      if (searchStatus != null) 'search_status': searchStatus,
      if (lastSearchTime != null) 'last_search_time': lastSearchTime,
      if (mediaType != null) 'media_type': mediaType,
      if (fandomWiki != null) 'fandom_wiki': fandomWiki,
      if (detectedName != null) 'detected_name': detectedName,
      if (resolvedPageTitle != null) 'resolved_page_title': resolvedPageTitle,
      if (imageProvider != null) 'image_provider': imageProvider,
      if (imageUrl != null) 'image_url': imageUrl,
      if (failureReason != null) 'failure_reason': failureReason,
      if (aliasesJson != null) 'aliases_json': aliasesJson,
      if (extensionsJson != null) 'extensions_json': extensionsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChatDetectedEntitiesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? chatId,
    Value<String>? characterName,
    Value<String>? normalizedName,
    Value<String?>? universe,
    Value<String?>? currentImageUrl,
    Value<String?>? localImagePath,
    Value<String?>? imageSource,
    Value<int>? firstSeen,
    Value<int>? lastSeen,
    Value<bool>? isLocked,
    Value<String>? searchStatus,
    Value<int>? lastSearchTime,
    Value<String?>? mediaType,
    Value<String?>? fandomWiki,
    Value<String?>? detectedName,
    Value<String?>? resolvedPageTitle,
    Value<String?>? imageProvider,
    Value<String?>? imageUrl,
    Value<String?>? failureReason,
    Value<String?>? aliasesJson,
    Value<String?>? extensionsJson,
    Value<int>? rowid,
  }) {
    return ChatDetectedEntitiesTableCompanion(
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
      mediaType: mediaType ?? this.mediaType,
      fandomWiki: fandomWiki ?? this.fandomWiki,
      detectedName: detectedName ?? this.detectedName,
      resolvedPageTitle: resolvedPageTitle ?? this.resolvedPageTitle,
      imageProvider: imageProvider ?? this.imageProvider,
      imageUrl: imageUrl ?? this.imageUrl,
      failureReason: failureReason ?? this.failureReason,
      aliasesJson: aliasesJson ?? this.aliasesJson,
      extensionsJson: extensionsJson ?? this.extensionsJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (chatId.present) {
      map['chat_id'] = Variable<String>(chatId.value);
    }
    if (characterName.present) {
      map['character_name'] = Variable<String>(characterName.value);
    }
    if (normalizedName.present) {
      map['normalized_name'] = Variable<String>(normalizedName.value);
    }
    if (universe.present) {
      map['universe'] = Variable<String>(universe.value);
    }
    if (currentImageUrl.present) {
      map['current_image_url'] = Variable<String>(currentImageUrl.value);
    }
    if (localImagePath.present) {
      map['local_image_path'] = Variable<String>(localImagePath.value);
    }
    if (imageSource.present) {
      map['image_source'] = Variable<String>(imageSource.value);
    }
    if (firstSeen.present) {
      map['first_seen'] = Variable<int>(firstSeen.value);
    }
    if (lastSeen.present) {
      map['last_seen'] = Variable<int>(lastSeen.value);
    }
    if (isLocked.present) {
      map['is_locked'] = Variable<bool>(isLocked.value);
    }
    if (searchStatus.present) {
      map['search_status'] = Variable<String>(searchStatus.value);
    }
    if (lastSearchTime.present) {
      map['last_search_time'] = Variable<int>(lastSearchTime.value);
    }
    if (mediaType.present) {
      map['media_type'] = Variable<String>(mediaType.value);
    }
    if (fandomWiki.present) {
      map['fandom_wiki'] = Variable<String>(fandomWiki.value);
    }
    if (detectedName.present) {
      map['detected_name'] = Variable<String>(detectedName.value);
    }
    if (resolvedPageTitle.present) {
      map['resolved_page_title'] = Variable<String>(resolvedPageTitle.value);
    }
    if (imageProvider.present) {
      map['image_provider'] = Variable<String>(imageProvider.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (failureReason.present) {
      map['failure_reason'] = Variable<String>(failureReason.value);
    }
    if (aliasesJson.present) {
      map['aliases_json'] = Variable<String>(aliasesJson.value);
    }
    if (extensionsJson.present) {
      map['extensions_json'] = Variable<String>(extensionsJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChatDetectedEntitiesTableCompanion(')
          ..write('id: $id, ')
          ..write('chatId: $chatId, ')
          ..write('characterName: $characterName, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('universe: $universe, ')
          ..write('currentImageUrl: $currentImageUrl, ')
          ..write('localImagePath: $localImagePath, ')
          ..write('imageSource: $imageSource, ')
          ..write('firstSeen: $firstSeen, ')
          ..write('lastSeen: $lastSeen, ')
          ..write('isLocked: $isLocked, ')
          ..write('searchStatus: $searchStatus, ')
          ..write('lastSearchTime: $lastSearchTime, ')
          ..write('mediaType: $mediaType, ')
          ..write('fandomWiki: $fandomWiki, ')
          ..write('detectedName: $detectedName, ')
          ..write('resolvedPageTitle: $resolvedPageTitle, ')
          ..write('imageProvider: $imageProvider, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('failureReason: $failureReason, ')
          ..write('aliasesJson: $aliasesJson, ')
          ..write('extensionsJson: $extensionsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TtsAudioCacheTableTable extends TtsAudioCacheTable
    with TableInfo<$TtsAudioCacheTableTable, TtsAudioCacheTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TtsAudioCacheTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hashKeyMeta = const VerificationMeta(
    'hashKey',
  );
  @override
  late final GeneratedColumn<String> hashKey = GeneratedColumn<String>(
    'hash_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileSizeBytesMeta = const VerificationMeta(
    'fileSizeBytes',
  );
  @override
  late final GeneratedColumn<int> fileSizeBytes = GeneratedColumn<int>(
    'file_size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastAccessedAtMeta = const VerificationMeta(
    'lastAccessedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastAccessedAt =
      GeneratedColumn<DateTime>(
        'last_accessed_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    hashKey,
    fileSizeBytes,
    lastAccessedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tts_audio_cache_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<TtsAudioCacheTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('hash_key')) {
      context.handle(
        _hashKeyMeta,
        hashKey.isAcceptableOrUnknown(data['hash_key']!, _hashKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_hashKeyMeta);
    }
    if (data.containsKey('file_size_bytes')) {
      context.handle(
        _fileSizeBytesMeta,
        fileSizeBytes.isAcceptableOrUnknown(
          data['file_size_bytes']!,
          _fileSizeBytesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fileSizeBytesMeta);
    }
    if (data.containsKey('last_accessed_at')) {
      context.handle(
        _lastAccessedAtMeta,
        lastAccessedAt.isAcceptableOrUnknown(
          data['last_accessed_at']!,
          _lastAccessedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastAccessedAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {hashKey};
  @override
  TtsAudioCacheTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TtsAudioCacheTableData(
      hashKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hash_key'],
      )!,
      fileSizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size_bytes'],
      )!,
      lastAccessedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_accessed_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TtsAudioCacheTableTable createAlias(String alias) {
    return $TtsAudioCacheTableTable(attachedDatabase, alias);
  }
}

class TtsAudioCacheTableData extends DataClass
    implements Insertable<TtsAudioCacheTableData> {
  final String hashKey;
  final int fileSizeBytes;
  final DateTime lastAccessedAt;
  final DateTime createdAt;
  const TtsAudioCacheTableData({
    required this.hashKey,
    required this.fileSizeBytes,
    required this.lastAccessedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['hash_key'] = Variable<String>(hashKey);
    map['file_size_bytes'] = Variable<int>(fileSizeBytes);
    map['last_accessed_at'] = Variable<DateTime>(lastAccessedAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TtsAudioCacheTableCompanion toCompanion(bool nullToAbsent) {
    return TtsAudioCacheTableCompanion(
      hashKey: Value(hashKey),
      fileSizeBytes: Value(fileSizeBytes),
      lastAccessedAt: Value(lastAccessedAt),
      createdAt: Value(createdAt),
    );
  }

  factory TtsAudioCacheTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TtsAudioCacheTableData(
      hashKey: serializer.fromJson<String>(json['hashKey']),
      fileSizeBytes: serializer.fromJson<int>(json['fileSizeBytes']),
      lastAccessedAt: serializer.fromJson<DateTime>(json['lastAccessedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'hashKey': serializer.toJson<String>(hashKey),
      'fileSizeBytes': serializer.toJson<int>(fileSizeBytes),
      'lastAccessedAt': serializer.toJson<DateTime>(lastAccessedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  TtsAudioCacheTableData copyWith({
    String? hashKey,
    int? fileSizeBytes,
    DateTime? lastAccessedAt,
    DateTime? createdAt,
  }) => TtsAudioCacheTableData(
    hashKey: hashKey ?? this.hashKey,
    fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
    lastAccessedAt: lastAccessedAt ?? this.lastAccessedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  TtsAudioCacheTableData copyWithCompanion(TtsAudioCacheTableCompanion data) {
    return TtsAudioCacheTableData(
      hashKey: data.hashKey.present ? data.hashKey.value : this.hashKey,
      fileSizeBytes: data.fileSizeBytes.present
          ? data.fileSizeBytes.value
          : this.fileSizeBytes,
      lastAccessedAt: data.lastAccessedAt.present
          ? data.lastAccessedAt.value
          : this.lastAccessedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TtsAudioCacheTableData(')
          ..write('hashKey: $hashKey, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('lastAccessedAt: $lastAccessedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(hashKey, fileSizeBytes, lastAccessedAt, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TtsAudioCacheTableData &&
          other.hashKey == this.hashKey &&
          other.fileSizeBytes == this.fileSizeBytes &&
          other.lastAccessedAt == this.lastAccessedAt &&
          other.createdAt == this.createdAt);
}

class TtsAudioCacheTableCompanion
    extends UpdateCompanion<TtsAudioCacheTableData> {
  final Value<String> hashKey;
  final Value<int> fileSizeBytes;
  final Value<DateTime> lastAccessedAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const TtsAudioCacheTableCompanion({
    this.hashKey = const Value.absent(),
    this.fileSizeBytes = const Value.absent(),
    this.lastAccessedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TtsAudioCacheTableCompanion.insert({
    required String hashKey,
    required int fileSizeBytes,
    required DateTime lastAccessedAt,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : hashKey = Value(hashKey),
       fileSizeBytes = Value(fileSizeBytes),
       lastAccessedAt = Value(lastAccessedAt),
       createdAt = Value(createdAt);
  static Insertable<TtsAudioCacheTableData> custom({
    Expression<String>? hashKey,
    Expression<int>? fileSizeBytes,
    Expression<DateTime>? lastAccessedAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (hashKey != null) 'hash_key': hashKey,
      if (fileSizeBytes != null) 'file_size_bytes': fileSizeBytes,
      if (lastAccessedAt != null) 'last_accessed_at': lastAccessedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TtsAudioCacheTableCompanion copyWith({
    Value<String>? hashKey,
    Value<int>? fileSizeBytes,
    Value<DateTime>? lastAccessedAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return TtsAudioCacheTableCompanion(
      hashKey: hashKey ?? this.hashKey,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      lastAccessedAt: lastAccessedAt ?? this.lastAccessedAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (hashKey.present) {
      map['hash_key'] = Variable<String>(hashKey.value);
    }
    if (fileSizeBytes.present) {
      map['file_size_bytes'] = Variable<int>(fileSizeBytes.value);
    }
    if (lastAccessedAt.present) {
      map['last_accessed_at'] = Variable<DateTime>(lastAccessedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TtsAudioCacheTableCompanion(')
          ..write('hashKey: $hashKey, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('lastAccessedAt: $lastAccessedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AssistantProfileTableTable extends AssistantProfileTable
    with TableInfo<$AssistantProfileTableTable, AssistantProfileTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssistantProfileTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customSystemPromptMeta =
      const VerificationMeta('customSystemPrompt');
  @override
  late final GeneratedColumn<String> customSystemPrompt =
      GeneratedColumn<String>(
        'custom_system_prompt',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _defaultMadhhabMeta = const VerificationMeta(
    'defaultMadhhab',
  );
  @override
  late final GeneratedColumn<String> defaultMadhhab = GeneratedColumn<String>(
    'default_madhhab',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('general'),
  );
  static const VerificationMeta _perspectiveModeMeta = const VerificationMeta(
    'perspectiveMode',
  );
  @override
  late final GeneratedColumn<String> perspectiveMode = GeneratedColumn<String>(
    'perspective_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('general'),
  );
  static const VerificationMeta _citationStyleMeta = const VerificationMeta(
    'citationStyle',
  );
  @override
  late final GeneratedColumn<String> citationStyle = GeneratedColumn<String>(
    'citation_style',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('inline_ids'),
  );
  static const VerificationMeta _confidenceModeMeta = const VerificationMeta(
    'confidenceMode',
  );
  @override
  late final GeneratedColumn<String> confidenceMode = GeneratedColumn<String>(
    'confidence_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('when_low'),
  );
  static const VerificationMeta _responseStyleMeta = const VerificationMeta(
    'responseStyle',
  );
  @override
  late final GeneratedColumn<String> responseStyle = GeneratedColumn<String>(
    'response_style',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('detailed'),
  );
  static const VerificationMeta _languagePreferenceMeta =
      const VerificationMeta('languagePreference');
  @override
  late final GeneratedColumn<String> languagePreference =
      GeneratedColumn<String>(
        'language_preference',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('en'),
      );
  static const VerificationMeta _ttsEnabledMeta = const VerificationMeta(
    'ttsEnabled',
  );
  @override
  late final GeneratedColumn<bool> ttsEnabled = GeneratedColumn<bool>(
    'tts_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("tts_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _voiceIdMeta = const VerificationMeta(
    'voiceId',
  );
  @override
  late final GeneratedColumn<String> voiceId = GeneratedColumn<String>(
    'voice_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _voicePlaybackSettingsJsonMeta =
      const VerificationMeta('voicePlaybackSettingsJson');
  @override
  late final GeneratedColumn<String> voicePlaybackSettingsJson =
      GeneratedColumn<String>(
        'voice_playback_settings_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    displayName,
    customSystemPrompt,
    defaultMadhhab,
    perspectiveMode,
    citationStyle,
    confidenceMode,
    responseStyle,
    languagePreference,
    ttsEnabled,
    voiceId,
    voicePlaybackSettingsJson,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'assistant_profile_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<AssistantProfileTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('custom_system_prompt')) {
      context.handle(
        _customSystemPromptMeta,
        customSystemPrompt.isAcceptableOrUnknown(
          data['custom_system_prompt']!,
          _customSystemPromptMeta,
        ),
      );
    }
    if (data.containsKey('default_madhhab')) {
      context.handle(
        _defaultMadhhabMeta,
        defaultMadhhab.isAcceptableOrUnknown(
          data['default_madhhab']!,
          _defaultMadhhabMeta,
        ),
      );
    }
    if (data.containsKey('perspective_mode')) {
      context.handle(
        _perspectiveModeMeta,
        perspectiveMode.isAcceptableOrUnknown(
          data['perspective_mode']!,
          _perspectiveModeMeta,
        ),
      );
    }
    if (data.containsKey('citation_style')) {
      context.handle(
        _citationStyleMeta,
        citationStyle.isAcceptableOrUnknown(
          data['citation_style']!,
          _citationStyleMeta,
        ),
      );
    }
    if (data.containsKey('confidence_mode')) {
      context.handle(
        _confidenceModeMeta,
        confidenceMode.isAcceptableOrUnknown(
          data['confidence_mode']!,
          _confidenceModeMeta,
        ),
      );
    }
    if (data.containsKey('response_style')) {
      context.handle(
        _responseStyleMeta,
        responseStyle.isAcceptableOrUnknown(
          data['response_style']!,
          _responseStyleMeta,
        ),
      );
    }
    if (data.containsKey('language_preference')) {
      context.handle(
        _languagePreferenceMeta,
        languagePreference.isAcceptableOrUnknown(
          data['language_preference']!,
          _languagePreferenceMeta,
        ),
      );
    }
    if (data.containsKey('tts_enabled')) {
      context.handle(
        _ttsEnabledMeta,
        ttsEnabled.isAcceptableOrUnknown(data['tts_enabled']!, _ttsEnabledMeta),
      );
    }
    if (data.containsKey('voice_id')) {
      context.handle(
        _voiceIdMeta,
        voiceId.isAcceptableOrUnknown(data['voice_id']!, _voiceIdMeta),
      );
    }
    if (data.containsKey('voice_playback_settings_json')) {
      context.handle(
        _voicePlaybackSettingsJsonMeta,
        voicePlaybackSettingsJson.isAcceptableOrUnknown(
          data['voice_playback_settings_json']!,
          _voicePlaybackSettingsJsonMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AssistantProfileTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AssistantProfileTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      customSystemPrompt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_system_prompt'],
      ),
      defaultMadhhab: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_madhhab'],
      )!,
      perspectiveMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}perspective_mode'],
      )!,
      citationStyle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}citation_style'],
      )!,
      confidenceMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}confidence_mode'],
      )!,
      responseStyle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}response_style'],
      )!,
      languagePreference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_preference'],
      )!,
      ttsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}tts_enabled'],
      )!,
      voiceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}voice_id'],
      ),
      voicePlaybackSettingsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}voice_playback_settings_json'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AssistantProfileTableTable createAlias(String alias) {
    return $AssistantProfileTableTable(attachedDatabase, alias);
  }
}

class AssistantProfileTableData extends DataClass
    implements Insertable<AssistantProfileTableData> {
  final String id;
  final String displayName;
  final String? customSystemPrompt;
  final String defaultMadhhab;
  final String perspectiveMode;
  final String citationStyle;
  final String confidenceMode;
  final String responseStyle;
  final String languagePreference;
  final bool ttsEnabled;
  final String? voiceId;
  final String? voicePlaybackSettingsJson;
  final DateTime createdAt;
  final DateTime updatedAt;
  const AssistantProfileTableData({
    required this.id,
    required this.displayName,
    this.customSystemPrompt,
    required this.defaultMadhhab,
    required this.perspectiveMode,
    required this.citationStyle,
    required this.confidenceMode,
    required this.responseStyle,
    required this.languagePreference,
    required this.ttsEnabled,
    this.voiceId,
    this.voicePlaybackSettingsJson,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['display_name'] = Variable<String>(displayName);
    if (!nullToAbsent || customSystemPrompt != null) {
      map['custom_system_prompt'] = Variable<String>(customSystemPrompt);
    }
    map['default_madhhab'] = Variable<String>(defaultMadhhab);
    map['perspective_mode'] = Variable<String>(perspectiveMode);
    map['citation_style'] = Variable<String>(citationStyle);
    map['confidence_mode'] = Variable<String>(confidenceMode);
    map['response_style'] = Variable<String>(responseStyle);
    map['language_preference'] = Variable<String>(languagePreference);
    map['tts_enabled'] = Variable<bool>(ttsEnabled);
    if (!nullToAbsent || voiceId != null) {
      map['voice_id'] = Variable<String>(voiceId);
    }
    if (!nullToAbsent || voicePlaybackSettingsJson != null) {
      map['voice_playback_settings_json'] = Variable<String>(
        voicePlaybackSettingsJson,
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AssistantProfileTableCompanion toCompanion(bool nullToAbsent) {
    return AssistantProfileTableCompanion(
      id: Value(id),
      displayName: Value(displayName),
      customSystemPrompt: customSystemPrompt == null && nullToAbsent
          ? const Value.absent()
          : Value(customSystemPrompt),
      defaultMadhhab: Value(defaultMadhhab),
      perspectiveMode: Value(perspectiveMode),
      citationStyle: Value(citationStyle),
      confidenceMode: Value(confidenceMode),
      responseStyle: Value(responseStyle),
      languagePreference: Value(languagePreference),
      ttsEnabled: Value(ttsEnabled),
      voiceId: voiceId == null && nullToAbsent
          ? const Value.absent()
          : Value(voiceId),
      voicePlaybackSettingsJson:
          voicePlaybackSettingsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(voicePlaybackSettingsJson),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AssistantProfileTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AssistantProfileTableData(
      id: serializer.fromJson<String>(json['id']),
      displayName: serializer.fromJson<String>(json['displayName']),
      customSystemPrompt: serializer.fromJson<String?>(
        json['customSystemPrompt'],
      ),
      defaultMadhhab: serializer.fromJson<String>(json['defaultMadhhab']),
      perspectiveMode: serializer.fromJson<String>(json['perspectiveMode']),
      citationStyle: serializer.fromJson<String>(json['citationStyle']),
      confidenceMode: serializer.fromJson<String>(json['confidenceMode']),
      responseStyle: serializer.fromJson<String>(json['responseStyle']),
      languagePreference: serializer.fromJson<String>(
        json['languagePreference'],
      ),
      ttsEnabled: serializer.fromJson<bool>(json['ttsEnabled']),
      voiceId: serializer.fromJson<String?>(json['voiceId']),
      voicePlaybackSettingsJson: serializer.fromJson<String?>(
        json['voicePlaybackSettingsJson'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'displayName': serializer.toJson<String>(displayName),
      'customSystemPrompt': serializer.toJson<String?>(customSystemPrompt),
      'defaultMadhhab': serializer.toJson<String>(defaultMadhhab),
      'perspectiveMode': serializer.toJson<String>(perspectiveMode),
      'citationStyle': serializer.toJson<String>(citationStyle),
      'confidenceMode': serializer.toJson<String>(confidenceMode),
      'responseStyle': serializer.toJson<String>(responseStyle),
      'languagePreference': serializer.toJson<String>(languagePreference),
      'ttsEnabled': serializer.toJson<bool>(ttsEnabled),
      'voiceId': serializer.toJson<String?>(voiceId),
      'voicePlaybackSettingsJson': serializer.toJson<String?>(
        voicePlaybackSettingsJson,
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AssistantProfileTableData copyWith({
    String? id,
    String? displayName,
    Value<String?> customSystemPrompt = const Value.absent(),
    String? defaultMadhhab,
    String? perspectiveMode,
    String? citationStyle,
    String? confidenceMode,
    String? responseStyle,
    String? languagePreference,
    bool? ttsEnabled,
    Value<String?> voiceId = const Value.absent(),
    Value<String?> voicePlaybackSettingsJson = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => AssistantProfileTableData(
    id: id ?? this.id,
    displayName: displayName ?? this.displayName,
    customSystemPrompt: customSystemPrompt.present
        ? customSystemPrompt.value
        : this.customSystemPrompt,
    defaultMadhhab: defaultMadhhab ?? this.defaultMadhhab,
    perspectiveMode: perspectiveMode ?? this.perspectiveMode,
    citationStyle: citationStyle ?? this.citationStyle,
    confidenceMode: confidenceMode ?? this.confidenceMode,
    responseStyle: responseStyle ?? this.responseStyle,
    languagePreference: languagePreference ?? this.languagePreference,
    ttsEnabled: ttsEnabled ?? this.ttsEnabled,
    voiceId: voiceId.present ? voiceId.value : this.voiceId,
    voicePlaybackSettingsJson: voicePlaybackSettingsJson.present
        ? voicePlaybackSettingsJson.value
        : this.voicePlaybackSettingsJson,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AssistantProfileTableData copyWithCompanion(
    AssistantProfileTableCompanion data,
  ) {
    return AssistantProfileTableData(
      id: data.id.present ? data.id.value : this.id,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      customSystemPrompt: data.customSystemPrompt.present
          ? data.customSystemPrompt.value
          : this.customSystemPrompt,
      defaultMadhhab: data.defaultMadhhab.present
          ? data.defaultMadhhab.value
          : this.defaultMadhhab,
      perspectiveMode: data.perspectiveMode.present
          ? data.perspectiveMode.value
          : this.perspectiveMode,
      citationStyle: data.citationStyle.present
          ? data.citationStyle.value
          : this.citationStyle,
      confidenceMode: data.confidenceMode.present
          ? data.confidenceMode.value
          : this.confidenceMode,
      responseStyle: data.responseStyle.present
          ? data.responseStyle.value
          : this.responseStyle,
      languagePreference: data.languagePreference.present
          ? data.languagePreference.value
          : this.languagePreference,
      ttsEnabled: data.ttsEnabled.present
          ? data.ttsEnabled.value
          : this.ttsEnabled,
      voiceId: data.voiceId.present ? data.voiceId.value : this.voiceId,
      voicePlaybackSettingsJson: data.voicePlaybackSettingsJson.present
          ? data.voicePlaybackSettingsJson.value
          : this.voicePlaybackSettingsJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AssistantProfileTableData(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('customSystemPrompt: $customSystemPrompt, ')
          ..write('defaultMadhhab: $defaultMadhhab, ')
          ..write('perspectiveMode: $perspectiveMode, ')
          ..write('citationStyle: $citationStyle, ')
          ..write('confidenceMode: $confidenceMode, ')
          ..write('responseStyle: $responseStyle, ')
          ..write('languagePreference: $languagePreference, ')
          ..write('ttsEnabled: $ttsEnabled, ')
          ..write('voiceId: $voiceId, ')
          ..write('voicePlaybackSettingsJson: $voicePlaybackSettingsJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    displayName,
    customSystemPrompt,
    defaultMadhhab,
    perspectiveMode,
    citationStyle,
    confidenceMode,
    responseStyle,
    languagePreference,
    ttsEnabled,
    voiceId,
    voicePlaybackSettingsJson,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AssistantProfileTableData &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.customSystemPrompt == this.customSystemPrompt &&
          other.defaultMadhhab == this.defaultMadhhab &&
          other.perspectiveMode == this.perspectiveMode &&
          other.citationStyle == this.citationStyle &&
          other.confidenceMode == this.confidenceMode &&
          other.responseStyle == this.responseStyle &&
          other.languagePreference == this.languagePreference &&
          other.ttsEnabled == this.ttsEnabled &&
          other.voiceId == this.voiceId &&
          other.voicePlaybackSettingsJson == this.voicePlaybackSettingsJson &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AssistantProfileTableCompanion
    extends UpdateCompanion<AssistantProfileTableData> {
  final Value<String> id;
  final Value<String> displayName;
  final Value<String?> customSystemPrompt;
  final Value<String> defaultMadhhab;
  final Value<String> perspectiveMode;
  final Value<String> citationStyle;
  final Value<String> confidenceMode;
  final Value<String> responseStyle;
  final Value<String> languagePreference;
  final Value<bool> ttsEnabled;
  final Value<String?> voiceId;
  final Value<String?> voicePlaybackSettingsJson;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AssistantProfileTableCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.customSystemPrompt = const Value.absent(),
    this.defaultMadhhab = const Value.absent(),
    this.perspectiveMode = const Value.absent(),
    this.citationStyle = const Value.absent(),
    this.confidenceMode = const Value.absent(),
    this.responseStyle = const Value.absent(),
    this.languagePreference = const Value.absent(),
    this.ttsEnabled = const Value.absent(),
    this.voiceId = const Value.absent(),
    this.voicePlaybackSettingsJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AssistantProfileTableCompanion.insert({
    required String id,
    required String displayName,
    this.customSystemPrompt = const Value.absent(),
    this.defaultMadhhab = const Value.absent(),
    this.perspectiveMode = const Value.absent(),
    this.citationStyle = const Value.absent(),
    this.confidenceMode = const Value.absent(),
    this.responseStyle = const Value.absent(),
    this.languagePreference = const Value.absent(),
    this.ttsEnabled = const Value.absent(),
    this.voiceId = const Value.absent(),
    this.voicePlaybackSettingsJson = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       displayName = Value(displayName),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<AssistantProfileTableData> custom({
    Expression<String>? id,
    Expression<String>? displayName,
    Expression<String>? customSystemPrompt,
    Expression<String>? defaultMadhhab,
    Expression<String>? perspectiveMode,
    Expression<String>? citationStyle,
    Expression<String>? confidenceMode,
    Expression<String>? responseStyle,
    Expression<String>? languagePreference,
    Expression<bool>? ttsEnabled,
    Expression<String>? voiceId,
    Expression<String>? voicePlaybackSettingsJson,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (customSystemPrompt != null)
        'custom_system_prompt': customSystemPrompt,
      if (defaultMadhhab != null) 'default_madhhab': defaultMadhhab,
      if (perspectiveMode != null) 'perspective_mode': perspectiveMode,
      if (citationStyle != null) 'citation_style': citationStyle,
      if (confidenceMode != null) 'confidence_mode': confidenceMode,
      if (responseStyle != null) 'response_style': responseStyle,
      if (languagePreference != null) 'language_preference': languagePreference,
      if (ttsEnabled != null) 'tts_enabled': ttsEnabled,
      if (voiceId != null) 'voice_id': voiceId,
      if (voicePlaybackSettingsJson != null)
        'voice_playback_settings_json': voicePlaybackSettingsJson,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AssistantProfileTableCompanion copyWith({
    Value<String>? id,
    Value<String>? displayName,
    Value<String?>? customSystemPrompt,
    Value<String>? defaultMadhhab,
    Value<String>? perspectiveMode,
    Value<String>? citationStyle,
    Value<String>? confidenceMode,
    Value<String>? responseStyle,
    Value<String>? languagePreference,
    Value<bool>? ttsEnabled,
    Value<String?>? voiceId,
    Value<String?>? voicePlaybackSettingsJson,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return AssistantProfileTableCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      customSystemPrompt: customSystemPrompt ?? this.customSystemPrompt,
      defaultMadhhab: defaultMadhhab ?? this.defaultMadhhab,
      perspectiveMode: perspectiveMode ?? this.perspectiveMode,
      citationStyle: citationStyle ?? this.citationStyle,
      confidenceMode: confidenceMode ?? this.confidenceMode,
      responseStyle: responseStyle ?? this.responseStyle,
      languagePreference: languagePreference ?? this.languagePreference,
      ttsEnabled: ttsEnabled ?? this.ttsEnabled,
      voiceId: voiceId ?? this.voiceId,
      voicePlaybackSettingsJson:
          voicePlaybackSettingsJson ?? this.voicePlaybackSettingsJson,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (customSystemPrompt.present) {
      map['custom_system_prompt'] = Variable<String>(customSystemPrompt.value);
    }
    if (defaultMadhhab.present) {
      map['default_madhhab'] = Variable<String>(defaultMadhhab.value);
    }
    if (perspectiveMode.present) {
      map['perspective_mode'] = Variable<String>(perspectiveMode.value);
    }
    if (citationStyle.present) {
      map['citation_style'] = Variable<String>(citationStyle.value);
    }
    if (confidenceMode.present) {
      map['confidence_mode'] = Variable<String>(confidenceMode.value);
    }
    if (responseStyle.present) {
      map['response_style'] = Variable<String>(responseStyle.value);
    }
    if (languagePreference.present) {
      map['language_preference'] = Variable<String>(languagePreference.value);
    }
    if (ttsEnabled.present) {
      map['tts_enabled'] = Variable<bool>(ttsEnabled.value);
    }
    if (voiceId.present) {
      map['voice_id'] = Variable<String>(voiceId.value);
    }
    if (voicePlaybackSettingsJson.present) {
      map['voice_playback_settings_json'] = Variable<String>(
        voicePlaybackSettingsJson.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssistantProfileTableCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('customSystemPrompt: $customSystemPrompt, ')
          ..write('defaultMadhhab: $defaultMadhhab, ')
          ..write('perspectiveMode: $perspectiveMode, ')
          ..write('citationStyle: $citationStyle, ')
          ..write('confidenceMode: $confidenceMode, ')
          ..write('responseStyle: $responseStyle, ')
          ..write('languagePreference: $languagePreference, ')
          ..write('ttsEnabled: $ttsEnabled, ')
          ..write('voiceId: $voiceId, ')
          ..write('voicePlaybackSettingsJson: $voicePlaybackSettingsJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PrivacySettingsTableTable extends PrivacySettingsTable
    with TableInfo<$PrivacySettingsTableTable, PrivacySettingsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrivacySettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modeIndexMeta = const VerificationMeta(
    'modeIndex',
  );
  @override
  late final GeneratedColumn<int> modeIndex = GeneratedColumn<int>(
    'mode_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _userAcknowledgedWebDisclosureMeta =
      const VerificationMeta('userAcknowledgedWebDisclosure');
  @override
  late final GeneratedColumn<bool> userAcknowledgedWebDisclosure =
      GeneratedColumn<bool>(
        'user_acknowledged_web_disclosure',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("user_acknowledged_web_disclosure" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _lastModeChangeAtMeta = const VerificationMeta(
    'lastModeChangeAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastModeChangeAt =
      GeneratedColumn<DateTime>(
        'last_mode_change_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _configuredSearchProviderMeta =
      const VerificationMeta('configuredSearchProvider');
  @override
  late final GeneratedColumn<String> configuredSearchProvider =
      GeneratedColumn<String>(
        'configured_search_provider',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    modeIndex,
    userAcknowledgedWebDisclosure,
    lastModeChangeAt,
    configuredSearchProvider,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'privacy_settings_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<PrivacySettingsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('mode_index')) {
      context.handle(
        _modeIndexMeta,
        modeIndex.isAcceptableOrUnknown(data['mode_index']!, _modeIndexMeta),
      );
    }
    if (data.containsKey('user_acknowledged_web_disclosure')) {
      context.handle(
        _userAcknowledgedWebDisclosureMeta,
        userAcknowledgedWebDisclosure.isAcceptableOrUnknown(
          data['user_acknowledged_web_disclosure']!,
          _userAcknowledgedWebDisclosureMeta,
        ),
      );
    }
    if (data.containsKey('last_mode_change_at')) {
      context.handle(
        _lastModeChangeAtMeta,
        lastModeChangeAt.isAcceptableOrUnknown(
          data['last_mode_change_at']!,
          _lastModeChangeAtMeta,
        ),
      );
    }
    if (data.containsKey('configured_search_provider')) {
      context.handle(
        _configuredSearchProviderMeta,
        configuredSearchProvider.isAcceptableOrUnknown(
          data['configured_search_provider']!,
          _configuredSearchProviderMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PrivacySettingsTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrivacySettingsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      modeIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mode_index'],
      )!,
      userAcknowledgedWebDisclosure: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}user_acknowledged_web_disclosure'],
      )!,
      lastModeChangeAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_mode_change_at'],
      ),
      configuredSearchProvider: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}configured_search_provider'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PrivacySettingsTableTable createAlias(String alias) {
    return $PrivacySettingsTableTable(attachedDatabase, alias);
  }
}

class PrivacySettingsTableData extends DataClass
    implements Insertable<PrivacySettingsTableData> {
  final String id;
  final int modeIndex;
  final bool userAcknowledgedWebDisclosure;
  final DateTime? lastModeChangeAt;
  final String? configuredSearchProvider;
  final DateTime updatedAt;
  const PrivacySettingsTableData({
    required this.id,
    required this.modeIndex,
    required this.userAcknowledgedWebDisclosure,
    this.lastModeChangeAt,
    this.configuredSearchProvider,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['mode_index'] = Variable<int>(modeIndex);
    map['user_acknowledged_web_disclosure'] = Variable<bool>(
      userAcknowledgedWebDisclosure,
    );
    if (!nullToAbsent || lastModeChangeAt != null) {
      map['last_mode_change_at'] = Variable<DateTime>(lastModeChangeAt);
    }
    if (!nullToAbsent || configuredSearchProvider != null) {
      map['configured_search_provider'] = Variable<String>(
        configuredSearchProvider,
      );
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PrivacySettingsTableCompanion toCompanion(bool nullToAbsent) {
    return PrivacySettingsTableCompanion(
      id: Value(id),
      modeIndex: Value(modeIndex),
      userAcknowledgedWebDisclosure: Value(userAcknowledgedWebDisclosure),
      lastModeChangeAt: lastModeChangeAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastModeChangeAt),
      configuredSearchProvider: configuredSearchProvider == null && nullToAbsent
          ? const Value.absent()
          : Value(configuredSearchProvider),
      updatedAt: Value(updatedAt),
    );
  }

  factory PrivacySettingsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrivacySettingsTableData(
      id: serializer.fromJson<String>(json['id']),
      modeIndex: serializer.fromJson<int>(json['modeIndex']),
      userAcknowledgedWebDisclosure: serializer.fromJson<bool>(
        json['userAcknowledgedWebDisclosure'],
      ),
      lastModeChangeAt: serializer.fromJson<DateTime?>(
        json['lastModeChangeAt'],
      ),
      configuredSearchProvider: serializer.fromJson<String?>(
        json['configuredSearchProvider'],
      ),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'modeIndex': serializer.toJson<int>(modeIndex),
      'userAcknowledgedWebDisclosure': serializer.toJson<bool>(
        userAcknowledgedWebDisclosure,
      ),
      'lastModeChangeAt': serializer.toJson<DateTime?>(lastModeChangeAt),
      'configuredSearchProvider': serializer.toJson<String?>(
        configuredSearchProvider,
      ),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PrivacySettingsTableData copyWith({
    String? id,
    int? modeIndex,
    bool? userAcknowledgedWebDisclosure,
    Value<DateTime?> lastModeChangeAt = const Value.absent(),
    Value<String?> configuredSearchProvider = const Value.absent(),
    DateTime? updatedAt,
  }) => PrivacySettingsTableData(
    id: id ?? this.id,
    modeIndex: modeIndex ?? this.modeIndex,
    userAcknowledgedWebDisclosure:
        userAcknowledgedWebDisclosure ?? this.userAcknowledgedWebDisclosure,
    lastModeChangeAt: lastModeChangeAt.present
        ? lastModeChangeAt.value
        : this.lastModeChangeAt,
    configuredSearchProvider: configuredSearchProvider.present
        ? configuredSearchProvider.value
        : this.configuredSearchProvider,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PrivacySettingsTableData copyWithCompanion(
    PrivacySettingsTableCompanion data,
  ) {
    return PrivacySettingsTableData(
      id: data.id.present ? data.id.value : this.id,
      modeIndex: data.modeIndex.present ? data.modeIndex.value : this.modeIndex,
      userAcknowledgedWebDisclosure: data.userAcknowledgedWebDisclosure.present
          ? data.userAcknowledgedWebDisclosure.value
          : this.userAcknowledgedWebDisclosure,
      lastModeChangeAt: data.lastModeChangeAt.present
          ? data.lastModeChangeAt.value
          : this.lastModeChangeAt,
      configuredSearchProvider: data.configuredSearchProvider.present
          ? data.configuredSearchProvider.value
          : this.configuredSearchProvider,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrivacySettingsTableData(')
          ..write('id: $id, ')
          ..write('modeIndex: $modeIndex, ')
          ..write(
            'userAcknowledgedWebDisclosure: $userAcknowledgedWebDisclosure, ',
          )
          ..write('lastModeChangeAt: $lastModeChangeAt, ')
          ..write('configuredSearchProvider: $configuredSearchProvider, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    modeIndex,
    userAcknowledgedWebDisclosure,
    lastModeChangeAt,
    configuredSearchProvider,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrivacySettingsTableData &&
          other.id == this.id &&
          other.modeIndex == this.modeIndex &&
          other.userAcknowledgedWebDisclosure ==
              this.userAcknowledgedWebDisclosure &&
          other.lastModeChangeAt == this.lastModeChangeAt &&
          other.configuredSearchProvider == this.configuredSearchProvider &&
          other.updatedAt == this.updatedAt);
}

class PrivacySettingsTableCompanion
    extends UpdateCompanion<PrivacySettingsTableData> {
  final Value<String> id;
  final Value<int> modeIndex;
  final Value<bool> userAcknowledgedWebDisclosure;
  final Value<DateTime?> lastModeChangeAt;
  final Value<String?> configuredSearchProvider;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PrivacySettingsTableCompanion({
    this.id = const Value.absent(),
    this.modeIndex = const Value.absent(),
    this.userAcknowledgedWebDisclosure = const Value.absent(),
    this.lastModeChangeAt = const Value.absent(),
    this.configuredSearchProvider = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PrivacySettingsTableCompanion.insert({
    required String id,
    this.modeIndex = const Value.absent(),
    this.userAcknowledgedWebDisclosure = const Value.absent(),
    this.lastModeChangeAt = const Value.absent(),
    this.configuredSearchProvider = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt);
  static Insertable<PrivacySettingsTableData> custom({
    Expression<String>? id,
    Expression<int>? modeIndex,
    Expression<bool>? userAcknowledgedWebDisclosure,
    Expression<DateTime>? lastModeChangeAt,
    Expression<String>? configuredSearchProvider,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (modeIndex != null) 'mode_index': modeIndex,
      if (userAcknowledgedWebDisclosure != null)
        'user_acknowledged_web_disclosure': userAcknowledgedWebDisclosure,
      if (lastModeChangeAt != null) 'last_mode_change_at': lastModeChangeAt,
      if (configuredSearchProvider != null)
        'configured_search_provider': configuredSearchProvider,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PrivacySettingsTableCompanion copyWith({
    Value<String>? id,
    Value<int>? modeIndex,
    Value<bool>? userAcknowledgedWebDisclosure,
    Value<DateTime?>? lastModeChangeAt,
    Value<String?>? configuredSearchProvider,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PrivacySettingsTableCompanion(
      id: id ?? this.id,
      modeIndex: modeIndex ?? this.modeIndex,
      userAcknowledgedWebDisclosure:
          userAcknowledgedWebDisclosure ?? this.userAcknowledgedWebDisclosure,
      lastModeChangeAt: lastModeChangeAt ?? this.lastModeChangeAt,
      configuredSearchProvider:
          configuredSearchProvider ?? this.configuredSearchProvider,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (modeIndex.present) {
      map['mode_index'] = Variable<int>(modeIndex.value);
    }
    if (userAcknowledgedWebDisclosure.present) {
      map['user_acknowledged_web_disclosure'] = Variable<bool>(
        userAcknowledgedWebDisclosure.value,
      );
    }
    if (lastModeChangeAt.present) {
      map['last_mode_change_at'] = Variable<DateTime>(lastModeChangeAt.value);
    }
    if (configuredSearchProvider.present) {
      map['configured_search_provider'] = Variable<String>(
        configuredSearchProvider.value,
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrivacySettingsTableCompanion(')
          ..write('id: $id, ')
          ..write('modeIndex: $modeIndex, ')
          ..write(
            'userAcknowledgedWebDisclosure: $userAcknowledgedWebDisclosure, ',
          )
          ..write('lastModeChangeAt: $lastModeChangeAt, ')
          ..write('configuredSearchProvider: $configuredSearchProvider, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $VoiceLibraryTableTable voiceLibraryTable =
      $VoiceLibraryTableTable(this);
  late final $CharactersTableTable charactersTable = $CharactersTableTable(
    this,
  );
  late final $ChatsTableTable chatsTable = $ChatsTableTable(this);
  late final $MessagesTableTable messagesTable = $MessagesTableTable(this);
  late final $HistorySummariesTableTable historySummariesTable =
      $HistorySummariesTableTable(this);
  late final $MemoriesTableTable memoriesTable = $MemoriesTableTable(this);
  late final $LoreBooksTableTable loreBooksTable = $LoreBooksTableTable(this);
  late final $LoreEntriesTableTable loreEntriesTable = $LoreEntriesTableTable(
    this,
  );
  late final $ModelConfigsTableTable modelConfigsTable =
      $ModelConfigsTableTable(this);
  late final $AppSettingsTableTable appSettingsTable = $AppSettingsTableTable(
    this,
  );
  late final $StoryKnowledgeTableTable storyKnowledgeTable =
      $StoryKnowledgeTableTable(this);
  late final $ChatDetectedEntitiesTableTable chatDetectedEntitiesTable =
      $ChatDetectedEntitiesTableTable(this);
  late final $TtsAudioCacheTableTable ttsAudioCacheTable =
      $TtsAudioCacheTableTable(this);
  late final $AssistantProfileTableTable assistantProfileTable =
      $AssistantProfileTableTable(this);
  late final $PrivacySettingsTableTable privacySettingsTable =
      $PrivacySettingsTableTable(this);
  late final Index idxMessagesChatIdProcessed = Index(
    'idx_messages_chat_id_processed',
    'CREATE INDEX idx_messages_chat_id_processed ON messages_table (chat_id, story_knowledge_processed)',
  );
  late final Index idxStoryKnowledgeChatId = Index(
    'idx_story_knowledge_chat_id',
    'CREATE INDEX idx_story_knowledge_chat_id ON story_knowledge_table (chat_id)',
  );
  late final Index idxChatDetectedEntitiesChatId = Index(
    'idx_chat_detected_entities_chat_id',
    'CREATE INDEX idx_chat_detected_entities_chat_id ON chat_detected_entities_table (chat_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    voiceLibraryTable,
    charactersTable,
    chatsTable,
    messagesTable,
    historySummariesTable,
    memoriesTable,
    loreBooksTable,
    loreEntriesTable,
    modelConfigsTable,
    appSettingsTable,
    storyKnowledgeTable,
    chatDetectedEntitiesTable,
    ttsAudioCacheTable,
    assistantProfileTable,
    privacySettingsTable,
    idxMessagesChatIdProcessed,
    idxStoryKnowledgeChatId,
    idxChatDetectedEntitiesChatId,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'voice_library_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('characters_table', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'characters_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('chats_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'chats_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('messages_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'chats_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('history_summaries_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'chats_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('memories_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'characters_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('lore_books_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'lore_books_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('lore_entries_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'characters_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('lore_entries_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'chats_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('story_knowledge_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'chats_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('chat_detected_entities_table', kind: UpdateKind.delete),
      ],
    ),
  ]);
}

typedef $$VoiceLibraryTableTableCreateCompanionBuilder =
    VoiceLibraryTableCompanion Function({
      required String id,
      required String name,
      Value<String?> previewAudioPath,
      Value<String?> referenceAudioPath,
      required String referenceTranscript,
      Value<String> preferredEngineId,
      Value<String> preferredEngineVersion,
      Value<String?> gender,
      Value<String?> ageGroup,
      Value<String?> language,
      Value<String?> accent,
      Value<String> tagsJson,
      Value<double?> durationSeconds,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$VoiceLibraryTableTableUpdateCompanionBuilder =
    VoiceLibraryTableCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> previewAudioPath,
      Value<String?> referenceAudioPath,
      Value<String> referenceTranscript,
      Value<String> preferredEngineId,
      Value<String> preferredEngineVersion,
      Value<String?> gender,
      Value<String?> ageGroup,
      Value<String?> language,
      Value<String?> accent,
      Value<String> tagsJson,
      Value<double?> durationSeconds,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$VoiceLibraryTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $VoiceLibraryTableTable,
          VoiceLibraryTableData
        > {
  $$VoiceLibraryTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$CharactersTableTable, List<CharactersTableData>>
  _charactersTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.charactersTable,
    aliasName: $_aliasNameGenerator(
      db.voiceLibraryTable.id,
      db.charactersTable.voiceId,
    ),
  );

  $$CharactersTableTableProcessedTableManager get charactersTableRefs {
    final manager = $$CharactersTableTableTableManager(
      $_db,
      $_db.charactersTable,
    ).filter((f) => f.voiceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _charactersTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$VoiceLibraryTableTableFilterComposer
    extends Composer<_$AppDatabase, $VoiceLibraryTableTable> {
  $$VoiceLibraryTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get previewAudioPath => $composableBuilder(
    column: $table.previewAudioPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceAudioPath => $composableBuilder(
    column: $table.referenceAudioPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referenceTranscript => $composableBuilder(
    column: $table.referenceTranscript,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preferredEngineId => $composableBuilder(
    column: $table.preferredEngineId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preferredEngineVersion => $composableBuilder(
    column: $table.preferredEngineVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ageGroup => $composableBuilder(
    column: $table.ageGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accent => $composableBuilder(
    column: $table.accent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> charactersTableRefs(
    Expression<bool> Function($$CharactersTableTableFilterComposer f) f,
  ) {
    final $$CharactersTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.charactersTable,
      getReferencedColumn: (t) => t.voiceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CharactersTableTableFilterComposer(
            $db: $db,
            $table: $db.charactersTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VoiceLibraryTableTableOrderingComposer
    extends Composer<_$AppDatabase, $VoiceLibraryTableTable> {
  $$VoiceLibraryTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get previewAudioPath => $composableBuilder(
    column: $table.previewAudioPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceAudioPath => $composableBuilder(
    column: $table.referenceAudioPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referenceTranscript => $composableBuilder(
    column: $table.referenceTranscript,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preferredEngineId => $composableBuilder(
    column: $table.preferredEngineId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preferredEngineVersion => $composableBuilder(
    column: $table.preferredEngineVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ageGroup => $composableBuilder(
    column: $table.ageGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accent => $composableBuilder(
    column: $table.accent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VoiceLibraryTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $VoiceLibraryTableTable> {
  $$VoiceLibraryTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get previewAudioPath => $composableBuilder(
    column: $table.previewAudioPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referenceAudioPath => $composableBuilder(
    column: $table.referenceAudioPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referenceTranscript => $composableBuilder(
    column: $table.referenceTranscript,
    builder: (column) => column,
  );

  GeneratedColumn<String> get preferredEngineId => $composableBuilder(
    column: $table.preferredEngineId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get preferredEngineVersion => $composableBuilder(
    column: $table.preferredEngineVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<String> get ageGroup =>
      $composableBuilder(column: $table.ageGroup, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get accent =>
      $composableBuilder(column: $table.accent, builder: (column) => column);

  GeneratedColumn<String> get tagsJson =>
      $composableBuilder(column: $table.tagsJson, builder: (column) => column);

  GeneratedColumn<double> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> charactersTableRefs<T extends Object>(
    Expression<T> Function($$CharactersTableTableAnnotationComposer a) f,
  ) {
    final $$CharactersTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.charactersTable,
      getReferencedColumn: (t) => t.voiceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CharactersTableTableAnnotationComposer(
            $db: $db,
            $table: $db.charactersTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VoiceLibraryTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VoiceLibraryTableTable,
          VoiceLibraryTableData,
          $$VoiceLibraryTableTableFilterComposer,
          $$VoiceLibraryTableTableOrderingComposer,
          $$VoiceLibraryTableTableAnnotationComposer,
          $$VoiceLibraryTableTableCreateCompanionBuilder,
          $$VoiceLibraryTableTableUpdateCompanionBuilder,
          (VoiceLibraryTableData, $$VoiceLibraryTableTableReferences),
          VoiceLibraryTableData,
          PrefetchHooks Function({bool charactersTableRefs})
        > {
  $$VoiceLibraryTableTableTableManager(
    _$AppDatabase db,
    $VoiceLibraryTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VoiceLibraryTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VoiceLibraryTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VoiceLibraryTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> previewAudioPath = const Value.absent(),
                Value<String?> referenceAudioPath = const Value.absent(),
                Value<String> referenceTranscript = const Value.absent(),
                Value<String> preferredEngineId = const Value.absent(),
                Value<String> preferredEngineVersion = const Value.absent(),
                Value<String?> gender = const Value.absent(),
                Value<String?> ageGroup = const Value.absent(),
                Value<String?> language = const Value.absent(),
                Value<String?> accent = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<double?> durationSeconds = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VoiceLibraryTableCompanion(
                id: id,
                name: name,
                previewAudioPath: previewAudioPath,
                referenceAudioPath: referenceAudioPath,
                referenceTranscript: referenceTranscript,
                preferredEngineId: preferredEngineId,
                preferredEngineVersion: preferredEngineVersion,
                gender: gender,
                ageGroup: ageGroup,
                language: language,
                accent: accent,
                tagsJson: tagsJson,
                durationSeconds: durationSeconds,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> previewAudioPath = const Value.absent(),
                Value<String?> referenceAudioPath = const Value.absent(),
                required String referenceTranscript,
                Value<String> preferredEngineId = const Value.absent(),
                Value<String> preferredEngineVersion = const Value.absent(),
                Value<String?> gender = const Value.absent(),
                Value<String?> ageGroup = const Value.absent(),
                Value<String?> language = const Value.absent(),
                Value<String?> accent = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<double?> durationSeconds = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => VoiceLibraryTableCompanion.insert(
                id: id,
                name: name,
                previewAudioPath: previewAudioPath,
                referenceAudioPath: referenceAudioPath,
                referenceTranscript: referenceTranscript,
                preferredEngineId: preferredEngineId,
                preferredEngineVersion: preferredEngineVersion,
                gender: gender,
                ageGroup: ageGroup,
                language: language,
                accent: accent,
                tagsJson: tagsJson,
                durationSeconds: durationSeconds,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$VoiceLibraryTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({charactersTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (charactersTableRefs) db.charactersTable,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (charactersTableRefs)
                    await $_getPrefetchedData<
                      VoiceLibraryTableData,
                      $VoiceLibraryTableTable,
                      CharactersTableData
                    >(
                      currentTable: table,
                      referencedTable: $$VoiceLibraryTableTableReferences
                          ._charactersTableRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$VoiceLibraryTableTableReferences(
                            db,
                            table,
                            p0,
                          ).charactersTableRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.voiceId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$VoiceLibraryTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VoiceLibraryTableTable,
      VoiceLibraryTableData,
      $$VoiceLibraryTableTableFilterComposer,
      $$VoiceLibraryTableTableOrderingComposer,
      $$VoiceLibraryTableTableAnnotationComposer,
      $$VoiceLibraryTableTableCreateCompanionBuilder,
      $$VoiceLibraryTableTableUpdateCompanionBuilder,
      (VoiceLibraryTableData, $$VoiceLibraryTableTableReferences),
      VoiceLibraryTableData,
      PrefetchHooks Function({bool charactersTableRefs})
    >;
typedef $$CharactersTableTableCreateCompanionBuilder =
    CharactersTableCompanion Function({
      required String id,
      required String name,
      required String description,
      required String personality,
      required String scenario,
      required String greetingsJson,
      required String exampleMessages,
      required String creatorNotes,
      required String systemPrompt,
      required String tagsJson,
      Value<Uint8List?> avatar,
      Value<bool> enableOnlineImages,
      Value<String> universe,
      Value<String> mediaType,
      Value<String?> fandomWiki,
      Value<String?> voiceId,
      Value<String?> voicePlaybackSettingsJson,
      Value<String?> postHistoryInstructions,
      Value<String?> depthPrompt,
      Value<int?> depthPromptDepth,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$CharactersTableTableUpdateCompanionBuilder =
    CharactersTableCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> description,
      Value<String> personality,
      Value<String> scenario,
      Value<String> greetingsJson,
      Value<String> exampleMessages,
      Value<String> creatorNotes,
      Value<String> systemPrompt,
      Value<String> tagsJson,
      Value<Uint8List?> avatar,
      Value<bool> enableOnlineImages,
      Value<String> universe,
      Value<String> mediaType,
      Value<String?> fandomWiki,
      Value<String?> voiceId,
      Value<String?> voicePlaybackSettingsJson,
      Value<String?> postHistoryInstructions,
      Value<String?> depthPrompt,
      Value<int?> depthPromptDepth,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$CharactersTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $CharactersTableTable,
          CharactersTableData
        > {
  $$CharactersTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $VoiceLibraryTableTable _voiceIdTable(_$AppDatabase db) =>
      db.voiceLibraryTable.createAlias(
        $_aliasNameGenerator(
          db.charactersTable.voiceId,
          db.voiceLibraryTable.id,
        ),
      );

  $$VoiceLibraryTableTableProcessedTableManager? get voiceId {
    final $_column = $_itemColumn<String>('voice_id');
    if ($_column == null) return null;
    final manager = $$VoiceLibraryTableTableTableManager(
      $_db,
      $_db.voiceLibraryTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_voiceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ChatsTableTable, List<ChatsTableData>>
  _chatsTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.chatsTable,
    aliasName: $_aliasNameGenerator(
      db.charactersTable.id,
      db.chatsTable.characterId,
    ),
  );

  $$ChatsTableTableProcessedTableManager get chatsTableRefs {
    final manager = $$ChatsTableTableTableManager(
      $_db,
      $_db.chatsTable,
    ).filter((f) => f.characterId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_chatsTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LoreBooksTableTable, List<LoreBooksTableData>>
  _loreBooksTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.loreBooksTable,
    aliasName: $_aliasNameGenerator(
      db.charactersTable.id,
      db.loreBooksTable.characterId,
    ),
  );

  $$LoreBooksTableTableProcessedTableManager get loreBooksTableRefs {
    final manager = $$LoreBooksTableTableTableManager(
      $_db,
      $_db.loreBooksTable,
    ).filter((f) => f.characterId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_loreBooksTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LoreEntriesTableTable, List<LoreEntriesTableData>>
  _loreEntriesTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.loreEntriesTable,
    aliasName: $_aliasNameGenerator(
      db.charactersTable.id,
      db.loreEntriesTable.characterId,
    ),
  );

  $$LoreEntriesTableTableProcessedTableManager get loreEntriesTableRefs {
    final manager = $$LoreEntriesTableTableTableManager(
      $_db,
      $_db.loreEntriesTable,
    ).filter((f) => f.characterId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _loreEntriesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CharactersTableTableFilterComposer
    extends Composer<_$AppDatabase, $CharactersTableTable> {
  $$CharactersTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personality => $composableBuilder(
    column: $table.personality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scenario => $composableBuilder(
    column: $table.scenario,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get greetingsJson => $composableBuilder(
    column: $table.greetingsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleMessages => $composableBuilder(
    column: $table.exampleMessages,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get creatorNotes => $composableBuilder(
    column: $table.creatorNotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get systemPrompt => $composableBuilder(
    column: $table.systemPrompt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get avatar => $composableBuilder(
    column: $table.avatar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enableOnlineImages => $composableBuilder(
    column: $table.enableOnlineImages,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get universe => $composableBuilder(
    column: $table.universe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fandomWiki => $composableBuilder(
    column: $table.fandomWiki,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get voicePlaybackSettingsJson => $composableBuilder(
    column: $table.voicePlaybackSettingsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get postHistoryInstructions => $composableBuilder(
    column: $table.postHistoryInstructions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get depthPrompt => $composableBuilder(
    column: $table.depthPrompt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get depthPromptDepth => $composableBuilder(
    column: $table.depthPromptDepth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$VoiceLibraryTableTableFilterComposer get voiceId {
    final $$VoiceLibraryTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.voiceId,
      referencedTable: $db.voiceLibraryTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VoiceLibraryTableTableFilterComposer(
            $db: $db,
            $table: $db.voiceLibraryTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> chatsTableRefs(
    Expression<bool> Function($$ChatsTableTableFilterComposer f) f,
  ) {
    final $$ChatsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.chatsTable,
      getReferencedColumn: (t) => t.characterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatsTableTableFilterComposer(
            $db: $db,
            $table: $db.chatsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> loreBooksTableRefs(
    Expression<bool> Function($$LoreBooksTableTableFilterComposer f) f,
  ) {
    final $$LoreBooksTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loreBooksTable,
      getReferencedColumn: (t) => t.characterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoreBooksTableTableFilterComposer(
            $db: $db,
            $table: $db.loreBooksTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> loreEntriesTableRefs(
    Expression<bool> Function($$LoreEntriesTableTableFilterComposer f) f,
  ) {
    final $$LoreEntriesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loreEntriesTable,
      getReferencedColumn: (t) => t.characterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoreEntriesTableTableFilterComposer(
            $db: $db,
            $table: $db.loreEntriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CharactersTableTableOrderingComposer
    extends Composer<_$AppDatabase, $CharactersTableTable> {
  $$CharactersTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personality => $composableBuilder(
    column: $table.personality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scenario => $composableBuilder(
    column: $table.scenario,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get greetingsJson => $composableBuilder(
    column: $table.greetingsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleMessages => $composableBuilder(
    column: $table.exampleMessages,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get creatorNotes => $composableBuilder(
    column: $table.creatorNotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get systemPrompt => $composableBuilder(
    column: $table.systemPrompt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get avatar => $composableBuilder(
    column: $table.avatar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enableOnlineImages => $composableBuilder(
    column: $table.enableOnlineImages,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get universe => $composableBuilder(
    column: $table.universe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fandomWiki => $composableBuilder(
    column: $table.fandomWiki,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voicePlaybackSettingsJson => $composableBuilder(
    column: $table.voicePlaybackSettingsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get postHistoryInstructions => $composableBuilder(
    column: $table.postHistoryInstructions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get depthPrompt => $composableBuilder(
    column: $table.depthPrompt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get depthPromptDepth => $composableBuilder(
    column: $table.depthPromptDepth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$VoiceLibraryTableTableOrderingComposer get voiceId {
    final $$VoiceLibraryTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.voiceId,
      referencedTable: $db.voiceLibraryTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VoiceLibraryTableTableOrderingComposer(
            $db: $db,
            $table: $db.voiceLibraryTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CharactersTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $CharactersTableTable> {
  $$CharactersTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get personality => $composableBuilder(
    column: $table.personality,
    builder: (column) => column,
  );

  GeneratedColumn<String> get scenario =>
      $composableBuilder(column: $table.scenario, builder: (column) => column);

  GeneratedColumn<String> get greetingsJson => $composableBuilder(
    column: $table.greetingsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exampleMessages => $composableBuilder(
    column: $table.exampleMessages,
    builder: (column) => column,
  );

  GeneratedColumn<String> get creatorNotes => $composableBuilder(
    column: $table.creatorNotes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get systemPrompt => $composableBuilder(
    column: $table.systemPrompt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tagsJson =>
      $composableBuilder(column: $table.tagsJson, builder: (column) => column);

  GeneratedColumn<Uint8List> get avatar =>
      $composableBuilder(column: $table.avatar, builder: (column) => column);

  GeneratedColumn<bool> get enableOnlineImages => $composableBuilder(
    column: $table.enableOnlineImages,
    builder: (column) => column,
  );

  GeneratedColumn<String> get universe =>
      $composableBuilder(column: $table.universe, builder: (column) => column);

  GeneratedColumn<String> get mediaType =>
      $composableBuilder(column: $table.mediaType, builder: (column) => column);

  GeneratedColumn<String> get fandomWiki => $composableBuilder(
    column: $table.fandomWiki,
    builder: (column) => column,
  );

  GeneratedColumn<String> get voicePlaybackSettingsJson => $composableBuilder(
    column: $table.voicePlaybackSettingsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get postHistoryInstructions => $composableBuilder(
    column: $table.postHistoryInstructions,
    builder: (column) => column,
  );

  GeneratedColumn<String> get depthPrompt => $composableBuilder(
    column: $table.depthPrompt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get depthPromptDepth => $composableBuilder(
    column: $table.depthPromptDepth,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$VoiceLibraryTableTableAnnotationComposer get voiceId {
    final $$VoiceLibraryTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.voiceId,
          referencedTable: $db.voiceLibraryTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$VoiceLibraryTableTableAnnotationComposer(
                $db: $db,
                $table: $db.voiceLibraryTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> chatsTableRefs<T extends Object>(
    Expression<T> Function($$ChatsTableTableAnnotationComposer a) f,
  ) {
    final $$ChatsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.chatsTable,
      getReferencedColumn: (t) => t.characterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.chatsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> loreBooksTableRefs<T extends Object>(
    Expression<T> Function($$LoreBooksTableTableAnnotationComposer a) f,
  ) {
    final $$LoreBooksTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loreBooksTable,
      getReferencedColumn: (t) => t.characterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoreBooksTableTableAnnotationComposer(
            $db: $db,
            $table: $db.loreBooksTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> loreEntriesTableRefs<T extends Object>(
    Expression<T> Function($$LoreEntriesTableTableAnnotationComposer a) f,
  ) {
    final $$LoreEntriesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loreEntriesTable,
      getReferencedColumn: (t) => t.characterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoreEntriesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.loreEntriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CharactersTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CharactersTableTable,
          CharactersTableData,
          $$CharactersTableTableFilterComposer,
          $$CharactersTableTableOrderingComposer,
          $$CharactersTableTableAnnotationComposer,
          $$CharactersTableTableCreateCompanionBuilder,
          $$CharactersTableTableUpdateCompanionBuilder,
          (CharactersTableData, $$CharactersTableTableReferences),
          CharactersTableData,
          PrefetchHooks Function({
            bool voiceId,
            bool chatsTableRefs,
            bool loreBooksTableRefs,
            bool loreEntriesTableRefs,
          })
        > {
  $$CharactersTableTableTableManager(
    _$AppDatabase db,
    $CharactersTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CharactersTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CharactersTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CharactersTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> personality = const Value.absent(),
                Value<String> scenario = const Value.absent(),
                Value<String> greetingsJson = const Value.absent(),
                Value<String> exampleMessages = const Value.absent(),
                Value<String> creatorNotes = const Value.absent(),
                Value<String> systemPrompt = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<Uint8List?> avatar = const Value.absent(),
                Value<bool> enableOnlineImages = const Value.absent(),
                Value<String> universe = const Value.absent(),
                Value<String> mediaType = const Value.absent(),
                Value<String?> fandomWiki = const Value.absent(),
                Value<String?> voiceId = const Value.absent(),
                Value<String?> voicePlaybackSettingsJson = const Value.absent(),
                Value<String?> postHistoryInstructions = const Value.absent(),
                Value<String?> depthPrompt = const Value.absent(),
                Value<int?> depthPromptDepth = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CharactersTableCompanion(
                id: id,
                name: name,
                description: description,
                personality: personality,
                scenario: scenario,
                greetingsJson: greetingsJson,
                exampleMessages: exampleMessages,
                creatorNotes: creatorNotes,
                systemPrompt: systemPrompt,
                tagsJson: tagsJson,
                avatar: avatar,
                enableOnlineImages: enableOnlineImages,
                universe: universe,
                mediaType: mediaType,
                fandomWiki: fandomWiki,
                voiceId: voiceId,
                voicePlaybackSettingsJson: voicePlaybackSettingsJson,
                postHistoryInstructions: postHistoryInstructions,
                depthPrompt: depthPrompt,
                depthPromptDepth: depthPromptDepth,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String description,
                required String personality,
                required String scenario,
                required String greetingsJson,
                required String exampleMessages,
                required String creatorNotes,
                required String systemPrompt,
                required String tagsJson,
                Value<Uint8List?> avatar = const Value.absent(),
                Value<bool> enableOnlineImages = const Value.absent(),
                Value<String> universe = const Value.absent(),
                Value<String> mediaType = const Value.absent(),
                Value<String?> fandomWiki = const Value.absent(),
                Value<String?> voiceId = const Value.absent(),
                Value<String?> voicePlaybackSettingsJson = const Value.absent(),
                Value<String?> postHistoryInstructions = const Value.absent(),
                Value<String?> depthPrompt = const Value.absent(),
                Value<int?> depthPromptDepth = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CharactersTableCompanion.insert(
                id: id,
                name: name,
                description: description,
                personality: personality,
                scenario: scenario,
                greetingsJson: greetingsJson,
                exampleMessages: exampleMessages,
                creatorNotes: creatorNotes,
                systemPrompt: systemPrompt,
                tagsJson: tagsJson,
                avatar: avatar,
                enableOnlineImages: enableOnlineImages,
                universe: universe,
                mediaType: mediaType,
                fandomWiki: fandomWiki,
                voiceId: voiceId,
                voicePlaybackSettingsJson: voicePlaybackSettingsJson,
                postHistoryInstructions: postHistoryInstructions,
                depthPrompt: depthPrompt,
                depthPromptDepth: depthPromptDepth,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CharactersTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                voiceId = false,
                chatsTableRefs = false,
                loreBooksTableRefs = false,
                loreEntriesTableRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (chatsTableRefs) db.chatsTable,
                    if (loreBooksTableRefs) db.loreBooksTable,
                    if (loreEntriesTableRefs) db.loreEntriesTable,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (voiceId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.voiceId,
                                    referencedTable:
                                        $$CharactersTableTableReferences
                                            ._voiceIdTable(db),
                                    referencedColumn:
                                        $$CharactersTableTableReferences
                                            ._voiceIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (chatsTableRefs)
                        await $_getPrefetchedData<
                          CharactersTableData,
                          $CharactersTableTable,
                          ChatsTableData
                        >(
                          currentTable: table,
                          referencedTable: $$CharactersTableTableReferences
                              ._chatsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CharactersTableTableReferences(
                                db,
                                table,
                                p0,
                              ).chatsTableRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.characterId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (loreBooksTableRefs)
                        await $_getPrefetchedData<
                          CharactersTableData,
                          $CharactersTableTable,
                          LoreBooksTableData
                        >(
                          currentTable: table,
                          referencedTable: $$CharactersTableTableReferences
                              ._loreBooksTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CharactersTableTableReferences(
                                db,
                                table,
                                p0,
                              ).loreBooksTableRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.characterId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (loreEntriesTableRefs)
                        await $_getPrefetchedData<
                          CharactersTableData,
                          $CharactersTableTable,
                          LoreEntriesTableData
                        >(
                          currentTable: table,
                          referencedTable: $$CharactersTableTableReferences
                              ._loreEntriesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CharactersTableTableReferences(
                                db,
                                table,
                                p0,
                              ).loreEntriesTableRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.characterId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CharactersTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CharactersTableTable,
      CharactersTableData,
      $$CharactersTableTableFilterComposer,
      $$CharactersTableTableOrderingComposer,
      $$CharactersTableTableAnnotationComposer,
      $$CharactersTableTableCreateCompanionBuilder,
      $$CharactersTableTableUpdateCompanionBuilder,
      (CharactersTableData, $$CharactersTableTableReferences),
      CharactersTableData,
      PrefetchHooks Function({
        bool voiceId,
        bool chatsTableRefs,
        bool loreBooksTableRefs,
        bool loreEntriesTableRefs,
      })
    >;
typedef $$ChatsTableTableCreateCompanionBuilder =
    ChatsTableCompanion Function({
      required String id,
      required String characterId,
      required String title,
      Value<String> userName,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ChatsTableTableUpdateCompanionBuilder =
    ChatsTableCompanion Function({
      Value<String> id,
      Value<String> characterId,
      Value<String> title,
      Value<String> userName,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$ChatsTableTableReferences
    extends BaseReferences<_$AppDatabase, $ChatsTableTable, ChatsTableData> {
  $$ChatsTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CharactersTableTable _characterIdTable(_$AppDatabase db) =>
      db.charactersTable.createAlias(
        $_aliasNameGenerator(db.chatsTable.characterId, db.charactersTable.id),
      );

  $$CharactersTableTableProcessedTableManager get characterId {
    final $_column = $_itemColumn<String>('character_id')!;

    final manager = $$CharactersTableTableTableManager(
      $_db,
      $_db.charactersTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_characterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$MessagesTableTable, List<MessagesTableData>>
  _messagesTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.messagesTable,
    aliasName: $_aliasNameGenerator(db.chatsTable.id, db.messagesTable.chatId),
  );

  $$MessagesTableTableProcessedTableManager get messagesTableRefs {
    final manager = $$MessagesTableTableTableManager(
      $_db,
      $_db.messagesTable,
    ).filter((f) => f.chatId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_messagesTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $HistorySummariesTableTable,
    List<HistorySummariesTableData>
  >
  _historySummariesTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.historySummariesTable,
        aliasName: $_aliasNameGenerator(
          db.chatsTable.id,
          db.historySummariesTable.chatId,
        ),
      );

  $$HistorySummariesTableTableProcessedTableManager
  get historySummariesTableRefs {
    final manager = $$HistorySummariesTableTableTableManager(
      $_db,
      $_db.historySummariesTable,
    ).filter((f) => f.chatId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _historySummariesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MemoriesTableTable, List<MemoriesTableData>>
  _memoriesTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.memoriesTable,
    aliasName: $_aliasNameGenerator(db.chatsTable.id, db.memoriesTable.chatId),
  );

  $$MemoriesTableTableProcessedTableManager get memoriesTableRefs {
    final manager = $$MemoriesTableTableTableManager(
      $_db,
      $_db.memoriesTable,
    ).filter((f) => f.chatId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_memoriesTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $StoryKnowledgeTableTable,
    List<StoryKnowledgeTableData>
  >
  _storyKnowledgeTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.storyKnowledgeTable,
        aliasName: $_aliasNameGenerator(
          db.chatsTable.id,
          db.storyKnowledgeTable.chatId,
        ),
      );

  $$StoryKnowledgeTableTableProcessedTableManager get storyKnowledgeTableRefs {
    final manager = $$StoryKnowledgeTableTableTableManager(
      $_db,
      $_db.storyKnowledgeTable,
    ).filter((f) => f.chatId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _storyKnowledgeTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ChatDetectedEntitiesTableTable,
    List<ChatDetectedEntitiesTableData>
  >
  _chatDetectedEntitiesTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.chatDetectedEntitiesTable,
        aliasName: $_aliasNameGenerator(
          db.chatsTable.id,
          db.chatDetectedEntitiesTable.chatId,
        ),
      );

  $$ChatDetectedEntitiesTableTableProcessedTableManager
  get chatDetectedEntitiesTableRefs {
    final manager = $$ChatDetectedEntitiesTableTableTableManager(
      $_db,
      $_db.chatDetectedEntitiesTable,
    ).filter((f) => f.chatId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _chatDetectedEntitiesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ChatsTableTableFilterComposer
    extends Composer<_$AppDatabase, $ChatsTableTable> {
  $$ChatsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userName => $composableBuilder(
    column: $table.userName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CharactersTableTableFilterComposer get characterId {
    final $$CharactersTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.characterId,
      referencedTable: $db.charactersTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CharactersTableTableFilterComposer(
            $db: $db,
            $table: $db.charactersTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> messagesTableRefs(
    Expression<bool> Function($$MessagesTableTableFilterComposer f) f,
  ) {
    final $$MessagesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.messagesTable,
      getReferencedColumn: (t) => t.chatId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableTableFilterComposer(
            $db: $db,
            $table: $db.messagesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> historySummariesTableRefs(
    Expression<bool> Function($$HistorySummariesTableTableFilterComposer f) f,
  ) {
    final $$HistorySummariesTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.historySummariesTable,
          getReferencedColumn: (t) => t.chatId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$HistorySummariesTableTableFilterComposer(
                $db: $db,
                $table: $db.historySummariesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> memoriesTableRefs(
    Expression<bool> Function($$MemoriesTableTableFilterComposer f) f,
  ) {
    final $$MemoriesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.memoriesTable,
      getReferencedColumn: (t) => t.chatId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MemoriesTableTableFilterComposer(
            $db: $db,
            $table: $db.memoriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> storyKnowledgeTableRefs(
    Expression<bool> Function($$StoryKnowledgeTableTableFilterComposer f) f,
  ) {
    final $$StoryKnowledgeTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.storyKnowledgeTable,
      getReferencedColumn: (t) => t.chatId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoryKnowledgeTableTableFilterComposer(
            $db: $db,
            $table: $db.storyKnowledgeTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> chatDetectedEntitiesTableRefs(
    Expression<bool> Function($$ChatDetectedEntitiesTableTableFilterComposer f)
    f,
  ) {
    final $$ChatDetectedEntitiesTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.chatDetectedEntitiesTable,
          getReferencedColumn: (t) => t.chatId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ChatDetectedEntitiesTableTableFilterComposer(
                $db: $db,
                $table: $db.chatDetectedEntitiesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ChatsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ChatsTableTable> {
  $$ChatsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userName => $composableBuilder(
    column: $table.userName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CharactersTableTableOrderingComposer get characterId {
    final $$CharactersTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.characterId,
      referencedTable: $db.charactersTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CharactersTableTableOrderingComposer(
            $db: $db,
            $table: $db.charactersTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChatsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChatsTableTable> {
  $$ChatsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get userName =>
      $composableBuilder(column: $table.userName, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CharactersTableTableAnnotationComposer get characterId {
    final $$CharactersTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.characterId,
      referencedTable: $db.charactersTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CharactersTableTableAnnotationComposer(
            $db: $db,
            $table: $db.charactersTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> messagesTableRefs<T extends Object>(
    Expression<T> Function($$MessagesTableTableAnnotationComposer a) f,
  ) {
    final $$MessagesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.messagesTable,
      getReferencedColumn: (t) => t.chatId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.messagesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> historySummariesTableRefs<T extends Object>(
    Expression<T> Function($$HistorySummariesTableTableAnnotationComposer a) f,
  ) {
    final $$HistorySummariesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.historySummariesTable,
          getReferencedColumn: (t) => t.chatId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$HistorySummariesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.historySummariesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> memoriesTableRefs<T extends Object>(
    Expression<T> Function($$MemoriesTableTableAnnotationComposer a) f,
  ) {
    final $$MemoriesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.memoriesTable,
      getReferencedColumn: (t) => t.chatId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MemoriesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.memoriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> storyKnowledgeTableRefs<T extends Object>(
    Expression<T> Function($$StoryKnowledgeTableTableAnnotationComposer a) f,
  ) {
    final $$StoryKnowledgeTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.storyKnowledgeTable,
          getReferencedColumn: (t) => t.chatId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$StoryKnowledgeTableTableAnnotationComposer(
                $db: $db,
                $table: $db.storyKnowledgeTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> chatDetectedEntitiesTableRefs<T extends Object>(
    Expression<T> Function($$ChatDetectedEntitiesTableTableAnnotationComposer a)
    f,
  ) {
    final $$ChatDetectedEntitiesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.chatDetectedEntitiesTable,
          getReferencedColumn: (t) => t.chatId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ChatDetectedEntitiesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.chatDetectedEntitiesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ChatsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChatsTableTable,
          ChatsTableData,
          $$ChatsTableTableFilterComposer,
          $$ChatsTableTableOrderingComposer,
          $$ChatsTableTableAnnotationComposer,
          $$ChatsTableTableCreateCompanionBuilder,
          $$ChatsTableTableUpdateCompanionBuilder,
          (ChatsTableData, $$ChatsTableTableReferences),
          ChatsTableData,
          PrefetchHooks Function({
            bool characterId,
            bool messagesTableRefs,
            bool historySummariesTableRefs,
            bool memoriesTableRefs,
            bool storyKnowledgeTableRefs,
            bool chatDetectedEntitiesTableRefs,
          })
        > {
  $$ChatsTableTableTableManager(_$AppDatabase db, $ChatsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChatsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChatsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChatsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> characterId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> userName = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChatsTableCompanion(
                id: id,
                characterId: characterId,
                title: title,
                userName: userName,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String characterId,
                required String title,
                Value<String> userName = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ChatsTableCompanion.insert(
                id: id,
                characterId: characterId,
                title: title,
                userName: userName,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ChatsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                characterId = false,
                messagesTableRefs = false,
                historySummariesTableRefs = false,
                memoriesTableRefs = false,
                storyKnowledgeTableRefs = false,
                chatDetectedEntitiesTableRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (messagesTableRefs) db.messagesTable,
                    if (historySummariesTableRefs) db.historySummariesTable,
                    if (memoriesTableRefs) db.memoriesTable,
                    if (storyKnowledgeTableRefs) db.storyKnowledgeTable,
                    if (chatDetectedEntitiesTableRefs)
                      db.chatDetectedEntitiesTable,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (characterId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.characterId,
                                    referencedTable: $$ChatsTableTableReferences
                                        ._characterIdTable(db),
                                    referencedColumn:
                                        $$ChatsTableTableReferences
                                            ._characterIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (messagesTableRefs)
                        await $_getPrefetchedData<
                          ChatsTableData,
                          $ChatsTableTable,
                          MessagesTableData
                        >(
                          currentTable: table,
                          referencedTable: $$ChatsTableTableReferences
                              ._messagesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChatsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).messagesTableRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.chatId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (historySummariesTableRefs)
                        await $_getPrefetchedData<
                          ChatsTableData,
                          $ChatsTableTable,
                          HistorySummariesTableData
                        >(
                          currentTable: table,
                          referencedTable: $$ChatsTableTableReferences
                              ._historySummariesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChatsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).historySummariesTableRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.chatId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (memoriesTableRefs)
                        await $_getPrefetchedData<
                          ChatsTableData,
                          $ChatsTableTable,
                          MemoriesTableData
                        >(
                          currentTable: table,
                          referencedTable: $$ChatsTableTableReferences
                              ._memoriesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChatsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).memoriesTableRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.chatId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (storyKnowledgeTableRefs)
                        await $_getPrefetchedData<
                          ChatsTableData,
                          $ChatsTableTable,
                          StoryKnowledgeTableData
                        >(
                          currentTable: table,
                          referencedTable: $$ChatsTableTableReferences
                              ._storyKnowledgeTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChatsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).storyKnowledgeTableRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.chatId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (chatDetectedEntitiesTableRefs)
                        await $_getPrefetchedData<
                          ChatsTableData,
                          $ChatsTableTable,
                          ChatDetectedEntitiesTableData
                        >(
                          currentTable: table,
                          referencedTable: $$ChatsTableTableReferences
                              ._chatDetectedEntitiesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChatsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).chatDetectedEntitiesTableRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.chatId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ChatsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChatsTableTable,
      ChatsTableData,
      $$ChatsTableTableFilterComposer,
      $$ChatsTableTableOrderingComposer,
      $$ChatsTableTableAnnotationComposer,
      $$ChatsTableTableCreateCompanionBuilder,
      $$ChatsTableTableUpdateCompanionBuilder,
      (ChatsTableData, $$ChatsTableTableReferences),
      ChatsTableData,
      PrefetchHooks Function({
        bool characterId,
        bool messagesTableRefs,
        bool historySummariesTableRefs,
        bool memoriesTableRefs,
        bool storyKnowledgeTableRefs,
        bool chatDetectedEntitiesTableRefs,
      })
    >;
typedef $$MessagesTableTableCreateCompanionBuilder =
    MessagesTableCompanion Function({
      required String id,
      required String chatId,
      required String role,
      required String content,
      required int tokenCount,
      Value<bool> isSummary,
      Value<bool> storyKnowledgeProcessed,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$MessagesTableTableUpdateCompanionBuilder =
    MessagesTableCompanion Function({
      Value<String> id,
      Value<String> chatId,
      Value<String> role,
      Value<String> content,
      Value<int> tokenCount,
      Value<bool> isSummary,
      Value<bool> storyKnowledgeProcessed,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$MessagesTableTableReferences
    extends
        BaseReferences<_$AppDatabase, $MessagesTableTable, MessagesTableData> {
  $$MessagesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ChatsTableTable _chatIdTable(_$AppDatabase db) =>
      db.chatsTable.createAlias(
        $_aliasNameGenerator(db.messagesTable.chatId, db.chatsTable.id),
      );

  $$ChatsTableTableProcessedTableManager get chatId {
    final $_column = $_itemColumn<String>('chat_id')!;

    final manager = $$ChatsTableTableTableManager(
      $_db,
      $_db.chatsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_chatIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MessagesTableTableFilterComposer
    extends Composer<_$AppDatabase, $MessagesTableTable> {
  $$MessagesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tokenCount => $composableBuilder(
    column: $table.tokenCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSummary => $composableBuilder(
    column: $table.isSummary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get storyKnowledgeProcessed => $composableBuilder(
    column: $table.storyKnowledgeProcessed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ChatsTableTableFilterComposer get chatId {
    final $$ChatsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chatId,
      referencedTable: $db.chatsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatsTableTableFilterComposer(
            $db: $db,
            $table: $db.chatsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MessagesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $MessagesTableTable> {
  $$MessagesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tokenCount => $composableBuilder(
    column: $table.tokenCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSummary => $composableBuilder(
    column: $table.isSummary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get storyKnowledgeProcessed => $composableBuilder(
    column: $table.storyKnowledgeProcessed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChatsTableTableOrderingComposer get chatId {
    final $$ChatsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chatId,
      referencedTable: $db.chatsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatsTableTableOrderingComposer(
            $db: $db,
            $table: $db.chatsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MessagesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $MessagesTableTable> {
  $$MessagesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<int> get tokenCount => $composableBuilder(
    column: $table.tokenCount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isSummary =>
      $composableBuilder(column: $table.isSummary, builder: (column) => column);

  GeneratedColumn<bool> get storyKnowledgeProcessed => $composableBuilder(
    column: $table.storyKnowledgeProcessed,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ChatsTableTableAnnotationComposer get chatId {
    final $$ChatsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chatId,
      referencedTable: $db.chatsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.chatsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MessagesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MessagesTableTable,
          MessagesTableData,
          $$MessagesTableTableFilterComposer,
          $$MessagesTableTableOrderingComposer,
          $$MessagesTableTableAnnotationComposer,
          $$MessagesTableTableCreateCompanionBuilder,
          $$MessagesTableTableUpdateCompanionBuilder,
          (MessagesTableData, $$MessagesTableTableReferences),
          MessagesTableData,
          PrefetchHooks Function({bool chatId})
        > {
  $$MessagesTableTableTableManager(_$AppDatabase db, $MessagesTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MessagesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MessagesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MessagesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> chatId = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<int> tokenCount = const Value.absent(),
                Value<bool> isSummary = const Value.absent(),
                Value<bool> storyKnowledgeProcessed = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessagesTableCompanion(
                id: id,
                chatId: chatId,
                role: role,
                content: content,
                tokenCount: tokenCount,
                isSummary: isSummary,
                storyKnowledgeProcessed: storyKnowledgeProcessed,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String chatId,
                required String role,
                required String content,
                required int tokenCount,
                Value<bool> isSummary = const Value.absent(),
                Value<bool> storyKnowledgeProcessed = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => MessagesTableCompanion.insert(
                id: id,
                chatId: chatId,
                role: role,
                content: content,
                tokenCount: tokenCount,
                isSummary: isSummary,
                storyKnowledgeProcessed: storyKnowledgeProcessed,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MessagesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({chatId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (chatId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.chatId,
                                referencedTable: $$MessagesTableTableReferences
                                    ._chatIdTable(db),
                                referencedColumn: $$MessagesTableTableReferences
                                    ._chatIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MessagesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MessagesTableTable,
      MessagesTableData,
      $$MessagesTableTableFilterComposer,
      $$MessagesTableTableOrderingComposer,
      $$MessagesTableTableAnnotationComposer,
      $$MessagesTableTableCreateCompanionBuilder,
      $$MessagesTableTableUpdateCompanionBuilder,
      (MessagesTableData, $$MessagesTableTableReferences),
      MessagesTableData,
      PrefetchHooks Function({bool chatId})
    >;
typedef $$HistorySummariesTableTableCreateCompanionBuilder =
    HistorySummariesTableCompanion Function({
      required String id,
      required String chatId,
      required String content,
      required int tokenCount,
      required int messagesCompressed,
      Value<bool> isManuallyEdited,
      required DateTime generatedAt,
      Value<int> rowid,
    });
typedef $$HistorySummariesTableTableUpdateCompanionBuilder =
    HistorySummariesTableCompanion Function({
      Value<String> id,
      Value<String> chatId,
      Value<String> content,
      Value<int> tokenCount,
      Value<int> messagesCompressed,
      Value<bool> isManuallyEdited,
      Value<DateTime> generatedAt,
      Value<int> rowid,
    });

final class $$HistorySummariesTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $HistorySummariesTableTable,
          HistorySummariesTableData
        > {
  $$HistorySummariesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ChatsTableTable _chatIdTable(_$AppDatabase db) =>
      db.chatsTable.createAlias(
        $_aliasNameGenerator(db.historySummariesTable.chatId, db.chatsTable.id),
      );

  $$ChatsTableTableProcessedTableManager get chatId {
    final $_column = $_itemColumn<String>('chat_id')!;

    final manager = $$ChatsTableTableTableManager(
      $_db,
      $_db.chatsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_chatIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$HistorySummariesTableTableFilterComposer
    extends Composer<_$AppDatabase, $HistorySummariesTableTable> {
  $$HistorySummariesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tokenCount => $composableBuilder(
    column: $table.tokenCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get messagesCompressed => $composableBuilder(
    column: $table.messagesCompressed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isManuallyEdited => $composableBuilder(
    column: $table.isManuallyEdited,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get generatedAt => $composableBuilder(
    column: $table.generatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ChatsTableTableFilterComposer get chatId {
    final $$ChatsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chatId,
      referencedTable: $db.chatsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatsTableTableFilterComposer(
            $db: $db,
            $table: $db.chatsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HistorySummariesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $HistorySummariesTableTable> {
  $$HistorySummariesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tokenCount => $composableBuilder(
    column: $table.tokenCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get messagesCompressed => $composableBuilder(
    column: $table.messagesCompressed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isManuallyEdited => $composableBuilder(
    column: $table.isManuallyEdited,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get generatedAt => $composableBuilder(
    column: $table.generatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChatsTableTableOrderingComposer get chatId {
    final $$ChatsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chatId,
      referencedTable: $db.chatsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatsTableTableOrderingComposer(
            $db: $db,
            $table: $db.chatsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HistorySummariesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $HistorySummariesTableTable> {
  $$HistorySummariesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<int> get tokenCount => $composableBuilder(
    column: $table.tokenCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get messagesCompressed => $composableBuilder(
    column: $table.messagesCompressed,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isManuallyEdited => $composableBuilder(
    column: $table.isManuallyEdited,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get generatedAt => $composableBuilder(
    column: $table.generatedAt,
    builder: (column) => column,
  );

  $$ChatsTableTableAnnotationComposer get chatId {
    final $$ChatsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chatId,
      referencedTable: $db.chatsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.chatsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HistorySummariesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HistorySummariesTableTable,
          HistorySummariesTableData,
          $$HistorySummariesTableTableFilterComposer,
          $$HistorySummariesTableTableOrderingComposer,
          $$HistorySummariesTableTableAnnotationComposer,
          $$HistorySummariesTableTableCreateCompanionBuilder,
          $$HistorySummariesTableTableUpdateCompanionBuilder,
          (HistorySummariesTableData, $$HistorySummariesTableTableReferences),
          HistorySummariesTableData,
          PrefetchHooks Function({bool chatId})
        > {
  $$HistorySummariesTableTableTableManager(
    _$AppDatabase db,
    $HistorySummariesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HistorySummariesTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$HistorySummariesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$HistorySummariesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> chatId = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<int> tokenCount = const Value.absent(),
                Value<int> messagesCompressed = const Value.absent(),
                Value<bool> isManuallyEdited = const Value.absent(),
                Value<DateTime> generatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HistorySummariesTableCompanion(
                id: id,
                chatId: chatId,
                content: content,
                tokenCount: tokenCount,
                messagesCompressed: messagesCompressed,
                isManuallyEdited: isManuallyEdited,
                generatedAt: generatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String chatId,
                required String content,
                required int tokenCount,
                required int messagesCompressed,
                Value<bool> isManuallyEdited = const Value.absent(),
                required DateTime generatedAt,
                Value<int> rowid = const Value.absent(),
              }) => HistorySummariesTableCompanion.insert(
                id: id,
                chatId: chatId,
                content: content,
                tokenCount: tokenCount,
                messagesCompressed: messagesCompressed,
                isManuallyEdited: isManuallyEdited,
                generatedAt: generatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$HistorySummariesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({chatId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (chatId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.chatId,
                                referencedTable:
                                    $$HistorySummariesTableTableReferences
                                        ._chatIdTable(db),
                                referencedColumn:
                                    $$HistorySummariesTableTableReferences
                                        ._chatIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$HistorySummariesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HistorySummariesTableTable,
      HistorySummariesTableData,
      $$HistorySummariesTableTableFilterComposer,
      $$HistorySummariesTableTableOrderingComposer,
      $$HistorySummariesTableTableAnnotationComposer,
      $$HistorySummariesTableTableCreateCompanionBuilder,
      $$HistorySummariesTableTableUpdateCompanionBuilder,
      (HistorySummariesTableData, $$HistorySummariesTableTableReferences),
      HistorySummariesTableData,
      PrefetchHooks Function({bool chatId})
    >;
typedef $$MemoriesTableTableCreateCompanionBuilder =
    MemoriesTableCompanion Function({
      required String id,
      required String chatId,
      required String content,
      Value<bool> pinned,
      required int tokenCount,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$MemoriesTableTableUpdateCompanionBuilder =
    MemoriesTableCompanion Function({
      Value<String> id,
      Value<String> chatId,
      Value<String> content,
      Value<bool> pinned,
      Value<int> tokenCount,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$MemoriesTableTableReferences
    extends
        BaseReferences<_$AppDatabase, $MemoriesTableTable, MemoriesTableData> {
  $$MemoriesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ChatsTableTable _chatIdTable(_$AppDatabase db) =>
      db.chatsTable.createAlias(
        $_aliasNameGenerator(db.memoriesTable.chatId, db.chatsTable.id),
      );

  $$ChatsTableTableProcessedTableManager get chatId {
    final $_column = $_itemColumn<String>('chat_id')!;

    final manager = $$ChatsTableTableTableManager(
      $_db,
      $_db.chatsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_chatIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MemoriesTableTableFilterComposer
    extends Composer<_$AppDatabase, $MemoriesTableTable> {
  $$MemoriesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tokenCount => $composableBuilder(
    column: $table.tokenCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ChatsTableTableFilterComposer get chatId {
    final $$ChatsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chatId,
      referencedTable: $db.chatsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatsTableTableFilterComposer(
            $db: $db,
            $table: $db.chatsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MemoriesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $MemoriesTableTable> {
  $$MemoriesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tokenCount => $composableBuilder(
    column: $table.tokenCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChatsTableTableOrderingComposer get chatId {
    final $$ChatsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chatId,
      referencedTable: $db.chatsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatsTableTableOrderingComposer(
            $db: $db,
            $table: $db.chatsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MemoriesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $MemoriesTableTable> {
  $$MemoriesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<bool> get pinned =>
      $composableBuilder(column: $table.pinned, builder: (column) => column);

  GeneratedColumn<int> get tokenCount => $composableBuilder(
    column: $table.tokenCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ChatsTableTableAnnotationComposer get chatId {
    final $$ChatsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chatId,
      referencedTable: $db.chatsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.chatsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MemoriesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MemoriesTableTable,
          MemoriesTableData,
          $$MemoriesTableTableFilterComposer,
          $$MemoriesTableTableOrderingComposer,
          $$MemoriesTableTableAnnotationComposer,
          $$MemoriesTableTableCreateCompanionBuilder,
          $$MemoriesTableTableUpdateCompanionBuilder,
          (MemoriesTableData, $$MemoriesTableTableReferences),
          MemoriesTableData,
          PrefetchHooks Function({bool chatId})
        > {
  $$MemoriesTableTableTableManager(_$AppDatabase db, $MemoriesTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MemoriesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MemoriesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MemoriesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> chatId = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<bool> pinned = const Value.absent(),
                Value<int> tokenCount = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MemoriesTableCompanion(
                id: id,
                chatId: chatId,
                content: content,
                pinned: pinned,
                tokenCount: tokenCount,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String chatId,
                required String content,
                Value<bool> pinned = const Value.absent(),
                required int tokenCount,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => MemoriesTableCompanion.insert(
                id: id,
                chatId: chatId,
                content: content,
                pinned: pinned,
                tokenCount: tokenCount,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MemoriesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({chatId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (chatId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.chatId,
                                referencedTable: $$MemoriesTableTableReferences
                                    ._chatIdTable(db),
                                referencedColumn: $$MemoriesTableTableReferences
                                    ._chatIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MemoriesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MemoriesTableTable,
      MemoriesTableData,
      $$MemoriesTableTableFilterComposer,
      $$MemoriesTableTableOrderingComposer,
      $$MemoriesTableTableAnnotationComposer,
      $$MemoriesTableTableCreateCompanionBuilder,
      $$MemoriesTableTableUpdateCompanionBuilder,
      (MemoriesTableData, $$MemoriesTableTableReferences),
      MemoriesTableData,
      PrefetchHooks Function({bool chatId})
    >;
typedef $$LoreBooksTableTableCreateCompanionBuilder =
    LoreBooksTableCompanion Function({
      required String id,
      required String name,
      required String description,
      Value<String?> characterId,
      Value<bool> enabled,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$LoreBooksTableTableUpdateCompanionBuilder =
    LoreBooksTableCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> description,
      Value<String?> characterId,
      Value<bool> enabled,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$LoreBooksTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $LoreBooksTableTable,
          LoreBooksTableData
        > {
  $$LoreBooksTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CharactersTableTable _characterIdTable(_$AppDatabase db) =>
      db.charactersTable.createAlias(
        $_aliasNameGenerator(
          db.loreBooksTable.characterId,
          db.charactersTable.id,
        ),
      );

  $$CharactersTableTableProcessedTableManager? get characterId {
    final $_column = $_itemColumn<String>('character_id');
    if ($_column == null) return null;
    final manager = $$CharactersTableTableTableManager(
      $_db,
      $_db.charactersTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_characterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$LoreEntriesTableTable, List<LoreEntriesTableData>>
  _loreEntriesTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.loreEntriesTable,
    aliasName: $_aliasNameGenerator(
      db.loreBooksTable.id,
      db.loreEntriesTable.bookId,
    ),
  );

  $$LoreEntriesTableTableProcessedTableManager get loreEntriesTableRefs {
    final manager = $$LoreEntriesTableTableTableManager(
      $_db,
      $_db.loreEntriesTable,
    ).filter((f) => f.bookId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _loreEntriesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LoreBooksTableTableFilterComposer
    extends Composer<_$AppDatabase, $LoreBooksTableTable> {
  $$LoreBooksTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CharactersTableTableFilterComposer get characterId {
    final $$CharactersTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.characterId,
      referencedTable: $db.charactersTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CharactersTableTableFilterComposer(
            $db: $db,
            $table: $db.charactersTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> loreEntriesTableRefs(
    Expression<bool> Function($$LoreEntriesTableTableFilterComposer f) f,
  ) {
    final $$LoreEntriesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loreEntriesTable,
      getReferencedColumn: (t) => t.bookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoreEntriesTableTableFilterComposer(
            $db: $db,
            $table: $db.loreEntriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LoreBooksTableTableOrderingComposer
    extends Composer<_$AppDatabase, $LoreBooksTableTable> {
  $$LoreBooksTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CharactersTableTableOrderingComposer get characterId {
    final $$CharactersTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.characterId,
      referencedTable: $db.charactersTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CharactersTableTableOrderingComposer(
            $db: $db,
            $table: $db.charactersTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoreBooksTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $LoreBooksTableTable> {
  $$LoreBooksTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CharactersTableTableAnnotationComposer get characterId {
    final $$CharactersTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.characterId,
      referencedTable: $db.charactersTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CharactersTableTableAnnotationComposer(
            $db: $db,
            $table: $db.charactersTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> loreEntriesTableRefs<T extends Object>(
    Expression<T> Function($$LoreEntriesTableTableAnnotationComposer a) f,
  ) {
    final $$LoreEntriesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.loreEntriesTable,
      getReferencedColumn: (t) => t.bookId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoreEntriesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.loreEntriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LoreBooksTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LoreBooksTableTable,
          LoreBooksTableData,
          $$LoreBooksTableTableFilterComposer,
          $$LoreBooksTableTableOrderingComposer,
          $$LoreBooksTableTableAnnotationComposer,
          $$LoreBooksTableTableCreateCompanionBuilder,
          $$LoreBooksTableTableUpdateCompanionBuilder,
          (LoreBooksTableData, $$LoreBooksTableTableReferences),
          LoreBooksTableData,
          PrefetchHooks Function({bool characterId, bool loreEntriesTableRefs})
        > {
  $$LoreBooksTableTableTableManager(
    _$AppDatabase db,
    $LoreBooksTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LoreBooksTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LoreBooksTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LoreBooksTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> characterId = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LoreBooksTableCompanion(
                id: id,
                name: name,
                description: description,
                characterId: characterId,
                enabled: enabled,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String description,
                Value<String?> characterId = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => LoreBooksTableCompanion.insert(
                id: id,
                name: name,
                description: description,
                characterId: characterId,
                enabled: enabled,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$LoreBooksTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({characterId = false, loreEntriesTableRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (loreEntriesTableRefs) db.loreEntriesTable,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (characterId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.characterId,
                                    referencedTable:
                                        $$LoreBooksTableTableReferences
                                            ._characterIdTable(db),
                                    referencedColumn:
                                        $$LoreBooksTableTableReferences
                                            ._characterIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (loreEntriesTableRefs)
                        await $_getPrefetchedData<
                          LoreBooksTableData,
                          $LoreBooksTableTable,
                          LoreEntriesTableData
                        >(
                          currentTable: table,
                          referencedTable: $$LoreBooksTableTableReferences
                              ._loreEntriesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LoreBooksTableTableReferences(
                                db,
                                table,
                                p0,
                              ).loreEntriesTableRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.bookId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$LoreBooksTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LoreBooksTableTable,
      LoreBooksTableData,
      $$LoreBooksTableTableFilterComposer,
      $$LoreBooksTableTableOrderingComposer,
      $$LoreBooksTableTableAnnotationComposer,
      $$LoreBooksTableTableCreateCompanionBuilder,
      $$LoreBooksTableTableUpdateCompanionBuilder,
      (LoreBooksTableData, $$LoreBooksTableTableReferences),
      LoreBooksTableData,
      PrefetchHooks Function({bool characterId, bool loreEntriesTableRefs})
    >;
typedef $$LoreEntriesTableTableCreateCompanionBuilder =
    LoreEntriesTableCompanion Function({
      required String id,
      required String bookId,
      required String title,
      required String content,
      required String keywordsJson,
      required String secondaryKeywordsJson,
      Value<int> priority,
      Value<int> insertionOrder,
      required int tokenCount,
      Value<bool> enabled,
      Value<bool> isConstant,
      Value<bool> caseSensitive,
      Value<bool> wholeWord,
      Value<bool> useRegex,
      Value<bool> recursive,
      Value<String?> characterId,
      Value<int> rowid,
    });
typedef $$LoreEntriesTableTableUpdateCompanionBuilder =
    LoreEntriesTableCompanion Function({
      Value<String> id,
      Value<String> bookId,
      Value<String> title,
      Value<String> content,
      Value<String> keywordsJson,
      Value<String> secondaryKeywordsJson,
      Value<int> priority,
      Value<int> insertionOrder,
      Value<int> tokenCount,
      Value<bool> enabled,
      Value<bool> isConstant,
      Value<bool> caseSensitive,
      Value<bool> wholeWord,
      Value<bool> useRegex,
      Value<bool> recursive,
      Value<String?> characterId,
      Value<int> rowid,
    });

final class $$LoreEntriesTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $LoreEntriesTableTable,
          LoreEntriesTableData
        > {
  $$LoreEntriesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LoreBooksTableTable _bookIdTable(_$AppDatabase db) =>
      db.loreBooksTable.createAlias(
        $_aliasNameGenerator(db.loreEntriesTable.bookId, db.loreBooksTable.id),
      );

  $$LoreBooksTableTableProcessedTableManager get bookId {
    final $_column = $_itemColumn<String>('book_id')!;

    final manager = $$LoreBooksTableTableTableManager(
      $_db,
      $_db.loreBooksTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CharactersTableTable _characterIdTable(_$AppDatabase db) =>
      db.charactersTable.createAlias(
        $_aliasNameGenerator(
          db.loreEntriesTable.characterId,
          db.charactersTable.id,
        ),
      );

  $$CharactersTableTableProcessedTableManager? get characterId {
    final $_column = $_itemColumn<String>('character_id');
    if ($_column == null) return null;
    final manager = $$CharactersTableTableTableManager(
      $_db,
      $_db.charactersTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_characterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LoreEntriesTableTableFilterComposer
    extends Composer<_$AppDatabase, $LoreEntriesTableTable> {
  $$LoreEntriesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keywordsJson => $composableBuilder(
    column: $table.keywordsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get secondaryKeywordsJson => $composableBuilder(
    column: $table.secondaryKeywordsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get insertionOrder => $composableBuilder(
    column: $table.insertionOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tokenCount => $composableBuilder(
    column: $table.tokenCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isConstant => $composableBuilder(
    column: $table.isConstant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get caseSensitive => $composableBuilder(
    column: $table.caseSensitive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get wholeWord => $composableBuilder(
    column: $table.wholeWord,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get useRegex => $composableBuilder(
    column: $table.useRegex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get recursive => $composableBuilder(
    column: $table.recursive,
    builder: (column) => ColumnFilters(column),
  );

  $$LoreBooksTableTableFilterComposer get bookId {
    final $$LoreBooksTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.loreBooksTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoreBooksTableTableFilterComposer(
            $db: $db,
            $table: $db.loreBooksTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CharactersTableTableFilterComposer get characterId {
    final $$CharactersTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.characterId,
      referencedTable: $db.charactersTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CharactersTableTableFilterComposer(
            $db: $db,
            $table: $db.charactersTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoreEntriesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $LoreEntriesTableTable> {
  $$LoreEntriesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keywordsJson => $composableBuilder(
    column: $table.keywordsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get secondaryKeywordsJson => $composableBuilder(
    column: $table.secondaryKeywordsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get insertionOrder => $composableBuilder(
    column: $table.insertionOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tokenCount => $composableBuilder(
    column: $table.tokenCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isConstant => $composableBuilder(
    column: $table.isConstant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get caseSensitive => $composableBuilder(
    column: $table.caseSensitive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get wholeWord => $composableBuilder(
    column: $table.wholeWord,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get useRegex => $composableBuilder(
    column: $table.useRegex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get recursive => $composableBuilder(
    column: $table.recursive,
    builder: (column) => ColumnOrderings(column),
  );

  $$LoreBooksTableTableOrderingComposer get bookId {
    final $$LoreBooksTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.loreBooksTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoreBooksTableTableOrderingComposer(
            $db: $db,
            $table: $db.loreBooksTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CharactersTableTableOrderingComposer get characterId {
    final $$CharactersTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.characterId,
      referencedTable: $db.charactersTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CharactersTableTableOrderingComposer(
            $db: $db,
            $table: $db.charactersTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoreEntriesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $LoreEntriesTableTable> {
  $$LoreEntriesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get keywordsJson => $composableBuilder(
    column: $table.keywordsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get secondaryKeywordsJson => $composableBuilder(
    column: $table.secondaryKeywordsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<int> get insertionOrder => $composableBuilder(
    column: $table.insertionOrder,
    builder: (column) => column,
  );

  GeneratedColumn<int> get tokenCount => $composableBuilder(
    column: $table.tokenCount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<bool> get isConstant => $composableBuilder(
    column: $table.isConstant,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get caseSensitive => $composableBuilder(
    column: $table.caseSensitive,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get wholeWord =>
      $composableBuilder(column: $table.wholeWord, builder: (column) => column);

  GeneratedColumn<bool> get useRegex =>
      $composableBuilder(column: $table.useRegex, builder: (column) => column);

  GeneratedColumn<bool> get recursive =>
      $composableBuilder(column: $table.recursive, builder: (column) => column);

  $$LoreBooksTableTableAnnotationComposer get bookId {
    final $$LoreBooksTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bookId,
      referencedTable: $db.loreBooksTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LoreBooksTableTableAnnotationComposer(
            $db: $db,
            $table: $db.loreBooksTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CharactersTableTableAnnotationComposer get characterId {
    final $$CharactersTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.characterId,
      referencedTable: $db.charactersTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CharactersTableTableAnnotationComposer(
            $db: $db,
            $table: $db.charactersTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LoreEntriesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LoreEntriesTableTable,
          LoreEntriesTableData,
          $$LoreEntriesTableTableFilterComposer,
          $$LoreEntriesTableTableOrderingComposer,
          $$LoreEntriesTableTableAnnotationComposer,
          $$LoreEntriesTableTableCreateCompanionBuilder,
          $$LoreEntriesTableTableUpdateCompanionBuilder,
          (LoreEntriesTableData, $$LoreEntriesTableTableReferences),
          LoreEntriesTableData,
          PrefetchHooks Function({bool bookId, bool characterId})
        > {
  $$LoreEntriesTableTableTableManager(
    _$AppDatabase db,
    $LoreEntriesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LoreEntriesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LoreEntriesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LoreEntriesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> bookId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String> keywordsJson = const Value.absent(),
                Value<String> secondaryKeywordsJson = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<int> insertionOrder = const Value.absent(),
                Value<int> tokenCount = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<bool> isConstant = const Value.absent(),
                Value<bool> caseSensitive = const Value.absent(),
                Value<bool> wholeWord = const Value.absent(),
                Value<bool> useRegex = const Value.absent(),
                Value<bool> recursive = const Value.absent(),
                Value<String?> characterId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LoreEntriesTableCompanion(
                id: id,
                bookId: bookId,
                title: title,
                content: content,
                keywordsJson: keywordsJson,
                secondaryKeywordsJson: secondaryKeywordsJson,
                priority: priority,
                insertionOrder: insertionOrder,
                tokenCount: tokenCount,
                enabled: enabled,
                isConstant: isConstant,
                caseSensitive: caseSensitive,
                wholeWord: wholeWord,
                useRegex: useRegex,
                recursive: recursive,
                characterId: characterId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String bookId,
                required String title,
                required String content,
                required String keywordsJson,
                required String secondaryKeywordsJson,
                Value<int> priority = const Value.absent(),
                Value<int> insertionOrder = const Value.absent(),
                required int tokenCount,
                Value<bool> enabled = const Value.absent(),
                Value<bool> isConstant = const Value.absent(),
                Value<bool> caseSensitive = const Value.absent(),
                Value<bool> wholeWord = const Value.absent(),
                Value<bool> useRegex = const Value.absent(),
                Value<bool> recursive = const Value.absent(),
                Value<String?> characterId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LoreEntriesTableCompanion.insert(
                id: id,
                bookId: bookId,
                title: title,
                content: content,
                keywordsJson: keywordsJson,
                secondaryKeywordsJson: secondaryKeywordsJson,
                priority: priority,
                insertionOrder: insertionOrder,
                tokenCount: tokenCount,
                enabled: enabled,
                isConstant: isConstant,
                caseSensitive: caseSensitive,
                wholeWord: wholeWord,
                useRegex: useRegex,
                recursive: recursive,
                characterId: characterId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$LoreEntriesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bookId = false, characterId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (bookId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.bookId,
                                referencedTable:
                                    $$LoreEntriesTableTableReferences
                                        ._bookIdTable(db),
                                referencedColumn:
                                    $$LoreEntriesTableTableReferences
                                        ._bookIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (characterId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.characterId,
                                referencedTable:
                                    $$LoreEntriesTableTableReferences
                                        ._characterIdTable(db),
                                referencedColumn:
                                    $$LoreEntriesTableTableReferences
                                        ._characterIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LoreEntriesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LoreEntriesTableTable,
      LoreEntriesTableData,
      $$LoreEntriesTableTableFilterComposer,
      $$LoreEntriesTableTableOrderingComposer,
      $$LoreEntriesTableTableAnnotationComposer,
      $$LoreEntriesTableTableCreateCompanionBuilder,
      $$LoreEntriesTableTableUpdateCompanionBuilder,
      (LoreEntriesTableData, $$LoreEntriesTableTableReferences),
      LoreEntriesTableData,
      PrefetchHooks Function({bool bookId, bool characterId})
    >;
typedef $$ModelConfigsTableTableCreateCompanionBuilder =
    ModelConfigsTableCompanion Function({
      required String id,
      required String modelPath,
      required int contextSize,
      required int threads,
      required int batchSize,
      required int gpuLayers,
      required String samplingJson,
      Value<String?> promptFormatOverride,
      Value<String?> customPromptTemplate,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ModelConfigsTableTableUpdateCompanionBuilder =
    ModelConfigsTableCompanion Function({
      Value<String> id,
      Value<String> modelPath,
      Value<int> contextSize,
      Value<int> threads,
      Value<int> batchSize,
      Value<int> gpuLayers,
      Value<String> samplingJson,
      Value<String?> promptFormatOverride,
      Value<String?> customPromptTemplate,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ModelConfigsTableTableFilterComposer
    extends Composer<_$AppDatabase, $ModelConfigsTableTable> {
  $$ModelConfigsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelPath => $composableBuilder(
    column: $table.modelPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get contextSize => $composableBuilder(
    column: $table.contextSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get threads => $composableBuilder(
    column: $table.threads,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get batchSize => $composableBuilder(
    column: $table.batchSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gpuLayers => $composableBuilder(
    column: $table.gpuLayers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get samplingJson => $composableBuilder(
    column: $table.samplingJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get promptFormatOverride => $composableBuilder(
    column: $table.promptFormatOverride,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customPromptTemplate => $composableBuilder(
    column: $table.customPromptTemplate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ModelConfigsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ModelConfigsTableTable> {
  $$ModelConfigsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelPath => $composableBuilder(
    column: $table.modelPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get contextSize => $composableBuilder(
    column: $table.contextSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get threads => $composableBuilder(
    column: $table.threads,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get batchSize => $composableBuilder(
    column: $table.batchSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gpuLayers => $composableBuilder(
    column: $table.gpuLayers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get samplingJson => $composableBuilder(
    column: $table.samplingJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get promptFormatOverride => $composableBuilder(
    column: $table.promptFormatOverride,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customPromptTemplate => $composableBuilder(
    column: $table.customPromptTemplate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ModelConfigsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ModelConfigsTableTable> {
  $$ModelConfigsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get modelPath =>
      $composableBuilder(column: $table.modelPath, builder: (column) => column);

  GeneratedColumn<int> get contextSize => $composableBuilder(
    column: $table.contextSize,
    builder: (column) => column,
  );

  GeneratedColumn<int> get threads =>
      $composableBuilder(column: $table.threads, builder: (column) => column);

  GeneratedColumn<int> get batchSize =>
      $composableBuilder(column: $table.batchSize, builder: (column) => column);

  GeneratedColumn<int> get gpuLayers =>
      $composableBuilder(column: $table.gpuLayers, builder: (column) => column);

  GeneratedColumn<String> get samplingJson => $composableBuilder(
    column: $table.samplingJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get promptFormatOverride => $composableBuilder(
    column: $table.promptFormatOverride,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customPromptTemplate => $composableBuilder(
    column: $table.customPromptTemplate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ModelConfigsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ModelConfigsTableTable,
          ModelConfigsTableData,
          $$ModelConfigsTableTableFilterComposer,
          $$ModelConfigsTableTableOrderingComposer,
          $$ModelConfigsTableTableAnnotationComposer,
          $$ModelConfigsTableTableCreateCompanionBuilder,
          $$ModelConfigsTableTableUpdateCompanionBuilder,
          (
            ModelConfigsTableData,
            BaseReferences<
              _$AppDatabase,
              $ModelConfigsTableTable,
              ModelConfigsTableData
            >,
          ),
          ModelConfigsTableData,
          PrefetchHooks Function()
        > {
  $$ModelConfigsTableTableTableManager(
    _$AppDatabase db,
    $ModelConfigsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ModelConfigsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ModelConfigsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ModelConfigsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> modelPath = const Value.absent(),
                Value<int> contextSize = const Value.absent(),
                Value<int> threads = const Value.absent(),
                Value<int> batchSize = const Value.absent(),
                Value<int> gpuLayers = const Value.absent(),
                Value<String> samplingJson = const Value.absent(),
                Value<String?> promptFormatOverride = const Value.absent(),
                Value<String?> customPromptTemplate = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ModelConfigsTableCompanion(
                id: id,
                modelPath: modelPath,
                contextSize: contextSize,
                threads: threads,
                batchSize: batchSize,
                gpuLayers: gpuLayers,
                samplingJson: samplingJson,
                promptFormatOverride: promptFormatOverride,
                customPromptTemplate: customPromptTemplate,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String modelPath,
                required int contextSize,
                required int threads,
                required int batchSize,
                required int gpuLayers,
                required String samplingJson,
                Value<String?> promptFormatOverride = const Value.absent(),
                Value<String?> customPromptTemplate = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ModelConfigsTableCompanion.insert(
                id: id,
                modelPath: modelPath,
                contextSize: contextSize,
                threads: threads,
                batchSize: batchSize,
                gpuLayers: gpuLayers,
                samplingJson: samplingJson,
                promptFormatOverride: promptFormatOverride,
                customPromptTemplate: customPromptTemplate,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ModelConfigsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ModelConfigsTableTable,
      ModelConfigsTableData,
      $$ModelConfigsTableTableFilterComposer,
      $$ModelConfigsTableTableOrderingComposer,
      $$ModelConfigsTableTableAnnotationComposer,
      $$ModelConfigsTableTableCreateCompanionBuilder,
      $$ModelConfigsTableTableUpdateCompanionBuilder,
      (
        ModelConfigsTableData,
        BaseReferences<
          _$AppDatabase,
          $ModelConfigsTableTable,
          ModelConfigsTableData
        >,
      ),
      ModelConfigsTableData,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableTableCreateCompanionBuilder =
    AppSettingsTableCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableTableUpdateCompanionBuilder =
    AppSettingsTableCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTableTable,
          AppSettingsTableData,
          $$AppSettingsTableTableFilterComposer,
          $$AppSettingsTableTableOrderingComposer,
          $$AppSettingsTableTableAnnotationComposer,
          $$AppSettingsTableTableCreateCompanionBuilder,
          $$AppSettingsTableTableUpdateCompanionBuilder,
          (
            AppSettingsTableData,
            BaseReferences<
              _$AppDatabase,
              $AppSettingsTableTable,
              AppSettingsTableData
            >,
          ),
          AppSettingsTableData,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableTableManager(
    _$AppDatabase db,
    $AppSettingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsTableCompanion(
                key: key,
                value: value,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsTableCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTableTable,
      AppSettingsTableData,
      $$AppSettingsTableTableFilterComposer,
      $$AppSettingsTableTableOrderingComposer,
      $$AppSettingsTableTableAnnotationComposer,
      $$AppSettingsTableTableCreateCompanionBuilder,
      $$AppSettingsTableTableUpdateCompanionBuilder,
      (
        AppSettingsTableData,
        BaseReferences<
          _$AppDatabase,
          $AppSettingsTableTable,
          AppSettingsTableData
        >,
      ),
      AppSettingsTableData,
      PrefetchHooks Function()
    >;
typedef $$StoryKnowledgeTableTableCreateCompanionBuilder =
    StoryKnowledgeTableCompanion Function({
      required String id,
      required String chatId,
      required String category,
      required String title,
      required String content,
      required String keywordsJson,
      Value<String> importance,
      Value<bool> pinned,
      required String source,
      Value<double> confidence,
      Value<int> lastChunkIndex,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$StoryKnowledgeTableTableUpdateCompanionBuilder =
    StoryKnowledgeTableCompanion Function({
      Value<String> id,
      Value<String> chatId,
      Value<String> category,
      Value<String> title,
      Value<String> content,
      Value<String> keywordsJson,
      Value<String> importance,
      Value<bool> pinned,
      Value<String> source,
      Value<double> confidence,
      Value<int> lastChunkIndex,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$StoryKnowledgeTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $StoryKnowledgeTableTable,
          StoryKnowledgeTableData
        > {
  $$StoryKnowledgeTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ChatsTableTable _chatIdTable(_$AppDatabase db) =>
      db.chatsTable.createAlias(
        $_aliasNameGenerator(db.storyKnowledgeTable.chatId, db.chatsTable.id),
      );

  $$ChatsTableTableProcessedTableManager get chatId {
    final $_column = $_itemColumn<String>('chat_id')!;

    final manager = $$ChatsTableTableTableManager(
      $_db,
      $_db.chatsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_chatIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StoryKnowledgeTableTableFilterComposer
    extends Composer<_$AppDatabase, $StoryKnowledgeTableTable> {
  $$StoryKnowledgeTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keywordsJson => $composableBuilder(
    column: $table.keywordsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get importance => $composableBuilder(
    column: $table.importance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastChunkIndex => $composableBuilder(
    column: $table.lastChunkIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ChatsTableTableFilterComposer get chatId {
    final $$ChatsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chatId,
      referencedTable: $db.chatsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatsTableTableFilterComposer(
            $db: $db,
            $table: $db.chatsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StoryKnowledgeTableTableOrderingComposer
    extends Composer<_$AppDatabase, $StoryKnowledgeTableTable> {
  $$StoryKnowledgeTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keywordsJson => $composableBuilder(
    column: $table.keywordsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get importance => $composableBuilder(
    column: $table.importance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastChunkIndex => $composableBuilder(
    column: $table.lastChunkIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChatsTableTableOrderingComposer get chatId {
    final $$ChatsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chatId,
      referencedTable: $db.chatsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatsTableTableOrderingComposer(
            $db: $db,
            $table: $db.chatsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StoryKnowledgeTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $StoryKnowledgeTableTable> {
  $$StoryKnowledgeTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get keywordsJson => $composableBuilder(
    column: $table.keywordsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get importance => $composableBuilder(
    column: $table.importance,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get pinned =>
      $composableBuilder(column: $table.pinned, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastChunkIndex => $composableBuilder(
    column: $table.lastChunkIndex,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ChatsTableTableAnnotationComposer get chatId {
    final $$ChatsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chatId,
      referencedTable: $db.chatsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.chatsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StoryKnowledgeTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StoryKnowledgeTableTable,
          StoryKnowledgeTableData,
          $$StoryKnowledgeTableTableFilterComposer,
          $$StoryKnowledgeTableTableOrderingComposer,
          $$StoryKnowledgeTableTableAnnotationComposer,
          $$StoryKnowledgeTableTableCreateCompanionBuilder,
          $$StoryKnowledgeTableTableUpdateCompanionBuilder,
          (StoryKnowledgeTableData, $$StoryKnowledgeTableTableReferences),
          StoryKnowledgeTableData,
          PrefetchHooks Function({bool chatId})
        > {
  $$StoryKnowledgeTableTableTableManager(
    _$AppDatabase db,
    $StoryKnowledgeTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoryKnowledgeTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoryKnowledgeTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$StoryKnowledgeTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> chatId = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String> keywordsJson = const Value.absent(),
                Value<String> importance = const Value.absent(),
                Value<bool> pinned = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<int> lastChunkIndex = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoryKnowledgeTableCompanion(
                id: id,
                chatId: chatId,
                category: category,
                title: title,
                content: content,
                keywordsJson: keywordsJson,
                importance: importance,
                pinned: pinned,
                source: source,
                confidence: confidence,
                lastChunkIndex: lastChunkIndex,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String chatId,
                required String category,
                required String title,
                required String content,
                required String keywordsJson,
                Value<String> importance = const Value.absent(),
                Value<bool> pinned = const Value.absent(),
                required String source,
                Value<double> confidence = const Value.absent(),
                Value<int> lastChunkIndex = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => StoryKnowledgeTableCompanion.insert(
                id: id,
                chatId: chatId,
                category: category,
                title: title,
                content: content,
                keywordsJson: keywordsJson,
                importance: importance,
                pinned: pinned,
                source: source,
                confidence: confidence,
                lastChunkIndex: lastChunkIndex,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$StoryKnowledgeTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({chatId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (chatId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.chatId,
                                referencedTable:
                                    $$StoryKnowledgeTableTableReferences
                                        ._chatIdTable(db),
                                referencedColumn:
                                    $$StoryKnowledgeTableTableReferences
                                        ._chatIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$StoryKnowledgeTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StoryKnowledgeTableTable,
      StoryKnowledgeTableData,
      $$StoryKnowledgeTableTableFilterComposer,
      $$StoryKnowledgeTableTableOrderingComposer,
      $$StoryKnowledgeTableTableAnnotationComposer,
      $$StoryKnowledgeTableTableCreateCompanionBuilder,
      $$StoryKnowledgeTableTableUpdateCompanionBuilder,
      (StoryKnowledgeTableData, $$StoryKnowledgeTableTableReferences),
      StoryKnowledgeTableData,
      PrefetchHooks Function({bool chatId})
    >;
typedef $$ChatDetectedEntitiesTableTableCreateCompanionBuilder =
    ChatDetectedEntitiesTableCompanion Function({
      required String id,
      required String chatId,
      required String characterName,
      required String normalizedName,
      Value<String?> universe,
      Value<String?> currentImageUrl,
      Value<String?> localImagePath,
      Value<String?> imageSource,
      required int firstSeen,
      required int lastSeen,
      Value<bool> isLocked,
      Value<String> searchStatus,
      Value<int> lastSearchTime,
      Value<String?> mediaType,
      Value<String?> fandomWiki,
      Value<String?> detectedName,
      Value<String?> resolvedPageTitle,
      Value<String?> imageProvider,
      Value<String?> imageUrl,
      Value<String?> failureReason,
      Value<String?> aliasesJson,
      Value<String?> extensionsJson,
      Value<int> rowid,
    });
typedef $$ChatDetectedEntitiesTableTableUpdateCompanionBuilder =
    ChatDetectedEntitiesTableCompanion Function({
      Value<String> id,
      Value<String> chatId,
      Value<String> characterName,
      Value<String> normalizedName,
      Value<String?> universe,
      Value<String?> currentImageUrl,
      Value<String?> localImagePath,
      Value<String?> imageSource,
      Value<int> firstSeen,
      Value<int> lastSeen,
      Value<bool> isLocked,
      Value<String> searchStatus,
      Value<int> lastSearchTime,
      Value<String?> mediaType,
      Value<String?> fandomWiki,
      Value<String?> detectedName,
      Value<String?> resolvedPageTitle,
      Value<String?> imageProvider,
      Value<String?> imageUrl,
      Value<String?> failureReason,
      Value<String?> aliasesJson,
      Value<String?> extensionsJson,
      Value<int> rowid,
    });

final class $$ChatDetectedEntitiesTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ChatDetectedEntitiesTableTable,
          ChatDetectedEntitiesTableData
        > {
  $$ChatDetectedEntitiesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ChatsTableTable _chatIdTable(_$AppDatabase db) =>
      db.chatsTable.createAlias(
        $_aliasNameGenerator(
          db.chatDetectedEntitiesTable.chatId,
          db.chatsTable.id,
        ),
      );

  $$ChatsTableTableProcessedTableManager get chatId {
    final $_column = $_itemColumn<String>('chat_id')!;

    final manager = $$ChatsTableTableTableManager(
      $_db,
      $_db.chatsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_chatIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ChatDetectedEntitiesTableTableFilterComposer
    extends Composer<_$AppDatabase, $ChatDetectedEntitiesTableTable> {
  $$ChatDetectedEntitiesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get characterName => $composableBuilder(
    column: $table.characterName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get universe => $composableBuilder(
    column: $table.universe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currentImageUrl => $composableBuilder(
    column: $table.currentImageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localImagePath => $composableBuilder(
    column: $table.localImagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageSource => $composableBuilder(
    column: $table.imageSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstSeen => $composableBuilder(
    column: $table.firstSeen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSeen => $composableBuilder(
    column: $table.lastSeen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLocked => $composableBuilder(
    column: $table.isLocked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get searchStatus => $composableBuilder(
    column: $table.searchStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSearchTime => $composableBuilder(
    column: $table.lastSearchTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fandomWiki => $composableBuilder(
    column: $table.fandomWiki,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detectedName => $composableBuilder(
    column: $table.detectedName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resolvedPageTitle => $composableBuilder(
    column: $table.resolvedPageTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageProvider => $composableBuilder(
    column: $table.imageProvider,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get failureReason => $composableBuilder(
    column: $table.failureReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aliasesJson => $composableBuilder(
    column: $table.aliasesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extensionsJson => $composableBuilder(
    column: $table.extensionsJson,
    builder: (column) => ColumnFilters(column),
  );

  $$ChatsTableTableFilterComposer get chatId {
    final $$ChatsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chatId,
      referencedTable: $db.chatsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatsTableTableFilterComposer(
            $db: $db,
            $table: $db.chatsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChatDetectedEntitiesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ChatDetectedEntitiesTableTable> {
  $$ChatDetectedEntitiesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get characterName => $composableBuilder(
    column: $table.characterName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get universe => $composableBuilder(
    column: $table.universe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currentImageUrl => $composableBuilder(
    column: $table.currentImageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localImagePath => $composableBuilder(
    column: $table.localImagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageSource => $composableBuilder(
    column: $table.imageSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstSeen => $composableBuilder(
    column: $table.firstSeen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSeen => $composableBuilder(
    column: $table.lastSeen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLocked => $composableBuilder(
    column: $table.isLocked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get searchStatus => $composableBuilder(
    column: $table.searchStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSearchTime => $composableBuilder(
    column: $table.lastSearchTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fandomWiki => $composableBuilder(
    column: $table.fandomWiki,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detectedName => $composableBuilder(
    column: $table.detectedName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resolvedPageTitle => $composableBuilder(
    column: $table.resolvedPageTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageProvider => $composableBuilder(
    column: $table.imageProvider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get failureReason => $composableBuilder(
    column: $table.failureReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aliasesJson => $composableBuilder(
    column: $table.aliasesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extensionsJson => $composableBuilder(
    column: $table.extensionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChatsTableTableOrderingComposer get chatId {
    final $$ChatsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chatId,
      referencedTable: $db.chatsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatsTableTableOrderingComposer(
            $db: $db,
            $table: $db.chatsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChatDetectedEntitiesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChatDetectedEntitiesTableTable> {
  $$ChatDetectedEntitiesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get characterName => $composableBuilder(
    column: $table.characterName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get universe =>
      $composableBuilder(column: $table.universe, builder: (column) => column);

  GeneratedColumn<String> get currentImageUrl => $composableBuilder(
    column: $table.currentImageUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localImagePath => $composableBuilder(
    column: $table.localImagePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imageSource => $composableBuilder(
    column: $table.imageSource,
    builder: (column) => column,
  );

  GeneratedColumn<int> get firstSeen =>
      $composableBuilder(column: $table.firstSeen, builder: (column) => column);

  GeneratedColumn<int> get lastSeen =>
      $composableBuilder(column: $table.lastSeen, builder: (column) => column);

  GeneratedColumn<bool> get isLocked =>
      $composableBuilder(column: $table.isLocked, builder: (column) => column);

  GeneratedColumn<String> get searchStatus => $composableBuilder(
    column: $table.searchStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastSearchTime => $composableBuilder(
    column: $table.lastSearchTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mediaType =>
      $composableBuilder(column: $table.mediaType, builder: (column) => column);

  GeneratedColumn<String> get fandomWiki => $composableBuilder(
    column: $table.fandomWiki,
    builder: (column) => column,
  );

  GeneratedColumn<String> get detectedName => $composableBuilder(
    column: $table.detectedName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get resolvedPageTitle => $composableBuilder(
    column: $table.resolvedPageTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imageProvider => $composableBuilder(
    column: $table.imageProvider,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<String> get failureReason => $composableBuilder(
    column: $table.failureReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aliasesJson => $composableBuilder(
    column: $table.aliasesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get extensionsJson => $composableBuilder(
    column: $table.extensionsJson,
    builder: (column) => column,
  );

  $$ChatsTableTableAnnotationComposer get chatId {
    final $$ChatsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chatId,
      referencedTable: $db.chatsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChatsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.chatsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChatDetectedEntitiesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChatDetectedEntitiesTableTable,
          ChatDetectedEntitiesTableData,
          $$ChatDetectedEntitiesTableTableFilterComposer,
          $$ChatDetectedEntitiesTableTableOrderingComposer,
          $$ChatDetectedEntitiesTableTableAnnotationComposer,
          $$ChatDetectedEntitiesTableTableCreateCompanionBuilder,
          $$ChatDetectedEntitiesTableTableUpdateCompanionBuilder,
          (
            ChatDetectedEntitiesTableData,
            $$ChatDetectedEntitiesTableTableReferences,
          ),
          ChatDetectedEntitiesTableData,
          PrefetchHooks Function({bool chatId})
        > {
  $$ChatDetectedEntitiesTableTableTableManager(
    _$AppDatabase db,
    $ChatDetectedEntitiesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChatDetectedEntitiesTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ChatDetectedEntitiesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ChatDetectedEntitiesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> chatId = const Value.absent(),
                Value<String> characterName = const Value.absent(),
                Value<String> normalizedName = const Value.absent(),
                Value<String?> universe = const Value.absent(),
                Value<String?> currentImageUrl = const Value.absent(),
                Value<String?> localImagePath = const Value.absent(),
                Value<String?> imageSource = const Value.absent(),
                Value<int> firstSeen = const Value.absent(),
                Value<int> lastSeen = const Value.absent(),
                Value<bool> isLocked = const Value.absent(),
                Value<String> searchStatus = const Value.absent(),
                Value<int> lastSearchTime = const Value.absent(),
                Value<String?> mediaType = const Value.absent(),
                Value<String?> fandomWiki = const Value.absent(),
                Value<String?> detectedName = const Value.absent(),
                Value<String?> resolvedPageTitle = const Value.absent(),
                Value<String?> imageProvider = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String?> failureReason = const Value.absent(),
                Value<String?> aliasesJson = const Value.absent(),
                Value<String?> extensionsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChatDetectedEntitiesTableCompanion(
                id: id,
                chatId: chatId,
                characterName: characterName,
                normalizedName: normalizedName,
                universe: universe,
                currentImageUrl: currentImageUrl,
                localImagePath: localImagePath,
                imageSource: imageSource,
                firstSeen: firstSeen,
                lastSeen: lastSeen,
                isLocked: isLocked,
                searchStatus: searchStatus,
                lastSearchTime: lastSearchTime,
                mediaType: mediaType,
                fandomWiki: fandomWiki,
                detectedName: detectedName,
                resolvedPageTitle: resolvedPageTitle,
                imageProvider: imageProvider,
                imageUrl: imageUrl,
                failureReason: failureReason,
                aliasesJson: aliasesJson,
                extensionsJson: extensionsJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String chatId,
                required String characterName,
                required String normalizedName,
                Value<String?> universe = const Value.absent(),
                Value<String?> currentImageUrl = const Value.absent(),
                Value<String?> localImagePath = const Value.absent(),
                Value<String?> imageSource = const Value.absent(),
                required int firstSeen,
                required int lastSeen,
                Value<bool> isLocked = const Value.absent(),
                Value<String> searchStatus = const Value.absent(),
                Value<int> lastSearchTime = const Value.absent(),
                Value<String?> mediaType = const Value.absent(),
                Value<String?> fandomWiki = const Value.absent(),
                Value<String?> detectedName = const Value.absent(),
                Value<String?> resolvedPageTitle = const Value.absent(),
                Value<String?> imageProvider = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String?> failureReason = const Value.absent(),
                Value<String?> aliasesJson = const Value.absent(),
                Value<String?> extensionsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChatDetectedEntitiesTableCompanion.insert(
                id: id,
                chatId: chatId,
                characterName: characterName,
                normalizedName: normalizedName,
                universe: universe,
                currentImageUrl: currentImageUrl,
                localImagePath: localImagePath,
                imageSource: imageSource,
                firstSeen: firstSeen,
                lastSeen: lastSeen,
                isLocked: isLocked,
                searchStatus: searchStatus,
                lastSearchTime: lastSearchTime,
                mediaType: mediaType,
                fandomWiki: fandomWiki,
                detectedName: detectedName,
                resolvedPageTitle: resolvedPageTitle,
                imageProvider: imageProvider,
                imageUrl: imageUrl,
                failureReason: failureReason,
                aliasesJson: aliasesJson,
                extensionsJson: extensionsJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ChatDetectedEntitiesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({chatId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (chatId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.chatId,
                                referencedTable:
                                    $$ChatDetectedEntitiesTableTableReferences
                                        ._chatIdTable(db),
                                referencedColumn:
                                    $$ChatDetectedEntitiesTableTableReferences
                                        ._chatIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ChatDetectedEntitiesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChatDetectedEntitiesTableTable,
      ChatDetectedEntitiesTableData,
      $$ChatDetectedEntitiesTableTableFilterComposer,
      $$ChatDetectedEntitiesTableTableOrderingComposer,
      $$ChatDetectedEntitiesTableTableAnnotationComposer,
      $$ChatDetectedEntitiesTableTableCreateCompanionBuilder,
      $$ChatDetectedEntitiesTableTableUpdateCompanionBuilder,
      (
        ChatDetectedEntitiesTableData,
        $$ChatDetectedEntitiesTableTableReferences,
      ),
      ChatDetectedEntitiesTableData,
      PrefetchHooks Function({bool chatId})
    >;
typedef $$TtsAudioCacheTableTableCreateCompanionBuilder =
    TtsAudioCacheTableCompanion Function({
      required String hashKey,
      required int fileSizeBytes,
      required DateTime lastAccessedAt,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$TtsAudioCacheTableTableUpdateCompanionBuilder =
    TtsAudioCacheTableCompanion Function({
      Value<String> hashKey,
      Value<int> fileSizeBytes,
      Value<DateTime> lastAccessedAt,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$TtsAudioCacheTableTableFilterComposer
    extends Composer<_$AppDatabase, $TtsAudioCacheTableTable> {
  $$TtsAudioCacheTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get hashKey => $composableBuilder(
    column: $table.hashKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastAccessedAt => $composableBuilder(
    column: $table.lastAccessedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TtsAudioCacheTableTableOrderingComposer
    extends Composer<_$AppDatabase, $TtsAudioCacheTableTable> {
  $$TtsAudioCacheTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get hashKey => $composableBuilder(
    column: $table.hashKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastAccessedAt => $composableBuilder(
    column: $table.lastAccessedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TtsAudioCacheTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $TtsAudioCacheTableTable> {
  $$TtsAudioCacheTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get hashKey =>
      $composableBuilder(column: $table.hashKey, builder: (column) => column);

  GeneratedColumn<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastAccessedAt => $composableBuilder(
    column: $table.lastAccessedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$TtsAudioCacheTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TtsAudioCacheTableTable,
          TtsAudioCacheTableData,
          $$TtsAudioCacheTableTableFilterComposer,
          $$TtsAudioCacheTableTableOrderingComposer,
          $$TtsAudioCacheTableTableAnnotationComposer,
          $$TtsAudioCacheTableTableCreateCompanionBuilder,
          $$TtsAudioCacheTableTableUpdateCompanionBuilder,
          (
            TtsAudioCacheTableData,
            BaseReferences<
              _$AppDatabase,
              $TtsAudioCacheTableTable,
              TtsAudioCacheTableData
            >,
          ),
          TtsAudioCacheTableData,
          PrefetchHooks Function()
        > {
  $$TtsAudioCacheTableTableTableManager(
    _$AppDatabase db,
    $TtsAudioCacheTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TtsAudioCacheTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TtsAudioCacheTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TtsAudioCacheTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> hashKey = const Value.absent(),
                Value<int> fileSizeBytes = const Value.absent(),
                Value<DateTime> lastAccessedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TtsAudioCacheTableCompanion(
                hashKey: hashKey,
                fileSizeBytes: fileSizeBytes,
                lastAccessedAt: lastAccessedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String hashKey,
                required int fileSizeBytes,
                required DateTime lastAccessedAt,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => TtsAudioCacheTableCompanion.insert(
                hashKey: hashKey,
                fileSizeBytes: fileSizeBytes,
                lastAccessedAt: lastAccessedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TtsAudioCacheTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TtsAudioCacheTableTable,
      TtsAudioCacheTableData,
      $$TtsAudioCacheTableTableFilterComposer,
      $$TtsAudioCacheTableTableOrderingComposer,
      $$TtsAudioCacheTableTableAnnotationComposer,
      $$TtsAudioCacheTableTableCreateCompanionBuilder,
      $$TtsAudioCacheTableTableUpdateCompanionBuilder,
      (
        TtsAudioCacheTableData,
        BaseReferences<
          _$AppDatabase,
          $TtsAudioCacheTableTable,
          TtsAudioCacheTableData
        >,
      ),
      TtsAudioCacheTableData,
      PrefetchHooks Function()
    >;
typedef $$AssistantProfileTableTableCreateCompanionBuilder =
    AssistantProfileTableCompanion Function({
      required String id,
      required String displayName,
      Value<String?> customSystemPrompt,
      Value<String> defaultMadhhab,
      Value<String> perspectiveMode,
      Value<String> citationStyle,
      Value<String> confidenceMode,
      Value<String> responseStyle,
      Value<String> languagePreference,
      Value<bool> ttsEnabled,
      Value<String?> voiceId,
      Value<String?> voicePlaybackSettingsJson,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$AssistantProfileTableTableUpdateCompanionBuilder =
    AssistantProfileTableCompanion Function({
      Value<String> id,
      Value<String> displayName,
      Value<String?> customSystemPrompt,
      Value<String> defaultMadhhab,
      Value<String> perspectiveMode,
      Value<String> citationStyle,
      Value<String> confidenceMode,
      Value<String> responseStyle,
      Value<String> languagePreference,
      Value<bool> ttsEnabled,
      Value<String?> voiceId,
      Value<String?> voicePlaybackSettingsJson,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$AssistantProfileTableTableFilterComposer
    extends Composer<_$AppDatabase, $AssistantProfileTableTable> {
  $$AssistantProfileTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customSystemPrompt => $composableBuilder(
    column: $table.customSystemPrompt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultMadhhab => $composableBuilder(
    column: $table.defaultMadhhab,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get perspectiveMode => $composableBuilder(
    column: $table.perspectiveMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get citationStyle => $composableBuilder(
    column: $table.citationStyle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get confidenceMode => $composableBuilder(
    column: $table.confidenceMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get responseStyle => $composableBuilder(
    column: $table.responseStyle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get languagePreference => $composableBuilder(
    column: $table.languagePreference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ttsEnabled => $composableBuilder(
    column: $table.ttsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get voiceId => $composableBuilder(
    column: $table.voiceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get voicePlaybackSettingsJson => $composableBuilder(
    column: $table.voicePlaybackSettingsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AssistantProfileTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AssistantProfileTableTable> {
  $$AssistantProfileTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customSystemPrompt => $composableBuilder(
    column: $table.customSystemPrompt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultMadhhab => $composableBuilder(
    column: $table.defaultMadhhab,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get perspectiveMode => $composableBuilder(
    column: $table.perspectiveMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get citationStyle => $composableBuilder(
    column: $table.citationStyle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get confidenceMode => $composableBuilder(
    column: $table.confidenceMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get responseStyle => $composableBuilder(
    column: $table.responseStyle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get languagePreference => $composableBuilder(
    column: $table.languagePreference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ttsEnabled => $composableBuilder(
    column: $table.ttsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voiceId => $composableBuilder(
    column: $table.voiceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get voicePlaybackSettingsJson => $composableBuilder(
    column: $table.voicePlaybackSettingsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AssistantProfileTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssistantProfileTableTable> {
  $$AssistantProfileTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customSystemPrompt => $composableBuilder(
    column: $table.customSystemPrompt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultMadhhab => $composableBuilder(
    column: $table.defaultMadhhab,
    builder: (column) => column,
  );

  GeneratedColumn<String> get perspectiveMode => $composableBuilder(
    column: $table.perspectiveMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get citationStyle => $composableBuilder(
    column: $table.citationStyle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get confidenceMode => $composableBuilder(
    column: $table.confidenceMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get responseStyle => $composableBuilder(
    column: $table.responseStyle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get languagePreference => $composableBuilder(
    column: $table.languagePreference,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get ttsEnabled => $composableBuilder(
    column: $table.ttsEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get voiceId =>
      $composableBuilder(column: $table.voiceId, builder: (column) => column);

  GeneratedColumn<String> get voicePlaybackSettingsJson => $composableBuilder(
    column: $table.voicePlaybackSettingsJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AssistantProfileTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AssistantProfileTableTable,
          AssistantProfileTableData,
          $$AssistantProfileTableTableFilterComposer,
          $$AssistantProfileTableTableOrderingComposer,
          $$AssistantProfileTableTableAnnotationComposer,
          $$AssistantProfileTableTableCreateCompanionBuilder,
          $$AssistantProfileTableTableUpdateCompanionBuilder,
          (
            AssistantProfileTableData,
            BaseReferences<
              _$AppDatabase,
              $AssistantProfileTableTable,
              AssistantProfileTableData
            >,
          ),
          AssistantProfileTableData,
          PrefetchHooks Function()
        > {
  $$AssistantProfileTableTableTableManager(
    _$AppDatabase db,
    $AssistantProfileTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssistantProfileTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$AssistantProfileTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AssistantProfileTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String?> customSystemPrompt = const Value.absent(),
                Value<String> defaultMadhhab = const Value.absent(),
                Value<String> perspectiveMode = const Value.absent(),
                Value<String> citationStyle = const Value.absent(),
                Value<String> confidenceMode = const Value.absent(),
                Value<String> responseStyle = const Value.absent(),
                Value<String> languagePreference = const Value.absent(),
                Value<bool> ttsEnabled = const Value.absent(),
                Value<String?> voiceId = const Value.absent(),
                Value<String?> voicePlaybackSettingsJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AssistantProfileTableCompanion(
                id: id,
                displayName: displayName,
                customSystemPrompt: customSystemPrompt,
                defaultMadhhab: defaultMadhhab,
                perspectiveMode: perspectiveMode,
                citationStyle: citationStyle,
                confidenceMode: confidenceMode,
                responseStyle: responseStyle,
                languagePreference: languagePreference,
                ttsEnabled: ttsEnabled,
                voiceId: voiceId,
                voicePlaybackSettingsJson: voicePlaybackSettingsJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String displayName,
                Value<String?> customSystemPrompt = const Value.absent(),
                Value<String> defaultMadhhab = const Value.absent(),
                Value<String> perspectiveMode = const Value.absent(),
                Value<String> citationStyle = const Value.absent(),
                Value<String> confidenceMode = const Value.absent(),
                Value<String> responseStyle = const Value.absent(),
                Value<String> languagePreference = const Value.absent(),
                Value<bool> ttsEnabled = const Value.absent(),
                Value<String?> voiceId = const Value.absent(),
                Value<String?> voicePlaybackSettingsJson = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AssistantProfileTableCompanion.insert(
                id: id,
                displayName: displayName,
                customSystemPrompt: customSystemPrompt,
                defaultMadhhab: defaultMadhhab,
                perspectiveMode: perspectiveMode,
                citationStyle: citationStyle,
                confidenceMode: confidenceMode,
                responseStyle: responseStyle,
                languagePreference: languagePreference,
                ttsEnabled: ttsEnabled,
                voiceId: voiceId,
                voicePlaybackSettingsJson: voicePlaybackSettingsJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AssistantProfileTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AssistantProfileTableTable,
      AssistantProfileTableData,
      $$AssistantProfileTableTableFilterComposer,
      $$AssistantProfileTableTableOrderingComposer,
      $$AssistantProfileTableTableAnnotationComposer,
      $$AssistantProfileTableTableCreateCompanionBuilder,
      $$AssistantProfileTableTableUpdateCompanionBuilder,
      (
        AssistantProfileTableData,
        BaseReferences<
          _$AppDatabase,
          $AssistantProfileTableTable,
          AssistantProfileTableData
        >,
      ),
      AssistantProfileTableData,
      PrefetchHooks Function()
    >;
typedef $$PrivacySettingsTableTableCreateCompanionBuilder =
    PrivacySettingsTableCompanion Function({
      required String id,
      Value<int> modeIndex,
      Value<bool> userAcknowledgedWebDisclosure,
      Value<DateTime?> lastModeChangeAt,
      Value<String?> configuredSearchProvider,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$PrivacySettingsTableTableUpdateCompanionBuilder =
    PrivacySettingsTableCompanion Function({
      Value<String> id,
      Value<int> modeIndex,
      Value<bool> userAcknowledgedWebDisclosure,
      Value<DateTime?> lastModeChangeAt,
      Value<String?> configuredSearchProvider,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$PrivacySettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $PrivacySettingsTableTable> {
  $$PrivacySettingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get modeIndex => $composableBuilder(
    column: $table.modeIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get userAcknowledgedWebDisclosure => $composableBuilder(
    column: $table.userAcknowledgedWebDisclosure,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastModeChangeAt => $composableBuilder(
    column: $table.lastModeChangeAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get configuredSearchProvider => $composableBuilder(
    column: $table.configuredSearchProvider,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PrivacySettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PrivacySettingsTableTable> {
  $$PrivacySettingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get modeIndex => $composableBuilder(
    column: $table.modeIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get userAcknowledgedWebDisclosure => $composableBuilder(
    column: $table.userAcknowledgedWebDisclosure,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastModeChangeAt => $composableBuilder(
    column: $table.lastModeChangeAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get configuredSearchProvider => $composableBuilder(
    column: $table.configuredSearchProvider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PrivacySettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PrivacySettingsTableTable> {
  $$PrivacySettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get modeIndex =>
      $composableBuilder(column: $table.modeIndex, builder: (column) => column);

  GeneratedColumn<bool> get userAcknowledgedWebDisclosure => $composableBuilder(
    column: $table.userAcknowledgedWebDisclosure,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastModeChangeAt => $composableBuilder(
    column: $table.lastModeChangeAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get configuredSearchProvider => $composableBuilder(
    column: $table.configuredSearchProvider,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PrivacySettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PrivacySettingsTableTable,
          PrivacySettingsTableData,
          $$PrivacySettingsTableTableFilterComposer,
          $$PrivacySettingsTableTableOrderingComposer,
          $$PrivacySettingsTableTableAnnotationComposer,
          $$PrivacySettingsTableTableCreateCompanionBuilder,
          $$PrivacySettingsTableTableUpdateCompanionBuilder,
          (
            PrivacySettingsTableData,
            BaseReferences<
              _$AppDatabase,
              $PrivacySettingsTableTable,
              PrivacySettingsTableData
            >,
          ),
          PrivacySettingsTableData,
          PrefetchHooks Function()
        > {
  $$PrivacySettingsTableTableTableManager(
    _$AppDatabase db,
    $PrivacySettingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrivacySettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PrivacySettingsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PrivacySettingsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> modeIndex = const Value.absent(),
                Value<bool> userAcknowledgedWebDisclosure =
                    const Value.absent(),
                Value<DateTime?> lastModeChangeAt = const Value.absent(),
                Value<String?> configuredSearchProvider = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PrivacySettingsTableCompanion(
                id: id,
                modeIndex: modeIndex,
                userAcknowledgedWebDisclosure: userAcknowledgedWebDisclosure,
                lastModeChangeAt: lastModeChangeAt,
                configuredSearchProvider: configuredSearchProvider,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int> modeIndex = const Value.absent(),
                Value<bool> userAcknowledgedWebDisclosure =
                    const Value.absent(),
                Value<DateTime?> lastModeChangeAt = const Value.absent(),
                Value<String?> configuredSearchProvider = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PrivacySettingsTableCompanion.insert(
                id: id,
                modeIndex: modeIndex,
                userAcknowledgedWebDisclosure: userAcknowledgedWebDisclosure,
                lastModeChangeAt: lastModeChangeAt,
                configuredSearchProvider: configuredSearchProvider,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PrivacySettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PrivacySettingsTableTable,
      PrivacySettingsTableData,
      $$PrivacySettingsTableTableFilterComposer,
      $$PrivacySettingsTableTableOrderingComposer,
      $$PrivacySettingsTableTableAnnotationComposer,
      $$PrivacySettingsTableTableCreateCompanionBuilder,
      $$PrivacySettingsTableTableUpdateCompanionBuilder,
      (
        PrivacySettingsTableData,
        BaseReferences<
          _$AppDatabase,
          $PrivacySettingsTableTable,
          PrivacySettingsTableData
        >,
      ),
      PrivacySettingsTableData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$VoiceLibraryTableTableTableManager get voiceLibraryTable =>
      $$VoiceLibraryTableTableTableManager(_db, _db.voiceLibraryTable);
  $$CharactersTableTableTableManager get charactersTable =>
      $$CharactersTableTableTableManager(_db, _db.charactersTable);
  $$ChatsTableTableTableManager get chatsTable =>
      $$ChatsTableTableTableManager(_db, _db.chatsTable);
  $$MessagesTableTableTableManager get messagesTable =>
      $$MessagesTableTableTableManager(_db, _db.messagesTable);
  $$HistorySummariesTableTableTableManager get historySummariesTable =>
      $$HistorySummariesTableTableTableManager(_db, _db.historySummariesTable);
  $$MemoriesTableTableTableManager get memoriesTable =>
      $$MemoriesTableTableTableManager(_db, _db.memoriesTable);
  $$LoreBooksTableTableTableManager get loreBooksTable =>
      $$LoreBooksTableTableTableManager(_db, _db.loreBooksTable);
  $$LoreEntriesTableTableTableManager get loreEntriesTable =>
      $$LoreEntriesTableTableTableManager(_db, _db.loreEntriesTable);
  $$ModelConfigsTableTableTableManager get modelConfigsTable =>
      $$ModelConfigsTableTableTableManager(_db, _db.modelConfigsTable);
  $$AppSettingsTableTableTableManager get appSettingsTable =>
      $$AppSettingsTableTableTableManager(_db, _db.appSettingsTable);
  $$StoryKnowledgeTableTableTableManager get storyKnowledgeTable =>
      $$StoryKnowledgeTableTableTableManager(_db, _db.storyKnowledgeTable);
  $$ChatDetectedEntitiesTableTableTableManager get chatDetectedEntitiesTable =>
      $$ChatDetectedEntitiesTableTableTableManager(
        _db,
        _db.chatDetectedEntitiesTable,
      );
  $$TtsAudioCacheTableTableTableManager get ttsAudioCacheTable =>
      $$TtsAudioCacheTableTableTableManager(_db, _db.ttsAudioCacheTable);
  $$AssistantProfileTableTableTableManager get assistantProfileTable =>
      $$AssistantProfileTableTableTableManager(_db, _db.assistantProfileTable);
  $$PrivacySettingsTableTableTableManager get privacySettingsTable =>
      $$PrivacySettingsTableTableTableManager(_db, _db.privacySettingsTable);
}
