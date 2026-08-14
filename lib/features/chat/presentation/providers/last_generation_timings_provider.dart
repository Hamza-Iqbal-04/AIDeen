import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Stores the formatted ASCII timing table from the most recent generation.
final lastGenerationTimingsProvider = StateProvider<String?>((ref) => null);
