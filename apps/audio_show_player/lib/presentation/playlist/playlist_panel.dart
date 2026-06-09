import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../domain/track_state.dart';
import '../theme.dart';

class PlaylistPanel extends ConsumerStatefulWidget {
  const PlaylistPanel({super.key});

  @override
  ConsumerState<PlaylistPanel> createState() => _PlaylistPanelState();
}

class _PlaylistPanelState extends ConsumerState<PlaylistPanel> {
  bool _dragging = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(showControllerProvider);
    final controller = ref.read(showControllerProvider.notifier);
    final tracks = state.project.tracks;

    return DropTarget(
      onDragEntered: (_) => setState(() => _dragging = true),
      onDragExited: (_) => setState(() => _dragging = false),
      onDragDone: (details) {
        setState(() => _dragging = false);
        controller.importPaths(details.files.map((f) => f.path).toList());
      },
      child: Container(
        decoration: BoxDecoration(
          color: _dragging
              ? AppTheme.accent.withValues(alpha: 0.08)
              : AppTheme.surfaceHigh,
          border: Border.all(
            color: _dragging ? AppTheme.accent : AppTheme.border,
            width: _dragging ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Playlist',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (tracks.isEmpty)
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'Drag audio files here\nor use Import',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white54,
                          ),
                    ),
                  ),
                ),
              )
            else
              Expanded(
                child: ReorderableListView.builder(
                  padding: const EdgeInsets.only(bottom: 8),
                  itemCount: tracks.length,
                  onReorderItem: (oldIndex, newIndex) =>
                      controller.reorderTracks(oldIndex, newIndex),
                  itemBuilder: (context, index) {
                    final track = tracks[index];
                    final trackState = state.stateFor(track.id);
                    return _TrackTile(
                      key: ValueKey(track.id),
                      index: index,
                      name: track.displayName,
                      state: trackState,
                      progress: trackState == TrackState.playing &&
                              state.durationMs > 0
                          ? state.positionMs / state.durationMs
                          : null,
                      onTap: () => controller.armTrack(track.id),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TrackTile extends StatelessWidget {
  const _TrackTile({
    required super.key,
    required this.index,
    required this.name,
    required this.state,
    this.progress,
    required this.onTap,
  });

  final int index;
  final String name;
  final TrackState state;
  final double? progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = switch (state) {
      TrackState.armed => AppTheme.armed,
      TrackState.playing => AppTheme.playing,
      TrackState.idle => Colors.transparent,
    };
    final fillColor = state == TrackState.playing
        ? AppTheme.playing.withValues(alpha: 0.15)
        : state == TrackState.armed
            ? AppTheme.armed.withValues(alpha: 0.08)
            : Colors.transparent;

    return Material(
      color: fillColor,
      child: InkWell(
        onTap: onTap,
        onLongPress: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: borderColor, width: 4),
              bottom: const BorderSide(color: AppTheme.border, width: 0.5),
            ),
          ),
          child: Stack(
            children: [
              if (progress != null)
                Positioned.fill(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: progress!.clamp(0, 1),
                      child: Container(
                        color: AppTheme.playing.withValues(alpha: 0.2),
                      ),
                    ),
                  ),
                ),
              ListTile(
                dense: true,
                leading: ReorderableDragStartListener(
                  index: index,
                  child: const Icon(Icons.drag_handle, color: Colors.white38),
                ),
                title: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: _stateBadge(state),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stateBadge(TrackState state) {
    final (label, color) = switch (state) {
      TrackState.armed => ('ARMED', AppTheme.armed),
      TrackState.playing => ('PLAY', AppTheme.playing),
      TrackState.idle => ('', Colors.transparent),
    };
    if (label.isEmpty) return const SizedBox(width: 8);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.bold),
      ),
    );
  }
}
