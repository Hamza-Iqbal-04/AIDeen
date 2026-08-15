import '../models/evidence_state.dart';
import '../strategies/knowledge_retrieval_strategy.dart';
import 'contradiction_detector.dart';

class EvidenceBlockResult {
  final String formattedBlock;
  final EvidenceState evidenceState;
  final Map<String, RetrievedEntry> sourceMap; // Maps sourceId -> entry

  const EvidenceBlockResult({
    required this.formattedBlock,
    required this.evidenceState,
    required this.sourceMap,
  });
}

class EvidenceBlockBuilder {
  static const String noEvidenceWarning =
      '[NO_RELIABLE_EVIDENCE]\n'
      'Notice: No verified canonical Islamic sources were matched in the database for this specific inquiry. '
      'You must respond with epistemic humility: clearly state that you do not have verified source records for this, '
      'and strictly avoid inventing Quran verse numbers, hadith narrations, or definitive legal rulings.\n'
      '[END NO_RELIABLE_EVIDENCE]\n\n';

  /// Builds the structured [ISLAMIC EVIDENCE] prompt block from retrieved entries.
  static EvidenceBlockResult build({
    required List<RetrievedEntry> entries,
    EvidenceState? overrideEvidenceState,
  }) {
    final state = overrideEvidenceState ?? EvidenceStateAssessor.assess(entries);
    final Map<String, RetrievedEntry> sourceMap = {};

    if (state == EvidenceState.noReliableEvidence || entries.isEmpty) {
      return EvidenceBlockResult(
        formattedBlock: noEvidenceWarning,
        evidenceState: EvidenceState.noReliableEvidence,
        sourceMap: sourceMap,
      );
    }

    final contradictionAnalysis = ContradictionDetector.analyze(entries);
    final buffer = StringBuffer();

    buffer.write(
      '[ISLAMIC EVIDENCE — AUTHORITATIVE SOURCE OF TRUTH]\n'
      'These entries are verified Islamic reference sources. '
      'Cite sources using their exact SOURCE_ID (e.g. SOURCE_ID=quran_2_255 or SOURCE_ID=bukhari_1). '
      'Do not invent sources not present in this block. '
      'Do not merge conflicting legal opinions.\n\n',
    );

    if (contradictionAnalysis.hasMultiplePositions) {
      buffer.write(
        'NOTE: Multiple valid jurisprudential opinions (Madhhabs) are present in the evidence below. '
        'Attribute each ruling to its respective school.\n\n',
      );
    }

    int index = 1;
    for (final entry in contradictionAnalysis.taggedEntries) {
      if (!entry.passedThreshold) continue;

      final sourceId = _generateSourceId(entry, index++);
      sourceMap[sourceId] = entry;

      buffer.write('--- SOURCE_ID=$sourceId ---\n');
      buffer.write('Title: ${entry.title}\n');
      buffer.write('Category: ${entry.category}\n');
      buffer.write('Origin: ${entry.retrievalOrigin}\n');
      buffer.write('Content:\n${entry.content.trim()}\n\n');
    }

    buffer.write('[END ISLAMIC EVIDENCE]\n');

    return EvidenceBlockResult(
      formattedBlock: buffer.toString(),
      evidenceState: state,
      sourceMap: sourceMap,
    );
  }

  static String _generateSourceId(RetrievedEntry entry, int fallbackIndex) {
    final cat = entry.category.toLowerCase();
    final title = entry.title.toLowerCase();

    // Check for Quran 2:255 pattern
    final quranMatch = RegExp(r'(\d+)\s*:\s*(\d+)').firstMatch(title);
    if (quranMatch != null || cat.contains('quran')) {
      if (quranMatch != null) {
        return 'quran_${quranMatch.group(1)}_${quranMatch.group(2)}';
      }
      return 'quran_$fallbackIndex';
    }

    // Check for Bukhari / Muslim hadith number
    if (title.contains('bukhari') || cat.contains('bukhari')) {
      final numMatch = RegExp(r'#?(\d+)').firstMatch(title);
      if (numMatch != null) {
        return 'bukhari_${numMatch.group(1)}';
      }
      return 'bukhari_$fallbackIndex';
    }

    if (title.contains('muslim') || cat.contains('muslim')) {
      final numMatch = RegExp(r'#?(\d+)').firstMatch(title);
      if (numMatch != null) {
        return 'muslim_${numMatch.group(1)}';
      }
      return 'muslim_$fallbackIndex';
    }

    // Generic source slug
    final sanitizedTitle = entry.title
        .replaceAll(RegExp(r'[^a-zA-Z0-9]+'), '_')
        .toLowerCase()
        .trim();
    final shortTitle = sanitizedTitle.length > 20 ? sanitizedTitle.substring(0, 20) : sanitizedTitle;
    return '${shortTitle}_$fallbackIndex';
  }
}
