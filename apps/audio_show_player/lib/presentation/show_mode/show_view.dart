import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../domain/track_state.dart';
import '../controls/performance_controls.dart';
import '../controls/playback_mode_bar.dart';

class ShowView extends ConsumerWidget {
  const ShowView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(showControllerProvider);
    final controller = ref.read(showControllerProvider.notifier);
    final armed = state.project.armedTrack;
    final nextIdx = state.project.armedIndex;
    final nextTrack = nextIdx != null && nextIdx + 1 < state.project.tracks.length
        ? state.project.tracks[nextIdx + 1]
        : null;

    final status = state.isPlaying
        ? 'Playing'
        : armed != null && state.stateFor(armed.id) == TrackState.armed
            ? 'Armed'
            : 'Stopped';

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (armed != null) ...[
            Text(
              armed.displayName,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            if (nextTrack != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Next: ${nextTrack.displayName}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white54,
                      ),
                ),
              ),
          ] else
            Text(
              'No track armed',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white38,
                  ),
            ),
          const Spacer(),
          Center(
            child: PerformanceControls(
              isPlaying: state.isPlaying,
              statusLabel: status,
              onPlayPause: controller.togglePlayPause,
              onStop: controller.stop,
            ),
          ),
          const Spacer(),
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
