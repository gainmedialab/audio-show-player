import 'package:flutter/material.dart';

import '../../domain/audio_track.dart';

class FadeGapControls extends StatelessWidget {
  const FadeGapControls({
    super.key,
    required this.track,
    required this.defaultGapMs,
    required this.crossfadeMs,
    required this.onFadeInChanged,
    required this.onFadeOutChanged,
    required this.onVolumeChanged,
    required this.onLoopChanged,
    required this.onGapChanged,
    required this.onCrossfadeChanged,
  });

  final AudioTrack track;
  final double defaultGapMs;
  final double crossfadeMs;
  final ValueChanged<double> onFadeInChanged;
  final ValueChanged<double> onFadeOutChanged;
  final ValueChanged<double> onVolumeChanged;
  final ValueChanged<bool> onLoopChanged;
  final ValueChanged<double> onGapChanged;
  final ValueChanged<double> onCrossfadeChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _slider(
          label: 'Fade In',
          value: track.fadeInMs,
          max: 10000,
          format: _formatMs,
          onChanged: onFadeInChanged,
        ),
        _slider(
          label: 'Fade Out',
          value: track.fadeOutMs,
          max: 10000,
          format: _formatMs,
          onChanged: onFadeOutChanged,
        ),
        _slider(
          label: 'Volume',
          value: track.volume * 100,
          max: 100,
          format: (v) => '${v.round()}%',
          onChanged: (v) => onVolumeChanged(v / 100),
        ),
        _slider(
          label: 'Gap',
          value: defaultGapMs,
          max: 10000,
          format: _formatMs,
          onChanged: onGapChanged,
        ),
        _slider(
          label: 'Crossfade',
          value: crossfadeMs,
          max: 10000,
          format: _formatMs,
          onChanged: onCrossfadeChanged,
        ),
        FilterChip(
          label: const Text('Loop cue'),
          selected: track.loopCueRegion,
          onSelected: onLoopChanged,
        ),
      ],
    );
  }

  Widget _slider({
    required String label,
    required double value,
    required double max,
    required String Function(double) format,
    required ValueChanged<double> onChanged,
  }) {
    return SizedBox(
      width: 200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label: ${format(value)}', style: const TextStyle(fontSize: 12)),
          Slider(
            value: value.clamp(0, max),
            min: 0,
            max: max,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  String _formatMs(double ms) {
    final seconds = ms / 1000;
    return '${seconds.toStringAsFixed(1)}s';
  }
}
