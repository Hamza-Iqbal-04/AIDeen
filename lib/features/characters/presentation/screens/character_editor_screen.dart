import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../providers/character_providers.dart';
import '../widgets/character_field_editor.dart';
import '../../domain/entities/character.dart';
import '../../../voice/presentation/providers/voice_providers.dart';
import '../../../voice/data/repositories/voice_repository_impl.dart';
import '../../../voice/domain/entities/voice_playback_settings.dart';

class CharacterEditorScreen extends ConsumerStatefulWidget {
  final String? characterId;

  const CharacterEditorScreen({
    super.key,
    this.characterId,
  });

  @override
  ConsumerState<CharacterEditorScreen> createState() => _CharacterEditorScreenState();
}

class _CharacterEditorScreenState extends ConsumerState<CharacterEditorScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _initialized = false;
  bool _isLoading = false;

  // Form Fields State
  String _id = '';
  String _name = '';
  String _description = '';
  String _personality = '';
  String _scenario = '';
  List<String> _greetings = [''];
  String _exampleMessages = '';
  String _creatorNotes = '';
  String _systemPrompt = '';
  List<String> _tags = [];
  Uint8List? _avatarBytes;
  bool _enableOnlineImages = false;
  String _universe = '';
  String _mediaType = 'Other';
  String _fandomWiki = '';
  String? _voiceId;
  bool _autoPlayVoice = false;
  bool? _skipRoleplayNarration;
  String _postHistoryInstructions = '';
  String _depthPrompt = '';
  int _depthPromptDepth = 0;
  DateTime? _createdAt;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {}); // Redraw to update sliding segmented control selection
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _initCharacterState() async {
    if (_initialized) return;

    if (widget.characterId == null) {
      // Setup default empty fields for new character
      _id = const Uuid().v4();
      _name = '';
      _description = '';
      _personality = '';
      _scenario = '';
      _greetings = ['Hello! I am ready to roleplay.'];
      _exampleMessages = '';
      _creatorNotes = '';
      _systemPrompt = 'Write {{char}}\'s next reply in a fictional chat roleplay. Maintain character attributes, formatting, and speaking style.';
      _tags = [];
      _avatarBytes = null;
      _enableOnlineImages = false;
      _universe = '';
      _mediaType = 'Other';
      _fandomWiki = '';
      _postHistoryInstructions = '';
      _depthPrompt = '';
      _depthPromptDepth = 0;
      _createdAt = DateTime.now();
      _initialized = true;
      return;
    }

    // Load existing character from DB
    setState(() => _isLoading = true);
    try {
      final repository = ref.read(characterRepositoryProvider);
      final character = await repository.getCharacterById(widget.characterId!);
      if (character != null) {
        _id = character.id;
        _name = character.name;
        _description = character.description;
        _personality = character.personality;
        _scenario = character.scenario;
        _greetings = List.from(character.greetings);
        _exampleMessages = character.exampleMessages;
        _creatorNotes = character.creatorNotes;
        _systemPrompt = character.systemPrompt;
        _tags = List.from(character.tags);
        _avatarBytes = character.avatarBytes;
        _enableOnlineImages = character.enableOnlineImages;
        _universe = character.universe;
        _mediaType = character.mediaType;
        _fandomWiki = character.fandomWiki ?? '';
        _voiceId = character.voiceId;
        _autoPlayVoice = character.voicePlaybackSettings?.autoPlay ?? false;
        _skipRoleplayNarration = character.voicePlaybackSettings?.skipRoleplayNarration;
        _postHistoryInstructions = character.postHistoryInstructions ?? '';
        _depthPrompt = character.depthPrompt ?? '';
        _depthPromptDepth = character.depthPromptDepth;
        _createdAt = character.createdAt;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load character: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _initialized = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    _initCharacterState();

    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CupertinoActivityIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.characterId == null ? 'New Character' : 'Edit Character',
          style: AppTypography.titleMedium.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.background,
        shape: const Border(
          bottom: BorderSide(color: AppColors.border, width: 0.5),
        ),
        actions: [
          TextButton(
            onPressed: _saveCharacter,
            child: const Text(
              'Save',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: SizedBox(
              width: double.infinity,
              child: CupertinoSlidingSegmentedControl<int>(
                groupValue: _tabController.index,
                backgroundColor: AppColors.surfaceLight,
                thumbColor: AppColors.surface,
                children: const {
                  0: Padding(
                    padding: EdgeInsets.symmetric(vertical: 6),
                    child: Text('Profile', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                  ),
                  1: Padding(
                    padding: EdgeInsets.symmetric(vertical: 6),
                    child: Text('Advanced', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                  ),
                  2: Padding(
                    padding: EdgeInsets.symmetric(vertical: 6),
                    child: Text('Tags', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                  ),
                },
                onValueChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _tabController.animateTo(val);
                    });
                  }
                },
              ),
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildProfileTab(),
          _buildAdvancedTab(),
          _buildTagsTab(),
        ],
      ),
    );
  }

  Widget _buildProfileTab() {
    return SingleChildScrollView(
      child: ResponsiveContainer(
        maxWidth: 800,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          // Avatar Picker Widget
          Center(
            child: Column(
              children: [
                GestureDetector(
                  onTap: _pickAvatar,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border, width: 0.5),
                    ),
                    child: _avatarBytes != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.memory(
                              _avatarBytes!,
                              fit: BoxFit.cover,
                            ),
                          )
                        : const Icon(
                            Icons.add_a_photo_outlined,
                            size: 32,
                            color: AppColors.textMuted,
                          ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Profile Image (tap to upload)',
                  style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Name field
          CharacterFieldEditor(
            label: 'Character Name',
            hintText: 'e.g. Rachel',
            initialValue: _name,
            onChanged: (val) => _name = val,
          ),

          // Description field
          CharacterFieldEditor(
            label: 'Summary / Description',
            hintText: 'Provide a brief summary of the character\'s role, background, or physical description.',
            initialValue: _description,
            isMultiline: true,
            minLines: 3,
            onChanged: (val) => _description = val,
          ),

          // Personality field
          CharacterFieldEditor(
            label: 'Personality & Traits',
            hintText: 'W++ format [e.g. personality("witty", "kind")] or descriptive paragraph.',
            initialValue: _personality,
            isMultiline: true,
            minLines: 4,
            onChanged: (val) => _personality = val,
          ),

          // Scenario field
          CharacterFieldEditor(
            label: 'Scenario',
            hintText: 'Define the starting situation (e.g. "{{char}} is waiting in a library when {{user}} walks in").',
            initialValue: _scenario,
            isMultiline: true,
            minLines: 3,
            onChanged: (val) => _scenario = val,
          ),
        ],
      ),
    ),
  ),
);
}

  Widget _buildAdvancedTab() {
    return SingleChildScrollView(
      child: ResponsiveContainer(
        maxWidth: 800,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          if (widget.characterId != null) ...[
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border, width: 0.5),
              ),
              child: ListTile(
                leading: const Icon(CupertinoIcons.book, color: AppColors.primary),
                title: const Text('Character Lorebook / World Info'),
                trailing: const Icon(CupertinoIcons.chevron_right, size: 16, color: AppColors.textMuted),
                onTap: () {
                  context.push('/characters/lorebook/${widget.characterId}');
                },
              ),
            ),
            const SizedBox(height: 20),
          ],
          // Online Character Images Toggle
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Enable Online Character Images',
                      style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Automatically search and display a portrait above assistant messages.',
                      style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
                CupertinoSwitch(
                  value: _enableOnlineImages,
                  activeTrackColor: AppColors.primary,
                  onChanged: (val) => setState(() => _enableOnlineImages = val),
                ),
            ],
          ),
          const SizedBox(height: 16),
          // Voice Pack Selection
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Voice Pack', style: AppTypography.titleSmall.copyWith(color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              if (VoiceRepositoryImpl.syncDebugLog.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Sync Debug Logs', style: AppTypography.labelMedium.copyWith(color: AppColors.textSecondary)),
                        TextButton.icon(
                          icon: const Icon(Icons.copy, size: 16),
                          label: const Text('Copy Logs'),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: VoiceRepositoryImpl.syncDebugLog));
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Logs copied to clipboard')));
                          },
                        ),
                      ],
                    ),
                    Container(
                      height: 120, // Make it smaller and scrollable
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(8)),
                      child: SingleChildScrollView(
                        child: Text(
                          VoiceRepositoryImpl.syncDebugLog,
                          style: const TextStyle(color: Colors.greenAccent, fontFamily: 'monospace', fontSize: 10),
                        ),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 8),
              Consumer(builder: (context, ref, child) {
                final voiceListAsync = ref.watch(voiceLibraryProvider);
                return voiceListAsync.when(
                  data: (voices) {
                    final List<DropdownMenuItem<String?>> items = [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text('No Voice Pack', style: AppTypography.bodyMedium),
                      ),
                      ...voices.map((v) => DropdownMenuItem<String?>(
                            value: v.id,
                            child: Text(v.name, style: AppTypography.bodyMedium),
                          ))
                    ];
                    return DropdownButtonFormField<String?>(
                      initialValue: _voiceId,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.surfaceLight,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.border, width: 0.5),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      ),
                      dropdownColor: AppColors.surface,
                      items: items,
                      onChanged: (val) {
                        setState(() => _voiceId = val);
                      },
                    );
                  },
                  loading: () => const Center(child: CupertinoActivityIndicator()),
                  error: (e, st) => Text('Error loading voices: $e', style: const TextStyle(color: AppColors.error)),
                );
              }),
              if (_voiceId != null) ...[
                const SizedBox(height: 8),
                SwitchListTile(
                  title: Text('Auto-play Voice', style: AppTypography.bodyMedium),
                  subtitle: Text('Automatically speak messages generated by this character', style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
                  value: _autoPlayVoice,
                  onChanged: (val) {
                    setState(() => _autoPlayVoice = val);
                  },
                  activeColor: AppColors.primary,
                  contentPadding: EdgeInsets.zero,
                ),
                const SizedBox(height: 12),
                Text('Skip Roleplay Narration (*...*)', style: AppTypography.titleSmall.copyWith(color: AppColors.textPrimary)),
                const SizedBox(height: 8),
                DropdownButtonFormField<bool?>(
                  value: _skipRoleplayNarration,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.surfaceLight,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.border, width: 0.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                  dropdownColor: AppColors.surface,
                  items: const [
                    DropdownMenuItem<bool?>(
                      value: null,
                      child: Text('Use Global Setting (Default)'),
                    ),
                    DropdownMenuItem<bool?>(
                      value: true,
                      child: Text('Always Skip'),
                    ),
                    DropdownMenuItem<bool?>(
                      value: false,
                      child: Text('Never Skip'),
                    ),
                  ],
                  onChanged: (val) {
                    setState(() => _skipRoleplayNarration = val);
                  },
                ),
              ],
            ],
          ),
          const SizedBox(height: 20),

          // Universe Field
          CharacterFieldEditor(
            label: 'Universe (for Image Search)',
            hintText: 'e.g., Breaking Bad, Marvel, Game of Thrones',
            initialValue: _universe,
            onChanged: (val) => _universe = val,
          ),
          const SizedBox(height: 20),

          // Media Type Dropdown
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Media Type', style: AppTypography.titleSmall.copyWith(color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _mediaType,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.surfaceLight,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.border, width: 0.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                dropdownColor: AppColors.surface,
                items: ['TV', 'Movie', 'Anime', 'Game', 'Other']
                    .map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(type, style: AppTypography.bodyMedium),
                        ))
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _mediaType = val);
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Fandom Wiki Field
          CharacterFieldEditor(
            label: 'Fandom Wiki (Optional)',
            hintText: 'e.g., marvelcinematicuniverse, sopranos',
            initialValue: _fandomWiki,
            onChanged: (val) => _fandomWiki = val,
          ),
          const SizedBox(height: 20),

          // System Prompt override
          CharacterFieldEditor(
            label: 'System Prompt Override',
            hintText: 'System instructions that govern character behaviors and responses.',
            initialValue: _systemPrompt,
            isMultiline: true,
            minLines: 3,
            onChanged: (val) => _systemPrompt = val,
          ),

          // First Greeting
          CharacterFieldEditor(
            label: 'Primary Greeting Message',
            hintText: 'The initial message the character sends to kickstart the chat.',
            initialValue: _greetings.isNotEmpty ? _greetings.first : '',
            isMultiline: true,
            minLines: 3,
            onChanged: (val) {
              if (_greetings.isEmpty) {
                _greetings.add(val);
              } else {
                _greetings[0] = val;
              }
            },
          ),

          const SizedBox(height: 12),
          Text(
            'Alternate Greetings',
            style: AppTypography.titleSmall.copyWith(color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),

          // List of alternate greetings
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _greetings.length - 1,
            itemBuilder: (context, idx) {
              final altIdx = idx + 1;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        initialValue: _greetings[altIdx],
                        maxLines: null,
                        style: AppTypography.bodyMedium,
                        decoration: InputDecoration(
                          hintText: 'Alternative greeting text...',
                          filled: true,
                          fillColor: AppColors.surfaceLight,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: AppColors.border, width: 0.5),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: AppColors.primary, width: 1.0),
                          ),
                          contentPadding: const EdgeInsets.all(12),
                        ),
                        onChanged: (val) => _greetings[altIdx] = val,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(CupertinoIcons.trash, color: AppColors.error, size: 20),
                      onPressed: () {
                        setState(() {
                          _greetings.removeAt(altIdx);
                        });
                      },
                    ),
                  ],
                ),
              );
            },
          ),
          TextButton.icon(
            onPressed: () {
              setState(() {
                _greetings.add('');
              });
            },
            icon: const Icon(CupertinoIcons.add, size: 16, color: AppColors.primary),
            label: const Text('Add Alternate Greeting'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              textStyle: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),

          const SizedBox(height: 16),

          // Example Messages
          CharacterFieldEditor(
            label: 'Example Dialogue',
            hintText: '<START>\n{{user}}: Hello!\n{{char}}: Nice to meet you.',
            initialValue: _exampleMessages,
            isMultiline: true,
            minLines: 5,
            onChanged: (val) => _exampleMessages = val,
          ),

          // Creator Notes
          CharacterFieldEditor(
            label: 'Creator Notes',
            hintText: 'Notes, suggestions, or licensing information.',
            initialValue: _creatorNotes,
            isMultiline: true,
            minLines: 3,
            onChanged: (val) => _creatorNotes = val,
          ),
          const SizedBox(height: 20),

          // Post History Instructions
          CharacterFieldEditor(
            label: 'Post History Instructions (V2)',
            hintText: 'Instructions injected after the chat history and right before the model generates its reply.',
            initialValue: _postHistoryInstructions,
            isMultiline: true,
            minLines: 2,
            onChanged: (val) => _postHistoryInstructions = val,
          ),
          const SizedBox(height: 20),

          // Depth Prompt
          CharacterFieldEditor(
            label: 'Depth Prompt (V2)',
            hintText: 'Prompt inserted at a specific depth in the chat history.',
            initialValue: _depthPrompt,
            isMultiline: true,
            minLines: 2,
            onChanged: (val) => _depthPrompt = val,
          ),
          
          // Depth Prompt Depth
          Row(
            children: [
              Expanded(
                child: Text(
                  'Depth Prompt Depth',
                  style: AppTypography.titleSmall.copyWith(color: AppColors.textPrimary),
                ),
              ),
              SizedBox(
                width: 100,
                child: TextFormField(
                  initialValue: _depthPromptDepth.toString(),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.surfaceLight,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.border, width: 0.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  onChanged: (val) {
                    _depthPromptDepth = int.tryParse(val) ?? 0;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '0 = Immediately before generation. Higher values move it further back in history.',
            style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    ),
  ),
);
}

  Widget _buildTagsTab() {
    final textController = TextEditingController(text: _tags.join(', '));

    return SingleChildScrollView(
      child: ResponsiveContainer(
        maxWidth: 800,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          Text(
            'Tags',
            style: AppTypography.titleMedium.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Enter tags separated by commas. Tags make characters searchable and help group them in the Tavern.',
            style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: textController,
            style: AppTypography.bodyMedium,
            decoration: InputDecoration(
              hintText: 'e.g. fantasy, helper, witty',
              filled: true,
              fillColor: AppColors.surfaceLight,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.border, width: 0.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.primary, width: 1.0),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
            onChanged: (val) {
              _tags = val
                  .split(',')
                  .map((t) => t.trim())
                  .where((t) => t.isNotEmpty)
                  .toList();
            },
          ),
          const SizedBox(height: 24),
          Text('Preview Chips:', style: AppTypography.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _tags.map((tag) {
              return Chip(
                label: Text(tag),
                backgroundColor: AppColors.surfaceLight,
                side: const BorderSide(color: AppColors.border, width: 0.5),
              );
            }).toList(),
          ),
        ],
      ),
    ),
  ),
);
}

  Future<void> _pickAvatar() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
      );

      if (result != null && result.files.single.path != null) {
        final path = result.files.single.path!;
        final bytes = await File(path).readAsBytes();
        setState(() {
          _avatarBytes = bytes;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load image: $e')),
        );
      }
    }
  }

  Future<void> _saveCharacter() async {
    if (_name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a character name.')),
      );
      _tabController.animateTo(0);
      return;
    }

    final character = Character(
      id: _id,
      name: _name,
      description: _description,
      personality: _personality,
      scenario: _scenario,
      greetings: _greetings.where((g) => g.isNotEmpty).toList(),
      exampleMessages: _exampleMessages,
      creatorNotes: _creatorNotes,
      systemPrompt: _systemPrompt,
      tags: _tags,
      avatarBytes: _avatarBytes,
      enableOnlineImages: _enableOnlineImages,
      universe: _universe,
      mediaType: _mediaType,
      fandomWiki: _fandomWiki.isEmpty ? null : _fandomWiki,
      voiceId: _voiceId,
      voicePlaybackSettings: VoicePlaybackSettings(
        autoPlay: _autoPlayVoice,
        skipRoleplayNarration: _skipRoleplayNarration,
      ),
      postHistoryInstructions: _postHistoryInstructions.isEmpty ? null : _postHistoryInstructions,
      depthPrompt: _depthPrompt.isEmpty ? null : _depthPrompt,
      depthPromptDepth: _depthPromptDepth,
      createdAt: _createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    try {
      await ref.read(characterOpsProvider.notifier).save(character);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Character saved successfully.')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save character: $e')),
        );
      }
    }
  }
}
