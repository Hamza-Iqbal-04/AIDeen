import 'package:flutter_test/flutter_test.dart';
import 'package:aideen/features/hardware/domain/services/device_performance_profile_service.dart';
import 'package:aideen/features/prompt_engine/domain/services/islamic_context_pruner.dart';
import 'package:aideen/features/prompt_engine/domain/services/islamic_prompt_formatter.dart';
import 'package:aideen/features/prompt_engine/domain/services/smooth_stream_buffer.dart';

void main() {
  group('Phase 13: Mobile Optimization (12GB RAM, Metal GPU & Smooth Streaming) Tests', () {
    test('DevicePerformanceProfileService configures full Metal GPU offloading for iPhone 17 Air (12GB)', () {
      final profile12gb = DevicePerformanceProfileService.profile12GB;

      expect(profile12gb.tier, equals(DeviceMemoryTier.extreme12GB));
      expect(profile12gb.gpuLayers, equals(99)); // 100% Metal GPU offloading
      expect(profile12gb.contextLength, equals(8192));
      expect(profile12gb.threads, equals(4));
      expect(profile12gb.batchSize, equals(512));
      expect(profile12gb.enableFlashAttention, isTrue);
      expect(profile12gb.enableKvCacheReuse, isTrue);

      final profile8gb = DevicePerformanceProfileService.getProfile(DeviceMemoryTier.high8GB);
      expect(profile8gb.contextLength, equals(4096));

      final profile6gb = DevicePerformanceProfileService.getProfile(DeviceMemoryTier.balanced6GB);
      expect(profile6gb.gpuLayers, equals(32));
      expect(profile6gb.contextLength, equals(2048));
    });

    test('IslamicContextPruner preserves System Policy and Canonical Evidence Block under tight budgets', () {
      final systemPrompt = 'You are AIDeen, an authentic Islamic AI assistant.';
      final evidenceBlock = '[CANONICAL ISLAMIC EVIDENCE]\n[Quran 2:255] Allahu la ilaha illa Huwa...\n[Hadith Bukhari #1] Actions are by intentions';
      final currentUserMessage = 'Explain the spiritual significance of Ayat al-Kursi in depth.';

      // Generate 20 long multi-turn history messages
      final history = List.generate(
        20,
        (i) => ChatMessageTurn(
          role: i % 2 == 0 ? 'user' : 'assistant',
          content: 'This is historical conversation turn number $i discussing extensive details of Islamic jurisprudence and classical history with many words.',
        ),
      );

      // Prune with a tight 500 token budget
      final pruned = IslamicContextPruner.prune(
        systemPrompt: systemPrompt,
        evidenceBlock: evidenceBlock,
        conversationHistory: history,
        currentUserMessage: currentUserMessage,
        maxContextTokens: 600,
        reserveTokensForGeneration: 100,
      );

      // Mandatory evidence & system core MUST be preserved intact
      expect(pruned.systemPrompt, equals(systemPrompt));
      expect(pruned.evidenceBlock, equals(evidenceBlock));
      expect(pruned.currentUserMessage, equals(currentUserMessage));

      // Oldest turns must be pruned to strictly fit within budget
      expect(pruned.prunedTurnsCount, greaterThan(0));
      expect(pruned.totalEstimatedTokens, lessThanOrEqualTo(500));
      expect(pruned.retainedHistory.length, lessThan(history.length));
    });

    test('SmoothStreamBuffer paces token bursts into smooth chunks without losing characters', () async {
      final buffer = SmoothStreamBuffer(flushInterval: const Duration(milliseconds: 10));

      final rawTokens = ['Bismillah', ' ir-Rahman', ' ir-Rahim', '.\n', 'Ayat ', 'al-Kursi ', 'is ', 'the ', 'greatest ', 'verse.'];
      final rawStream = Stream.fromIterable(rawTokens);

      final smoothedStream = buffer.transform(rawStream);
      final emittedChunks = await smoothedStream.toList();

      final fullReconstructedText = emittedChunks.join('');
      expect(fullReconstructedText, equals(rawTokens.join('')));
      expect(emittedChunks.isNotEmpty, isTrue);
    });
  });
}
