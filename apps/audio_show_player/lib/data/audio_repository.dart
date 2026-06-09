import 'package:audio_engine/audio_engine.dart';

import '../domain/audio_track.dart';
import '../domain/playback_mode.dart';
import '../domain/show_project.dart';

class AudioRepository {
  AudioRepository(this._engine);

  final AudioEngine _engine;

  Stream<AudioEngineEvent> get events => _engine.events;

  Future<double> getDurationMs(AudioTrack track) =>
      _engine.getDurationMs(track.sourceUri, bookmark: track.bookmark);

  Future<String?> createBookmark(String path) => _engine.createBookmark(path);

  AudioPlaybackConfig configForTrack(
    AudioTrack track,
    ShowProject project, {
    AudioTrack? nextTrack,
  }) {
    final useCrossfade = project.playbackMode == PlaybackMode.playAll &&
        nextTrack != null;
    return AudioPlaybackConfig(
      uri: track.sourceUri,
      bookmark: track.bookmark,
      cueInMs: track.cueInMs,
      cueOutMs: track.effectiveCueOutMs,
      fadeInMs: track.fadeInMs,
      fadeOutMs: track.fadeOutMs,
      volume: track.volume,
      loopCueRegion: track.loopCueRegion,
      crossfadeMs: useCrossfade ? project.crossfadeMs : 0,
      gapMs: project.defaultGapMs,
    );
  }

  Future<void> playTrack(
    AudioTrack track,
    ShowProject project, {
    AudioTrack? nextTrack,
  }) async {
    if (nextTrack != null &&
        (project.playbackMode == PlaybackMode.playAll ||
            project.playbackMode == PlaybackMode.auto)) {
      await _engine.armNext(configForTrack(nextTrack, project));
    }
    await _engine.play(configForTrack(track, project, nextTrack: nextTrack));
  }

  Future<void> stop() => _engine.stop();

  Future<void> pause() => _engine.pause();

  Future<List<double>> generateWaveformPeaks(AudioTrack track) =>
      _engine.generateWaveformPeaks(
        track.sourceUri,
        bookmark: track.bookmark,
      );
}
