import '../../../model_backend/domain/repositories/model_repository.dart';
import '../../../model_backend/domain/entities/sampling_params.dart';
import '../../../model_backend/domain/entities/model_info.dart';
import '../../domain/entities/story_knowledge_result.dart';
import '../../domain/repositories/story_knowledge_repository.dart';
import '../../domain/entities/story_knowledge.dart';
import '../../../chat/domain/entities/chat_message.dart';
import '../../../chat/data/models/prompt_assembler.dart';
import '../../../settings/presentation/providers/chat_defaults_provider.dart';
import '../../../entity_detection/domain/repositories/chat_detected_entities_repository.dart';
import '../../../prompt_engine/domain/services/entity_resolver.dart';
import '../../../memory/domain/entities/memory_entry.dart';
import 'story_knowledge_logger.dart';
import 'generator_queue_manager.dart';
import 'story_summary_generator.dart';
import 'dart:developer' as developer;

typedef ExtractionOutcome = ({
  StoryKnowledgeResult result,
  StoryKnowledgeClassification classification,
  Set<String> writtenTitles,
  int acceptedCount,
  int rejectedCount,
  List<String> rejectionReasons,
  String rawPrompt,
  String rawResponse,
  String? errorMessage,
});
typedef ParsedProposition = ({String text, String evidence});
typedef ParsedBullet = ({String rawBullet, String? type, List<ParsedProposition> propositions});
typedef ParsedSection = ({String title, List<ParsedBullet> bullets, bool isNew, String category});

const double kMinimumStoryKnowledgeConfidence = 0.70;

class AnchoredEntityTarget {
  final String? existingId;
  final String title;
  final String category;
  final List<String> keywords;
  final String existingContent;
  final bool isProtected;

  AnchoredEntityTarget({
    this.existingId,
    required this.title,
    required this.category,
    required this.keywords,
    this.existingContent = '',
    this.isProtected = false,
  });
}

class StoryKnowledgeGenerator {
  // Developer mode for detailed extraction tracing
  static const bool debugExtraction = true;
  final ModelRepository modelRepo;
  final StoryKnowledgeRepository skRepo;
  final StoryKnowledgeLogger logger;
  final GeneratorQueueManager queueManager;
  final ChatDetectedEntitiesRepository? detectedEntitiesRepo;
  final EntityResolver? entityResolver;
  final StorySummaryGenerator? summaryGenerator;

  StoryKnowledgeGenerator({
    required this.modelRepo,
    required this.skRepo,
    required this.logger,
    required this.queueManager,
    this.detectedEntitiesRepo,
    this.entityResolver,
    this.summaryGenerator,
  });

  Future<void> _logFinalDiagnosis({
    required String chatId,
    required String prompt,
    required String response,
    required String stage1Status,
    required String stage2Status,
    required String stage3Status,
    required String stage4Status,
    required String stage5Status,
    required int acceptedCount,
    required int rejectedCount,
    required List<String> rejectionReasons,
    required List<String> rejectedEntries,
    required StoryKnowledgeClassification classification,
    String? error,
    String? storySummaryDiagnostics,
  }) async {
    developer.log('\n[StoryKnowledge]\nStage 1 - Build Prompt\n$stage1Status\n\nStage 2 - Model Generation\n$stage2Status\n\nStage 3 - Parse Response\n$stage3Status\n\nStage 4 - Structural Validation\n$stage4Status\n\nStage 5 - Database Write\n$stage5Status\n\nStory Summary\n${storySummaryDiagnostics ?? 'Not Run'}\n\nFinal Result: ${classification.label}', name: 'StoryKnowledgeDiagnostics');
    await logger.logExtraction(
      chatId: chatId,
      prompt: prompt,
      response: response,
      classification: classification,
      stage1Status: stage1Status,
      stage2Status: stage2Status,
      stage3Status: stage3Status,
      acceptedCount: acceptedCount,
      rejectedCount: rejectedCount,
      rejectionReasons: rejectionReasons,
      rejectedEntries: rejectedEntries,
      stage5Status: '$stage5Status\n\nStory Summary\n${storySummaryDiagnostics ?? 'Not Run'}',
      error: error,
    );
  }

