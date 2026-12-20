import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The app's loading indicator: a rubber band held between two pegs that
/// stretches back, snaps forward with a wobble, and goes again until the
/// work is done.
///
/// Drop-in for a small [CircularProgressIndicator]: give it a size with a
/// [SizedBox] and a [color] (it uses the text colour around it otherwise).
/// With Reduce Motion on, it gently pulses instead of snapping.
class RubberBandLoader extends StatefulWidget {
  const RubberBandLoader({super.key, this.color, this.strokeWidth = 2.2});

  final Color? color;
  final double strokeWidth;

  @override
  State<RubberBandLoader> createState() => _RubberBandLoaderState();
}

class _RubberBandLoaderState extends State<RubberBandLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color =
        widget.color ??
        DefaultTextStyle.of(context).style.color ??
        Theme.of(context).colorScheme.primary;

    return Semantics(
      label: 'Loading',
      child: SizedBox.expand(
        child: CustomPaint(
          painter: _RubberBandPainter(
            progress: _controller,
            color: color,
            strokeWidth: widget.strokeWidth,
            reduceMotion: MediaQuery.disableAnimationsOf(context),
          ),
        ),
      ),
    );
  }
}

class _RubberBandPainter extends CustomPainter {
  _RubberBandPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
    required this.reduceMotion,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;
  final double strokeWidth;
  final bool reduceMotion;

  /// How far the middle of the band is pulled (1 = fully stretched back,
  /// negative = flung past straight) at point [t] of one cycle.
  static double pull(double t) {
    if (t < 0.5) {
      // Stretch: pulled back slowly, harder towards the end.
      return Curves.easeInOutCubic.transform(t / 0.5);
    }
    if (t < 0.58) {
      // Snap: lets go and flies past straight in a blink.
      final s = (t - 0.5) / 0.08;
      return 1 - 1.6 * Curves.easeOut.transform(s);
    }
    // Wobble: bounces either side of straight, settling to rest.
    final s = (t - 0.58) / 0.42;
    return -0.6 * math.exp(-5 * s) * math.cos(s * math.pi * 4);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final amount = reduceMotion
        ? 0.35 + 0.15 * math.sin(t * 2 * math.pi)
        : pull(t);

    final w = size.width;
    final h = size.height;
    final midY = h * 0.5;
    // Pegs pinch in slightly while the band is stretched.
    final inset = w * 0.12 + w * 0.05 * amount.clamp(0, 1);
    final left = Offset(inset, midY);
    final right = Offset(w - inset, midY);
    // The band is pulled down; it flies up past straight on the snap.
    final control = Offset(w / 2, midY + h * 0.9 * amount);

    final band = Path()
      ..moveTo(left.dx, left.dy)
      ..quadraticBezierTo(control.dx, control.dy, right.dx, right.dy);

    // Thinner when stretched, like real rubber.
    final thickness = strokeWidth * (1 - 0.3 * amount.clamp(0, 1));
    canvas.drawPath(
      band,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = thickness
        ..color = color,
    );

    final peg = Paint()..color = color;
    canvas
      ..drawCircle(left, strokeWidth * 1.1, peg)
      ..drawCircle(right, strokeWidth * 1.1, peg);
  }

  @override
  bool shouldRepaint(_RubberBandPainter old) =>
      old.color != color ||
      old.strokeWidth != strokeWidth ||
      old.reduceMotion != reduceMotion;
}
