import 'package:audio_engine/audio_engine.dart';

class WaveformGenerator {
  WaveformGenerator({AudioEngine? engine}) : _engine = engine ?? AudioEngine();

  final AudioEngine _engine;

  Future<List<double>> generatePeaks(
    String uri, {
    String? bookmark,
    int pointCount = 2000,
  }) =>
      _engine.generateWaveformPeaks(
        uri,
        bookmark: bookmark,
        pointCount: pointCount,
      );
}
