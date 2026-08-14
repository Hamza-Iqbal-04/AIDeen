import 'dart:typed_data';
import 'package:uuid/uuid.dart';
import '../../domain/entities/character.dart';
import '../../../../core/utils/content_parser.dart';

class CharacterCardMapper {
  CharacterCardMapper._();

  /// Maps an raw JSON map (representing V1 flat, V2 data, or V3 data cards) to a domain [Character] entity.
  static Character fromJson(Map<String, dynamic> json, {String? id, Uint8List? avatarBytes}) {
    // If nested under 'data', grab the data map. Otherwise use the top-level map.
    final Map<String, dynamic> data = (json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : json;

    final String name = data['name']?.toString() ?? 'Unnamed Character';
    final String description = data['description']?.toString() ?? '';
    final String personality = data['personality']?.toString() ?? '';
    final String scenario = data['scenario']?.toString() ?? '';

    final List<String> greetings = [];
    final String? firstMes = data['first_mes']?.toString() ?? data['greeting']?.toString();
    if (firstMes != null && firstMes.isNotEmpty) {
      greetings.add(firstMes);
    }

    final alternateGreetingsVal = data['alternate_greetings'] ?? data['alternateGreetings'];
    if (alternateGreetingsVal is List) {
      for (final val in alternateGreetingsVal) {
        final str = val?.toString() ?? '';
        if (str.isNotEmpty) {
          greetings.add(str);
        }
      }
    }

    // Ensure we have at least one greeting
    if (greetings.isEmpty) {
      greetings.add('Hello! I am ready to roleplay.');
    }

    final String exampleMessages = data['mes_example']?.toString() ?? data['exampleMessages']?.toString() ?? '';
    final String creatorNotes = data['creator_notes']?.toString() ?? data['creatorNotes']?.toString() ?? '';
    final String systemPrompt = data['system_prompt']?.toString() ?? data['systemPrompt']?.toString() ?? '';
    final String postHistoryInstructions = data['post_history_instructions']?.toString() ?? data['postHistoryInstructions']?.toString() ?? '';

    String? depthPrompt;
    int depthPromptDepth = 0;
    final extensions = data['extensions'];
    if (extensions is Map<String, dynamic>) {
      final dp = extensions['depth_prompt'];
      if (dp is Map<String, dynamic>) {
        depthPrompt = dp['prompt']?.toString();
        depthPromptDepth = (dp['depth'] as num?)?.toInt() ?? 0;
      }
    }

    final List<String> tags = [];
    final tagsVal = data['tags'];
    if (tagsVal is List) {
      for (final val in tagsVal) {
        final str = val?.toString() ?? '';
        if (str.isNotEmpty) {
          tags.add(str);
        }
      }
    }

    final now = DateTime.now();

    final bool enableOnlineImages = data['enable_online_images'] as bool? ?? data['enableOnlineImages'] as bool? ?? false;
    final String universe = data['universe']?.toString() ?? '';
    final String? voiceId = data['voice_id']?.toString() ?? data['voiceId']?.toString();

    // Prime the content parser cache for native rendering in the UI
    ContentParser.parse(description);
    ContentParser.parse(personality);
    ContentParser.parse(scenario);
    for (final greeting in greetings) {
      ContentParser.parse(greeting);
    }
    ContentParser.parse(exampleMessages);
    ContentParser.parse(creatorNotes);

    return Character(
      id: id ?? const Uuid().v4(),
      name: name,
      description: description,
      personality: personality,
      scenario: scenario,
      greetings: greetings,
      exampleMessages: exampleMessages,
      creatorNotes: creatorNotes,
      systemPrompt: systemPrompt,
      postHistoryInstructions: postHistoryInstructions.isNotEmpty ? postHistoryInstructions : null,
      depthPrompt: depthPrompt,
      depthPromptDepth: depthPromptDepth,
      tags: tags,
      avatarBytes: avatarBytes,
      enableOnlineImages: enableOnlineImages,
      universe: universe,
      voiceId: voiceId,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Converts a [Character] entity to SillyTavern Character Card V2 JSON format.
  static Map<String, dynamic> toJsonV2(Character character) {
    return {
      'spec': 'chara_card_v2',
      'spec_version': '2.0',
      'data': {
        'name': character.name,
        'description': character.description,
        'personality': character.personality,
        'scenario': character.scenario,
        'first_mes': character.greetings.isNotEmpty ? character.greetings.first : '',
        'mes_example': character.exampleMessages,
        'creator_notes': character.creatorNotes,
        'system_prompt': character.systemPrompt,
        'alternate_greetings': character.greetings.length > 1 
            ? character.greetings.sublist(1) 
            : <String>[],
        'tags': character.tags,
        if (character.postHistoryInstructions != null && character.postHistoryInstructions!.isNotEmpty)
          'post_history_instructions': character.postHistoryInstructions,
        if (character.depthPrompt != null && character.depthPrompt!.isNotEmpty)
          'extensions': {
            'depth_prompt': {
              'prompt': character.depthPrompt,
              'depth': character.depthPromptDepth,
            }
          },
        'enable_online_images': character.enableOnlineImages,
        'universe': character.universe,
        if (character.voiceId != null) 'voice_id': character.voiceId,
      }
    };
  }
}
