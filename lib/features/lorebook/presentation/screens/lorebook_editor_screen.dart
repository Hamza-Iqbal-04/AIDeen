import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../presentation/providers/lorebook_providers.dart';
import '../../domain/entities/lorebook.dart';
import '../../domain/entities/lore_entry.dart';
import '../../../characters/presentation/providers/character_providers.dart';
import '../../../characters/domain/entities/character.dart';

class LorebookEditorScreen extends ConsumerStatefulWidget {
  final String? characterId;

  const LorebookEditorScreen({
    super.key,
    required this.characterId,
  });

  @override
  ConsumerState<LorebookEditorScreen> createState() => _LorebookEditorScreenState();
}

class _LorebookEditorScreenState extends ConsumerState<LorebookEditorScreen> {
  Character? _character;
  bool _resolvedCharacter = false;
  Lorebook? _selectedBook;
  LoreEntry? _selectedEntry;
  bool _isCreatingNew = false;

  // Selection Mode State
  bool _isSelectionMode = false;
  final Set<String> _selectedEntryIds = {};

  // Form Controllers
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _keywordsController = TextEditingController();
  final _secondaryKeywordsController = TextEditingController();
  int _priority = 10;
  bool _enabled = true;
  bool _isConstant = false;
  bool _caseSensitive = false;
  bool _wholeWord = false;
  bool _useRegex = false;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _keywordsController.dispose();
    _secondaryKeywordsController.dispose();
    super.dispose();
  }

  void _resolveCharacter() {
    if (_resolvedCharacter || widget.characterId == null) return;
    _resolvedCharacter = true;
    Future.microtask(() async {
      final charRepo = ref.read(characterRepositoryProvider);
      final char = await charRepo.getCharacterById(widget.characterId!);
      if (mounted) setState(() => _character = char);
    });
  }

  void _selectEntry(LoreEntry? entry, {bool isCreatingNew = false}) {
    setState(() {
      _selectedEntry = entry;
      _isCreatingNew = isCreatingNew;
      if (entry != null) {
        _titleController.text = entry.title;
        _contentController.text = entry.content;
        _keywordsController.text = entry.keywords.join(', ');
        _secondaryKeywordsController.text = entry.secondaryKeywords.join(', ');
        _priority = entry.priority;
        _enabled = entry.enabled;
        _isConstant = entry.isConstant;
        _caseSensitive = entry.caseSensitive;
        _wholeWord = entry.wholeWord;
        _useRegex = entry.useRegex;
      } else {
        _titleController.clear();
        _contentController.clear();
        _keywordsController.clear();
        _secondaryKeywordsController.clear();
        _priority = 10;
        _enabled = true;
        _isConstant = false;
        _caseSensitive = false;
        _wholeWord = false;
        _useRegex = false;
      }
    });
  }

  Future<void> _importLorebook() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result == null || result.files.single.path == null) return;

      final file = File(result.files.single.path!);
      final fileName = result.files.single.name.replaceAll(RegExp(r'_world_info\.json$|\.json$'), '').replaceAll('_', ' ').trim();
      final String jsonString = await file.readAsString();
      final Map<String, dynamic> data = jsonDecode(jsonString);

      // Extract entries from various JSON shapes (standalone lorebook or embedded in V2 character card)
      dynamic rawEntries;
      String bookName = data['name']?.toString() ?? '';
      if (bookName.isEmpty) bookName = fileName;

      if (data.containsKey('data') && data['data'] is Map && data['data']['character_book'] is Map) {
        rawEntries = data['data']['character_book']['entries'];
        if (bookName.isEmpty) bookName = data['data']['character_book']['name']?.toString() ?? fileName;
      } else {
        rawEntries = data['entries'];
      }

      // Convert rawEntries into an Iterable of Maps
      Iterable<dynamic> entriesIterable = [];
      if (rawEntries is Map) {
        entriesIterable = rawEntries.values;
      } else if (rawEntries is List) {
        entriesIterable = rawEntries;
      }

      if (entriesIterable.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No valid entries found in JSON.')),
          );
        }
        return;
      }

      // Create a NEW lorebook for this import
      final repo = ref.read(lorebookRepositoryProvider);
      final newBook = await repo.createLorebook(
        name: bookName.isNotEmpty ? bookName : 'Imported Lorebook',
        characterId: widget.characterId,
      );

      int imported = 0;
      for (final value in entriesIterable) {
        if (value is Map<String, dynamic>) {
          final keysRaw = value['keys'] ?? value['key'];
          final keys = (keysRaw as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [];

          final secondaryKeysRaw = value['secondary_keys'] ?? value['keysecondary'];
          final secondaryKeys = (secondaryKeysRaw as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [];

          final content = value['content']?.toString() ?? '';
          final priority = (value['priority'] as num?)?.toInt() ?? 10;
          final enabled = (value['enabled'] ?? !(value['disable'] == true)) as bool? ?? true;
          final isConstant = value['constant'] as bool? ?? false;
          final caseSensitive = value['case_sensitive'] as bool? ?? false;

          if (keys.isEmpty && secondaryKeys.isEmpty && content.isEmpty) continue;

          String title = value['name']?.toString() ?? '';
          if (title.isEmpty) title = value['comment']?.toString() ?? '';
          if (title.isEmpty) title = 'Imported Entry';

          final newEntry = LoreEntry(
            id: const Uuid().v4(),
            bookId: newBook.id,
            title: title,
            content: content,
            keywords: keys,
            secondaryKeywords: secondaryKeys,
            priority: priority,
            enabled: enabled,
            isConstant: isConstant,
            caseSensitive: caseSensitive,
            wholeWord: false,
            characterId: widget.characterId,
            tokenCount: (content.length / 4).ceil(),
          );
          await repo.saveLoreEntry(newEntry);
          imported++;
        }
      }

      if (imported > 0) {
        ref.invalidate(lorebooksListProvider(widget.characterId));
        ref.invalidate(loreEntriesListProvider(newBook.id));
        if (mounted) {
          setState(() => _selectedBook = newBook);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Imported $imported entries into "$bookName" successfully!')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to import Lorebook: $e')),
        );
      }
    }
  }

  Future<void> _createNewBook() async {
    final charName = _character?.name ?? 'Global';
    final nameController = TextEditingController(text: '$charName Lorebook');
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('New Lorebook'),
        content: Padding(
          padding: const EdgeInsets.only(top: 12.0),
          child: CupertinoTextField(
            controller: nameController,
            placeholder: 'Lorebook Name',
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
    if (confirmed == true && nameController.text.trim().isNotEmpty) {
      final ops = ref.read(lorebookOpsProvider.notifier);
      await ops.createBook(nameController.text.trim(), widget.characterId);
      ref.invalidate(lorebooksListProvider(widget.characterId));
    }
  }

  Future<void> _deleteBook(Lorebook book) async {
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Delete Lorebook'),
        content: Text('Are you sure you want to delete "${book.name}" and all its entries? This cannot be undone.'),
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
    if (confirmed == true && mounted) {
      final repo = ref.read(lorebookRepositoryProvider);
      await repo.deleteLorebook(book.id);
      ref.invalidate(lorebooksListProvider(widget.characterId));
      setState(() {
        if (_selectedBook?.id == book.id) _selectedBook = null;
      });
    }
  }

  Future<void> _renameBook(Lorebook book) async {
    final nameController = TextEditingController(text: book.name);
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Rename Lorebook'),
        content: Padding(
          padding: const EdgeInsets.only(top: 12.0),
          child: CupertinoTextField(
            controller: nameController,
            placeholder: 'Lorebook Name',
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
    
    if (confirmed == true && nameController.text.trim().isNotEmpty) {
      final ops = ref.read(lorebookOpsProvider.notifier);
      final updatedBook = book.copyWith(name: nameController.text.trim());
      await ops.saveBook(updatedBook);
      if (_selectedBook?.id == book.id) {
        setState(() => _selectedBook = updatedBook);
      }
    }
  }

  Future<void> _deleteSelectedEntries(String bookId) async {
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Delete Entries'),
        content: Text('Are you sure you want to delete ${_selectedEntryIds.length} lore entries? This cannot be undone.'),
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

    if (confirmed == true && mounted) {
      final repo = ref.read(lorebookRepositoryProvider);
      for (final id in _selectedEntryIds) {
        await repo.deleteLoreEntry(id);
      }
      ref.invalidate(loreEntriesListProvider(bookId));
      setState(() {
        _isSelectionMode = false;
        _selectedEntryIds.clear();
        _selectedEntry = null;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Selected lore entries deleted successfully')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    _resolveCharacter();

    final booksAsync = ref.watch(lorebooksListProvider(widget.characterId));
    final charName = _character?.name ?? 'Global';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '$charName World Info',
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
            icon: const Icon(CupertinoIcons.folder_badge_plus, color: AppColors.textSecondary),
            tooltip: 'Import Lorebook from JSON',
            onPressed: _importLorebook,
          ),
          IconButton(
            icon: const Icon(CupertinoIcons.plus, color: AppColors.textSecondary),
            tooltip: 'New Empty Lorebook',
            onPressed: _createNewBook,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: booksAsync.when(
        data: (books) {
          if (books.isEmpty) {
            return _buildNoLorebookState(context, ref);
          }

          // Auto-select first book if none selected
          if (_selectedBook == null || !books.any((b) => b.id == _selectedBook!.id)) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) setState(() => _selectedBook = books.first);
            });
          }

          final activeBook = _selectedBook ?? books.first;
          final entriesAsync = ref.watch(loreEntriesListProvider(activeBook.id));

          return Column(
            children: [
              // ── Book selector strip ──
              _buildBookSelectorStrip(context, books, activeBook),
              const Divider(height: 1, color: AppColors.border),
              // ── Entries area ──
              Expanded(
                child: entriesAsync.when(
                  data: (entries) => LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 700;
                      if (isWide) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(width: 280, child: _buildEntriesList(context, ref, activeBook, entries)),
                            const VerticalDivider(width: 1, color: AppColors.border),
                            Expanded(child: _buildDetailEditor(context, ref, activeBook)),
                          ],
                        );
                      } else {
                        return _buildEntriesList(context, ref, activeBook, entries);
                      }
                    },
                  ),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(child: Text('Error loading entries: $err')),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error loading lorebooks: $err')),
      ),
    );
  }

  Widget _buildBookSelectorStrip(BuildContext context, List<Lorebook> books, Lorebook activeBook) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: SizedBox(
        height: 38,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: books.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, idx) {
            final book = books[idx];
            final isActive = book.id == activeBook.id;
            
            Widget chip = FilterChip(
              selected: isActive,
              label: Text(
                book.name,
                style: AppTypography.bodySmall.copyWith(
                  color: isActive ? AppColors.primary : AppColors.textSecondary,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              selectedColor: AppColors.primary.withAlpha(30),
              checkmarkColor: AppColors.primary,
              backgroundColor: AppColors.surfaceLight,
              side: BorderSide(color: isActive ? AppColors.primary : AppColors.border),
              onSelected: (_) {
                setState(() {
                  _selectedBook = book;
                  _selectedEntry = null;
                  _isCreatingNew = false;
                });
              },
            );

            return GestureDetector(
              onLongPress: () => _deleteBook(book),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  chip,
                  if (isActive) ...[
                    const SizedBox(width: 4),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      onPressed: () => _renameBook(book),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                      color: AppColors.textMuted,
                      tooltip: 'Rename Book',
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildNoLorebookState(BuildContext context, WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.menu_book_outlined, size: 64, color: AppColors.textMuted),
          const SizedBox(height: 16),
          Text(
            'No lorebooks yet.',
            style: AppTypography.titleLarge.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            'Create one manually or import a JSON file.',
            style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Create Lorebook'),
                onPressed: _createNewBook,
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                icon: const Icon(Icons.file_download_outlined),
                label: const Text('Import JSON'),
                onPressed: _importLorebook,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEntriesList(BuildContext context, WidgetRef ref, Lorebook book, List<LoreEntry> entries) {
    return Container(
      color: AppColors.surface,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: _isSelectionMode
                ? Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${_selectedEntryIds.length} Selected',
                          style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _isSelectionMode = false;
                            _selectedEntryIds.clear();
                          });
                        },
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 8),
                      CupertinoButton(
                        color: AppColors.error,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        borderRadius: BorderRadius.circular(8),
                        child: const Row(
                          children: [
                            Icon(CupertinoIcons.trash, size: 14, color: Colors.white),
                            SizedBox(width: 4),
                            Text('Delete', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        onPressed: _selectedEntryIds.isEmpty
                            ? null
                            : () => _deleteSelectedEntries(book.id),
                      ),
                    ],
                  )
                : ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(40),
                      backgroundColor: AppColors.surfaceLight,
                    ),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Add Entry'),
                    onPressed: () {
                      _selectEntry(null, isCreatingNew: true);
                      if (MediaQuery.of(context).size.width <= 700) {
                        _showMobileEditorSheet(context, ref, book);
                      }
                    },
                  ),
          ),
          const Divider(height: 1, color: AppColors.border),
          Expanded(
            child: entries.isEmpty
                ? Center(
                    child: Text(
                      'No entries. Import a JSON or add manually.',
                      style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.builder(
                    itemCount: entries.length,
                    itemBuilder: (context, idx) {
                      final entry = entries[idx];
                      final isSelected = _selectedEntry?.id == entry.id;
                      final isChosen = _selectedEntryIds.contains(entry.id);

                      final Color? rowColor = _isSelectionMode
                          ? (isChosen ? AppColors.primary.withAlpha(25) : null)
                          : (isSelected ? AppColors.primary.withAlpha(20) : null);

                      return Container(
                        color: rowColor,
                        child: ListTile(
                          leading: _isSelectionMode
                              ? Icon(
                                  isChosen ? CupertinoIcons.checkmark_circle_fill : CupertinoIcons.circle,
                                  color: isChosen ? AppColors.primary : AppColors.textMuted,
                                  size: 20,
                                )
                              : (entry.isConstant
                                  ? Tooltip(
                                      message: 'Always Active',
                                      child: Icon(Icons.push_pin, size: 14, color: AppColors.secondary.withAlpha(200)),
                                    )
                                  : null),
                          title: Text(
                            entry.title,
                            style: AppTypography.titleSmall.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: isChosen ? FontWeight.bold : FontWeight.normal,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            entry.isConstant ? '📌 Always injected' : 'Keys: ${entry.keywords.join(", ")}',
                            style: AppTypography.bodySmall.copyWith(color: AppColors.textMuted),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: _isSelectionMode
                              ? null
                              : Icon(
                                  entry.enabled ? Icons.check_circle_outline : Icons.cancel_outlined,
                                  size: 16,
                                  color: entry.enabled ? AppColors.secondary : AppColors.textMuted,
                                ),
                          selected: _isSelectionMode ? isChosen : isSelected,
                          onTap: () {
                            if (_isSelectionMode) {
                              setState(() {
                                if (_selectedEntryIds.contains(entry.id)) {
                                  _selectedEntryIds.remove(entry.id);
                                  if (_selectedEntryIds.isEmpty) {
                                    _isSelectionMode = false;
                                  }
                                } else {
                                  _selectedEntryIds.add(entry.id);
                                }
                              });
                            } else {
                              _selectEntry(entry);
                              if (MediaQuery.of(context).size.width <= 700) {
                                _showMobileEditorSheet(context, ref, book);
                              }
                            }
                          },
                          onLongPress: () {
                            if (!_isSelectionMode) {
                              setState(() {
                                _isSelectionMode = true;
                                _selectedEntryIds.add(entry.id);
                              });
                            }
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailEditor(BuildContext context, WidgetRef ref, Lorebook book) {
    if (_selectedEntry == null && !_isCreatingNew) {
      return Center(
        child: Text(
          'Select an entry from the list or add a new one to edit.',
          style: AppTypography.bodyMedium.copyWith(color: AppColors.textMuted),
        ),
      );
    }

    return SingleChildScrollView(
      child: ResponsiveContainer(
        maxWidth: 800,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _selectedEntry == null ? 'New Lore Entry' : 'Edit Lore Entry',
              style: AppTypography.titleMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Entry Title / Name',
                border: OutlineInputBorder(),
              ),
              validator: (v) => v == null || v.trim().isEmpty ? 'Please enter a title' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _keywordsController,
              decoration: const InputDecoration(
                labelText: 'Primary Keywords (comma-separated)',
                hintText: 'e.g. city, palace, king',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _secondaryKeywordsController,
              decoration: const InputDecoration(
                labelText: 'Secondary Keywords (selective match, optional)',
                hintText: 'e.g. tour, map',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _contentController,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Injection Text Content',
                hintText: 'Describe the lore to inject...',
                border: OutlineInputBorder(),
              ),
              validator: (v) => v == null || v.trim().isEmpty ? 'Please enter entry content' : null,
            ),
            const SizedBox(height: 16),
            const Divider(color: AppColors.border),
            const SizedBox(height: 8),
            Text('Trigger Configs', style: AppTypography.titleSmall.copyWith(color: AppColors.textPrimary)),
            const SizedBox(height: 8),

            // Toggle Switches
            Wrap(
              spacing: 24,
              runSpacing: 12,
              children: [
                _buildSwitch('Enabled', _enabled, (val) => setState(() => _enabled = val)),
                _buildSwitch('Always Active', _isConstant, (val) => setState(() => _isConstant = val),
                    tooltip: 'Always inject regardless of keywords (constant: true)'),
                _buildSwitch('Case Sensitive', _caseSensitive, (val) => setState(() => _caseSensitive = val)),
                _buildSwitch('Whole Word Match', _wholeWord, (val) => setState(() => _wholeWord = val)),
                _buildSwitch('Use Regex Keys', _useRegex, (val) => setState(() => _useRegex = val)),
              ],
            ),
            const SizedBox(height: 16),

            // Priority slider
            Row(
              children: [
                Text('Insertion Priority: $_priority', style: AppTypography.bodyMedium),
                Expanded(
                  child: Slider(
                    value: _priority.toDouble(),
                    min: 0,
                    max: 100,
                    divisions: 100,
                    label: '$_priority',
                    onChanged: (val) {
                      setState(() => _priority = val.toInt());
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.save),
                  label: const Text('Save Entry'),
                  onPressed: () => _handleSaveEntry(context, ref, book),
                ),
                const SizedBox(width: 12),
                if (_selectedEntry != null)
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete'),
                    onPressed: () => _handleDeleteEntry(context, ref),
                  ),
              ],
            ),
            ],
          ),
        ),
      ),
    ),
  );
}

  Widget _buildSwitch(String label, bool value, ValueChanged<bool> onChanged, {String? tooltip}) {
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Switch(value: value, onChanged: onChanged),
        const SizedBox(width: 4),
        Text(label, style: AppTypography.bodyMedium),
      ],
    );
    if (tooltip != null) {
      return Tooltip(message: tooltip, child: row);
    }
    return row;
  }

  Future<void> _handleSaveEntry(BuildContext context, WidgetRef ref, Lorebook book) async {
    if (_formKey.currentState?.validate() == true) {
      final List<String> primaryKeys = _keywordsController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      final List<String> secondaryKeys = _secondaryKeywordsController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      final newEntry = LoreEntry(
        id: _selectedEntry?.id ?? const Uuid().v4(),
        bookId: book.id,
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        keywords: primaryKeys,
        secondaryKeywords: secondaryKeys,
        priority: _priority,
        enabled: _enabled,
        isConstant: _isConstant,
        caseSensitive: _caseSensitive,
        wholeWord: _wholeWord,
        useRegex: _useRegex,
        characterId: widget.characterId,
        tokenCount: (_contentController.text.trim().length / 4).ceil(),
      );

      final ops = ref.read(lorebookOpsProvider.notifier);
      await ops.saveEntry(newEntry);

      _selectEntry(null);
      if (context.mounted) {
        if (MediaQuery.of(context).size.width <= 700) {
          Navigator.of(context).pop();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Lore entry saved successfully')),
          );
        }
      }
    }
  }

  Future<void> _handleDeleteEntry(BuildContext context, WidgetRef ref) async {
    if (_selectedEntry == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Lore Entry'),
        content: Text('Are you sure you want to delete "${_selectedEntry!.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final ops = ref.read(lorebookOpsProvider.notifier);
      await ops.deleteEntry(_selectedEntry!.id, _selectedEntry!.bookId);
      _selectEntry(null);
      if (context.mounted && MediaQuery.of(context).size.width <= 700) {
        Navigator.of(context).pop();
      }
    }
  }

  void _showMobileEditorSheet(BuildContext context, WidgetRef ref, Lorebook book) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: FractionallySizedBox(
          heightFactor: 0.9,
          child: Column(
            children: [
              AppBar(
                title: const Text('Edit Entry'),
                leading: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              Expanded(child: _buildDetailEditor(context, ref, book)),
            ],
          ),
        ),
      ),
    );
  }
}
