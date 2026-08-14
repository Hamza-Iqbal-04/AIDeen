import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../providers/character_providers.dart';
import '../providers/character_groups_provider.dart';
import '../../domain/entities/character_group.dart';
import '../../../chat/presentation/providers/chat_providers.dart';
import '../widgets/character_card_tile.dart';
import '../../domain/entities/character.dart';

class CharacterListScreen extends ConsumerWidget {
  const CharacterListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final charactersAsync = ref.watch(characterListProvider);
    final searchQuery = ref.watch(characterSearchQueryProvider);
    final selectedTags = ref.watch(characterSelectedTagsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Tavern Characters',
          style: AppTypography.titleMedium.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.background,
        shape: const Border(
          bottom: BorderSide(color: AppColors.border, width: 0.5),
        ),
        actions: [
          IconButton(
            icon: const Icon(CupertinoIcons.add, color: AppColors.primary),
            tooltip: 'Create Character',
            onPressed: () {
              context.push('/characters/create');
            },
          ),
          IconButton(
            icon: const Icon(CupertinoIcons.share_up, color: AppColors.secondary),
            tooltip: 'Import Character Card',
            onPressed: () => _handleImport(context, ref),
          ),
        ],
      ),
      body: ResponsiveContainer(
        maxWidth: 1100,
        child: Column(
          children: [
            // Search & Filter Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                children: [
                  Expanded(
                    child: CupertinoSearchTextField(
                      placeholder: 'Search characters by name, traits...',
                      placeholderStyle: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted),
                      style: const TextStyle(color: AppColors.textPrimary),
                      backgroundColor: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(10),
                      onChanged: (val) {
                        ref.read(characterSearchQueryProvider.notifier).state = val;
                      },
                    ),
                  ),
                ],
              ),
            ),

            // Custom Groups Filter Row
            _buildGroupsBar(context, ref),

          // Selected Tags Row
          if (selectedTags.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: selectedTags.map((tag) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: InputChip(
                        label: Text(tag, style: const TextStyle(fontSize: 12)),
                        onDeleted: () {
                          ref.read(characterSelectedTagsProvider.notifier).state =
                              selectedTags.where((t) => t != tag).toList();
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

          const SizedBox(height: 8),

          // Main Character List View
          Expanded(
            child: charactersAsync.when(
              data: (characters) {
                final selectedGroupId = ref.watch(selectedGroupIdProvider);
                final groups = ref.watch(characterGroupsProvider);

                List<Character> filteredCharacters = characters;
                if (selectedGroupId != 'all') {
                  final activeGroup = groups.firstWhere(
                    (g) => g.id == selectedGroupId,
                    orElse: () => CharacterGroup(id: '', name: '', characterIds: []),
                  );
                  filteredCharacters = characters
                      .where((c) => activeGroup.characterIds.contains(c.id))
                      .toList();
                }

                if (filteredCharacters.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.people_outline, color: AppColors.textMuted, size: 64),
                        const SizedBox(height: 16),
                        Text(
                          searchQuery.isNotEmpty 
                              ? 'No characters match your search.'
                              : (selectedGroupId != 'all' ? 'This group is empty.' : 'Your Tavern is empty.'),
                          style: AppTypography.titleLarge.copyWith(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 8),
                        if (selectedGroupId != 'all')
                          ElevatedButton.icon(
                            onPressed: () {
                              final activeGroup = groups.firstWhere((g) => g.id == selectedGroupId);
                              _showManageGroupCharactersSheet(context, ref, activeGroup);
                            },
                            icon: const Icon(CupertinoIcons.plus),
                            label: const Text('Add Characters to Group'),
                          )
                        else
                          ElevatedButton.icon(
                            onPressed: () => _handleImport(context, ref),
                            icon: const Icon(Icons.file_upload),
                            label: const Text('Import PNG or JSON Card'),
                          ),
                      ],
                    ),
                  );
                }

                // Adaptive Grid column count (Minimum 2 columns for a clean Bento grid look)
                final width = MediaQuery.of(context).size.width;
                final crossAxisCount = width > 1200
                    ? 5
                    : (width > 800 ? 4 : (width > 500 ? 3 : 2));

                return GridView.builder(
                  padding: const EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 100), // Clear space for the floating nav bar
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.75, // Movie-poster visual vertical aspect ratio
                  ),
                  itemCount: filteredCharacters.length,
                  itemBuilder: (context, idx) {
                    return _buildTile(context, ref, filteredCharacters[idx]);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(
                child: Text('Error loading characters: $err', style: TextStyle(color: AppColors.error)),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

  Widget _buildTile(BuildContext context, WidgetRef ref, Character character) {
    return CharacterCardTile(
      character: character,
      onTap: () async {
        final repository = ref.read(chatRepositoryProvider);
        final chats = await repository.getChats(characterId: character.id);
        if (context.mounted) {
          if (chats.isNotEmpty) {
            // Provide a choice if there are existing chats, or just start a new one
            _showExistingOrNewDialog(context, ref, character, chats.first.id);
          } else {
            _showNewChatDialog(context, ref, character);
          }
        }
      },
      onEdit: () {
        context.push('/characters/edit/${character.id}');
      },
      onExport: () => _handleExport(context, ref, character),
      onDelete: () => _handleDelete(context, ref, character),
    );
  }

  Future<void> _handleImport(BuildContext context, WidgetRef ref) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['png', 'json'],
        allowMultiple: true,
      );

      if (result != null && result.files.isNotEmpty) {
        int successCount = 0;
        final failedNames = <String>[];
        
        for (final file in result.files) {
          if (file.path != null) {
            try {
              await ref.read(characterOpsProvider.notifier).import(file.path!);
              successCount++;
            } catch (e) {
              failedNames.add(file.name);
            }
          }
        }
        
        if (context.mounted) {
          if (failedNames.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Successfully imported $successCount character(s)')),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Imported $successCount, failed: ${failedNames.join(", ")}')),
            );
          }
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Import failed: $e')),
        );
      }
    }
  }

  Future<void> _handleExport(BuildContext context, WidgetRef ref, Character character) async {
    try {
      // Pick dynamic directory or output path
      final result = await FilePicker.platform.getDirectoryPath();
      if (result != null) {
        // Export file name based on character name
        final safeName = character.name.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
        final targetPath = '$result/${safeName}_card.png';
        
        await ref.read(characterOpsProvider.notifier).export(character, targetPath, asPng: true);
        
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Character card exported to: $targetPath')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }

  Future<void> _handleDelete(BuildContext context, WidgetRef ref, Character character) async {
    final confirm = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Delete Character'),
        content: Text('Are you sure you want to delete ${character.name}? This will remove them permanently from local storage.'),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ref.read(characterOpsProvider.notifier).delete(character.id);
    }
  }

  Future<void> _showExistingOrNewDialog(BuildContext context, WidgetRef ref, Character character, String existingChatId) async {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text('Chat with ${character.name}'),
        content: const Text('You already have a chat history with this character. Do you want to resume it or start a new one?'),
        actions: [
          CupertinoDialogAction(
            onPressed: () {
              Navigator.pop(context);
              _showNewChatDialog(context, ref, character);
            },
            child: const Text('Start New'),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () {
              Navigator.pop(context);
              context.push('/chats/$existingChatId');
            },
            child: const Text('Resume'),
          ),
        ],
      ),
    );
  }

  Future<void> _showNewChatDialog(BuildContext context, WidgetRef ref, Character character) async {
    final titleController = TextEditingController(text: 'Chat with ${character.name}');
    final userController = TextEditingController(text: 'User');

    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Start New Chat'),
        content: Padding(
          padding: const EdgeInsets.only(top: 12.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CupertinoTextField(
                controller: titleController,
                placeholder: 'Chat Title',
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border, width: 0.5),
                ),
              ),
              const SizedBox(height: 12),
              CupertinoTextField(
                controller: userController,
                placeholder: 'Your Persona Name',
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border, width: 0.5),
                ),
              ),
            ],
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () async {
              final repository = ref.read(chatRepositoryProvider);
              final newChat = await repository.createChat(
                character.id, 
                titleController.text.trim(),
                userName: userController.text.trim().isNotEmpty ? userController.text.trim() : 'User',
              );
              if (context.mounted) {
                ref.invalidate(chatListProvider);
                Navigator.pop(context);
                context.push('/chats/${newChat.id}');
              }
            },
            child: const Text('Start'),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupsBar(BuildContext context, WidgetRef ref) {
    final selectedGroupId = ref.watch(selectedGroupIdProvider);
    final groups = ref.watch(characterGroupsProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildGroupPill(
                    context,
                    ref,
                    id: 'all',
                    name: 'All',
                    isSelected: selectedGroupId == 'all',
                  ),
                  const SizedBox(width: 8),
                  ...groups.map((group) {
                    final isSelected = selectedGroupId == group.id;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: _buildGroupPill(
                        context,
                        ref,
                        id: group.id,
                        name: group.name,
                        isSelected: isSelected,
                        group: group,
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(CupertinoIcons.folder_badge_plus, size: 22, color: AppColors.primary),
            onPressed: () => _showCreateGroupDialog(context, ref),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            tooltip: 'Create Group',
          ),
        ],
      ),
    );
  }

  Widget _buildGroupPill(
    BuildContext context,
    WidgetRef ref, {
    required String id,
    required String name,
    required bool isSelected,
    CharacterGroup? group,
  }) {
    return GestureDetector(
      onTap: () {
        ref.read(selectedGroupIdProvider.notifier).state = id;
      },
      onLongPress: group != null ? () => _showGroupActions(context, ref, group) : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: 0.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            name,
            style: TextStyle(
              color: isSelected ? Colors.black : AppColors.textSecondary,
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  void _showGroupActions(BuildContext context, WidgetRef ref, CharacterGroup group) {
    showCupertinoModalPopup(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text('Group Options for "${group.name}"'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
              _showRenameGroupDialog(context, ref, group);
            },
            child: const Text('Rename Group'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
              _showManageGroupCharactersSheet(context, ref, group);
            },
            child: const Text('Manage Characters'),
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.pop(ctx);
              _showDeleteGroupConfirm(context, ref, group);
            },
            child: const Text('Delete Group'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
      ),
    );
  }

  Future<void> _showCreateGroupDialog(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('New Group'),
        content: Padding(
          padding: const EdgeInsets.only(top: 12.0),
          child: CupertinoTextField(
            controller: controller,
            placeholder: 'Group Name',
            style: const TextStyle(color: AppColors.textPrimary),
            autofocus: true,
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Create'),
          ),
        ],
      ),
    );

    if (confirmed == true && controller.text.trim().isNotEmpty) {
      await ref.read(characterGroupsProvider.notifier).createGroup(controller.text.trim());
    }
  }

  Future<void> _showRenameGroupDialog(BuildContext context, WidgetRef ref, CharacterGroup group) async {
    final controller = TextEditingController(text: group.name);
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Rename Group'),
        content: Padding(
          padding: const EdgeInsets.only(top: 12.0),
          child: CupertinoTextField(
            controller: controller,
            placeholder: 'Group Name',
            style: const TextStyle(color: AppColors.textPrimary),
            autofocus: true,
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (confirmed == true && controller.text.trim().isNotEmpty) {
      await ref.read(characterGroupsProvider.notifier).renameGroup(group.id, controller.text.trim());
    }
  }

  Future<void> _showDeleteGroupConfirm(BuildContext context, WidgetRef ref, CharacterGroup group) async {
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Delete Group'),
        content: Text('Are you sure you want to delete the group "${group.name}"? The character cards themselves will not be deleted.'),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (ref.read(selectedGroupIdProvider) == group.id) {
        ref.read(selectedGroupIdProvider.notifier).state = 'all';
      }
      await ref.read(characterGroupsProvider.notifier).deleteGroup(group.id);
    }
  }

  void _showManageGroupCharactersSheet(BuildContext context, WidgetRef ref, CharacterGroup group) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          maxChildSize: 0.95,
          minChildSize: 0.5,
          expand: false,
          builder: (context, scrollController) {
            return Consumer(
              builder: (context, ref, child) {
                final charactersAsync = ref.watch(characterListProvider);
                final currentGroups = ref.watch(characterGroupsProvider);

                final currentGroup = currentGroups.firstWhere(
                  (g) => g.id == group.id,
                  orElse: () => group,
                );

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Edit "${currentGroup.name}"',
                            style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                          ),
                          CupertinoButton(
                            padding: EdgeInsets.zero,
                            child: const Text('Done', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: charactersAsync.when(
                        data: (characters) {
                          if (characters.isEmpty) {
                            return const Center(
                              child: Text('No characters in Tavern.'),
                            );
                          }

                          return ListView.builder(
                            controller: scrollController,
                            itemCount: characters.length,
                            itemBuilder: (context, idx) {
                              final char = characters[idx];
                              final isSelected = currentGroup.characterIds.contains(char.id);

                              return ListTile(
                                leading: _buildSmallAvatar(char),
                                title: Text(char.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                subtitle: Text(
                                  char.description.isNotEmpty ? char.description : 'Tavern Character',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12),
                                ),
                                trailing: Icon(
                                  isSelected ? CupertinoIcons.checkmark_circle_fill : CupertinoIcons.circle,
                                  color: isSelected ? AppColors.primary : AppColors.textMuted,
                                ),
                                onTap: () {
                                  ref.read(characterGroupsProvider.notifier).toggleCharacterInGroup(currentGroup.id, char.id);
                                },
                              );
                            },
                          );
                        },
                        loading: () => const Center(child: CupertinoActivityIndicator()),
                        error: (err, _) => Center(child: Text('Error: $err')),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildSmallAvatar(Character character) {
    final avatar = character.avatarBytes;
    if (avatar != null) {
      return Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          image: DecorationImage(image: MemoryImage(avatar), fit: BoxFit.cover),
        ),
      );
    }
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Text(
          character.name.isNotEmpty ? character.name[0].toUpperCase() : '?',
          style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
    );
  }
}
