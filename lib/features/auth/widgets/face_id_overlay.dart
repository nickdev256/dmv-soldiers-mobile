import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// The steps the Face ID card shows.
enum FaceIdStage { scanning, processing, unlocked }

const _green = Color(0xFF34E36B);

/// Shows the Face ID card over the whole screen: a dimmed, blurred
/// background and a dark card that goes Scanning → Processing → Unlocked.
/// Move it along with [stage], and take it down with [close].
class FaceIdOverlayController {
  final stage = ValueNotifier(FaceIdStage.scanning);
  OverlayEntry? _entry;

  void show(BuildContext context, {VoidCallback? onCancel}) {
    close();
    stage.value = FaceIdStage.scanning;
    _entry = OverlayEntry(
      builder: (_) => _FaceIdOverlay(stage: stage, onCancel: onCancel),
    );
    Overlay.of(context, rootOverlay: true).insert(_entry!);
  }

  void close() {
    _entry?.remove();
    _entry = null;
  }
}

class _FaceIdOverlay extends StatefulWidget {
  const _FaceIdOverlay({required this.stage, this.onCancel});

  final ValueNotifier<FaceIdStage> stage;
  final VoidCallback? onCancel;

  @override
  State<_FaceIdOverlay> createState() => _FaceIdOverlayState();
}

