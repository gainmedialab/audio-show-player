import 'dart:async';

import 'package:audio_engine/audio_engine.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:state_notifier/state_notifier.dart';

import '../data/audio_repository.dart';
import '../data/import_repository.dart';
import '../data/project_repository.dart';
import '../data/waveform_cache.dart';
import '../domain/app_mode.dart';
import '../domain/audio_track.dart';
import '../domain/playback_mode.dart';
import '../domain/show_project.dart';
import '../domain/track_state.dart';

class ShowState {
  const ShowState({
    required this.project,
    this.appMode = AppMode.show,
    this.isPlaying = false,
    this.positionMs = 0,
    this.durationMs = 0,
    this.trackStates = const {},
    this.isGeneratingWaveform = false,
    this.statusMessage,
    this.projectPath,
  });

  final ShowProject project;
  final AppMode appMode;
  final bool isPlaying;
  final double positionMs;
  final double durationMs;
  final Map<String, TrackState> trackStates;
  final bool isGeneratingWaveform;
  final String? statusMessage;
  final String? projectPath;

  TrackState stateFor(String trackId) =>
      trackStates[trackId] ?? TrackState.idle;

  ShowState copyWith({
    ShowProject? project,
    AppMode? appMode,
    bool? isPlaying,
    double? positionMs,
    double? durationMs,
    Map<String, TrackState>? trackStates,
    bool? isGeneratingWaveform,
    String? statusMessage,
    String? projectPath,
    bool clearStatus = false,
  }) {
    return ShowState(
      project: project ?? this.project,
      appMode: appMode ?? this.appMode,
      isPlaying: isPlaying ?? this.isPlaying,
      positionMs: positionMs ?? this.positionMs,
      durationMs: durationMs ?? this.durationMs,
      trackStates: trackStates ?? this.trackStates,
      isGeneratingWaveform:
          isGeneratingWaveform ?? this.isGeneratingWaveform,
      statusMessage: clearStatus ? null : (statusMessage ?? this.statusMessage),
      projectPath: projectPath ?? this.projectPath,
    );
  }
}

class ShowController extends StateNotifier<ShowState> {
  ShowController({
    required AudioRepository audioRepository,
    required ImportRepository importRepository,
    required ProjectRepository projectRepository,
    required WaveformCache waveformCache,
  })  : _audio = audioRepository,
        _import = importRepository,
        _projects = projectRepository,
        _waveformCache = waveformCache,
        super(ShowState(project: ShowProject())) {
    _subscription = _audio.events.listen(_onAudioEvent);
  }

  final AudioRepository _audio;
  final ImportRepository _import;
  final ProjectRepository _projects;
  final WaveformCache _waveformCache;
  StreamSubscription<AudioEngineEvent>? _subscription;

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void setAppMode(AppMode mode) {
    state = state.copyWith(appMode: mode);
  }

  void setPlaybackMode(PlaybackMode mode) {
    state = state.copyWith(
      project: state.project.copyWith(playbackMode: mode),
    );
  }

  void setDefaultGap(double gapMs) {
    state = state.copyWith(
      project: state.project.copyWith(defaultGapMs: gapMs),
    );
  }

  void setCrossfade(double crossfadeMs) {
    state = state.copyWith(
      project: state.project.copyWith(crossfadeMs: crossfadeMs),
    );
  }

  Future<void> importPaths(List<String> paths) async {
    if (paths.isEmpty) return;
    final audioPaths = paths.where(_isAudioPath).toList();
    if (audioPaths.isEmpty) return;

    final imported = await _import.importFromPaths(audioPaths);
    final tracks = [...state.project.tracks, ...imported];
    var project = state.project.copyWith(tracks: tracks);
    if (project.armedTrackId == null && tracks.isNotEmpty) {
      project = project.copyWith(armedTrackId: tracks.first.id);
    }
    state = state.copyWith(project: project);

    for (final track in imported) {
      unawaited(_ensureWaveform(track.id));
    }
  }

  bool _isAudioPath(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.mp3') ||
        lower.endsWith('.wav') ||
        lower.endsWith('.aiff') ||
        lower.endsWith('.aif') ||
        lower.endsWith('.m4a') ||
        lower.endsWith('.flac') ||
        lower.endsWith('.ogg') ||
        lower.endsWith('.aac');
  }

