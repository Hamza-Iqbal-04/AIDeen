import '../models/evidence_state.dart';
import '../strategies/knowledge_retrieval_strategy.dart';
import 'contradiction_detector.dart';
import 'madhab_filter.dart';

class EvidenceBlockResult {
  final String formattedBlock;
  final EvidenceState evidenceState;
  final Map<String, RetrievedEntry> sourceMap; // Maps sourceId/alias -> entry
  final ContradictionAnalysis contradictionAnalysis;

  const EvidenceBlockResult({
    required this.formattedBlock,
    required this.evidenceState,
    required this.sourceMap,
    required this.contradictionAnalysis,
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
    String activeMadhhabMode = 'general',
  }) {
    final state = overrideEvidenceState ?? EvidenceStateAssessor.assess(entries);
    final Map<String, RetrievedEntry> sourceMap = {};
    final contradictionAnalysis = ContradictionDetector.analyze(entries);

    if (state == EvidenceState.noReliableEvidence || entries.isEmpty) {
      return EvidenceBlockResult(
        formattedBlock: noEvidenceWarning,
        evidenceState: EvidenceState.noReliableEvidence,
        sourceMap: sourceMap,
        contradictionAnalysis: contradictionAnalysis,
      );
    }

    final buffer = StringBuffer();

    buffer.write(
      '[ISLAMIC EVIDENCE — AUTHORITATIVE SOURCE OF TRUTH]\n'
      'These entries are verified Islamic reference sources. '
      'Cite sources naturally using authentic classical or institutional notation (e.g. [Quran 2:255], [Sahih al-Bukhari 1], [SeekersGuidance], [IslamQA], or [Dar al-Ifta]). '
      'CRITICAL: NEVER output raw technical strings, website URLs, or SOURCE_ID keys in your text. Cite by scholarly institution name only.\n'
      'Do not invent sources not present in this block. '
      'Do not merge conflicting legal opinions.\n\n',
    );

    final isComparative = activeMadhhabMode.toLowerCase() == 'compare' || contradictionAnalysis.hasMultiplePositions;

    if (isComparative) {
      buffer.write(
        '[COMPARATIVE FIQH MODE — SCHOLARLY DIFFERENCES (IKHTILAF)]\n'
        'The evidence below contains rulings from multiple established Sunnah schools (Madhhabs: ${contradictionAnalysis.detectedSchools.map((s) => s.toUpperCase()).join(', ')}).\n'
        'Multiple valid jurisprudential opinions (Madhhabs) are present in the evidence below.\n'
        'Rules for response:\n'
        '1. Explicitly attribute each ruling to its respective school (e.g. "In the Hanafi school...", "According to the Shafi\'i view...").\n'
        '2. Present each position respectfully with its underlying evidence without asserting one school as universally binding.\n'
        '3. Do not invent an artificial consensus where classical scholars differed.\n\n',
      );
    } else if (activeMadhhabMode.toLowerCase() != 'general') {
      final schoolName = activeMadhhabMode[0].toUpperCase() + activeMadhhabMode.substring(1).toLowerCase();
      buffer.write(
        '[MADHHAB FOCUS: $schoolName School]\n'
        'The user has requested jurisprudence according to the $schoolName school of thought. '
        'Prioritize $schoolName rulings while acknowledging foundational Quran and Hadith evidence.\n\n',
      );
    }

    int index = 1;
    for (final entry in contradictionAnalysis.taggedEntries) {
      if (!entry.passedThreshold) continue;

      final sourceId = _generateSourceId(entry, index++);
      
      // Register multiple lookup aliases into sourceMap
      sourceMap[sourceId] = entry;
      sourceMap[sourceId.toLowerCase()] = entry;
      sourceMap[entry.title.toLowerCase()] = entry;

      final quranMatch = RegExp(r'(\d+)\s*:\s*(\d+)').firstMatch(entry.title);
      if (quranMatch != null) {
        final surah = quranMatch.group(1)!;
        final ayah = quranMatch.group(2)!;
        sourceMap['quran_${surah}_$ayah'] = entry;
        sourceMap['$surah:$ayah'] = entry;
        sourceMap['quran $surah:$ayah'] = entry;
        sourceMap['surah $surah:$ayah'] = entry;
      }

      if (entry.source == 'web' || entry.category.toLowerCase().contains('web')) {
        final domainMatch = RegExp(r'\[Web:\s*([^\]]+)\]').firstMatch(entry.title);
        if (domainMatch != null) {
          final domain = domainMatch.group(1)!.trim();
          final domainBase = domain.split('.').first;
          sourceMap[domain] = entry;
          sourceMap[domain.toLowerCase()] = entry;
          sourceMap[domainBase] = entry;
          sourceMap[domainBase.toLowerCase()] = entry;
          sourceMap['web_$domainBase'] = entry;
        }
      }

      final detectedSchool = MadhabFilter.detectEntryMadhhab(entry);
      final schoolLabel = detectedSchool != null
          ? detectedSchool[0].toUpperCase() + detectedSchool.substring(1)
          : (entry.source == 'quran' || entry.category.toLowerCase().contains('quran')
              ? 'Quranic Canonical Source'
              : (entry.source == 'hadith' || entry.category.toLowerCase().contains('hadith')
                  ? 'Hadith Canonical Source'
                  : 'General / Consensus'));

      buffer.write('--- SOURCE_ID=$sourceId ---\n');
      buffer.write('Title: ${entry.title}\n');
      buffer.write('Category: ${entry.category}\n');
      buffer.write('Madhhab: $schoolLabel\n');
      buffer.write('Origin: ${entry.retrievalOrigin}\n');
      buffer.write('Content:\n${entry.content.trim()}\n\n');
    }

    buffer.write('[END ISLAMIC EVIDENCE]\n');

    return EvidenceBlockResult(
      formattedBlock: buffer.toString(),
      evidenceState: state,
      sourceMap: sourceMap,
      contradictionAnalysis: contradictionAnalysis,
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
