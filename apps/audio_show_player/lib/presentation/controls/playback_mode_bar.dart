import 'package:flutter/material.dart';

import '../../domain/playback_mode.dart';

class PlaybackModeBar extends StatelessWidget {
  const PlaybackModeBar({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  final PlaybackMode mode;
  final ValueChanged<PlaybackMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<PlaybackMode>(
      segments: PlaybackMode.values
          .map((m) => ButtonSegment(value: m, label: Text(m.label)))
          .toList(),
      selected: {mode},
      onSelectionChanged: (s) => onChanged(s.first),
    );
  }
}
