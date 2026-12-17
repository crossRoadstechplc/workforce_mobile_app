import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The shift as a ring that fills clockwise from the top over the scheduled
/// day, with [child] (the timer) in the middle.
///
/// [progress] is how far through the scheduled day the shift is (0–1; more
/// than 1 is overtime and shows a full ring). Before check-in ([started]
/// false) only the empty track shows.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.progress,
    required this.started,
    required this.color,
    required this.trackColor,
    required this.child,
    this.size = 196,
    this.stroke = 12,
    this.semanticLabel,
  });

  final double progress;
  final bool started;
  final Color color;
  final Color trackColor;
  final Widget child;
  final double size;
  final double stroke;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _RingPainter(
            progress: started ? progress.clamp(0.0, 1.0) : 0.0,
            color: color,
            trackColor: trackColor,
            stroke: stroke,
          ),
          child: Padding(
            padding: EdgeInsets.all(stroke + 10),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.stroke,
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: (size.shortestSide - stroke) / 2,
    );
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    if (progress <= 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = progress >= 1 ? StrokeCap.butt : StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color || old.trackColor != trackColor || old.stroke != stroke;
}
