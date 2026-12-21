import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Shoots a short burst of team-coloured confetti from [origin] (a point on
/// screen) over everything else, then cleans up. The returned future
/// completes when the confetti has fallen away.
///
/// Does nothing when the phone asks for reduced motion.
Future<void> showConfettiBurst(BuildContext context, {Offset? origin}) {
  if (MediaQuery.disableAnimationsOf(context)) return Future.value();

  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return Future.value();

  final size = MediaQuery.sizeOf(context);
  final start = origin ?? Offset(size.width / 2, size.height * 0.6);
  final done = Completer<void>();

  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => IgnorePointer(
      child: _ConfettiBurst(
        origin: start,
        onDone: () {
          entry.remove();
          if (!done.isCompleted) done.complete();
        },
      ),
    ),
  );
  overlay.insert(entry);
  return done.future;
}

class _ConfettiBurst extends StatefulWidget {
  const _ConfettiBurst({required this.origin, required this.onDone});

  final Offset origin;
  final VoidCallback onDone;

  @override
  State<_ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<_ConfettiBurst>
    with SingleTickerProviderStateMixin {
  static const _colors = [
    Color(0xFFFF7A1F), // brand orange
    Color(0xFFFFFFFF),
    Color(0xFF8CBDE3), // capital blue
    Color(0xFFFFC857), // gold
    Color(0xFFF26300),
  ];

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  late final List<_Piece> _pieces;

  @override
  void initState() {
    super.initState();
    final random = math.Random();
    _pieces = List.generate(90, (i) {
      // Mostly upwards, fanning out to both sides.
      final angle = -math.pi / 2 + (random.nextDouble() - 0.5) * math.pi * 0.9;
      final speed = 520 + random.nextDouble() * 620;
      return _Piece(
        velocity: Offset(math.cos(angle), math.sin(angle)) * speed,
        color: _colors[i % _colors.length],
        size: Size(6 + random.nextDouble() * 6, 9 + random.nextDouble() * 8),
        spin: (random.nextDouble() - 0.5) * 18,
        drift: (random.nextDouble() - 0.5) * 120,
      );
    });
    _controller.forward().whenComplete(widget.onDone);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _ConfettiPainter(
        progress: _controller,
        origin: widget.origin,
        pieces: _pieces,
      ),
    );
  }
}

class _Piece {
  const _Piece({
    required this.velocity,
    required this.color,
    required this.size,
    required this.spin,
    required this.drift,
  });

  final Offset velocity;
  final Color color;
  final Size size;
  final double spin;
  final double drift;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({
    required this.progress,
    required this.origin,
    required this.pieces,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Offset origin;
  final List<_Piece> pieces;

  static const _gravity = 1500.0;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value * 1.5; // seconds
    // Fade out over the last third.
    final opacity = (1 - (progress.value - 0.66) / 0.34).clamp(0.0, 1.0);
    final paint = Paint();

    for (final piece in pieces) {
      final position =
          origin +
          Offset(
            piece.velocity.dx * t + piece.drift * t * t,
            piece.velocity.dy * t + _gravity * t * t / 2,
          );

      canvas
        ..save()
        ..translate(position.dx, position.dy)
        ..rotate(piece.spin * t);
      // Paper flutter: the piece narrows and widens as it turns.
      final flutter = math.cos(piece.spin * t * 1.7).abs() * 0.8 + 0.2;
      paint.color = piece.color.withValues(alpha: opacity);
      canvas
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: piece.size.width * flutter,
              height: piece.size.height,
            ),
            const Radius.circular(1.5),
          ),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => false;
}
