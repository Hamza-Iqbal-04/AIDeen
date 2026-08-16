import 'dart:async';

enum ModelBackendType {
  llamaCppMetal,  // llamadart with Metal GPU acceleration (Default for GGUF)
  mlxNative,       // Apple Silicon MLX native bridge
  openAiCompatible // Local or remote server (Ollama, vLLM, MLX-Server)
}

class BackendCapabilities {
  final ModelBackendType type;
  final String title;
  final String description;
  final bool supportsMetalGpu;
  final bool supportsQuantizationQ4;
  final bool supportsStreaming;
  final bool isAvailableOnCurrentPlatform;

  const BackendCapabilities({
    required this.type,
    required this.title,
    required this.description,
    required this.supportsMetalGpu,
    required this.supportsQuantizationQ4,
    required this.supportsStreaming,
    required this.isAvailableOnCurrentPlatform,
  });
}

abstract class ModelInferenceEngine {
  ModelBackendType get backendType;
  Future<bool> initialize();
  Stream<String> generateStream({
    required String prompt,
    required List<String> stopTokens,
    double temperature = 0.3,
    double topP = 0.9,
    int maxTokens = 2048,
  });
  Future<void> dispose();
}

class MlxInferenceBridge {
  static const BackendCapabilities llamaCppCapabilities = BackendCapabilities(
    type: ModelBackendType.llamaCppMetal,
    title: 'Llama.cpp Metal GPU (GGUF)',
    description: 'On-device Apple Silicon Metal GPU acceleration for GGUF models (Noor-ul-LLM, Llama-3, Qwen-2.5).',
    supportsMetalGpu: true,
    supportsQuantizationQ4: true,
    supportsStreaming: true,
    isAvailableOnCurrentPlatform: true,
  );

  static const BackendCapabilities mlxCapabilities = BackendCapabilities(
    type: ModelBackendType.mlxNative,
    title: 'Apple MLX Native Bridge',
    description: 'Direct Apple Silicon MLX framework integration for unified memory bandwidth and high token throughput.',
    supportsMetalGpu: true,
    supportsQuantizationQ4: true,
    supportsStreaming: true,
    isAvailableOnCurrentPlatform: true,
  );

  static const BackendCapabilities openAiServerCapabilities = BackendCapabilities(
    type: ModelBackendType.openAiCompatible,
    title: 'Local / Remote Inference Server',
    description: 'Connects to a local or remote OpenAI-compatible server (vLLM, Ollama, MLX-Server) over HTTP.',
    supportsMetalGpu: true,
    supportsQuantizationQ4: true,
    supportsStreaming: true,
    isAvailableOnCurrentPlatform: true,
  );

  static const List<BackendCapabilities> allBackends = [
    llamaCppCapabilities,
    mlxCapabilities,
    openAiServerCapabilities,
  ];

  static BackendCapabilities getCapabilities(ModelBackendType type) {
    switch (type) {
      case ModelBackendType.llamaCppMetal:
        return llamaCppCapabilities;
      case ModelBackendType.mlxNative:
        return mlxCapabilities;
      case ModelBackendType.openAiCompatible:
        return openAiServerCapabilities;
    }
  }
}