class _FaceIdOverlayState extends State<_FaceIdOverlay>
    with TickerProviderStateMixin {
  late final _appear = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  )..forward();

  // Drives the scan line and the spinning ring.
  late final _loop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  // Draws the tick once unlocked.
  late final _tick = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void initState() {
    super.initState();
    widget.stage.addListener(_onStage);
  }

  void _onStage() {
    if (widget.stage.value == FaceIdStage.unlocked) _tick.forward(from: 0);
  }

  @override
  void dispose() {
    widget.stage.removeListener(_onStage);
    _appear.dispose();
    _loop.dispose();
    _tick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fade = CurvedAnimation(parent: _appear, curve: Curves.easeOut);

    return FadeTransition(
      opacity: fade,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Dim and soften the sign-in screen behind the card.
          BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
            child: ColoredBox(color: Colors.black.withValues(alpha: 0.45)),
          ),
          Center(
            child: ScaleTransition(
              scale: Tween(begin: 0.9, end: 1.0).animate(
                CurvedAnimation(parent: _appear, curve: Curves.easeOutBack),
              ),
              child: Material(
                color: const Color(0xF0101218),
                borderRadius: BorderRadius.circular(30),
                child: SizedBox(
                  width: 240,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 10),
                    child: ValueListenableBuilder<FaceIdStage>(
                      valueListenable: widget.stage,
                      builder: (context, stage, _) => Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox.square(
                            dimension: 150,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 260),
                              child: AnimatedBuilder(
                                key: ValueKey(stage == FaceIdStage.scanning),
                                animation: Listenable.merge([_loop, _tick]),
                                builder: (context, _) => CustomPaint(
                                  size: const Size.square(150),
                                  painter: stage == FaceIdStage.scanning
                                      ? _FaceScanPainter(_loop.value)
                                      : _RingPainter(
                                          spin: _loop.value,
                                          done: stage == FaceIdStage.unlocked,
                                          tick: _tick.value,
                                        ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: Text(
                              switch (stage) {
                                FaceIdStage.scanning => 'Scanning',
                                FaceIdStage.processing => 'Processing',
                                FaceIdStage.unlocked => 'Unlocked',
                              },
                              key: ValueKey(stage),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          AnimatedOpacity(
                            duration: const Duration(milliseconds: 200),
                            opacity: stage == FaceIdStage.unlocked ? 0 : 1,
                            child: TextButton(
                              onPressed:
                                  stage == FaceIdStage.scanning &&
                                      widget.onCancel != null
                                  ? widget.onCancel
                                  : null,
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.white70,
                                disabledForegroundColor: Colors.white24,
                              ),
                              child: const Text('Cancel'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Green corner brackets around a wireframe face: a real head shape
/// covered in a triangle mesh, with eyes, brows, nose and lips drawn in
/// bright green. A soft scan line sweeps down the face, over and over.
class _FaceScanPainter extends CustomPainter {
  _FaceScanPainter(this.t);

  final double t;

  static const _bracket = Color(0xFF8DF5A8);
  static const _feature = Color(0xFF9CFFB8);

  // The face's outline, in a box from -1 to 1 each way.
  static Path _headOutline() {
    final p = Path()..moveTo(0, -1);
    for (final side in [1.0, -1.0]) {
      if (side < 0) p.moveTo(0, -1);
      p
        ..cubicTo(0.55 * side, -1, 0.92 * side, -0.82, 0.92 * side, -0.48)
        ..cubicTo(0.93 * side, -0.22, 0.9 * side, -0.02, 0.86 * side, 0.14)
        ..cubicTo(0.8 * side, 0.42, 0.64 * side, 0.64, 0.44 * side, 0.8)
        ..cubicTo(0.3 * side, 0.92, 0.14 * side, 1, 0, 1);
    }
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;

    // Green corner brackets.
    final bracket = Paint()
      ..color = _bracket
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    const arm = 24.0, r = 12.0;
    final b = Rect.fromLTWH(2, 2, w - 4, h - 4);
    for (final (p, sx, sy) in [
      (b.topLeft, 1.0, 1.0),
      (b.topRight, -1.0, 1.0),
      (b.bottomLeft, 1.0, -1.0),
      (b.bottomRight, -1.0, -1.0),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(p.dx, p.dy + sy * arm)
          ..lineTo(p.dx, p.dy + sy * r)
          ..quadraticBezierTo(p.dx, p.dy, p.dx + sx * r, p.dy)
          ..lineTo(p.dx + sx * arm, p.dy),
        bracket,
      );
    }

    // Everything below is drawn in face units (-1..1), scaled into place.
    final fw = w * 0.3, fh = h * 0.39;
    canvas.save();
    canvas.translate(w / 2, h / 2 + h * 0.01);
    canvas.scale(fw, fh);
    final px = 1 / fw; // one screen pixel, in face units

    final head = _headOutline();

    // Dark green skin tone.
    canvas.drawPath(
      head,
      Paint()
        ..shader = ui.Gradient.linear(const Offset(0, -1), const Offset(0, 1), [
          const Color(0xFF0E2A18),
          const Color(0xFF07160D),
        ]),
    );

    // Triangle wireframe mesh across the whole face.
    canvas.save();
    canvas.clipPath(head);
    const rows = 11, cols = 8;
    Offset node(int row, int col) {
      final y = -1.05 + 2.1 * row / rows;
      final x = -1.05 + 2.1 * col / cols;
      // A fixed wobble so the mesh looks organic, not like graph paper.
      final jx = math.sin(row * 12.9898 + col * 78.233) * 0.06;
      final jy = math.cos(row * 39.346 + col * 11.135) * 0.05;
      // Curve the columns a little, like a face turning away at the sides.
      return Offset(x * (1 - 0.12 * y * y) + jx, y + jy);
    }

    final mesh = Paint()
      ..color = _green.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8 * px;
    final meshPath = Path();
    for (var row = 0; row < rows; row++) {
      for (var col = 0; col < cols; col++) {
        final a = node(row, col), b2 = node(row, col + 1);
        final c = node(row + 1, col), d = node(row + 1, col + 1);
        meshPath
          ..moveTo(a.dx, a.dy)
          ..lineTo(b2.dx, b2.dy)
          ..lineTo(d.dx, d.dy)
          ..lineTo(c.dx, c.dy)
          ..close()
          ..moveTo(
            (row + col).isEven ? a.dx : b2.dx,
            (row + col).isEven ? a.dy : b2.dy,
          )
          ..lineTo(
            (row + col).isEven ? d.dx : c.dx,
            (row + col).isEven ? d.dy : c.dy,
          );
      }
    }
    canvas.drawPath(meshPath, mesh);

    // A brighter band where the scan line passes.
    final scanY = -1.1 + 2.2 * Curves.easeInOut.transform(t);
    canvas.drawRect(
      Rect.fromLTRB(-1.2, scanY - 0.35, 1.2, scanY + 0.05),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, scanY - 0.35),
          Offset(0, scanY + 0.05),
          [_green.withValues(alpha: 0), _green.withValues(alpha: 0.22)],
        ),
    );
    canvas.restore();

    // Face outline.
    canvas.drawPath(
      head,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5 * px,
    );

    final feature = Paint()
      ..color = _feature
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8 * px
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final glow = Paint()
      ..color = _green.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2 * px
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2 * px);

    final features = Path();
    for (final side in [-1.0, 1.0]) {
      final cx = 0.38 * side;
      // Brow.
      features
        ..moveTo(0.14 * side, -0.3)
        ..quadraticBezierTo(0.36 * side, -0.42, 0.6 * side, -0.3);
      // Almond eye.
      features
        ..moveTo(cx - 0.17, -0.12)
        ..quadraticBezierTo(cx, -0.27, cx + 0.17, -0.12)
        ..quadraticBezierTo(cx, -0.01, cx - 0.17, -0.12);
      // Side of the nose.
      features
        ..moveTo(0.09 * side, -0.1)
        ..quadraticBezierTo(0.1 * side, 0.12, 0.15 * side, 0.3);
    }
    // Bottom of the nose.
    features
      ..moveTo(-0.2, 0.33)
      ..quadraticBezierTo(-0.12, 0.42, 0, 0.38)
      ..quadraticBezierTo(0.12, 0.42, 0.2, 0.33);
    // Lips: cupid's bow, the line between them, and the lower lip.
    final lips = Path()
      ..moveTo(-0.32, 0.6)
      ..quadraticBezierTo(-0.14, 0.48, 0, 0.53)
      ..quadraticBezierTo(0.14, 0.48, 0.32, 0.6)
      ..quadraticBezierTo(0, 0.8, -0.32, 0.6)
      ..close();
    canvas.drawPath(lips, Paint()..color = _green.withValues(alpha: 0.28));
    features
      ..addPath(lips, Offset.zero)
      ..moveTo(-0.32, 0.6)
      ..quadraticBezierTo(0, 0.63, 0.32, 0.6);

    canvas.drawPath(features, glow);
    canvas.drawPath(features, feature);

    // Pupils.
    for (final side in [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(0.38 * side, -0.13),
          width: 0.1,
          height: 0.1 * fw / fh,
        ),
        Paint()..color = _feature,
      );
    }
    canvas.restore();

    // The scan line itself, across the brackets.
    final lineY = h / 2 + h * 0.01 + scanY * fh;
    canvas.drawLine(
      Offset(w * 0.12, lineY),
      Offset(w * 0.88, lineY),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(w * 0.12, lineY),
          Offset(w * 0.88, lineY),
          [_green.withValues(alpha: 0), _green, _green.withValues(alpha: 0)],
          [0, 0.5, 1],
        )
        ..strokeWidth = 2
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
    );
  }

  @override
  bool shouldRepaint(_FaceScanPainter old) => old.t != t;
}

/// A green ring: spinning while processing, then full with a tick drawn in.
class _RingPainter extends CustomPainter {
  _RingPainter({required this.spin, required this.done, required this.tick});

  final double spin;
  final bool done;
  final double tick;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final radius = size.width * 0.4;
    final rect = Rect.fromCircle(center: c, radius: radius);

    canvas.drawCircle(
      c,
      radius,
      Paint()
        ..color = _green.withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );

    final ring = Paint()
      ..color = _green
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 3);

    if (!done) {
      canvas.drawArc(rect, spin * 2 * math.pi, math.pi * 1.2, false, ring);
      return;
    }

    canvas.drawCircle(c, radius, ring);
    if (tick <= 0) return;

    final check = Path()
      ..moveTo(c.dx - radius * 0.42, c.dy + radius * 0.02)
      ..lineTo(c.dx - radius * 0.1, c.dy + radius * 0.34)
      ..lineTo(c.dx + radius * 0.46, c.dy - radius * 0.3);
    final metric = check.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * Curves.easeOut.transform(tick)),
      Paint()
        ..color = _green
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.spin != spin || old.done != done || old.tick != tick;
}
