import 'audio_track.dart';
import 'playback_mode.dart';

class ShowProject {
  ShowProject({
    this.name = 'Untitled Show',
    this.playbackMode = PlaybackMode.manual,
    this.defaultGapMs = 0,
    this.crossfadeMs = 2000,
    this.tracks = const [],
    this.armedTrackId,
    this.playingTrackId,
  });

  factory ShowProject.fromJson(Map<String, dynamic> json) {
    return ShowProject(
      name: json['name'] as String? ?? 'Untitled Show',
      playbackMode: PlaybackMode.values.firstWhere(
        (m) => m.name == json['playbackMode'],
        orElse: () => PlaybackMode.manual,
      ),
      defaultGapMs: (json['defaultGapMs'] as num?)?.toDouble() ?? 0,
      crossfadeMs: (json['crossfadeMs'] as num?)?.toDouble() ?? 2000,
      tracks: (json['tracks'] as List<dynamic>?)
              ?.map((t) => AudioTrack.fromJson(t as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  final String name;
  final PlaybackMode playbackMode;
  final double defaultGapMs;
  final double crossfadeMs;
  final List<AudioTrack> tracks;
  final String? armedTrackId;
  final String? playingTrackId;

  AudioTrack? get armedTrack {
    final id = armedTrackId;
    if (id == null) return null;
    final i = tracks.indexWhere((t) => t.id == id);
    return i >= 0 ? tracks[i] : null;
  }

  AudioTrack? get playingTrack {
    final id = playingTrackId;
    if (id == null) return null;
    final i = tracks.indexWhere((t) => t.id == id);
    return i >= 0 ? tracks[i] : null;
  }

  int? get armedIndex {
    if (armedTrackId == null) return null;
    return tracks.indexWhere((t) => t.id == armedTrackId);
  }

  Map<String, dynamic> toJson() => {
        'version': 1,
        'name': name,
        'playbackMode': playbackMode.name,
        'defaultGapMs': defaultGapMs,
        'crossfadeMs': crossfadeMs,
        'tracks': tracks.map((t) => t.toJson()).toList(),
      };

  ShowProject copyWith({
    String? name,
    PlaybackMode? playbackMode,
    double? defaultGapMs,
    double? crossfadeMs,
    List<AudioTrack>? tracks,
    String? armedTrackId,
    String? playingTrackId,
    bool clearArmed = false,
    bool clearPlaying = false,
  }) {
    return ShowProject(
      name: name ?? this.name,
      playbackMode: playbackMode ?? this.playbackMode,
      defaultGapMs: defaultGapMs ?? this.defaultGapMs,
      crossfadeMs: crossfadeMs ?? this.crossfadeMs,
      tracks: tracks ?? this.tracks,
      armedTrackId:
          clearArmed ? null : (armedTrackId ?? this.armedTrackId),
      playingTrackId:
          clearPlaying ? null : (playingTrackId ?? this.playingTrackId),
    );
  }
}
