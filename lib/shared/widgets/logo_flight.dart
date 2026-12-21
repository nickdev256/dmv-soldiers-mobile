import 'package:flutter/material.dart';

/// The app-launch "shared element": the big splash logo flies across the
/// screen and lands in the small logo at the top of Home.
///
/// How it fits together:
/// - The splash tags its logo with [splashLogoKey]; Home's header tags its
///   logo with [headerLogoKey].
/// - The splash calls [launch] just before opening Home.
/// - [LogoFlightLayer], which sits above every screen, draws the flying
///   logo, following the header logo even while Home slides in.
/// - While the logo is flying, [flying] is true and the header hides its
///   own logo, so there is only ever one logo on screen.
class LogoFlight {
  LogoFlight._();

  static const asset = 'assets/images/logo.png';

  static final splashLogoKey = GlobalKey(debugLabel: 'splash logo');
  static final headerLogoKey = GlobalKey(debugLabel: 'header logo');

  /// True while the logo is in the air.
  static final flying = ValueNotifier<bool>(false);

  /// Where the flight starts; set by [launch], read by [LogoFlightLayer].
  static final _start = ValueNotifier<Rect?>(null);

  /// Starts the flight from wherever the splash logo is now.
  /// Does nothing with Reduce Motion on, or if the splash logo isn't shown.
  static void launch(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return;
    final from = rectOf(splashLogoKey);
    if (from == null) return;
    flying.value = true;
    _start.value = from;
  }

  /// Where the widget tagged with [key] is on screen, or null if it isn't.
  static Rect? rectOf(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }
}

/// Draws the flying logo above every screen. Put it once over the whole
/// app (in `MaterialApp.builder`).
class LogoFlightLayer extends StatefulWidget {
  const LogoFlightLayer({super.key});

  @override
  State<LogoFlightLayer> createState() => _LogoFlightLayerState();
}

class _LogoFlightLayerState extends State<LogoFlightLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  );

  Rect? _from;

  @override
  void initState() {
    super.initState();
    LogoFlight._start.addListener(_onLaunch);
  }

  void _onLaunch() {
    final from = LogoFlight._start.value;
    if (from == null) return;
    setState(() => _from = from);
    _controller.forward(from: 0).whenComplete(_land);
  }

  void _land() {
    if (!mounted) return;
    LogoFlight._start.value = null;
    LogoFlight.flying.value = false;
    setState(() => _from = null);
  }

  @override
  void dispose() {
    LogoFlight._start.removeListener(_onLaunch);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final from = _from;
    if (from == null) return const SizedBox.shrink();

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          // Home may still be sliding in, so look up the header every frame.
          final to = LogoFlight.rectOf(LogoFlight.headerLogoKey) ?? from;
          // A short pause in place, then a smooth swoop into the header.
          final t = Curves.easeInOutCubic.transform(
            ((_controller.value - 0.08) / 0.92).clamp(0.0, 1.0),
          );
          final rect = Rect.lerp(from, to, t)!;
          // A slight upward arc on the way.
          final lift = -40 * (1 - (2 * t - 1) * (2 * t - 1));

          return Stack(
            children: [
              Positioned.fromRect(
                rect: rect.shift(Offset(0, lift)),
                child: Image.asset(LogoFlight.asset, fit: BoxFit.contain),
              ),
            ],
          );
        },
      ),
    );
  }
}
