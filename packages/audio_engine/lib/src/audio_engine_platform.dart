import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'audio_engine_event.dart';
import 'audio_playback_config.dart';

abstract class AudioEnginePlatform extends PlatformInterface {
  AudioEnginePlatform() : super(token: _token);

  static final Object _token = Object();
  static AudioEnginePlatform _instance = _UnimplementedAudioEngine();

  static AudioEnginePlatform get instance => _instance;

  static set instance(AudioEnginePlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Stream<AudioEngineEvent> get events;

  Future<double> getDurationMs(String uri, {String? bookmark});

  Future<String?> createBookmark(String uri);

  Future<void> play(AudioPlaybackConfig config);

  Future<void> armNext(AudioPlaybackConfig config);

  Future<void> pause();

  Future<void> stop();

  Future<List<double>> generateWaveformPeaks(
    String uri, {
    String? bookmark,
    int pointCount = 2000,
  });
}

class _UnimplementedAudioEngine extends AudioEnginePlatform {
  @override
  Stream<AudioEngineEvent> get events => const Stream.empty();

  @override
  Future<double> getDurationMs(String uri, {String? bookmark}) {
    throw UnimplementedError('Audio engine not available on this platform.');
  }

  @override
  Future<String?> createBookmark(String uri) async => null;

  @override
  Future<void> play(AudioPlaybackConfig config) {
    throw UnimplementedError('Audio engine not available on this platform.');
  }

  @override
  Future<void> armNext(AudioPlaybackConfig config) async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> stop() async {}

  @override
  Future<List<double>> generateWaveformPeaks(
    String uri, {
    String? bookmark,
    int pointCount = 2000,
  }) async =>
      List<double>.filled(pointCount, 0);
}
