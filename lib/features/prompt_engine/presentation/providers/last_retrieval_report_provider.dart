import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/retrieval_report.dart';

final lastRetrievalReportProvider = StateProvider<RetrievalReport?>((ref) => null);
