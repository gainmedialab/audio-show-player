import 'package:audio_engine/audio_engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/audio_repository.dart';
import '../data/import_repository.dart';
import '../data/project_repository.dart';
import '../data/waveform_cache.dart';
import 'show_controller.dart';

final audioEngineProvider = Provider<AudioEngine>((ref) => AudioEngine());

final audioRepositoryProvider = Provider<AudioRepository>((ref) {
  return AudioRepository(ref.watch(audioEngineProvider));
});

final importRepositoryProvider = Provider<ImportRepository>((ref) {
  return ImportRepository(ref.watch(audioEngineProvider));
});

final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  return ProjectRepository();
});

final waveformCacheProvider = Provider<WaveformCache>((ref) {
  return WaveformCache();
});

final showControllerProvider =
    StateNotifierProvider<ShowController, ShowState>((ref) {
  return ShowController(
    audioRepository: ref.watch(audioRepositoryProvider),
    importRepository: ref.watch(importRepositoryProvider),
    projectRepository: ref.watch(projectRepositoryProvider),
    waveformCache: ref.watch(waveformCacheProvider),
  );
});
