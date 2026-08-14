import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'pocket_tts_coreml_method_channel.dart';

abstract class PocketTtsCoremlPlatform extends PlatformInterface {
  /// Constructs a PocketTtsCoremlPlatform.
  PocketTtsCoremlPlatform() : super(token: _token);

  static final Object _token = Object();

  static PocketTtsCoremlPlatform _instance = MethodChannelPocketTtsCoreml();

  /// The default instance of [PocketTtsCoremlPlatform] to use.
  ///
  /// Defaults to [MethodChannelPocketTtsCoreml].
  static PocketTtsCoremlPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [PocketTtsCoremlPlatform] when
  /// they register themselves.
  static set instance(PocketTtsCoremlPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
