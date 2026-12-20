import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_colors.dart';
import 'rubber_band_loader.dart';

/// Pull-to-refresh with a rubber band.
///
/// Pull the page down and a band across the top stretches with your
/// finger. Let go far enough and it snaps flat, then the rubber-band
/// loader runs while [onRefresh] works. Let go too early and it just
/// springs back.
///
/// Use it like [RefreshIndicator]. The scrollable inside should use
/// `AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics())` so the
/// page can be pulled down on both iPhone and Android.
class RubberBandRefresh extends StatefulWidget {
  const RubberBandRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.color,
  });

  final Future<void> Function() onRefresh;
  final Widget child;
  final Color? color;

  /// How far to pull before letting go starts a refresh.
  static const double triggerDistance = 90;

  @override
  State<RubberBandRefresh> createState() => _RubberBandRefreshState();
}

class _RubberBandRefreshState extends State<RubberBandRefresh> {
  /// How far the page is pulled down right now.
  final _pull = ValueNotifier<double>(0);

  bool _dragging = false;
  bool _refreshing = false;
  bool _armed = false;

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;

    if (n is ScrollUpdateNotification || n is OverscrollNotification) {
      final pixels = n.metrics.pixels - n.metrics.minScrollExtent;
      _pull.value = math.max(0, -pixels);

      final fingerDown = n is ScrollUpdateNotification
          ? n.dragDetails != null
          : (n as OverscrollNotification).dragDetails != null;

      if (fingerDown) {
        _dragging = true;
        // A small tick when the band is pulled far enough.
        final armed = _pull.value >= RubberBandRefresh.triggerDistance;
        if (armed && !_armed && !_refreshing) HapticFeedback.selectionClick();
        _armed = armed;
      } else if (_dragging) {
        _letGo();
      }
    } else if (n is ScrollEndNotification && _dragging) {
      _letGo();
    }
    return false;
  }

  void _letGo() {
    _dragging = false;
    if (_armed && !_refreshing) _refresh();
    _armed = false;
  }

  Future<void> _refresh() async {
    HapticFeedback.mediumImpact();
    setState(() => _refreshing = true);
    try {
      await widget.onRefresh();
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  @override
  void dispose() {
    _pull.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? AppColors.primary;

    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: widget.child,
        ),

        // The band, stretched by the pull. When the finger lets go the page
        // springs back, so the band snaps flat with it.
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: ValueListenableBuilder<double>(
              valueListenable: _pull,
              builder: (context, pull, _) {
                if (pull <= 0.5) return const SizedBox.shrink();
                return CustomPaint(
                  size: Size(double.infinity, pull),
                  painter: _BandPainter(
                    pull: pull,
                    color: color,
                    armed: pull >= RubberBandRefresh.triggerDistance,
                  ),
                );
              },
            ),
          ),
        ),

        // While refreshing: the rubber-band loader in a small bubble.
        Positioned(
          top: 14,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: Center(
              child: AnimatedScale(
                scale: _refreshing ? 1 : 0,
                duration: const Duration(milliseconds: 260),
                curve: _refreshing ? Curves.easeOutBack : Curves.easeIn,
                child: Container(
                  width: 64,
                  height: 38,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(19),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x40000000),
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: _refreshing
                      ? RubberBandLoader(color: color)
                      : const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BandPainter extends CustomPainter {
  _BandPainter({required this.pull, required this.color, required this.armed});

  final double pull;
  final Color color;
  final bool armed;

  @override
  void paint(Canvas canvas, Size size) {
    const pegY = 10.0;
    const pegInset = 40.0;
    final left = const Offset(pegInset, pegY);
    final right = Offset(size.width - pegInset, pegY);

    // The middle follows the finger (a bit behind it), with some give.
    final stretch = math.min(pull * 0.85, 150.0);
    final control = Offset(size.width / 2, pegY + stretch * 1.6);

    final band = Path()
      ..moveTo(left.dx, left.dy)
      ..quadraticBezierTo(control.dx, control.dy, right.dx, right.dy);

    // Thinner the further it is stretched, like real rubber.
    final progress = (pull / RubberBandRefresh.triggerDistance).clamp(0.0, 1.0);
    final thickness = 4.0 - 1.8 * progress;

    canvas.drawPath(
      band,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = thickness
        ..color = color.withValues(alpha: armed ? 1 : 0.45 + 0.4 * progress),
    );

    final peg = Paint()..color = color;
    canvas
      ..drawCircle(left, 4, peg)
      ..drawCircle(right, 4, peg);
  }

  @override
  bool shouldRepaint(_BandPainter old) =>
      old.pull != pull || old.color != color || old.armed != armed;
}
