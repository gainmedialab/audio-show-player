import 'package:uuid/uuid.dart';

class AudioTrack {
  AudioTrack({
    required this.id,
    required this.displayName,
    required this.sourceUri,
    this.bookmark,
    this.cueInMs = 0,
    this.cueOutMs = 0,
    this.fadeInMs = 0,
    this.fadeOutMs = 0,
    this.volume = 1.0,
    this.loopCueRegion = false,
    this.durationMs = 0,
    this.waveformPeaks,
  });

  factory AudioTrack.fromPath(String path, {String? bookmark}) {
    final name = path.split('/').last;
    return AudioTrack(
      id: const Uuid().v4(),
      displayName: name,
      sourceUri: path,
      bookmark: bookmark,
    );
  }

  factory AudioTrack.fromJson(Map<String, dynamic> json) {
    return AudioTrack(
      id: json['id'] as String,
      displayName: json['displayName'] as String,
      sourceUri: json['sourceUri'] as String,
      bookmark: json['bookmark'] as String?,
      cueInMs: (json['cueInMs'] as num?)?.toDouble() ?? 0,
      cueOutMs: (json['cueOutMs'] as num?)?.toDouble() ?? 0,
      fadeInMs: (json['fadeInMs'] as num?)?.toDouble() ?? 0,
      fadeOutMs: (json['fadeOutMs'] as num?)?.toDouble() ?? 0,
      volume: (json['volume'] as num?)?.toDouble() ?? 1.0,
      loopCueRegion: json['loopCueRegion'] as bool? ?? false,
      durationMs: (json['durationMs'] as num?)?.toDouble() ?? 0,
      waveformPeaks: (json['waveformPeaks'] as List<dynamic>?)
          ?.map((e) => (e as num).toDouble())
          .toList(),
    );
  }

  final String id;
  final String displayName;
  final String sourceUri;
  final String? bookmark;
  final double cueInMs;
  final double cueOutMs;
  final double fadeInMs;
  final double fadeOutMs;
  final double volume;
  final bool loopCueRegion;
  final double durationMs;
  final List<double>? waveformPeaks;

  double get effectiveCueOutMs =>
      cueOutMs > 0 ? cueOutMs : (durationMs > 0 ? durationMs : 0);

  Map<String, dynamic> toJson() => {
        'id': id,
        'displayName': displayName,
        'sourceUri': sourceUri,
        if (bookmark != null) 'bookmark': bookmark,
        'cueInMs': cueInMs,
        'cueOutMs': cueOutMs,
        'fadeInMs': fadeInMs,
        'fadeOutMs': fadeOutMs,
        'volume': volume,
        'loopCueRegion': loopCueRegion,
        'durationMs': durationMs,
        if (waveformPeaks != null) 'waveformPeaks': waveformPeaks,
      };

  AudioTrack copyWith({
    String? id,
    String? displayName,
    String? sourceUri,
    String? bookmark,
    double? cueInMs,
    double? cueOutMs,
    double? fadeInMs,
    double? fadeOutMs,
    double? volume,
    bool? loopCueRegion,
    double? durationMs,
    List<double>? waveformPeaks,
    bool clearWaveformPeaks = false,
  }) {
    return AudioTrack(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      sourceUri: sourceUri ?? this.sourceUri,
      bookmark: bookmark ?? this.bookmark,
      cueInMs: cueInMs ?? this.cueInMs,
      cueOutMs: cueOutMs ?? this.cueOutMs,
      fadeInMs: fadeInMs ?? this.fadeInMs,
      fadeOutMs: fadeOutMs ?? this.fadeOutMs,
      volume: volume ?? this.volume,
      loopCueRegion: loopCueRegion ?? this.loopCueRegion,
      durationMs: durationMs ?? this.durationMs,
      waveformPeaks:
          clearWaveformPeaks ? null : (waveformPeaks ?? this.waveformPeaks),
    );
  }
}
