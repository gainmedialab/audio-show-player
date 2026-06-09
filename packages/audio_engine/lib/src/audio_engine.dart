import 'audio_engine_event.dart';
import 'audio_engine_platform.dart';
import 'audio_playback_config.dart';

class AudioEngine {
  AudioEngine({AudioEnginePlatform? platform})
      : _platform = platform ?? AudioEnginePlatform.instance;

  final AudioEnginePlatform _platform;

  Stream<AudioEngineEvent> get events => _platform.events;

  Future<double> getDurationMs(String uri, {String? bookmark}) =>
      _platform.getDurationMs(uri, bookmark: bookmark);

  Future<String?> createBookmark(String uri) =>
      _platform.createBookmark(uri);

  Future<void> play(AudioPlaybackConfig config) => _platform.play(config);

  Future<void> armNext(AudioPlaybackConfig config) =>
      _platform.armNext(config);

  Future<void> pause() => _platform.pause();

  Future<void> stop() => _platform.stop();

  Future<List<double>> generateWaveformPeaks(
    String uri, {
    String? bookmark,
    int pointCount = 2000,
  }) =>
      _platform.generateWaveformPeaks(
        uri,
        bookmark: bookmark,
        pointCount: pointCount,
      );
}