  void reorderTracks(int oldIndex, int newIndex) {
    final tracks = [...state.project.tracks];
    final item = tracks.removeAt(oldIndex);
    tracks.insert(newIndex, item);
    state = state.copyWith(project: state.project.copyWith(tracks: tracks));
  }

  void armTrack(String trackId) {
    final states = _resetTrackStates();
    states[trackId] = TrackState.armed;
    state = state.copyWith(
      project: state.project.copyWith(armedTrackId: trackId, clearPlaying: true),
      trackStates: states,
      isPlaying: false,
      positionMs: 0,
    );
  }

  void armNext() {
    final idx = state.project.armedIndex;
    if (idx == null) return;
    final next = idx + 1;
    if (next < state.project.tracks.length) {
      armTrack(state.project.tracks[next].id);
    }
  }

  void armPrevious() {
    final idx = state.project.armedIndex;
    if (idx == null) return;
    final prev = idx - 1;
    if (prev >= 0) {
      armTrack(state.project.tracks[prev].id);
    }
  }

  Future<void> playArmed() async {
    final armed = state.project.armedTrack;
    if (armed == null) return;
    await _playTrack(armed);
  }

  Future<void> togglePlayPause() async {
    if (state.isPlaying) {
      await _audio.pause();
      state = state.copyWith(isPlaying: false);
    } else {
      await playArmed();
    }
  }

  Future<void> stop() async {
    await _audio.stop();
    final states = _resetTrackStates();
    final armed = state.project.armedTrackId;
    if (armed != null) states[armed] = TrackState.armed;
    state = state.copyWith(
      isPlaying: false,
      positionMs: 0,
      trackStates: states,
      project: state.project.copyWith(clearPlaying: true),
    );
  }

  Future<void> _playTrack(AudioTrack track) async {
    final idx = state.project.tracks.indexWhere((t) => t.id == track.id);
    AudioTrack? next;
    if (idx >= 0 && idx < state.project.tracks.length - 1) {
      next = state.project.tracks[idx + 1];
    }

    final states = _resetTrackStates();
    states[track.id] = TrackState.playing;

    state = state.copyWith(
      project: state.project.copyWith(
        armedTrackId: track.id,
        playingTrackId: track.id,
      ),
      trackStates: states,
      isPlaying: true,
      durationMs: track.effectiveCueOutMs - track.cueInMs,
    );

    await _audio.playTrack(track, state.project, nextTrack: next);
  }

  void _onAudioEvent(AudioEngineEvent event) {
    if (event.trackEnded) {
      _handleTrackEnded();
      return;
    }
    state = state.copyWith(
      isPlaying: event.state == AudioEngineState.playing,
      positionMs: event.positionMs,
      durationMs: event.durationMs > 0 ? event.durationMs : state.durationMs,
    );
    if (event.error != null) {
      state = state.copyWith(statusMessage: event.error);
    }
  }

  Future<void> _handleTrackEnded() async {
    final playingId = state.project.playingTrackId;
    final idx = state.project.tracks.indexWhere((t) => t.id == playingId);
    final mode = state.project.playbackMode;

    final states = _resetTrackStates();

    if (mode == PlaybackMode.manual) {
      final nextIdx = idx + 1;
      if (nextIdx < state.project.tracks.length) {
        final nextId = state.project.tracks[nextIdx].id;
        states[nextId] = TrackState.armed;
        state = state.copyWith(
          project: state.project.copyWith(
            armedTrackId: nextId,
            clearPlaying: true,
          ),
          trackStates: states,
          isPlaying: false,
          positionMs: 0,
        );
      } else {
        state = state.copyWith(
          project: state.project.copyWith(clearPlaying: true),
          trackStates: states,
          isPlaying: false,
          positionMs: 0,
        );
      }
      return;
    }

    if (mode == PlaybackMode.auto || mode == PlaybackMode.playAll) {
      final nextIdx = idx + 1;
      if (nextIdx < state.project.tracks.length) {
        final next = state.project.tracks[nextIdx];
        final gap = state.project.defaultGapMs;
        if (mode == PlaybackMode.auto && gap > 0) {
          await Future<void>.delayed(
            Duration(milliseconds: gap.round()),
          );
        }
        await _playTrack(next);
        return;
      }
    }

    state = state.copyWith(
      project: state.project.copyWith(clearPlaying: true),
      trackStates: states,
      isPlaying: false,
      positionMs: 0,
    );
  }

