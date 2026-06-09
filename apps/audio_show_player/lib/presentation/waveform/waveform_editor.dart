import 'package:flutter/material.dart';

import '../../domain/audio_track.dart';
import '../theme.dart';

class WaveformEditor extends StatefulWidget {
  const WaveformEditor({
    super.key,
    required this.track,
    required this.positionMs,
    required this.editable,
    required this.onCueInChanged,
    required this.onCueOutChanged,
  });

  final AudioTrack track;
  final double positionMs;
  final bool editable;
  final ValueChanged<double> onCueInChanged;
  final ValueChanged<double> onCueOutChanged;

  @override
  State<WaveformEditor> createState() => _WaveformEditorState();
}

class _WaveformEditorState extends State<WaveformEditor> {
  static const _handleWidth = 12.0;

  double? _draggingIn;
  double? _draggingOut;

  double get _durationMs => widget.track.durationMs > 0
      ? widget.track.durationMs
      : widget.track.effectiveCueOutMs;

  double get _cueInMs => _draggingIn ?? widget.track.cueInMs;
  double get _cueOutMs => _draggingOut ??
      (widget.track.cueOutMs > 0 ? widget.track.cueOutMs : _durationMs);

  @override
  Widget build(BuildContext context) {
    final peaks = widget.track.waveformPeaks;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        return GestureDetector(
          onHorizontalDragStart: widget.editable ? _onDragStart : null,
          onHorizontalDragUpdate:
              widget.editable ? (d) => _onDragUpdate(d, width) : null,
          onHorizontalDragEnd: widget.editable ? _onDragEnd : null,
          child: CustomPaint(
            size: Size(width, height),
            painter: _WaveformPainter(
              peaks: peaks,
              cueInMs: _cueInMs,
              cueOutMs: _cueOutMs,
              durationMs: _durationMs,
              positionMs: widget.positionMs,
              editable: widget.editable,
            ),
            child: widget.editable
                ? Stack(
                    children: [
                      _buildHandle(
                        _msToX(_cueInMs, width),
                        height,
                        AppTheme.accent,
                        isIn: true,
                      ),
                      _buildHandle(
                        _msToX(_cueOutMs, width),
                        height,
                        AppTheme.armed,
                        isIn: false,
                      ),
                    ],
                  )
                : null,
          ),
        );
      },
    );
  }

  Widget _buildHandle(
    double x,
    double height,
    Color color, {
    required bool isIn,
  }) {
    return Positioned(
      left: (x - _handleWidth / 2).clamp(0, double.infinity),
      top: 0,
      bottom: 0,
      child: Container(
        width: _handleWidth,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Icon(
          isIn ? Icons.first_page : Icons.last_page,
          size: 10,
          color: Colors.black,
        ),
      ),
    );
  }

  double _msToX(double ms, double width) {
    if (_durationMs <= 0) return 0;
    return (ms / _durationMs) * width;
  }

  double _xToMs(double x, double width) {
    if (width <= 0) return 0;
    return (x / width) * _durationMs;
  }

  void _onDragStart(DragStartDetails details) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final local = box.globalToLocal(details.globalPosition);
    final width = box.size.width;
    final inX = _msToX(_cueInMs, width);
    final outX = _msToX(_cueOutMs, width);
    if ((local.dx - inX).abs() < 24) {
      _draggingIn = _cueInMs;
    } else if ((local.dx - outX).abs() < 24) {
      _draggingOut = _cueOutMs;
    }
  }

  void _onDragUpdate(DragUpdateDetails details, double width) {
    final ms = _xToMs(details.localPosition.dx.clamp(0, width), width);
    setState(() {
      if (_draggingIn != null) {
        _draggingIn = ms.clamp(0, _cueOutMs - 100);
      }
      if (_draggingOut != null) {
        _draggingOut = ms.clamp(_cueInMs + 100, _durationMs);
      }
    });
  }

  void _onDragEnd(DragEndDetails details) {
    if (_draggingIn != null) {
      widget.onCueInChanged(_draggingIn!);
    }
    if (_draggingOut != null) {
      widget.onCueOutChanged(_draggingOut!);
    }
    setState(() {
      _draggingIn = null;
      _draggingOut = null;
    });
  }
}

class _WaveformPainter extends CustomPainter {
  _WaveformPainter({
    required this.peaks,
    required this.cueInMs,
    required this.cueOutMs,
    required this.durationMs,
    required this.positionMs,
    required this.editable,
  });

  final List<double>? peaks;
  final double cueInMs;
  final double cueOutMs;
  final double durationMs;
  final double positionMs;
  final bool editable;

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFF121216);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)),
      bg,
    );

    if (peaks != null && peaks!.isNotEmpty) {
      final barWidth = size.width / peaks!.length;
      final maxPeak = peaks!.reduce((a, b) => a > b ? a : b);
      final scale = maxPeak > 0 ? 1 / maxPeak : 1.0;
      final wavePaint = Paint()..color = AppTheme.accent.withValues(alpha: 0.7);

      for (var i = 0; i < peaks!.length; i++) {
        final h = peaks![i] * scale * size.height * 0.8;
        final x = i * barWidth;
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(x + barWidth / 2, size.height / 2),
            width: barWidth * 0.8,
            height: h,
          ),
          wavePaint,
        );
      }
    } else {
      final text = TextPainter(
        text: const TextSpan(
          text: 'Generating waveform…',
          style: TextStyle(color: Colors.white38, fontSize: 14),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(
        canvas,
        Offset(
          (size.width - text.width) / 2,
          (size.height - text.height) / 2,
        ),
      );
    }

    if (durationMs > 0) {
      final inX = (cueInMs / durationMs) * size.width;
      final outX = (cueOutMs / durationMs) * size.width;
      final dimPaint = Paint()..color = Colors.black.withValues(alpha: 0.45);
      canvas.drawRect(Rect.fromLTWH(0, 0, inX, size.height), dimPaint);
      canvas.drawRect(
        Rect.fromLTWH(outX, 0, size.width - outX, size.height),
        dimPaint,
      );

      final playX = (positionMs / durationMs) * size.width;
      final playhead = Paint()
        ..color = Colors.white
        ..strokeWidth = 2;
      canvas.drawLine(
        Offset(playX, 0),
        Offset(playX, size.height),
        playhead,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WaveformPainter oldDelegate) {
    return oldDelegate.peaks != peaks ||
        oldDelegate.cueInMs != cueInMs ||
        oldDelegate.cueOutMs != cueOutMs ||
        oldDelegate.positionMs != positionMs;
  }
}
