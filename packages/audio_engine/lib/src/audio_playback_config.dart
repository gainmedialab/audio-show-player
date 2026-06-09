class AudioPlaybackConfig {
  const AudioPlaybackConfig({
    required this.uri,
    this.bookmark,
    this.cueInMs = 0,
    this.cueOutMs = 0,
    this.fadeInMs = 0,
    this.fadeOutMs = 0,
    this.volume = 1.0,
    this.loopCueRegion = false,
    this.crossfadeMs = 0,
    this.gapMs = 0,
  });

  final String uri;
  final String? bookmark;
  final double cueInMs;
  final double cueOutMs;
  final double fadeInMs;
  final double fadeOutMs;
  final double volume;
  final bool loopCueRegion;
  final double crossfadeMs;
  final double gapMs;

  Map<String, dynamic> toMap() => {
        'uri': uri,
        if (bookmark != null) 'bookmark': bookmark,
        'cueInMs': cueInMs,
        'cueOutMs': cueOutMs,
        'fadeInMs': fadeInMs,
        'fadeOutMs': fadeOutMs,
        'volume': volume,
        'loopCueRegion': loopCueRegion,
        'crossfadeMs': crossfadeMs,
        'gapMs': gapMs,
      };

  AudioPlaybackConfig copyWith({
    String? uri,
    String? bookmark,
    double? cueInMs,
    double? cueOutMs,
    double? fadeInMs,
    double? fadeOutMs,
    double? volume,
    bool? loopCueRegion,
    double? crossfadeMs,
    double? gapMs,
  }) {
    return AudioPlaybackConfig(
      uri: uri ?? this.uri,
      bookmark: bookmark ?? this.bookmark,
      cueInMs: cueInMs ?? this.cueInMs,
      cueOutMs: cueOutMs ?? this.cueOutMs,
      fadeInMs: fadeInMs ?? this.fadeInMs,
      fadeOutMs: fadeOutMs ?? this.fadeOutMs,
      volume: volume ?? this.volume,
      loopCueRegion: loopCueRegion ?? this.loopCueRegion,
      crossfadeMs: crossfadeMs ?? this.crossfadeMs,
      gapMs: gapMs ?? this.gapMs,
    );
  }
}
