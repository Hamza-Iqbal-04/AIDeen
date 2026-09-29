import 'package:drift/drift.dart';
import '../../../../database/app_database.dart';
import '../../../prompt_engine/domain/models/citation_record.dart';
import '../../domain/entities/chat_session.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/history_summary.dart';

class ChatLocalDatasource {
  final AppDatabase _db;

  ChatLocalDatasource(this._db);

  // Mappers: Database to Domain
  ChatSession _mapToDomainSession(ChatsTableData row) {
    return ChatSession(
      id: row.id,
      characterId: row.characterId,
      title: row.title,
      userName: row.userName,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  ChatMessage _mapToDomainMessage(MessagesTableData row) {
    int tokens = row.tokenCount;
    if (tokens == 0 && row.content.isNotEmpty) {
      tokens = row.content.length ~/ 4;
    }
    return ChatMessage(
      id: row.id,
      chatId: row.chatId,
      role: row.role,
      content: row.content,
      tokenCount: tokens,
      isSummary: row.isSummary,
      storyKnowledgeProcessed: row.storyKnowledgeProcessed,
      createdAt: row.createdAt,
    );
  }

  HistorySummary _mapToDomainSummary(HistorySummariesTableData row) {
    int tokens = row.tokenCount;
    if (tokens == 0 && row.content.isNotEmpty) {
      tokens = row.content.length ~/ 4;
    }
    return HistorySummary(
      id: row.id,
      chatId: row.chatId,
      content: row.content,
      tokenCount: tokens,
      messagesCompressed: row.messagesCompressed,
      isManuallyEdited: row.isManuallyEdited,
      generatedAt: row.generatedAt,
    );
  }

  // Mappers: Domain to Companion
  ChatsTableCompanion _mapToSessionCompanion(ChatSession session) {
    return ChatsTableCompanion(
      id: Value(session.id),
      characterId: Value(session.characterId),
      title: Value(session.title),
      userName: Value(session.userName),
      createdAt: Value(session.createdAt),
      updatedAt: Value(session.updatedAt),
    );
  }

  MessagesTableCompanion _mapToMessageCompanion(ChatMessage message) {
    return MessagesTableCompanion(
      id: Value(message.id),
      chatId: Value(message.chatId),
      role: Value(message.role),
      content: Value(message.content),
      tokenCount: Value(message.tokenCount),
      isSummary: Value(message.isSummary),
      storyKnowledgeProcessed: Value(message.storyKnowledgeProcessed),
      createdAt: Value(message.createdAt),
    );
  }

  HistorySummariesTableCompanion _mapToSummaryCompanion(HistorySummary summary) {
    return HistorySummariesTableCompanion(
      id: Value(summary.id),
      chatId: Value(summary.chatId),
      content: Value(summary.content),
      tokenCount: Value(summary.tokenCount),
      messagesCompressed: Value(summary.messagesCompressed),
      isManuallyEdited: Value(summary.isManuallyEdited),
      generatedAt: Value(summary.generatedAt),
    );
  }

  // Session Operations
  Future<List<ChatSession>> getChats({String? characterId}) async {
    final selectQuery = _db.select(_db.chatsTable);
    if (characterId != null) {
      selectQuery.where((tbl) => tbl.characterId.equals(characterId));
    }
    
    final rows = await selectQuery.get();
    final list = rows.map(_mapToDomainSession).toList();
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  Future<ChatSession?> getChatById(String id) async {
    final row = await (_db.select(_db.chatsTable)..where((tbl) => tbl.id.equals(id))).getSingleOrNull();
    return row != null ? _mapToDomainSession(row) : null;
  }

  Future<void> saveChat(ChatSession session) async {
    await _db.into(_db.chatsTable).insertOnConflictUpdate(_mapToSessionCompanion(session));
  }

  Future<void> deleteChat(String id) async {
    await (_db.delete(_db.chatsTable)..where((tbl) => tbl.id.equals(id))).go();
    await deleteCitationsForChat(id);
  }

  // Message Operations
  Future<List<ChatMessage>> getMessages(String chatId) async {
    final rows = await (_db.select(_db.messagesTable)
          ..where((tbl) => tbl.chatId.equals(chatId))
          ..orderBy([(tbl) => OrderingTerm(expression: tbl.createdAt, mode: OrderingMode.asc)]))
        .get();
    return rows.map(_mapToDomainMessage).toList();
  }

  Future<void> saveMessage(ChatMessage message) async {
    await _db.into(_db.messagesTable).insertOnConflictUpdate(_mapToMessageCompanion(message));
  }

  Future<void> deleteMessage(String id) async {
    await (_db.delete(_db.messagesTable)..where((tbl) => tbl.id.equals(id))).go();
    await deleteCitationsForMessage(id);
  }

  // Citation Operations
  Future<List<CitationRecord>> getCitations(String chatId) async {
    try {
      final rows = await _db.customSelect(
        'SELECT id, chat_id, message_id, source_id, source_origin, title, subtitle, claimed_text, actual_text, status, failure_reason, created_at '
        'FROM citations_table WHERE chat_id = ? ORDER BY created_at ASC',
        variables: [Variable.withString(chatId)],
      ).get();

      return rows.map((r) {
        return CitationRecord(
          id: r.read<String>('id'),
          chatId: r.read<String>('chat_id'),
          messageId: r.read<String>('message_id'),
          sourceId: r.read<String>('source_id'),
          sourceOrigin: r.read<String>('source_origin'),
          title: r.read<String>('title'),
          subtitle: r.readNullable<String>('subtitle'),
          claimedText: r.readNullable<String>('claimed_text'),
          actualText: r.readNullable<String>('actual_text'),
          status: CitationStatus.values.firstWhere(
            (e) => e.name == r.read<String>('status'),
            orElse: () => CitationStatus.verified,
          ),
          failureReason: r.readNullable<String>('failure_reason'),
          createdAt: DateTime.fromMillisecondsSinceEpoch(r.read<int>('created_at')),
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCitations(List<CitationRecord> citations) async {
    if (citations.isEmpty) return;
    try {
      await _db.batch((batch) {
        for (final c in citations) {
          _db.customInsert(
            'INSERT OR REPLACE INTO citations_table '
            '(id, chat_id, message_id, source_id, source_origin, title, subtitle, claimed_text, actual_text, status, failure_reason, created_at) '
            'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
            variables: [
              Variable.withString(c.id),
              Variable.withString(c.chatId),
              Variable.withString(c.messageId),
              Variable.withString(c.sourceId),
              Variable.withString(c.sourceOrigin),
              Variable.withString(c.title),
              Variable.withString(c.subtitle ?? ''),
              Variable.withString(c.claimedText ?? ''),
              Variable.withString(c.actualText ?? ''),
              Variable.withString(c.status.name),
              Variable.withString(c.failureReason ?? ''),
              Variable.withInt(c.createdAt.millisecondsSinceEpoch),
            ],
          );
        }
      });
    } catch (_) {}
  }

  Future<void> deleteCitationsForMessage(String messageId) async {
    try {
      await _db.customStatement(
        'DELETE FROM citations_table WHERE message_id = ?',
        [messageId],
      );
    } catch (_) {}
  }

  Future<void> deleteCitationsForChat(String chatId) async {
    try {
      await _db.customStatement(
        'DELETE FROM citations_table WHERE chat_id = ?',
        [chatId],
      );
    } catch (_) {}
  }

  // Summary Operations
  Future<List<HistorySummary>> getHistorySummaries(String chatId) async {
    final rows = await (_db.select(_db.historySummariesTable)
          ..where((tbl) => tbl.chatId.equals(chatId))
          ..orderBy([(tbl) => OrderingTerm(expression: tbl.generatedAt, mode: OrderingMode.asc)]))
        .get();
    return rows.map(_mapToDomainSummary).toList();
  }

  Future<void> saveHistorySummary(HistorySummary summary) async {
    await _db.into(_db.historySummariesTable).insertOnConflictUpdate(_mapToSummaryCompanion(summary));
  }

  Future<void> deleteHistorySummary(String id) async {
    await (_db.delete(_db.historySummariesTable)..where((tbl) => tbl.id.equals(id))).go();
  }
}
