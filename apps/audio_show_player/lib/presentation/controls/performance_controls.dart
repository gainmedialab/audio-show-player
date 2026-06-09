import 'package:flutter/material.dart';

import '../theme.dart';

class PerformanceControls extends StatelessWidget {
  const PerformanceControls({
    super.key,
    required this.isPlaying,
    required this.statusLabel,
    required this.onPlayPause,
    required this.onStop,
    this.compact = false,
  });

  final bool isPlaying;
  final String statusLabel;
  final VoidCallback onPlayPause;
  final VoidCallback onStop;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final buttonSize = compact ? 80.0 : 140.0;
    final iconSize = compact ? 40.0 : 72.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          statusLabel.toUpperCase(),
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                letterSpacing: 2,
                color: Colors.white70,
              ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              iconSize: 32,
              onPressed: onStop,
              icon: const Icon(Icons.stop_circle_outlined),
              tooltip: 'Stop (Esc)',
            ),
            const SizedBox(width: 24),
            Material(
              color: isPlaying ? AppTheme.playing : AppTheme.accent,
              shape: const CircleBorder(),
              elevation: 8,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onPlayPause,
                child: SizedBox(
                  width: buttonSize,
                  height: buttonSize,
                  child: Icon(
                    isPlaying ? Icons.pause : Icons.play_arrow,
                    size: iconSize,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ],
        ),
        if (!compact) ...[
          const SizedBox(height: 8),
          Text(
            'Space to play/pause',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white38,
                ),
          ),
        ],
      ],
    );
  }
}