  /// Extracts structured knowledge facts from the latest turn and persists them.
  Future<ExtractionOutcome> extractAndApply({
    required String chatId,
    required List<ChatMessage> removedChunk,
    required ChatDefaultsState chatDefaults,
    EntityResolver? entityResolver,
    String? activeCharacterName,
  }) async {
    if (removedChunk.isEmpty) {
      return (
        result: StoryKnowledgeResult.noKnowledge,
        classification: StoryKnowledgeClassification.skippedNoKnowledge,
        writtenTitles: const <String>{},
        acceptedCount: 0,
        rejectedCount: 0,
        rejectionReasons: const <String>[],
        rawPrompt: '',
        rawResponse: '',
        errorMessage: null,
      );
    }

    return await queueManager.queueTask<ExtractionOutcome>(() async {
      String stage1Status = 'Pending';
      String stage2Status = 'Pending';
      String stage3Status = 'Pending';
      String stage4Status = 'Pending';
      String stage5Status = 'Pending';

      int acceptedCount = 0;
      int rejectedCount = 0;
      List<String> rejectionReasons = [];
      List<String> rejectedEntries = [];

      StoryKnowledgeClassification classification = StoryKnowledgeClassification.skippedNoKnowledge;
      StoryKnowledgeResult result = StoryKnowledgeResult.noKnowledge;

      if (!modelRepo.isLoaded) {
        developer.log('Skipping extraction: No GGUF model loaded.', name: 'StoryKnowledgeGenerator');
        return (
          result: StoryKnowledgeResult.noKnowledge,
          classification: StoryKnowledgeClassification.skippedNoKnowledge,
          writtenTitles: const <String>{},
          acceptedCount: 0,
          rejectedCount: 0,
          rejectionReasons: const <String>[],
          rawPrompt: '',
          rawResponse: '',
          errorMessage: 'No GGUF model loaded.',
        );
      }

      ModelInfo? skModelInfo = modelRepo.activeModel;

      if (chatDefaults.skModelProvider == 'dedicated' && chatDefaults.skDedicatedModelId.isNotEmpty) {
        try {
          final discovered = await modelRepo.discoverModels();
          skModelInfo = discovered.cast<ModelInfo?>().firstWhere(
            (m) => m?.path == chatDefaults.skDedicatedModelId, 
            orElse: () => modelRepo.activeModel
          );
        } catch (e) {
          developer.log('Failed to discover dedicated model. Falling back to active model.', name: 'StoryKnowledgeGenerator', error: e);
        }
      }

      if (skModelInfo == null) {
        developer.log('Skipping extraction: No active model info found.', name: 'StoryKnowledgeGenerator');
        return (
          result: StoryKnowledgeResult.noKnowledge,
          classification: StoryKnowledgeClassification.skippedNoKnowledge,
          writtenTitles: const <String>{},
          acceptedCount: 0,
          rejectedCount: 0,
          rejectionReasons: const <String>[],
          rawPrompt: '',
          rawResponse: '',
          errorMessage: 'No active model info found.',
        );
      }

      String prompt = '';
      List<AnchoredEntityTarget> anchoredTargets = [];
      String anchorDiagnosticLog = '';
      try {
        final anchorResult = await _anchorEntities(
          chatId: chatId,
          removedChunk: removedChunk,
          entityResolver: entityResolver,
          activeCharacterName: activeCharacterName,
        );
        anchoredTargets = anchorResult.$1;
        anchorDiagnosticLog = anchorResult.$2;

        final modifiableTargets = anchoredTargets.where((t) => !t.isProtected).toList();

        String previousSummary = 'No previous summary exists.';
        if (summaryGenerator != null) {
          try {
            final previousEntry = await summaryGenerator!.memoryRepo.getMemoryById('summary_$chatId');
            if (previousEntry != null && previousEntry.content.trim().isNotEmpty) {
              previousSummary = previousEntry.content.trim();
            }
          } catch (e) {
            developer.log('Failed to fetch previous summary for prompt: $e', name: 'StoryKnowledgeGenerator');
          }
        }

        final instruction = _buildPrompt(removedChunk, modifiableTargets, previousSummary);
        prompt = PromptAssembler.formatSingleInstruction(
          format: skModelInfo.promptFormatOverride ?? skModelInfo.detectedFormat,
          instruction: instruction,
          customTemplate: skModelInfo.customPromptTemplate,
          assistantPrefill: null,
        );
        
        stage1Status = '✅ Success';
        developer.log('✅ Success', name: 'StoryKnowledgeTrace');
      } catch (e, stack) {
        stage1Status = '❌ Exception: $e';
        classification = StoryKnowledgeClassification.backendError;
        await _logFinalDiagnosis(
          chatId: chatId, prompt: prompt, response: '',
          stage1Status: stage1Status, stage2Status: stage2Status, stage3Status: stage3Status,
          stage4Status: stage4Status, stage5Status: stage5Status,
          acceptedCount: 0, rejectedCount: 0, rejectionReasons: [], rejectedEntries: [],
          classification: classification, error: '$e\n$stack',
        );
        throw StoryKnowledgeDiagnosticException(classification, 'Stage 1 Build Prompt failed: $e', originalError: e, rawPrompt: prompt, rawResponse: '');
      }

      if (debugExtraction) {
        developer.log('--- START STORY KNOWLEDGE EXTRACTION TRACE ---', name: 'ExtractionTrace');
        developer.log('Exact Prompt Sent to Model:\n$prompt', name: 'ExtractionTrace');
      }

      String rawText = '';
      try {
        if (modelRepo.currentOwner == GenerationOwner.assistant) {
          throw GenerationPreemptedException('Assistant is active.');
        }

        developer.log('Story Knowledge generation started.', name: 'StoryKnowledgeTrace');
        final stream = modelRepo.generate(
          prompt,
          const SamplingParams(
            temperature: 0.1,
            topP: 0.9,
            topK: 40,
          ),
          stopSequences: const [
            '</s>',
            '<|eot_id|>',
            '<|im_end|>',
            '<|end_of_text|>',
            '<|end|>',
            '[/INST]',
            '<end_of_turn>',
            '<step>',
            'User:'
          ],
          owner: GenerationOwner.storyKnowledge,
        );

        final buffer = StringBuffer();
        await for (final chunk in stream) {
          buffer.write(chunk);
        }
        rawText = buffer.toString();
        
        stage2Status = '✅ Success';
        developer.log('Model generation completes.', name: 'ExtractionTrace');
      } on GenerationPreemptedException catch (e) {
        stage2Status = '❌ Generation Cancelled: $e';
        classification = StoryKnowledgeClassification.generationCancelled;
        result = StoryKnowledgeResult.preempted;
        await _logFinalDiagnosis(
          chatId: chatId, prompt: prompt, response: rawText,
          stage1Status: stage1Status, stage2Status: stage2Status, stage3Status: stage3Status,
          stage4Status: stage4Status, stage5Status: stage5Status,
          acceptedCount: 0, rejectedCount: 0, rejectionReasons: [], rejectedEntries: [],
          classification: classification,
        );
        return (
          result: result,
          classification: classification,
          writtenTitles: const <String>{},
          acceptedCount: 0,
          rejectedCount: 0,
          rejectionReasons: const <String>[],
          rawPrompt: prompt,
          rawResponse: rawText,
          errorMessage: '$e',
        );
      } catch (e, stack) {
        final errStr = e.toString().toLowerCase();
        if (errStr.contains('timeout')) {
          classification = StoryKnowledgeClassification.generationTimeout;
          stage2Status = '❌ Generation Timeout: $e';
        } else if (errStr.contains('cancel') || errStr.contains('preempt') || errStr.contains('abort')) {
          classification = StoryKnowledgeClassification.generationCancelled;
          stage2Status = '❌ Generation Cancelled: $e';
        } else {
          classification = StoryKnowledgeClassification.backendError;
          stage2Status = '❌ Backend Error: $e';
        }
        await _logFinalDiagnosis(
          chatId: chatId, prompt: prompt, response: rawText,
          stage1Status: stage1Status, stage2Status: stage2Status, stage3Status: stage3Status,
          stage4Status: stage4Status, stage5Status: stage5Status,
          acceptedCount: 0, rejectedCount: 0, rejectionReasons: [], rejectedEntries: [],
          classification: classification, error: '$e\n$stack',
        );
        throw StoryKnowledgeDiagnosticException(classification, 'Stage 2 Model Generation failed: $e', originalError: e, rawPrompt: prompt, rawResponse: rawText);
      }

      if (debugExtraction) {
        developer.log('Raw Model Response:\n$rawText', name: 'ExtractionTrace');
      }

      String storyKnowledgeText = rawText;
      String? storySummaryText;
      
      final summarySplit = rawText.split(RegExp(r'===\s*STORY SUMMARY\s*==='));
      if (summarySplit.length > 1) {
        storyKnowledgeText = summarySplit[0].trim();
        storySummaryText = summarySplit[1].trim();
      } else {
        developer.log('Warning: Model forgot "=== STORY SUMMARY ===" delimiter.', name: 'StoryKnowledgeTrace');
      }

      List<ParsedSection> sections = [];
      try {
        sections = _parseSectionResponse(storyKnowledgeText);
        stage3Status = '✅ Success (parsed ${sections.length} sections)';
        developer.log('Story Knowledge parsed ${sections.length} section updates.', name: 'StoryKnowledgeTrace');
      } catch (e, stack) {
        stage3Status = '❌ Parser Error: $e';
        classification = StoryKnowledgeClassification.parserError;
        await _logFinalDiagnosis(
          chatId: chatId, prompt: prompt, response: rawText,
          stage1Status: stage1Status, stage2Status: stage2Status, stage3Status: stage3Status,
          stage4Status: stage4Status, stage5Status: stage5Status,
          acceptedCount: 0, rejectedCount: 0, rejectionReasons: [], rejectedEntries: [],
          classification: classification, error: '$e\n$stack',
        );
        throw StoryKnowledgeDiagnosticException(classification, 'Stage 3 Parse Response failed: $e', originalError: e, rawPrompt: prompt, rawResponse: rawText);
      }
      final List<StoryKnowledge> toUpsert = [];
      final List<String> allAcceptedPropositions = [];

      final transcript = removedChunk.map((m) => m.content).join(' ');

      int statSceneChoreography = 0;
      int statTemporaryEmotion = 0;
      int statDialogue = 0;
      int statPhysicalIntimacy = 0;
      int statInsufficientGrounding = 0;
      int statProtectedEntity = 0;
      int statMerges = 0;
      int statNewWrites = 0;
      int statNoOps = 0;

      if (sections.isEmpty) {
        stage4Status = 'Skipped (no sections generated)';
        classification = StoryKnowledgeClassification.skippedNoKnowledge;
      } else {

        for (final section in sections) {
          final secTitleLower = _normalizeTitle(section.title);
          final target = _findMatchingTarget(section.title, anchoredTargets);
          
          final rawTitle = section.title;
          final normTitle = _normalizeTitle(rawTitle);

          if (target == null && debugExtraction) {
            developer.log('Entity matching failed for section: "${section.title}"', name: 'ExtractionValidation');
          }

          List<String> validBullets = [];
          List<String> validBulletLogs = [];
          double totalConfidence = 0.0;

          for (final parsedBullet in section.bullets) {
            final rawBullet = parsedBullet.rawBullet;

            // Proposition Verification
            final validPropositions = <String>[];
            final invalidPropositions = <String>[];
            bool hasMissingEvidence = false;
            
            if (parsedBullet.propositions.isNotEmpty) {
              for (final prop in parsedBullet.propositions) {
                if (prop.evidence == 'None' || prop.evidence.isEmpty) {
                  invalidPropositions.add('${prop.text} (No Evidence)');
                  hasMissingEvidence = true;
                } else {
                  // Handle multiple evidence pieces separated by /
                  final snippets = prop.evidence.split('/').map((e) => e.trim().replaceAll('"', '')).where((e) => e.isNotEmpty).toList();
                  bool anySnippetFailed = false;
                  
                  for (final snippet in snippets) {
                    final evidenceNorm = _normalizeEvidence(snippet);
                    final transcriptNorm = _normalizeEvidence(transcript);
                    if (evidenceNorm.isEmpty) continue;
                    
                    if (!transcriptNorm.contains(evidenceNorm)) {
                      final evWords = evidenceNorm.split(' ').where((w) => w.isNotEmpty).toSet();
                      final transcriptWords = transcriptNorm.split(' ').where((w) => w.isNotEmpty).toSet();
                      
                      if (evWords.isNotEmpty) {
                        final intersection = evWords.intersection(transcriptWords).length;
                        if (intersection / evWords.length < 0.70) {
                          anySnippetFailed = true;
                          break;
                        }
                      } else {
                        anySnippetFailed = true;
                        break;
                      }
                    }
                  }
                  if (!anySnippetFailed && snippets.isNotEmpty) {
                    validPropositions.add(prop.text);
                  } else {
                    invalidPropositions.add('${prop.text} (Evidence not found in transcript)');
                    hasMissingEvidence = true;
                  }
                }
              }
            } else {
              // Fallback to old behavior if LLM failed to format propositions
              validPropositions.add(rawBullet);
            }

            // Generate sanitized bullet
            String finalBulletText = rawBullet;
            if (hasMissingEvidence) {
               if (validPropositions.isNotEmpty) {
                 finalBulletText = validPropositions.join(' ');
               } else {
                 validPropositions.clear(); 
               }
            }

            List<String> validatorChain = [];
            bool isRejected = false;

            // 1. Entity Match
            bool entityMatchPassed = false;
            String category = parsedBullet.type ?? 'Enduring Fact';

            if (target != null) {
              entityMatchPassed = true;
            } else if (category.toLowerCase() == 'relationship') {
               final entities = rawTitle.split(RegExp(r'\s+(and|\+|↔)\s+', caseSensitive: false));
               if (entities.length >= 2) {
                 bool allGrounded = true;
                 for (final e in entities) {
                   final entityNorm = _normalizeTitle(e.trim());
                   bool grounded = false;
                   if (_isWordMatch(transcript, e.trim()) || transcript.toLowerCase().contains(entityNorm.split(' ').first)) {
                     grounded = true;
                   } else if (_findMatchingTarget(e.trim(), anchoredTargets) != null) {
                     grounded = true;
                   }
                   if (!grounded) {
                     allGrounded = false;
                     break;
                   }
                 }
                 if (allGrounded) entityMatchPassed = true;
               }
            } else if (category.toLowerCase() == 'event') {
               final titleTokens = rawTitle.toLowerCase().split(' ').where((w) => w.length > 3 && !['battle', 'the', 'of', 'and'].contains(w)).toList();
               bool allGrounded = true;
               for (final t in titleTokens) {
                 if (!transcript.toLowerCase().contains(t) && _findMatchingTarget(t, anchoredTargets) == null) {
                   allGrounded = false;
                   break;
                 }
               }
               if (allGrounded || titleTokens.isEmpty) {
                 entityMatchPassed = true;
               }
            } else if (category.toLowerCase() == 'world' || category.toLowerCase() == 'goal' || category.toLowerCase() == 'secret' || category.toLowerCase() == 'status' || category.toLowerCase() == 'location' || category.toLowerCase() == 'item') {
               entityMatchPassed = true;
            }

            if (entityMatchPassed) {
              validatorChain.add('✓ Entity Match');
            } else {
              validatorChain.add('✗ Entity Match');
              isRejected = true;
            }

            // 1b. First-Person Rejection
            final firstPersonRegex = RegExp(r'\b(i|me|my|mine|you|your|yours|we|our)\b', caseSensitive: false);
            if (!isRejected && firstPersonRegex.hasMatch(finalBulletText.toLowerCase())) {
               validatorChain.add('✗ First-Person Validation\n    Reason:\n    Unresolved first/second-person pronoun');
               isRejected = true;
               statInsufficientGrounding++;
            }

            // 2. Proposition Grounding
            if (!isRejected) {
                if (validPropositions.isEmpty) {
                  isRejected = true;
                  validatorChain.add('✗ Grounding\n    Reason:\n    Unsupported Propositions');
                  statInsufficientGrounding++;
                }
            }

            // 3. Factual Grounding (Unknown Entities)
            late FactualGroundingDetails groundingDetails;
            if (!isRejected) {
                groundingDetails = _calculateBulletGroundingDetails(
                  bullet: finalBulletText,
                  transcript: transcript,
                  anchoredTargets: anchoredTargets,
                  activeCharacterName: activeCharacterName,
                  entityResolver: entityResolver,
                );
                if (!groundingDetails.isGrounded) {
                  validatorChain.add('✗ Grounding\n    Reason:\n    ${groundingDetails.failureReason}');
                  isRejected = true;
                  statInsufficientGrounding++;
                } else {
                  validatorChain.add('✓ Grounding');
                }
            } else {
                // Mock grounding details if already rejected so confidence logic doesn't crash
                groundingDetails = FactualGroundingDetails(
                  isGrounded: false, failureReason: '', properNounsChecked: [], properNounsFailed: [], contentWords: [], matchedContentWords: [], missingContentWords: [], overlapRatio: 1.0, requiredRatio: 1.0
                );
            }

            // 4. Protected Entry
            if (!isRejected && target != null) {
              if (target.isProtected) {
                validatorChain.add('✗ Protected Entry\n    Reason:\n    Protected Entity');
                isRejected = true;
                statProtectedEntity++;
              } else if (target.category.toLowerCase() == 'event') {
                validatorChain.add('✗ Protected Entry\n    Reason:\n    Immutable Event');
                isRejected = true;
                statProtectedEntity++;
              } else {
                validatorChain.add('✓ Protected Entry');
              }
            }

            // Semantic Categorization runs strictly on the final sanitized text
            final lower = finalBulletText.toLowerCase();

            final sceneRegex = RegExp(r'\b(walks?|walking|walked|enters?|entering|entered|sits?|sitting|sat|leaves?|leaving|left|approaches?|approaching|approached|loiters?|loitering|loitered|waits?|waiting|waited|hangs? back|hanging back|hung back|watches?|watching|watched|observes?|observing|observed|glances?|glancing|glanced|looks? around|looking around|looked around)\b');
            final emotionRegex = RegExp(r'\b(smile|smiles|smiling|smiled|blush|blushes|blushing|blushed|nervous|embarrassed|arousal|aroused|surprise|surprised|sigh|sighs|sighing|sighed|laugh|laughs|laughing|laughed|frown|frowns|frowning|frowned)\b');
            final intimacyRegex = RegExp(r'\b(kiss|kisses|kissing|kissed|hug|hugs|hugging|hugged|embrace|embraces|embracing|embraced|caress|caresses|caressing|caressed|touch|touches|touching|touched)\b');
            final actionRegex = RegExp(r'\b(take|takes|taking|took|give|gives|giving|gave|grab|grabs|grabbing|grabbed|drop|drops|dropping|dropped|eat|eats|eating|ate|drink|drinks|drinking|drank)\b');

            if (sceneRegex.hasMatch(lower)) {
              category = 'Scene Choreography';
              if (!isRejected) statSceneChoreography++;
            } else if (emotionRegex.hasMatch(lower)) {
              category = 'Temporary Emotion';
              if (!isRejected) statTemporaryEmotion++;
            } else if (intimacyRegex.hasMatch(lower)) {
              category = 'Physical Intimacy';
              if (!isRejected) statPhysicalIntimacy++;
            } else if (actionRegex.hasMatch(lower)) {
              category = 'Temporary Action';
            }

            final isSceneDetail = [
              'Dialogue', 'Scene Choreography', 'Temporary Emotion', 'Physical Intimacy',
              'Clothing / Appearance', 'Body Description', 'Temporary Action', 'One-off Interaction', 'Play-by-play Narration'
            ].contains(category);

            // 5. Semantic Validator
            if (!isRejected) {
              if (isSceneDetail) {
                validatorChain.add('✗ Semantic Validator\n    Reason:\n    Scene Detail');
                isRejected = true;
              } else if (target != null && target.category.toLowerCase() == 'character' && (lower.contains('earthquake') || lower.contains('world changes') || lower.contains('weather'))) {
                validatorChain.add('✗ Semantic Validator\n    Reason:\n    Category Violation (World event in Character entry)');
                isRejected = true;
              } else if (target != null && (target.category.toLowerCase() == 'location' || target.category.toLowerCase() == 'item') && (lower.contains('feels') || lower.contains('thinks') || lower.contains('decides') || lower.contains('wants'))) {
                validatorChain.add('✗ Semantic Validator\n    Reason:\n    Category Violation (Character action in Item/Location entry)');
                isRejected = true;
              } else {
                validatorChain.add('✓ Semantic Validator');
              }
            }

            // Calculate Confidence
            double confidence = 1.0;
            List<String> confReasons = [];

            if (groundingDetails.properNounsFailed.isNotEmpty) {
              confidence -= 0.25;
              confReasons.add('✗ Unknown entity');
            }
            if (groundingDetails.overlapRatio < 0.5) {
              confidence -= 0.20;
              confReasons.add('✗ Weak grounding');
            }
            if (isSceneDetail) {
              confidence -= 0.20;
              confReasons.add('✗ Scene detail');
            }
            if (category == 'Temporary Action') {
              confidence -= 0.15;
              confReasons.add('✗ Temporary action');
            }
            if (category == 'Temporary Emotion') {
              confidence -= 0.15;
              confReasons.add('✗ Temporary emotion');
            }
            if (!['Relationship Change', 'Character Development', 'Role / Status Change', 'Goal', 'Secret', 'World Change', 'Historical Event', 'Enduring Fact'].contains(category)) {
              confidence -= 0.10;
              confReasons.add('✗ Low Permanence');
            }

            if (confidence > 1.0) confidence = 1.0;
            if (confidence < 0.0) confidence = 0.0;

            if (!isRejected && confidence < kMinimumStoryKnowledgeConfidence) {
              isRejected = true;
              validatorChain.add('✗ Confidence Threshold (Score: ${confidence.toStringAsFixed(2)} < $kMinimumStoryKnowledgeConfidence)');
            }

            final confStr = confidence.toStringAsFixed(2);
            final chainStr = validatorChain.join('\n');
            final confReasonsStr = confReasons.isNotEmpty ? confReasons.join('\n') : 'No specific signals';

            if (isRejected) {
              rejectedCount++;
              rejectedEntries.add('${section.title} (${section.category})');
              String rejectLog = 'Entity: ${section.title}\n\nBullet:\n"$rawBullet"';
              if (finalBulletText != rawBullet) {
                rejectLog += '\n\nSanitized:\n"$finalBulletText"';
              }
              if (hasMissingEvidence) {
                rejectLog += '\n\nInvalid Propositions:\n${invalidPropositions.join('\n')}';
              }
              rejectLog += '\n\nNarrative Category:\n$category\n\nDecision:\nRejected\n\nValidator chain\n$chainStr\n\nConfidence:\n$confStr\n\nReasons:\n$confReasonsStr';
              rejectionReasons.add(rejectLog);
            } else {
              validBullets.add(finalBulletText);
              totalConfidence += confidence;
              String acceptLog = 'Entity: ${section.title}\n\nBullet:\n"$rawBullet"';
              if (finalBulletText != rawBullet) {
                acceptLog += '\n\nSanitized:\n"$finalBulletText"';
              }
              acceptLog += '\n\nNarrative Category:\n$category\n\nDecision:\nAccepted\n\nValidator chain\n$chainStr\n\nConfidence:\n$confStr\n\nReasons:\n$confReasonsStr';
              validBulletLogs.add(acceptLog);
            }
          }

          if (validBullets.isEmpty) {
            continue;
          }
          allAcceptedPropositions.addAll(validBullets);

          if (target != null) {
            if (target.existingId != null && target.existingId!.isNotEmpty) {
              final existingList = await skRepo.getEntries(chatId);
              final existing = existingList.where((e) => e.id == target.existingId).firstOrNull;
              if (existing != null) {
                final mergedContent = _mergeContent(existing.content, validBullets.join('\n'));
                if (mergedContent.trim() != existing.content.trim()) {
                  final updated = existing.copyWith(
                    content: mergedContent,
                    updatedAt: DateTime.now(),
                    confidence: (existing.confidence + (totalConfidence / validBullets.length)) / 2, // Average confidence
                  );
                  toUpsert.add(updated);
                  for (final log in validBulletLogs) {
                    acceptedCount++;
                    statMerges++;
                    rejectionReasons.add(log);
                  }
                } else {
                  for (final log in validBulletLogs) {
                    acceptedCount++;
                    statNoOps++;
                    rejectionReasons.add(log);
                  }
                }
              }
            } else {
              final newEntry = StoryKnowledge(
                id: '',
                chatId: chatId,
                category: target.category,
                title: target.title,
                content: validBullets.join('\n'),
                keywords: target.keywords.isNotEmpty ? target.keywords : [target.title],
                importance: Importance.medium,
                pinned: false,
                source: 'ai',
                confidence: totalConfidence / validBullets.length,
                lastChunkIndex: 0,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              );
              toUpsert.add(newEntry);
              for (final log in validBulletLogs) {
                acceptedCount++;
                statNewWrites++;
                rejectionReasons.add(log);
              }
            }
          } else if (target == null) {
            final mainCategory = validBullets.isNotEmpty ? (section.bullets.first.type ?? section.category) : section.category;
            if (_canCreateNewEntity(section.title, mainCategory, validBullets, transcript)) {
              final newEntry = StoryKnowledge(
                id: '',
                chatId: chatId,
                category: mainCategory,
                title: section.title,
                content: validBullets.join('\n'),
                keywords: [section.title],
                importance: Importance.medium,
                pinned: false,
                source: 'ai',
                confidence: totalConfidence / validBullets.length,
                lastChunkIndex: 0,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              );
              toUpsert.add(newEntry);
              for (final log in validBulletLogs) {
                acceptedCount++;
                statNewWrites++;
                rejectionReasons.add(log);
              }
            } else {
              for (int i = 0; i < validBullets.length; i++) {
                rejectedCount++;
                rejectedEntries.add('${section.title} (${section.category})');
                rejectionReasons.add(validBulletLogs[i].replaceAll('Decision:\nAccepted', 'Decision:\nRejected\n\nRule:\nUnmatched Entity (Insufficient transcript evidence)'));
              }
            }
          }
        }
      }

      final finalPipelineAuditBuffer = StringBuffer();
      finalPipelineAuditBuffer.writeln('=== EXTRACTION PIPELINE DIAGNOSTIC ===');
        finalPipelineAuditBuffer.writeln('[VERSIONS]');
        finalPipelineAuditBuffer.writeln('Prompt Version: 3.0 (Proposition Multi-Type)');
        finalPipelineAuditBuffer.writeln('Validator Version: 3.0 (Deterministic)');
        finalPipelineAuditBuffer.writeln('Confidence Version: 3.0 (Deterministic)');
        finalPipelineAuditBuffer.writeln('Parser Version: 2.0 (Structured Metadata)');
        finalPipelineAuditBuffer.writeln('');
        finalPipelineAuditBuffer.writeln('[1. ANCHORING]');
        finalPipelineAuditBuffer.writeln(anchorDiagnosticLog);
        finalPipelineAuditBuffer.writeln('');
        finalPipelineAuditBuffer.writeln('[2. PROMPT]');
        finalPipelineAuditBuffer.writeln('Sent to model: ${anchoredTargets.length} targets.');
        finalPipelineAuditBuffer.writeln('');
        finalPipelineAuditBuffer.writeln('[3. PARSING]');
        finalPipelineAuditBuffer.writeln('Raw Response Sections: ${sections.length}');
        finalPipelineAuditBuffer.writeln('Parsed Bullets: ${acceptedCount + rejectedCount}');
        finalPipelineAuditBuffer.writeln('');
        finalPipelineAuditBuffer.writeln('[4. STORY KNOWLEDGE SELF AUDIT]');
        finalPipelineAuditBuffer.writeln('- Detected Entities Evaluated');
        finalPipelineAuditBuffer.writeln('- Anchored Targets Selected');
        finalPipelineAuditBuffer.writeln('- Generated Bullets: ${acceptedCount + rejectedCount}');
        finalPipelineAuditBuffer.writeln('- Validation Passed (Accepted): $acceptedCount');
        finalPipelineAuditBuffer.writeln('- Validation Failed (Rejected): $rejectedCount');
        finalPipelineAuditBuffer.writeln('- Merges Processed (Bullets): $statMerges');
        finalPipelineAuditBuffer.writeln('- New Writes (Bullets): $statNewWrites');
        finalPipelineAuditBuffer.writeln('- No-Ops (Bullets): $statNoOps');
        finalPipelineAuditBuffer.writeln('- Hallucinations (Invented/Ungrounded): $statInsufficientGrounding');
        finalPipelineAuditBuffer.writeln('');
        finalPipelineAuditBuffer.writeln('[OVERALL RESULT]');
        finalPipelineAuditBuffer.writeln(acceptedCount > 0 ? "✅ PASS" : "❌ FAIL (Or No Updates)");
        finalPipelineAuditBuffer.writeln('======================================');
        String finalPipelineAudit = finalPipelineAuditBuffer.toString();
        
        developer.log(finalPipelineAudit, name: 'ExtractionPipelineAudit');
        rejectionReasons.insert(0, '$finalPipelineAudit\nGeneration Summary\n\nTotal bullets: ${acceptedCount + rejectedCount}\n\nAccepted: $acceptedCount\n\nRejected: $rejectedCount\n\nBreakdown:\n\nScene Choreography: $statSceneChoreography\nTemporary Emotion: $statTemporaryEmotion\nDialogue: $statDialogue\nPhysical Intimacy: $statPhysicalIntimacy\nInsufficient Grounding: $statInsufficientGrounding\nProtected Entity: $statProtectedEntity\n\n======================\n');
        
        if (sections.isNotEmpty) {
           stage4Status = 'Accepted: $acceptedCount, Rejected: $rejectedCount';
        }
        
        // Process Story Summary First
        String storySummaryDiagnostics = 'Not Run';
        if (summaryGenerator != null) {
          if (storySummaryText == null || storySummaryText!.trim().isEmpty) {
            storySummaryDiagnostics = 'Failed: Model omitted "=== STORY SUMMARY ===" delimiter. Previous summary retained.';
            developer.log(storySummaryDiagnostics, name: 'StoryKnowledgeTrace');
          } else {
            String ssText = storySummaryText!.trim();
            ssText = ssText.replaceAll(RegExp(r'```markdown\n?'), '').replaceAll('```', '').trim();
            
            final endsWithPunctuation = ssText.endsWith('.') || ssText.endsWith('!') || ssText.endsWith('?') || ssText.endsWith('"');
            if (!endsWithPunctuation) {
               storySummaryDiagnostics = 'Failed: Truncated summary detected (missing sentence terminator). Previous summary retained.';
            } else {
               final summaryId = 'summary_$chatId';
               final previousEntry = await summaryGenerator!.memoryRepo.getMemoryById(summaryId);
               final previousText = previousEntry?.content ?? '';
               
               final allowedText = (allAcceptedPropositions.join(' ') + ' ' + previousText).toLowerCase();
               final allowedWords = allowedText.split(RegExp(r'[\s\-_,.!?;:()"]+')).where((w) => w.length > 3).toSet();
               
               final summaryWords = ssText.toLowerCase().split(RegExp(r'[\s\-_,.!?;:()"]+')).where((w) => w.length > 3).toSet();
               final stopWords = {'with', 'that', 'from', 'have', 'this', 'they', 'when', 'what', 'where', 'will', 'would', 'could', 'should', 'about', 'there', 'their', 'been', 'were', 'which', 'without', 'again', 'further', 'become', 'also', 'just', 'more', 'some'};
               
               final unsupportedWords = summaryWords.where((w) => !stopWords.contains(w) && !allowedWords.contains(w)).toList();
               
               if (unsupportedWords.length > 3) {
                 storySummaryDiagnostics = 'Failed: Validity overlap check failed. Found unsupported scene state: ${unsupportedWords.take(4).join(", ")}... Previous summary retained.';
               } else {
                 try {
                   int newTokens = await modelRepo.countTokens(ssText);
                   if (newTokens > 300) {
                     final words = ssText.split(' ');
                     if (words.length > 200) {
                       ssText = '${words.take(200).join(' ')}...';
                       newTokens = await modelRepo.countTokens(ssText);
                     }
                     if (newTokens > 300 && ssText.length > 1500) {
                       ssText = '${ssText.substring(0, 1497)}...';
                       newTokens = await modelRepo.countTokens(ssText);
                     }
                   }

                   final newMemory = MemoryEntry(
                     id: summaryId,
                     chatId: chatId,
                     content: ssText,
                     pinned: true,
                     tokenCount: newTokens,
                     createdAt: previousEntry?.createdAt ?? DateTime.now(),
                     updatedAt: DateTime.now(),
                   );

                   await summaryGenerator!.memoryRepo.saveMemory(newMemory);
                   storySummaryDiagnostics = 'Status: Success ($newTokens tokens)\n\nPrevious:\n${previousEntry?.content.trim() ?? 'None'}\n\nGenerated:\n$ssText';
                 } catch (e) {
                   storySummaryDiagnostics = 'Failed to process/save Story Summary: $e';
                 }
               }
            }
          }
        }
        rejectionReasons.add('\n=== STORY SUMMARY PIPELINE ===\n$storySummaryDiagnostics');

        String dbPipelineAudit = '=== DATABASE SAVE PIPELINE ===\n\nStage 1\nPreparing entries\n✓ Success\nEntries: ${toUpsert.length}\n\nStage 2\nCalling upsertAIEntries()\n✓ Success\n\n';
        
        try {
          if (toUpsert.isNotEmpty) {
            final repoAudit = await skRepo.upsertAIEntries(chatId, toUpsert, 0);
            dbPipelineAudit += repoAudit;
            stage5Status = '✅ Success (upserted ${toUpsert.length} entries)';
            classification = StoryKnowledgeClassification.success;
            result = StoryKnowledgeResult.success;
          } else {
            stage5Status = 'Skipped (no updates)';
            if (classification == StoryKnowledgeClassification.success || classification == StoryKnowledgeClassification.skippedNoKnowledge) {
              classification = StoryKnowledgeClassification.skippedNoKnowledge;
              result = StoryKnowledgeResult.noKnowledge;
            } else {
              result = StoryKnowledgeResult.noKnowledge;
            }
          }
          finalPipelineAudit += '\n\n' + dbPipelineAudit;
          developer.log('Story Knowledge inserted ${toUpsert.length} entries.', name: 'StoryKnowledgeTrace');
        } catch (e) {
          stage5Status = '❌ Database Write Failed';
          classification = StoryKnowledgeClassification.databaseWriteFailed;
          
          String errStr = e.toString();
          if (errStr.startsWith('Exception: Stage')) errStr = errStr.replaceFirst('Exception: ', '');
          
          dbPipelineAudit += errStr;
          finalPipelineAudit += '\n\n$dbPipelineAudit';
          
          rejectionReasons.insert(0, '$finalPipelineAudit\nGeneration Summary\n\nTotal bullets: ${acceptedCount + rejectedCount}\n\nAccepted: $acceptedCount\n\nRejected: $rejectedCount\n\nBreakdown:\n\nScene Choreography: $statSceneChoreography\nTemporary Emotion: $statTemporaryEmotion\nDialogue: $statDialogue\nPhysical Intimacy: $statPhysicalIntimacy\nInsufficient Grounding: $statInsufficientGrounding\nProtected Entity: $statProtectedEntity\n\n======================\n');
          
          await _logFinalDiagnosis(
            chatId: chatId, prompt: prompt, response: rawText,
            stage1Status: stage1Status, stage2Status: stage2Status, stage3Status: stage3Status,
            stage4Status: stage4Status, stage5Status: stage5Status,
            acceptedCount: acceptedCount, rejectedCount: rejectedCount, rejectionReasons: rejectionReasons, rejectedEntries: rejectedEntries,
            classification: classification, error: '$e',
            storySummaryDiagnostics: storySummaryDiagnostics,
          );
          throw StoryKnowledgeDiagnosticException(classification, 'Stage 5 Database Write failed: $e', originalError: e, rawPrompt: prompt, rawResponse: rawText);
        }

        await _logFinalDiagnosis(
          chatId: chatId, prompt: prompt, response: rawText,
          stage1Status: stage1Status, stage2Status: stage2Status, stage3Status: stage3Status,
          stage4Status: stage4Status, stage5Status: stage5Status,
          acceptedCount: acceptedCount, rejectedCount: rejectedCount, rejectionReasons: rejectionReasons, rejectedEntries: rejectedEntries,
          classification: classification,
          storySummaryDiagnostics: storySummaryDiagnostics,
        );

        final writtenTitles = toUpsert.map((e) => e.title).toSet();
        return (
          result: result,
          classification: classification,
          writtenTitles: writtenTitles,
          acceptedCount: acceptedCount,
          rejectedCount: rejectedCount,
          rejectionReasons: rejectionReasons,
          rawPrompt: prompt,
          rawResponse: rawText,
          errorMessage: null,
        );
      });
  }

