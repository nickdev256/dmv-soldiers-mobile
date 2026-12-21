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
                  width: 220,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 10),
                    child: ValueListenableBuilder<FaceIdStage>(
                      valueListenable: widget.stage,
                      builder: (context, stage, _) => Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox.square(
                            dimension: 120,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 260),
                              child: AnimatedBuilder(
                                key: ValueKey(stage == FaceIdStage.scanning),
                                animation: Listenable.merge([_loop, _tick]),
                                builder: (context, _) => CustomPaint(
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

/// Corner brackets around a line-drawn face, with a green mesh that a
/// scan line paints on from top to bottom, over and over.
class _FaceScanPainter extends CustomPainter {
  _FaceScanPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final line = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    // Corner brackets.
    const arm = 22.0, r = 10.0;
    final b = Rect.fromLTWH(2, 2, w - 4, h - 4);
    for (final corner in [
      (b.topLeft, 1.0, 1.0),
      (b.topRight, -1.0, 1.0),
      (b.bottomLeft, 1.0, -1.0),
      (b.bottomRight, -1.0, -1.0),
    ]) {
      final (p, sx, sy) = corner;
      canvas.drawPath(
        Path()
          ..moveTo(p.dx, p.dy + sy * arm)
          ..lineTo(p.dx, p.dy + sy * r)
          ..quadraticBezierTo(p.dx, p.dy, p.dx + sx * r, p.dy)
          ..lineTo(p.dx + sx * arm, p.dy),
        line,
      );
    }

    // The face.
    final face = Rect.fromCenter(
      center: Offset(w / 2, h / 2 + 2),
      width: w * 0.52,
      height: h * 0.66,
    );
    final head = Path()..addOval(face);

    // Green mesh revealed above the scan line.
    final scanY = face.top + face.height * Curves.easeInOut.transform(t);
    canvas.save();
    canvas.clipPath(head);
    canvas.clipRect(Rect.fromLTRB(0, 0, w, scanY));
    final mesh = Paint()
      ..color = _green.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;
    for (var i = 1; i < 8; i++) {
      final y = face.top + face.height * i / 8;
      final bulge = face.height * 0.04;
      canvas.drawPath(
        Path()
          ..moveTo(face.left, y)
          ..quadraticBezierTo(face.center.dx, y + bulge, face.right, y),
        mesh,
      );
    }
    for (var i = 1; i < 6; i++) {
      final x = face.left + face.width * i / 6;
      final lean = (x - face.center.dx) * 0.35;
      canvas.drawPath(
        Path()
          ..moveTo(x - lean, face.top)
          ..quadraticBezierTo(x + lean, face.center.dy, x - lean, face.bottom),
        mesh,
      );
    }
    canvas.restore();

    final featurePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(head, featurePaint);
    final eyeY = face.top + face.height * 0.4;
    for (final dx in [-0.2, 0.2]) {
      final ex = face.center.dx + face.width * dx;
      canvas.drawLine(Offset(ex - 6, eyeY), Offset(ex + 6, eyeY), featurePaint);
    }
    canvas.drawPath(
      Path()
        ..moveTo(face.center.dx, eyeY + 6)
        ..lineTo(face.center.dx, face.top + face.height * 0.62)
        ..lineTo(face.center.dx - 4, face.top + face.height * 0.62),
      featurePaint,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(face.center.dx, face.top + face.height * 0.7),
        width: face.width * 0.36,
        height: face.height * 0.12,
      ),
      0.2,
      math.pi - 0.4,
      false,
      featurePaint,
    );

    // The scan line itself, with a soft glow.
    final glow = Paint()
      ..shader = ui.Gradient.linear(
        Offset(face.left, scanY),
        Offset(face.right, scanY),
        [_green.withValues(alpha: 0), _green, _green.withValues(alpha: 0)],
        [0, 0.5, 1],
      )
      ..strokeWidth = 2.4
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    canvas.drawLine(
      Offset(face.left - 8, scanY),
      Offset(face.right + 8, scanY),
      glow,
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
