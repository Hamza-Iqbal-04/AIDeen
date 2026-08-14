import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/session_statistics.dart';
import '../../../model_backend/presentation/providers/model_providers.dart';

class SessionStatsNotifier extends Notifier<SessionStatistics> {
  @override
  SessionStatistics build() {
    return const SessionStatistics();
  }

  void updatePreGenerationStats(SessionStatistics preGenStats) {
    state = preGenStats.copyWith(
      timeToFirstToken: state.timeToFirstToken,
      tokensPerSecond: state.tokensPerSecond,
    );
  }

  void updateInferenceStats(double tft, double tps) {
    state = state.copyWith(
      timeToFirstToken: Duration(milliseconds: (tft * 1000).round()),
      tokensPerSecond: tps,
    );
  }
}

final sessionStatsProvider = NotifierProvider<SessionStatsNotifier, SessionStatistics>(() {
  return SessionStatsNotifier();
});