  Future<(List<AnchoredEntityTarget>, String)> _anchorEntities({
    required String chatId,
    required List<ChatMessage> removedChunk,
    EntityResolver? entityResolver,
    String? activeCharacterName,
  }) async {
    final transcript = removedChunk.map((m) => m.content).join(' ');
    final Map<String, AnchoredEntityTarget> candidates = {};
    final StringBuffer diagnosticLog = StringBuffer();
    diagnosticLog.writeln('ANCHORING PIPELINE LOG:');

    // 1. Active chat entities
    diagnosticLog.writeln('\n1. ChatDetectedEntitiesRepository:');
    if (detectedEntitiesRepo != null) {
      try {
        final detected = await detectedEntitiesRepo!.getEntitiesForChat(chatId);
        for (final entity in detected) {
          if (entity.matchesName(transcript) || _isWordMatch(transcript, entity.characterName) || entity.aliases.any((a) => _isWordMatch(transcript, a))) {
            final key = entity.characterName.toLowerCase();
            candidates[key] = AnchoredEntityTarget(
              title: entity.characterName,
              category: 'character',
              keywords: [entity.characterName, ...entity.aliases],
            );
            diagnosticLog.writeln('  [Accepted] ${entity.characterName} (Found in transcript)');
          } else {
            diagnosticLog.writeln('  [Rejected] ${entity.characterName} (Not found in transcript)');
          }
        }
      } catch (e) {
        developer.log('Error querying detectedEntitiesRepo during anchoring: $e', name: 'StoryKnowledgeGenerator');
        diagnosticLog.writeln('  [Error] $e');
      }
    }

    // 2. Existing Story Knowledge entries
    diagnosticLog.writeln('\n2. Existing Story Knowledge Entries:');
    try {
      final existingEntries = await skRepo.getEntries(chatId);
      for (final entry in existingEntries) {
        if (_isWordMatch(transcript, entry.title) || entry.keywords.any((k) => _isWordMatch(transcript, k))) {
          final key = entry.title.toLowerCase();
          final protected = !skRepo.canAIModify(entry) || entry.category.toLowerCase() == 'event';
          if (candidates.containsKey(key)) {
            final existing = candidates[key]!;
            final mergedKeywords = <String>{...existing.keywords, ...entry.keywords}.toList();
            candidates[key] = AnchoredEntityTarget(
              existingId: entry.id,
              title: entry.title,
              category: entry.category,
              keywords: mergedKeywords,
              existingContent: entry.content,
              isProtected: protected,
            );
          } else {
            candidates[key] = AnchoredEntityTarget(
              existingId: entry.id,
              title: entry.title,
              category: entry.category,
              keywords: entry.keywords,
              existingContent: entry.content,
              isProtected: protected,
            );
          }
          diagnosticLog.writeln('  [Accepted] ${entry.title} (Found in transcript)');
        } else {
          diagnosticLog.writeln('  [Rejected] ${entry.title} (Not found in transcript)');
        }
      }
    } catch (e) {
      developer.log('Error querying skRepo during anchoring: $e', name: 'StoryKnowledgeGenerator');
      diagnosticLog.writeln('  [Error] $e');
    }

    // 3. Active Character ALWAYS anchored
    diagnosticLog.writeln('\n3. Active Character Override:');
    if (activeCharacterName != null && activeCharacterName.trim().isNotEmpty) {
      final key = activeCharacterName.trim().toLowerCase();
      if (!candidates.containsKey(key)) {
        candidates[key] = AnchoredEntityTarget(
          title: activeCharacterName.trim(),
          category: 'character',
          keywords: [activeCharacterName.trim()],
        );
        diagnosticLog.writeln('  [Accepted] ${activeCharacterName.trim()} (Forced Override)');
      } else {
        diagnosticLog.writeln('  [Already Present] ${activeCharacterName.trim()}');
      }
    }

    // 4. EntityResolver aliases
    diagnosticLog.writeln('\n4. EntityResolver:');
    final resolver = entityResolver ?? this.entityResolver;
    if (resolver != null) {
      try {
        final resolvedTitles = resolver.extractEntities(transcript);
        for (final rTitle in resolvedTitles) {
          final key = rTitle.toLowerCase();
          if (!candidates.containsKey(key)) {
            candidates[key] = AnchoredEntityTarget(
              title: rTitle,
              category: 'character',
              keywords: [rTitle],
            );
            diagnosticLog.writeln('  [Accepted] $rTitle (Resolved by Alias)');
          } else {
            diagnosticLog.writeln('  [Already Present] $rTitle');
          }
        }
      } catch (e) {
        developer.log('Error querying entityResolver during anchoring: $e', name: 'StoryKnowledgeGenerator');
        diagnosticLog.writeln('  [Error] $e');
      }
    }



    diagnosticLog.writeln('\nFINAL ANCHORED TARGETS:');
    for (final t in candidates.values) {
      diagnosticLog.writeln('  - ${t.title} (${t.category})');
    }

    return (candidates.values.toList(), diagnosticLog.toString());
  }

