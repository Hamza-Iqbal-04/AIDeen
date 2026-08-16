import 'dart:math' as math;

class VectorUtils {
  static double dotProduct(List<double> a, List<double> b) {
    final len = math.min(a.length, b.length);
    double sum = 0.0;
    for (int i = 0; i < len; i++) {
      sum += a[i] * b[i];
    }
    return sum;
  }

  static double magnitude(List<double> vec) {
    double sum = 0.0;
    for (final val in vec) {
      sum += val * val;
    }
    return math.sqrt(sum);
  }

  static double cosineSimilarity(List<double> a, List<double> b) {
    if (a.isEmpty || b.isEmpty) return 0.0;
    final magA = magnitude(a);
    final magB = magnitude(b);
    if (magA == 0.0 || magB == 0.0) return 0.0;
    final dot = dotProduct(a, b);
    return dot / (magA * magB);
  }
}

/// Lightweight semantic vector representation service for on-device retrieval
class SemanticEmbeddingService {
  /// Generates an n-gram character and token hash-based dense embedding vector (dimension: 128)
  /// for real-time zero-dependency on-device semantic similarity.
  static List<double> generateEmbedding(String text, {int dimensions = 128}) {
    final vector = List<double>.filled(dimensions, 0.0);
    final normalized = text.toLowerCase().trim();
    if (normalized.isEmpty) return vector;

    final tokens = normalized.split(RegExp(r'\s+'));
    
    // 1. Unigram token hashing
    for (final token in tokens) {
      if (token.isEmpty) continue;
      final hash = _hashString(token);
      final idx = hash.abs() % dimensions;
      final sign = hash >= 0 ? 1.0 : -1.0;
      vector[idx] += 1.5 * sign;
    }

    // 2. Character 3-gram hashing (captures morphological roots and Arabic transliteration variants)
    if (normalized.length >= 3) {
      for (int i = 0; i <= normalized.length - 3; i++) {
        final trigram = normalized.substring(i, i + 3);
        final hash = _hashString(trigram);
        final idx = hash.abs() % dimensions;
        final sign = hash >= 0 ? 1.0 : -1.0;
        vector[idx] += 0.5 * sign;
      }
    }

    // 3. Normalize vector to unit length
    final mag = VectorUtils.magnitude(vector);
    if (mag > 0) {
      for (int i = 0; i < dimensions; i++) {
        vector[i] /= mag;
      }
    }

    return vector;
  }

  static int _hashString(String str) {
    int hash = 5381;
    for (int i = 0; i < str.length; i++) {
      hash = ((hash << 5) + hash) + str.codeUnitAt(i);
      hash = hash & 0x7FFFFFFF; // Keep 31-bit positive int
    }
    return hash;
  }

  /// Calculates semantic relevance score between 0 and 100
  static double calculateRelevance(String query, String document) {
    final vQuery = generateEmbedding(query);
    final vDoc = generateEmbedding(document);
    final similarity = VectorUtils.cosineSimilarity(vQuery, vDoc);
    // Scale [-1, 1] to [0, 100]
    final normalized = math.max(0.0, similarity);
    return normalized * 100.0;
  }
}
