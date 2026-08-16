import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../database/app_database.dart';
import '../../../../core/privacy/domain/entities/privacy_settings.dart';
import '../../../../core/privacy/presentation/providers/privacy_mode_provider.dart';
import '../../../qdi/presentation/providers/qdi_providers.dart';
import '../../data/services/tavily_islamic_search_service.dart';
import '../../data/services/duckduckgo_islamic_search_service.dart';
import '../../domain/services/web_evidence_verifier.dart';

final duckDuckGoIslamicSearchServiceProvider = Provider<DuckDuckGoIslamicSearchService>((ref) {
  return DuckDuckGoIslamicSearchService();
});

final tavilyIslamicSearchServiceProvider = Provider<TavilyIslamicSearchService>((ref) {
  return TavilyIslamicSearchService();
});

final webEvidenceVerifierProvider = Provider<WebEvidenceVerifier>((ref) {
  final knowledgeRepo = ref.watch(islamicKnowledgeRepositoryProvider);
  return WebEvidenceVerifier(knowledgeRepo: knowledgeRepo);
});

final tavilyApiKeyProvider = StateNotifierProvider<TavilyApiKeyNotifier, AsyncValue<String>>((ref) {
  final db = ref.watch(databaseProvider);
  return TavilyApiKeyNotifier(db);
});

class TavilyApiKeyNotifier extends StateNotifier<AsyncValue<String>> {
  final AppDatabase _db;
  static const _tavilyKeySetting = 'tavily_api_key';

  TavilyApiKeyNotifier(this._db) : super(const AsyncValue.loading()) {
    _loadKey();
  }

  Future<void> _loadKey() async {
    try {
      final query = _db.select(_db.appSettingsTable)..where((t) => t.key.equals(_tavilyKeySetting));
      final result = await query.getSingleOrNull();
      state = AsyncValue.data(result?.value ?? '');
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> setApiKey(String key) async {
    final cleanKey = key.trim();
    state = AsyncValue.data(cleanKey);
    await _db.into(_db.appSettingsTable).insertOnConflictUpdate(
      AppSettingsTableCompanion.insert(
        key: _tavilyKeySetting,
        value: cleanKey,
      ),
    );
  }
}

/// Tracks per-turn user permission when PrivacyMode is askBeforeWeb
final turnWebSearchPermissionProvider = StateProvider<bool?>((ref) => null);

final isWebSearchAllowedProvider = Provider<bool>((ref) {
  final privacy = ref.watch(privacySettingsProvider).value;
  if (privacy == null) return false;
  if (privacy.mode == PrivacyMode.privateOnly) return false;
  if (privacy.mode == PrivacyMode.webEnabled) return true;
  if (privacy.mode == PrivacyMode.askBeforeWeb) {
    final turnPermission = ref.watch(turnWebSearchPermissionProvider);
    return turnPermission == true;
  }
  return false;
});