  List<ParsedSection> _parseSectionResponse(String rawText) {
    final clean = rawText.trim();
    if (clean == '(No Updates)' || clean.isEmpty) return const [];

    final lines = clean.split('\n');
    final List<ParsedSection> sections = [];
    String? currentTitle;
    bool currentIsNew = false;
    String currentCategory = 'character';
    List<ParsedBullet> currentBullets = [];
    
    ParsedBullet? currentBullet;
    String? currentPropText;

    void commitBullet() {
      if (currentBullet != null) {
        if (currentPropText != null) {
          currentBullet!.propositions.add((text: currentPropText!, evidence: 'None'));
          currentPropText = null;
        }
        currentBullets.add(currentBullet!);
        currentBullet = null;
      }
    }

    void commitSection() {
      commitBullet();
      if (currentTitle != null && currentBullets.isNotEmpty) {
        sections.add((title: currentTitle, bullets: List.of(currentBullets), isNew: currentIsNew, category: currentCategory));
      }
    }

    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.startsWith('### ')) {
        commitSection();
        currentBullets = [];
        currentIsNew = false;
        currentCategory = 'character';

        String headerText = line.substring(4).trim();
        final lower = headerText.toLowerCase();
        if (lower.startsWith('entity:')) {
          currentTitle = headerText.substring(7).trim();
        } else if (lower.startsWith('new character:')) {
          currentTitle = headerText.substring(14).trim();
          currentIsNew = true;
          currentCategory = 'character';
        } else if (lower.startsWith('new event:')) {
          currentTitle = headerText.substring(10).trim();
          currentIsNew = true;
          currentCategory = 'event';
        } else if (lower.startsWith('new location:')) {
          currentTitle = headerText.substring(13).trim();
          currentIsNew = true;
          currentCategory = 'location';
        } else if (lower.startsWith('new item:')) {
          currentTitle = headerText.substring(9).trim();
          currentIsNew = true;
          currentCategory = 'item';
        } else {
          currentTitle = headerText;
        }

      } else if (line.startsWith('- ') || line.startsWith('* ')) {
        final lower = line.toLowerCase();
        if (lower.contains('[type]:')) {
          if (currentBullet != null) {
            final idx = lower.indexOf('[type]:');
            String typeText = line.substring(idx + 7).trim();
            // Create a new copy of currentBullet with the updated type
            currentBullet = (rawBullet: currentBullet!.rawBullet, type: typeText, propositions: currentBullet!.propositions);
          }
        } else if (lower.contains('[proposition]:')) {
          if (currentBullet != null) {
            if (currentPropText != null) {
              currentBullet!.propositions.add((text: currentPropText!, evidence: 'None'));
            }
            final idx = lower.indexOf('[proposition]:');
            currentPropText = line.substring(idx + 14).trim();
          }
        } else if (lower.contains('[evidence]:')) {
          if (currentBullet != null && currentPropText != null) {
            final idx = lower.indexOf('[evidence]:');
            String evidence = line.substring(idx + 11).trim();
            if (evidence.startsWith('"') && evidence.endsWith('"') && evidence.length >= 2) {
              evidence = evidence.substring(1, evidence.length - 1);
            }
            currentBullet!.propositions.add((text: currentPropText!, evidence: evidence));
            currentPropText = null;
          }
        } else if (currentTitle != null) {
          commitBullet();
          final text = line.substring(2).trim();
          if (text.isNotEmpty) {
            currentBullet = (rawBullet: text, type: null, propositions: []);
          }
        }
      }
    }

    commitSection();
    return sections;
  }

  bool _isWordMatch(String text, String phrase) {
    if (phrase.trim().isEmpty) return false;
    final cleanPhrase = phrase.trim();
    try {
      final pattern = RegExp(r'\b' + RegExp.escape(cleanPhrase) + r'\b', caseSensitive: false);
      return pattern.hasMatch(text);
    } catch (_) {
      return text.toLowerCase().contains(cleanPhrase.toLowerCase());
    }
  }

  String _normalizeEvidence(String text) {
    String norm = text.toLowerCase();
    // Remove common contractions
    norm = norm.replaceAll(RegExp(r"n't|'s|'re|'m|'ve|'ll|'d"), '');
    // Remove punctuation
    norm = norm.replaceAll(RegExp(r'[^\w\s]'), ' ');
    final words = norm.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    // Remove insignificant stop words
    final stopWords = {'the', 'a', 'an', 'and', 'but', 'or', 'so', 'is', 'are', 'was', 'were', 'be', 'been', 'being', 'in', 'on', 'at', 'to', 'for', 'with', 'of', 'that', 'this', 'it', 'he', 'she', 'they', 'we', 'i', 'you'};
    return words.where((w) => !stopWords.contains(w)).join(' ');
  }

  String _mergeContent(String existing, String extracted) {
    final existingBullets = existing.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
    final extractedBullets = extracted.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
    
    final finalBullets = List<String>.from(existingBullets);
    
    for (final newBullet in extractedBullets) {
      final newWords = _normalizeEvidence(newBullet).split(' ').where((w) => w.isNotEmpty).toSet();
      if (newWords.isEmpty) continue;
      
      int? bestMatchIndex;
      
      for (int i = 0; i < finalBullets.length; i++) {
        final existingWords = _normalizeEvidence(finalBullets[i]).split(' ').where((w) => w.isNotEmpty).toSet();
        if (existingWords.isEmpty) continue;
        
        // Check if new bullet is a strict semantic superset of existing bullet
        // Meaning EVERY significant word in the existing bullet is preserved in the new bullet.
        if (existingWords.every((w) => newWords.contains(w))) {
          bestMatchIndex = i;
          break; // Found a strict subset to replace
        }
      }
      
      if (bestMatchIndex != null) {
        // Semantic replacement: The new bullet is a strict semantic superset.
        // No information is lost, it is safe to replace.
        finalBullets[bestMatchIndex] = newBullet;
      } else if (!finalBullets.contains(newBullet)) {
        // Not a superset (information would be lost) or completely new fact. Keep both.
        finalBullets.add(newBullet);
      }
    }
    
    return finalBullets.join('\n');
  }

  String _normalizeTitle(String rawTitle) {
    String title = rawTitle.trim();
    title = title.replaceAll(RegExp(r'[:.\-]+$'), '').trim();
    title = title.replaceAll(RegExp(r'\s*[\(\[][^\]\)]+[\)\]]$'), '').trim();
    title = title.replaceAll(RegExp(r'[:.\-]+$'), '').trim();
    return title.toLowerCase();
  }

  AnchoredEntityTarget? _findMatchingTarget(String sectionTitle, List<AnchoredEntityTarget> targets) {
    final normSec = _normalizeTitle(sectionTitle);
    
    // 1. Exact title match
    for (final t in targets) {
      if (_normalizeTitle(t.title) == normSec) return t;
    }
    // 2. Alias/Keyword exact match
    for (final t in targets) {
      if (t.keywords.any((k) => _normalizeTitle(k) == normSec)) return t;
    }
    
    return null;
  }

  String _buildPrompt(List<ChatMessage> removedChunk, List<AnchoredEntityTarget> targets, String previousSummary) {
    final buffer = StringBuffer();
    buffer.writeln('You are a strict, grounded factual memory extraction engine.');
    buffer.writeln('Your objective is to generate TWO sections: Story Knowledge (permanent facts) and a Story Summary (current narrative state).');
    buffer.writeln('');
    buffer.writeln('=== PART 1: STORY KNOWLEDGE RULES ===');
    buffer.writeln('1. Extract ONLY permanent facts and enduring narrative consequences. Do not summarize what happened; extract only information that remains true after the scene ends.');
    buffer.writeln('2. All stored propositions must be written in objective third-person form using canonical character/entity names. Never store first-person or second-person perspective such as I, me, my, you, your, we, or our. Convert roleplay perspective into the appropriate third-person entity.');
    buffer.writeln('3. Do not store ordinary dialogue itself. However, store information revealed, decided, promised, threatened, confessed, announced, or otherwise established through dialogue when it creates durable narrative knowledge.');
    buffer.writeln('4. Use ONLY the supplied conversation transcript. Never invent characters, locations, or events.');
    buffer.writeln('5. Only extract facts for the explicitly listed Active Targets or designated ongoing arcs.');
    buffer.writeln('6. If no new long-term permanent facts occurred, return exactly: (No Updates) for the Story Knowledge section.');
    buffer.writeln('7. DO NOT extract temporary scene state (e.g., "standing", "looking", "wearing", "feeling tired"). Focus strictly on narrative consequences.');
    buffer.writeln('8. If an Existing Knowledge fact is provided and the transcript updates it, output a single MERGED fact that completely replaces the old one.');
    buffer.writeln('');
    buffer.writeln('KEEP vs DISCARD EXAMPLES FOR STORY KNOWLEDGE:');
    buffer.writeln('BAD (Scene Recap): "Mrs. Chow admitted to wearing lace underwear..."');
    buffer.writeln('BAD (Scene Recap): "Dakkar offered lunch."');
    buffer.writeln('BAD (Scene State): "Vivi hasn\'t approached Clark yet."');
    buffer.writeln('GOOD (Permanent Fact): "Mrs. Chow has abandoned professional boundaries with Adam."');
    buffer.writeln('GOOD (Permanent Fact): "Cindy entered a coercive arrangement with Connor to secure safety for herself and Emma."');
    buffer.writeln('GOOD (Permanent Fact): "Lucy became Dakkar\'s squire."');
    buffer.writeln('GOOD (Permanent Fact): "Vivi intentionally sought Clark again despite her distrust."');
    buffer.writeln('');
    buffer.writeln('=== PART 2: STORY SUMMARY RULES ===');
    buffer.writeln('1. Generate Story Summary using ONLY the Story Knowledge you generated above. Never introduce information that does not already exist in the Story Knowledge section.');
    buffer.writeln('2. Describe only stable narrative state. Do NOT recap the current scene. Do NOT include current physical positioning, temporary locations, scene choreography, weather, temporary emotions, dialogue, play-by-play events, or incidental scene description. Focus on "What is currently true about the story?"');
    buffer.writeln('3. You must use the Previous Summary ONLY for continuity.');
    buffer.writeln('4. The summary MUST strictly use the following headers (skip a header only if completely empty):');
    buffer.writeln('   Current Situation');
    buffer.writeln('   Active Objectives');
    buffer.writeln('   Important Relationships');
    buffer.writeln('   Important Ongoing Facts');
    buffer.writeln('');
    buffer.writeln('=== PREVIOUS SUMMARY (For continuity only) ===');
    buffer.writeln(previousSummary);
    buffer.writeln('==============================================');
    buffer.writeln('');
    buffer.writeln('FORMAT RULES:');
    buffer.writeln('You MUST output exactly two top-level sections separated by "=== STORY SUMMARY ===" as shown below:');
    buffer.writeln('');
    buffer.writeln('=== STORY KNOWLEDGE ===');
    buffer.writeln('1. You may ONLY use the supplied Active Targets as section headers.');
    buffer.writeln('2. Format your output STRICTLY using section headers and bullet points. For each bullet, break it down into atomic propositions and provide verbatim transcript evidence for each proposition. If a proposition is completely invented or implied without direct evidence, write "None".');
    buffer.writeln('### Entity: [Target Name]');
    buffer.writeln('* [Bullet fact]');
    buffer.writeln('  - [Type]: [Character, Relationship, Event, World, Goal, Secret, Status, Location, Item]');
    buffer.writeln('  - [Proposition]: [atomic fact]');
    buffer.writeln('  - [Evidence]: "[quote]"');
    buffer.writeln('');
    buffer.writeln('=== STORY SUMMARY ===');
    buffer.writeln('- [summary...]');
    buffer.writeln('');
    if (targets.isNotEmpty) {
      buffer.writeln('Active Targets available for update:');
      for (final t in targets) {
        buffer.writeln('- ${t.title} (${t.category})');
      }
      buffer.writeln('');
    } else {
      buffer.writeln('Active Targets available for update: (None)');
      buffer.writeln('');
    }
    buffer.writeln('Conversation Transcript Chunk:');
    for (final msg in removedChunk) {
      final roleLabel = msg.role == 'user' ? 'User' : 'Character';
      buffer.writeln('$roleLabel: ${msg.content}');
    }
    buffer.writeln('\nRESPOND STRICTLY WITH SECTION HEADERS AND BULLET POINTS (OR "(No Updates)"). DO NOT ADD ANY CONVERSATIONAL TEXT.');
    return buffer.toString();
  }

  FactualGroundingDetails _calculateBulletGroundingDetails({
    required String bullet,
    required String transcript,
    required List<AnchoredEntityTarget> anchoredTargets,
    String? activeCharacterName,
    EntityResolver? entityResolver,
  }) {
    final bulletTrimmed = bullet.trim();
    if (bulletTrimmed.isEmpty || transcript.trim().isEmpty) {
      return FactualGroundingDetails(
        isGrounded: false,
        failureReason: 'Empty bullet or transcript',
        properNounsChecked: const [],
        properNounsFailed: const [],
        contentWords: const [],
        matchedContentWords: const [],
        missingContentWords: const [],
        overlapRatio: 0.0,
        requiredRatio: 0.0,
      );
    }

    final transcriptLower = transcript.toLowerCase();
    final stopWords = {
      'with', 'that', 'from', 'have', 'this', 'they', 'when', 'what', 'where',
      'will', 'would', 'could', 'should', 'about', 'there', 'their', 'been', 'were',
      'which', 'who', 'whom', 'whose', 'than', 'then', 'some', 'such', 'only',
      'into', 'over', 'after', 'before', 'under', 'between', 'through', 'during',
      'without', 'again', 'further', 'become', 'agreed', 'also', 'just', 'more'
    };

    final knownEntities = <String>{};
    final allResolverEntities = <String>{};
    
    void addEntityTokens(Set<String> set, String text) {
      if (text.trim().isEmpty) return;
      final norm = _normalizeTitle(text);
      set.add(norm);
      for (final part in norm.split(' ')) {
        if (part.length > 2) set.add(part);
      }
    }
    
    for (final t in anchoredTargets) {
      addEntityTokens(knownEntities, t.title);
      for (final k in t.keywords) {
        addEntityTokens(knownEntities, k);
      }
    }
    if (activeCharacterName != null) {
      addEntityTokens(knownEntities, activeCharacterName);
    }
    if (entityResolver != null) {
      for (final key in entityResolver.entityIndex.keys) {
        addEntityTokens(allResolverEntities, key);
      }
      for (final val in entityResolver.entityIndex.values) {
        addEntityTokens(allResolverEntities, val);
      }
    }

    final rawWords = bulletTrimmed.split(RegExp(r'[\s\-_,.!?;:()]+')).where((w) => w.isNotEmpty).toList();
    final words = rawWords.map((w) => w.replaceAll(RegExp(r"['’]s$|s['’]$", caseSensitive: false), '')).toList();
    final properNounsChecked = <String>[];
    final properNounsFailed = <String>[];

    for (int i = 0; i < words.length; i++) {
      final w = words[i];
      if (w.length > 2 && w[0].toUpperCase() == w[0] && w[0].toLowerCase() != w[0]) {
        final wLower = w.toLowerCase();
        if (i == 0) {
          final isKnown = knownEntities.contains(wLower) || allResolverEntities.contains(wLower);
          final appearsCapitalizedMidSentence = words.skip(1).any((other) => other.toLowerCase() == wLower && other[0].toUpperCase() == other[0]);
          if (!isKnown && !appearsCapitalizedMidSentence) {
            continue;
          }
        }

        properNounsChecked.add(w);
        final foundInTranscript = transcriptLower.contains(wLower);
        final foundInEntities = knownEntities.contains(wLower) || allResolverEntities.contains(wLower);

        if (!foundInTranscript && !foundInEntities) {
          properNounsFailed.add(w);
        }
      }
    }

    if (properNounsFailed.isNotEmpty) {
      return FactualGroundingDetails(
        isGrounded: false,
        failureReason: 'Unknown Entity: ${properNounsFailed.join(", ")}',
        properNounsChecked: properNounsChecked,
        properNounsFailed: properNounsFailed,
        contentWords: const [],
        matchedContentWords: const [],
        missingContentWords: const [],
        overlapRatio: 0.0,
        requiredRatio: 0.0,
      );
    }

    final contentWords = words.where((w) => w.length > 2 && !stopWords.contains(w.toLowerCase())).toList();
    final matchedContentWords = <String>[];
    final missingContentWords = <String>[];

    for (final w in contentWords) {
      final wLower = w.toLowerCase();
      if (transcriptLower.contains(wLower) || knownEntities.contains(wLower)) {
        matchedContentWords.add(w);
      } else {
        missingContentWords.add(w);
      }
    }

    final overlapRatio = contentWords.isEmpty ? 1.0 : matchedContentWords.length / contentWords.length;
    final requiredRatio = contentWords.length <= 3 ? (contentWords.isNotEmpty ? 1 / contentWords.length : 0.0) : 0.20;
    final isGrounded = contentWords.isEmpty || overlapRatio >= requiredRatio;

    return FactualGroundingDetails(
      isGrounded: isGrounded,
      failureReason: isGrounded ? '' : 'Insufficient Content Overlap',
      properNounsChecked: properNounsChecked,
      properNounsFailed: properNounsFailed,
      contentWords: contentWords,
      matchedContentWords: matchedContentWords,
      missingContentWords: missingContentWords,
      overlapRatio: overlapRatio,
      requiredRatio: requiredRatio,
    );
  }



  bool _canCreateNewEntity(String title, String category, List<String> bullets, String transcript) {
    if (title.trim().isEmpty || bullets.isEmpty || transcript.trim().isEmpty) return false;
    final transcriptLower = transcript.toLowerCase();
    final titleLower = title.trim().toLowerCase();

    if (['relationship', 'event', 'world', 'goal', 'secret', 'status', 'location', 'item'].contains(category.toLowerCase())) {
      return true;
    }

    // 1. Explicitly named verbatim in transcript
    if (!_isWordMatch(transcript, title)) {
      if (debugExtraction) {
        developer.log('Discarded new entity creation (title not explicitly named in transcript): "$title"', name: 'ExtractionValidation');
      }
      return false;
    }

    int occurrences = 0;
    int idx = transcriptLower.indexOf(titleLower);
    while (idx != -1 && idx < transcriptLower.length) {
      occurrences++;
      idx = transcriptLower.indexOf(titleLower, idx + titleLower.length);
    }

    bool hasIntroPattern = false;
    final patterns = [
      'my name is $titleLower',
      'i am $titleLower',
      "i'm $titleLower",
      'this is $titleLower',
      'called $titleLower',
      'known as $titleLower',
      'named $titleLower',
      'welcome to $titleLower',
      'arrived at $titleLower',
      'arrives at $titleLower',
      'arrived in $titleLower',
      'arrives in $titleLower',
      'heading to $titleLower',
      'heads to $titleLower',
      'traveling to $titleLower',
      'enters $titleLower',
      'entered $titleLower',
      'battle of $titleLower',
    ];
    for (final p in patterns) {
      if (transcriptLower.contains(p)) {
        hasIntroPattern = true;
        break;
      }
    }

    if (occurrences < 2 && !hasIntroPattern) {
      if (debugExtraction) {
        developer.log('Discarded new entity creation (lacks intro pattern or multiple mentions): "$title"', name: 'ExtractionValidation');
      }
      return false;
    }

    return true;
  }
}


