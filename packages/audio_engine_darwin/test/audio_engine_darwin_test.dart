import 'package:flutter_test/flutter_test.dart';
import 'package:audio_engine_darwin/audio_engine_darwin.dart';
import 'package:audio_engine_darwin/audio_engine_darwin_platform_interface.dart';
import 'package:audio_engine_darwin/audio_engine_darwin_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockAudioEngineDarwinPlatform
    with MockPlatformInterfaceMixin
    implements AudioEngineDarwinPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final AudioEngineDarwinPlatform initialPlatform = AudioEngineDarwinPlatform.instance;

  test('$MethodChannelAudioEngineDarwin is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelAudioEngineDarwin>());
  });

  test('getPlatformVersion', () async {
    AudioEngineDarwin audioEngineDarwinPlugin = AudioEngineDarwin();
    MockAudioEngineDarwinPlatform fakePlatform = MockAudioEngineDarwinPlatform();
    AudioEngineDarwinPlatform.instance = fakePlatform;

    expect(await audioEngineDarwinPlugin.getPlatformVersion(), '42');
  });
}
