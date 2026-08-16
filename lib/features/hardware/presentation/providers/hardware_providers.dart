import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/services/device_performance_profile_service.dart';

final activeDeviceMemoryTierProvider = StateProvider<DeviceMemoryTier>((ref) {
  return DeviceMemoryTier.extreme12GB; // Default optimized for iPhone 17 Air (12GB RAM)
});

final activeDevicePerformanceProfileProvider = Provider<DevicePerformanceProfile>((ref) {
  final tier = ref.watch(activeDeviceMemoryTierProvider);
  return DevicePerformanceProfileService.getProfile(tier);
});
