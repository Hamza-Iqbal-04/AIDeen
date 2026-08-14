import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_tts_coreml/pocket_tts_coreml.dart';
import 'package:pocket_tts_coreml/pocket_tts_coreml_platform_interface.dart';
import 'package:pocket_tts_coreml/pocket_tts_coreml_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockPocketTtsCoremlPlatform
    with MockPlatformInterfaceMixin
    implements PocketTtsCoremlPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final PocketTtsCoremlPlatform initialPlatform = PocketTtsCoremlPlatform.instance;

  test('$MethodChannelPocketTtsCoreml is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelPocketTtsCoreml>());
  });

  test('getPlatformVersion', () async {
    PocketTtsCoreml pocketTtsCoremlPlugin = PocketTtsCoreml();
    MockPocketTtsCoremlPlatform fakePlatform = MockPocketTtsCoremlPlatform();
    PocketTtsCoremlPlatform.instance = fakePlatform;

    expect(await pocketTtsCoremlPlugin.getPlatformVersion(), '42');
  });
}
