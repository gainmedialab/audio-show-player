import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../domain/track_state.dart';
import '../controls/fade_gap_controls.dart';
import '../controls/performance_controls.dart';
import '../controls/playback_mode_bar.dart';
import '../waveform/waveform_editor.dart';

class EditView extends ConsumerStatefulWidget {
  const EditView({super.key});

  @override
  ConsumerState<EditView> createState() => _EditViewState();
}

class _EditViewState extends ConsumerState<EditView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(showControllerProvider.notifier).ensureArmedWaveform();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(showControllerProvider);
    final controller = ref.read(showControllerProvider.notifier);
    final armed = state.project.armedTrack;

    final status = state.isPlaying
        ? 'Playing'
        : armed != null && state.stateFor(armed.id) == TrackState.armed
            ? 'Armed'
            : 'Stopped';

    if (armed == null) {
      return const Center(
        child: Text('Select a track from the playlist'),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            armed.displayName,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Expanded(
            flex: 3,
            child: WaveformEditor(
              track: armed,
              positionMs: state.positionMs,
              editable: true,
              onCueInChanged: (ms) => controller.setCueIn(armed.id, ms),
              onCueOutChanged: (ms) => controller.setCueOut(armed.id, ms),
            ),
          ),
          const SizedBox(height: 16),
          FadeGapControls(
            track: armed,
            defaultGapMs: state.project.defaultGapMs,
            crossfadeMs: state.project.crossfadeMs,
            onFadeInChanged: (v) => controller.setFadeIn(armed.id, v),
            onFadeOutChanged: (v) => controller.setFadeOut(armed.id, v),
            onVolumeChanged: (v) => controller.setVolume(armed.id, v),
            onLoopChanged: (v) => controller.setLoopCue(armed.id, v),
            onGapChanged: controller.setDefaultGap,
            onCrossfadeChanged: controller.setCrossfade,
          ),
          const SizedBox(height: 16),
          Center(
            child: PerformanceControls(
              isPlaying: state.isPlaying,
              statusLabel: status,
              onPlayPause: controller.togglePlayPause,
              onStop: controller.stop,
              compact: true,
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: PlaybackModeBar(
              mode: state.project.playbackMode,
              onChanged: controller.setPlaybackMode,
            ),
          ),
        ],
      ),
    );
  }
}
