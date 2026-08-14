import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/image_search/candidate_image.dart';
import '../../domain/entities/chat_detected_entity.dart';
import '../../application/chat_entity_manager_service.dart';
import '../../data/repositories/chat_detected_entities_repository_impl.dart';

class CharacterDetailsScreen extends ConsumerStatefulWidget {
  final ChatDetectedEntity entity;
  final String chatId;

  const CharacterDetailsScreen({
    super.key,
    required this.entity,
    required this.chatId,
  });

  @override
  ConsumerState<CharacterDetailsScreen> createState() => _CharacterDetailsScreenState();
}

class _CharacterDetailsScreenState extends ConsumerState<CharacterDetailsScreen> {
  String _formatDate(int timestamp) {
    if (timestamp == 0) return 'Never';
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${date.month}/${date.day}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  void _showChangeImageSheet(BuildContext context, ChatDetectedEntity current) {
    showCupertinoModalPopup(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text('Change Portrait for ${current.characterName}'),
        message: const Text('Select the source for the new character portrait.'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.of(ctx).pop();
              _showOnlineSearchDialog(context, current);
            },
            child: const Text('Search Online'),
          ),
          CupertinoActionSheetAction(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final result = await FilePicker.platform.pickFiles(type: FileType.image);
              if (result != null && result.files.single.path != null) {
                final file = File(result.files.single.path!);
                await ref.read(chatEntityManagerServiceProvider).applyGalleryImage(current, file);
              }
            },
            child: const Text('Choose From Gallery'),
          ),
          if (current.localImagePath != null && current.localImagePath!.isNotEmpty)
            CupertinoActionSheetAction(
              isDestructiveAction: true,
              onPressed: () async {
                Navigator.of(ctx).pop();
                await ref.read(chatEntityManagerServiceProvider).removeImage(current);
              },
              child: const Text('Remove Image'),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Cancel'),
        ),
      ),
    );
  }

  void _showOnlineSearchDialog(BuildContext context, ChatDetectedEntity current) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _OnlineSearchSheet(entity: current),
    );
  }

  void _showAddAliasDialog(BuildContext context, ChatDetectedEntity current) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Add Alias', style: TextStyle(color: AppColors.textPrimary)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: const InputDecoration(
            hintText: 'e.g., Heisenberg, Mr. White',
            hintStyle: TextStyle(color: AppColors.textSecondary),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.border)),
            focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.primary)),
          ),
          onSubmitted: (_) => _submitAlias(ctx, controller.text, current),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => _submitAlias(ctx, controller.text, current),
            child: const Text('Add', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  void _submitAlias(BuildContext ctx, String text, ChatDetectedEntity current) {
    if (text.trim().isNotEmpty) {
      ref.read(chatEntityManagerServiceProvider).addAlias(current, text.trim());
    }
    Navigator.of(ctx).pop();
  }

  void _showMergeDialog(BuildContext context, ChatDetectedEntity current) async {
    final all = await ref.read(chatDetectedEntitiesRepositoryProvider).getEntitiesForChat(widget.chatId);
    final others = all.where((e) => e.id != current.id).toList();

    if (!mounted) return;

    if (others.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No other detected characters available in this chat session to merge.')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Merge into ${current.characterName}', style: const TextStyle(color: AppColors.textPrimary, fontSize: 18)),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select a character to merge into this one. All aliases and timestamps will be combined, and the duplicate record will be removed.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: others.length,
                  itemBuilder: (_, idx) {
                    final source = others[idx];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: AppColors.surfaceLight,
                        backgroundImage: source.localImageFile != null ? FileImage(source.localImageFile!) : null,
                        child: source.localImageFile == null ? const Icon(CupertinoIcons.person, color: AppColors.textSecondary) : null,
                      ),
                      title: Text(source.characterName, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                      subtitle: Text(source.aliases.isNotEmpty ? 'Aliases: ${source.aliases.join(", ")}' : 'No aliases', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                      onTap: () async {
                        Navigator.of(ctx).pop();
                        await ref.read(chatEntityManagerServiceProvider).mergeCharacters(current, source);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Merged ${source.characterName} into ${current.characterName}.')),
                          );
                        }
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, ChatDetectedEntity current) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Delete Character?', style: TextStyle(color: AppColors.textPrimary)),
        content: Text(
          'Are you sure you want to remove "${current.characterName}" and delete any cached portrait from this chat session? If the character is mentioned again later, it will be recreated automatically.',
          style: const TextStyle(color: AppColors.textSecondary, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await ref.read(chatEntityManagerServiceProvider).deleteCharacter(current);
              if (mounted) {
                Navigator.of(context).pop(); // Go back to manager list
              }
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repository = ref.watch(chatDetectedEntitiesRepositoryProvider);

    return StreamBuilder<List<ChatDetectedEntity>>(
      stream: repository.watchEntitiesForChat(widget.chatId),
      builder: (context, snapshot) {
        final entities = snapshot.data ?? [];
        final current = entities.cast<ChatDetectedEntity?>().firstWhere(
              (e) => e?.id == widget.entity.id,
              orElse: () => null,
            );

        if (current == null) {
          // Entity was deleted or merged away
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(backgroundColor: AppColors.surface),
            body: const Center(child: Text('Character no longer exists.', style: TextStyle(color: AppColors.textSecondary))),
          );
        }

        final localFile = current.localImageFile;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.surface,
            elevation: 0,
            title: Text(current.characterName, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
            iconTheme: const IconThemeData(color: AppColors.textPrimary),
            actions: [
              IconButton(
                icon: Icon(current.isLocked ? CupertinoIcons.lock_fill : CupertinoIcons.lock_open, color: current.isLocked ? AppColors.primary : AppColors.textSecondary),
                tooltip: current.isLocked ? 'Unlock Portrait' : 'Lock Portrait',
                onPressed: () => ref.read(chatEntityManagerServiceProvider).toggleLock(current),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Portrait Hero Area
                Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    Container(
                      height: 320,
                      width: double.infinity,
                      color: AppColors.surfaceLight,
                      child: localFile != null
                          ? Image.file(localFile, fit: BoxFit.cover)
                          : const Center(
                              child: Icon(CupertinoIcons.person_solid, size: 96, color: AppColors.textMuted),
                            ),
                    ),
                    Container(
                      height: 120,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, AppColors.background.withOpacity(0.95)],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 16,
                      left: 16,
                      right: 16,
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  current.characterName,
                                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  current.universe != null && current.universe!.isNotEmpty ? current.universe! : "Unknown Universe",
                                  style: const TextStyle(color: AppColors.secondary, fontSize: 14, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
                          if (current.isLocked)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppColors.primary),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(CupertinoIcons.lock_fill, size: 12, color: AppColors.primary),
                                  SizedBox(width: 4),
                                  Text('Locked', style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Quick Action Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _ActionButton(
                              icon: CupertinoIcons.photo,
                              label: 'Change Image',
                              onTap: () => _showChangeImageSheet(context, current),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _ActionButton(
                              icon: CupertinoIcons.refresh,
                              label: 'Retry Search',
                              onTap: () {
                                ref.read(chatEntityManagerServiceProvider).retryImageSearch(current);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Retrying image search...')),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _ActionButton(
                              icon: CupertinoIcons.arrow_merge,
                              label: 'Merge',
                              onTap: () => _showMergeDialog(context, current),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _ActionButton(
                              icon: CupertinoIcons.delete,
                              label: 'Delete',
                              isDestructive: true,
                              onTap: () => _confirmDelete(context, current),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Aliases Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Aliases & Nicknames',
                            style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                          TextButton.icon(
                            onPressed: () => _showAddAliasDialog(context, current),
                            icon: const Icon(CupertinoIcons.add, size: 16, color: AppColors.primary),
                            label: const Text('Add Alias', style: TextStyle(color: AppColors.primary, fontSize: 13)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Any name listed here will automatically resolve to this character\'s portrait during chat roleplay.',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.3),
                      ),
                      const SizedBox(height: 12),
                      if (current.aliases.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Text('No aliases added yet.', style: TextStyle(color: AppColors.textMuted, fontStyle: FontStyle.italic)),
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: current.aliases.map((alias) {
                            return Chip(
                              backgroundColor: AppColors.surface,
                              side: const BorderSide(color: AppColors.border),
                              label: Text(alias, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13)),
                              deleteIcon: const Icon(CupertinoIcons.clear_circled, size: 18, color: AppColors.textSecondary),
                              onDeleted: () => ref.read(chatEntityManagerServiceProvider).removeAlias(current, alias),
                            );
                          }).toList(),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Metadata Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Character Metadata', style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 12),
                        _MetaRow(label: 'Image Source', value: current.imageSource ?? 'None'),
                        const Divider(color: AppColors.border, height: 20),
                        _MetaRow(label: 'Search Status', value: current.searchStatus.toUpperCase()),
                        const Divider(color: AppColors.border, height: 20),
                        _MetaRow(label: 'First Seen', value: _formatDate(current.firstSeen)),
                        const Divider(color: AppColors.border, height: 20),
                        _MetaRow(label: 'Last Seen', value: _formatDate(current.lastSeen)),
                        if (current.mediaType != null) ...[
                          const Divider(color: AppColors.border, height: 20),
                          _MetaRow(label: 'Media Type', value: current.mediaType!),
                        ],
                        if (current.fandomWiki != null) ...[
                          const Divider(color: AppColors.border, height: 20),
                          _MetaRow(label: 'Fandom Wiki', value: current.fandomWiki!),
                        ],
                        if (current.detectedName != null) ...[
                          const Divider(color: AppColors.border, height: 20),
                          _MetaRow(label: 'Detected Name', value: current.detectedName!),
                        ],
                        if (current.resolvedPageTitle != null) ...[
                          const Divider(color: AppColors.border, height: 20),
                          _MetaRow(label: 'Resolved Page', value: current.resolvedPageTitle!),
                        ],
                        if (current.imageProvider != null) ...[
                          const Divider(color: AppColors.border, height: 20),
                          _MetaRow(label: 'Provider Used', value: current.imageProvider!),
                        ],
                        if (current.failureReason != null) ...[
                          const Divider(color: AppColors.border, height: 20),
                          _MetaRow(label: 'Failure Reason', value: current.failureReason!),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isDestructive ? AppColors.error.withOpacity(0.5) : AppColors.border),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: isDestructive ? AppColors.error : AppColors.primary),
            const SizedBox(height: 6),
            Text(label, style: TextStyle(color: isDestructive ? AppColors.error : AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final String label;
  final String value;

  const _MetaRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        Text(value, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w500)),
      ],
    );
  }
}

class _OnlineSearchSheet extends ConsumerStatefulWidget {
  final ChatDetectedEntity entity;

  const _OnlineSearchSheet({required this.entity});

  @override
  ConsumerState<_OnlineSearchSheet> createState() => _OnlineSearchSheetState();
}

class _OnlineSearchSheetState extends ConsumerState<_OnlineSearchSheet> {
  bool _loading = true;
  List<CandidateImage> _results = [];

  @override
  void initState() {
    super.initState();
    _search();
  }

  Future<void> _search() async {
    setState(() => _loading = true);
    final results = await ref.read(chatEntityManagerServiceProvider).searchAlternativeImages(widget.entity);
    if (mounted) {
      setState(() {
        _results = results;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Online Portraits for ${widget.entity.characterName}', style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
                  IconButton(
                    icon: const Icon(CupertinoIcons.clear_circled, color: AppColors.textSecondary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_loading)
                const Expanded(child: Center(child: CircularProgressIndicator()))
              else if (_results.isEmpty)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('No candidate images found online.', style: TextStyle(color: AppColors.textSecondary)),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: _search,
                          icon: const Icon(CupertinoIcons.refresh),
                          label: const Text('Retry Search'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Expanded(
                  child: GridView.builder(
                    controller: scrollController,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 3 / 4,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: _results.length,
                    itemBuilder: (context, idx) {
                      final candidate = _results[idx];
                      return InkWell(
                        onTap: () async {
                          Navigator.of(context).pop();
                          await ref.read(chatEntityManagerServiceProvider).applyManualImage(widget.entity, candidate);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Portrait updated and locked.')),
                            );
                          }
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.network(candidate.thumbnailUrl, fit: BoxFit.cover),
                              Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  color: Colors.black.withOpacity(0.7),
                                  child: Text(
                                    candidate.title,
                                    style: const TextStyle(color: Colors.white, fontSize: 11),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
