import 'package:audio_engine/audio_engine.dart';

import '../domain/audio_track.dart';

class ImportRepository {
  ImportRepository(this._engine);

  final AudioEngine _engine;

  Future<AudioTrack> importFromPath(String path) async {
    final bookmark = await _engine.createBookmark(path);
    var track = AudioTrack.fromPath(path, bookmark: bookmark);
    final duration = await _engine.getDurationMs(path, bookmark: bookmark);
    return track.copyWith(
      durationMs: duration,
      cueOutMs: duration,
    );
  }

  Future<List<AudioTrack>> importFromPaths(List<String> paths) async {
    final tracks = <AudioTrack>[];
    for (final path in paths) {
      tracks.add(await importFromPath(path));
    }
    return tracks;
  }
}
