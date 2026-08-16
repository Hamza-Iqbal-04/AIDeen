enum DeviceMemoryTier {
  extreme12GB, // iPhone 17 Air / 17 Pro / M-series iPads (12GB+ RAM)
  high8GB,     // iPhone 15 Pro / 16 / 16 Pro (8GB RAM)
  balanced6GB, // iPhone 13 / 14 / 15 base (6GB RAM)
}

class DevicePerformanceProfile {
  final DeviceMemoryTier tier;
  final String title;
  final String description;
  final int gpuLayers;
  final int contextLength;
  final int threads;
  final int batchSize;
  final double estimatedVramUsageGb;
  final bool enableFlashAttention;
  final bool enableKvCacheReuse;

  const DevicePerformanceProfile({
    required this.tier,
    required this.title,
    required this.description,
    required this.gpuLayers,
    required this.contextLength,
    required this.threads,
    required this.batchSize,
    required this.estimatedVramUsageGb,
    this.enableFlashAttention = true,
    this.enableKvCacheReuse = true,
  });
}

class DevicePerformanceProfileService {
  static const DevicePerformanceProfile profile12GB = DevicePerformanceProfile(
    tier: DeviceMemoryTier.extreme12GB,
    title: 'iPhone 17 Air / Pro (12GB Unified RAM)',
    description: 'Full Metal GPU acceleration with 8K context window, 4 threads, and maximum generation speed for 7B models.',
    gpuLayers: 99, // 100% full offload to Apple Silicon GPU
    contextLength: 8192,
    threads: 4,
    batchSize: 512,
    estimatedVramUsageGb: 4.6,
    enableFlashAttention: true,
    enableKvCacheReuse: true,
  );

  static const DevicePerformanceProfile profile8GB = DevicePerformanceProfile(
    tier: DeviceMemoryTier.high8GB,
    title: 'iPhone 15 Pro / 16 (8GB RAM)',
    description: 'High performance Metal GPU acceleration with 4K context window and optimal memory safety.',
    gpuLayers: 99,
    contextLength: 4096,
    threads: 4,
    batchSize: 256,
    estimatedVramUsageGb: 4.2,
    enableFlashAttention: true,
    enableKvCacheReuse: true,
  );

  static const DevicePerformanceProfile profile6GB = DevicePerformanceProfile(
    tier: DeviceMemoryTier.balanced6GB,
    title: 'Standard iPhone (6GB RAM)',
    description: 'Balanced hybrid CPU/GPU configuration to ensure memory safety and avoid background Jetsam termination.',
    gpuLayers: 32,
    contextLength: 2048,
    threads: 3,
    batchSize: 128,
    estimatedVramUsageGb: 2.8,
    enableFlashAttention: false,
    enableKvCacheReuse: false,
  );

  static const List<DevicePerformanceProfile> allProfiles = [
    profile12GB,
    profile8GB,
    profile6GB,
  ];

  static DevicePerformanceProfile getProfile(DeviceMemoryTier tier) {
    switch (tier) {
      case DeviceMemoryTier.extreme12GB:
        return profile12GB;
      case DeviceMemoryTier.high8GB:
        return profile8GB;
      case DeviceMemoryTier.balanced6GB:
        return profile6GB;
    }
  }

  /// Default profile tailored for iPhone 17 Air (12GB RAM)
  static DevicePerformanceProfile get defaultProfile => profile12GB;
}
