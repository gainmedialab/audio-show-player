enum AudioEngineState {
  stopped,
  playing,
  paused,
  armed,
}

class AudioEngineEvent {
  const AudioEngineEvent({
    required this.state,
    this.positionMs = 0,
    this.durationMs = 0,
    this.trackEnded = false,
    this.error,
  });

  final AudioEngineState state;
  final double positionMs;
  final double durationMs;
  final bool trackEnded;
  final String? error;

  factory AudioEngineEvent.fromMap(Map<dynamic, dynamic> map) {
    return AudioEngineEvent(
      state: AudioEngineState.values.firstWhere(
        (s) => s.name == map['state'],
        orElse: () => AudioEngineState.stopped,
      ),
      positionMs: (map['positionMs'] as num?)?.toDouble() ?? 0,
      durationMs: (map['durationMs'] as num?)?.toDouble() ?? 0,
      trackEnded: map['trackEnded'] as bool? ?? false,
      error: map['error'] as String?,
    );
  }
}