  Map<String, TrackState> _resetTrackStates() {
    return {for (final t in state.project.tracks) t.id: TrackState.idle};
  }

  void updateTrack(AudioTrack updated) {
    final tracks = state.project.tracks
        .map((t) => t.id == updated.id ? updated : t)
        .toList();
    state = state.copyWith(project: state.project.copyWith(tracks: tracks));
  }

  void setCueIn(String trackId, double ms) {
    final track = state.project.tracks.firstWhere((t) => t.id == trackId);
    updateTrack(track.copyWith(cueInMs: ms.clamp(0, track.effectiveCueOutMs)));
  }

  void setCueOut(String trackId, double ms) {
    final track = state.project.tracks.firstWhere((t) => t.id == trackId);
    final maxMs = track.durationMs > 0 ? track.durationMs : ms;
    updateTrack(track.copyWith(cueOutMs: ms.clamp(track.cueInMs, maxMs)));
  }

  void setFadeIn(String trackId, double ms) {
    final track = state.project.tracks.firstWhere((t) => t.id == trackId);
    updateTrack(track.copyWith(fadeInMs: ms.clamp(0, 30000)));
  }

  void setFadeOut(String trackId, double ms) {
    final track = state.project.tracks.firstWhere((t) => t.id == trackId);
    updateTrack(track.copyWith(fadeOutMs: ms.clamp(0, 30000)));
  }

  void setVolume(String trackId, double volume) {
    final track = state.project.tracks.firstWhere((t) => t.id == trackId);
    updateTrack(track.copyWith(volume: volume.clamp(0, 1)));
  }

  void setLoopCue(String trackId, bool loop) {
    final track = state.project.tracks.firstWhere((t) => t.id == trackId);
    updateTrack(track.copyWith(loopCueRegion: loop));
  }

  Future<void> _ensureWaveform(String trackId) async {
    final track = state.project.tracks.firstWhere((t) => t.id == trackId);
    if (track.waveformPeaks != null) return;

    var cached = await _waveformCache.load(track.sourceUri);
    if (cached != null) {
      updateTrack(track.copyWith(waveformPeaks: cached));
      return;
    }

    state = state.copyWith(isGeneratingWaveform: true);
    try {
      final peaks = await _audio.generateWaveformPeaks(track);
      await _waveformCache.save(track.sourceUri, peaks);
      final current = state.project.tracks.firstWhere((t) => t.id == trackId);
      updateTrack(current.copyWith(waveformPeaks: peaks));
    } finally {
      state = state.copyWith(isGeneratingWaveform: false);
    }
  }

  Future<void> ensureArmedWaveform() async {
    final armed = state.project.armedTrack;
    if (armed != null) {
      await _ensureWaveform(armed.id);
    }
  }

  Future<void> saveProject() async {
    final path = await _projects.saveProject(state.project, path: state.projectPath);
    if (path != null) {
      state = state.copyWith(
        projectPath: path,
        statusMessage: 'Saved to $path',
      );
    }
  }

  Future<void> loadProject() async {
    final project = await _projects.loadProject();
    if (project == null) return;
    var loaded = project;
    if (loaded.armedTrackId == null && loaded.tracks.isNotEmpty) {
      loaded = loaded.copyWith(armedTrackId: loaded.tracks.first.id);
    }
    final states = _resetTrackStatesFor(loaded);
    if (loaded.armedTrackId != null) {
      states[loaded.armedTrackId!] = TrackState.armed;
    }
    state = state.copyWith(
      project: loaded,
      trackStates: states,
      isPlaying: false,
      positionMs: 0,
    );
    for (final track in loaded.tracks) {
      unawaited(_ensureWaveform(track.id));
    }
  }

  Map<String, TrackState> _resetTrackStatesFor(ShowProject project) {
    return {for (final t in project.tracks) t.id: TrackState.idle};
  }

  KeyEventResult handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.space) {
      togglePlayPause();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      stop();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      armNext();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      armPrevious();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.enter) {
      playArmed();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }
}
