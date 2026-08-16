import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/services/mlx_inference_bridge.dart';

final activeModelBackendTypeProvider = StateProvider<ModelBackendType>((ref) {
  return ModelBackendType.llamaCppMetal; // Default on-device Metal GGUF engine
});

final activeBackendCapabilitiesProvider = Provider<BackendCapabilities>((ref) {
  final backendType = ref.watch(activeModelBackendTypeProvider);
  return MlxInferenceBridge.getCapabilities(backendType);
});