class FactualGroundingDetails {
  final bool isGrounded;
  final String failureReason;
  final List<String> properNounsChecked;
  final List<String> properNounsFailed;
  final List<String> contentWords;
  final List<String> matchedContentWords;
  final List<String> missingContentWords;
  final double overlapRatio;
  final double requiredRatio;

  FactualGroundingDetails({
    required this.isGrounded,
    required this.failureReason,
    required this.properNounsChecked,
    required this.properNounsFailed,
    required this.contentWords,
    required this.matchedContentWords,
    required this.missingContentWords,
    required this.overlapRatio,
    required this.requiredRatio,
  });

  String toLogString() {
    final nounsStr = properNounsChecked.isEmpty
        ? 'None'
        : properNounsChecked.map((n) => '$n (${properNounsFailed.contains(n) ? "FAILED" : "FOUND"})').join(', ');
    final contentStr = contentWords.isEmpty
        ? 'None'
        : 'Matched ${matchedContentWords.length}/${contentWords.length} (Ratio: ${overlapRatio.toStringAsFixed(2)}, Threshold: ${requiredRatio.toStringAsFixed(2)}) [Matched: $matchedContentWords, Missing: $missingContentWords]';
    
    return 'Proper Nouns Checked: $nounsStr\nContent Overlap: $contentStr\nFinal Grounding Decision: ${isGrounded ? "PASSED" : "FAILED ($failureReason)"}';
  }
}
