import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'pocket_tts_coreml_platform_interface.dart';

/// An implementation of [PocketTtsCoremlPlatform] that uses method channels.
class MethodChannelPocketTtsCoreml extends PocketTtsCoremlPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('pocket_tts_coreml');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>(
      'getPlatformVersion',
    );
    return version;
  }
}
