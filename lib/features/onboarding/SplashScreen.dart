import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app/router.dart';
import '../../app/theme/app_colors.dart';

/// Screen 01 – Brand splash: the DMV Soldiers logo, animated.
///
/// What plays, in order:
/// 1. Orange and blue rings ripple out from the centre.
/// 2. The logo springs in (grows with a bounce and settles its tilt).
/// 3. A light shine sweeps across the logo.
/// 4. "SOLDIER NATION" rises in under it, with a short orange bar filling.
///
/// The destination is selected automatically:
/// - Authenticated users go directly to Home.
/// - Returning signed-out users go to Sign In.
/// - First-time users go to photo onboarding.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  /// How long the splash stays on screen before navigating.
  static const duration = Duration(milliseconds: 5200);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  );

  late final Animation<double> _rings =
  _part(0.0, 0.45, Curves.easeOutCubic);

  late final Animation<double> _logoIn =
  _part(0.06, 0.24, Curves.easeOut);

  late final Animation<double> _logoSpring =
  _part(0.06, 0.58, Curves.elasticOut);

  late final Animation<double> _shine =
  _part(0.52, 0.78, Curves.easeInOut);

  late final Animation<double> _tagline =
  _part(0.58, 0.82, Curves.easeOutCubic);

  late final Animation<double> _bar =
  _part(0.66, 1.0, Curves.easeInOutCubic);

  Animation<double> _part(
      double begin,
      double end,
      Curve curve,
      ) {
    return CurvedAnimation(
      parent: _controller,
      curve: Interval(begin, end, curve: curve),
    );
  }

  late final Timer _timer;

  bool _left = false;

  @override
  void initState() {
    super.initState();

    // Start the splash countdown.
    _timer = Timer(SplashScreen.duration, _goNext);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (!_controller.isAnimating && _controller.value == 0) {
      _controller.forward();
    }
  }

  /// Selects the correct screen based on the user's saved session
  /// and onboarding completion status.
  Future<void> _openDestination() async {
    String destination;

    try {
      // A valid Supabase session takes priority.
      final session = Supabase.instance.client.auth.currentSession;

      if (session != null) {
        destination = Routes.home;
      } else {
        final prefs = await SharedPreferences.getInstance();

        final hasCompletedOnboarding =
            prefs.getBool('has_completed_onboarding') ?? false;

        destination = hasCompletedOnboarding
            ? Routes.signIn
            : Routes.onboarding;
      }
    } catch (error) {
      debugPrint('Could not determine startup destination: $error');

      // Safe fallback if local preferences cannot be read.
      destination = Routes.onboarding;
    }

    if (!mounted) return;

    context.go(destination);
  }

  /// Called automatically after the splash or when the user taps it.
  void _goNext() {
    if (_left || !mounted) return;

    _left = true;
    _timer.cancel();

    _openDestination();
  }

  @override
  void dispose() {
    _timer.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final logoWidth = (size.shortestSide * 0.62).clamp(180.0, 360.0);

    return Scaffold(
      backgroundColor: Colors.white,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _goNext,
        child: Stack(
          fit: StackFit.expand,
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _RipplePainter(
                    progress: _rings,
                    base: logoWidth,
                  ),
                ),
              ),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _AnimatedLogo(
                    width: logoWidth,
                    fade: _logoIn,
                    spring: _logoSpring,
                    shine: _shine,
                  ),
                  const SizedBox(height: 20),
                  _Tagline(
                    reveal: _tagline,
                    bar: _bar,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The logo: fades in, springs from small and tilted to full size,
/// then gets a diagonal shine passing over it.
class _AnimatedLogo extends StatelessWidget {
  const _AnimatedLogo({
    required this.width,
    required this.fade,
    required this.spring,
    required this.shine,
  });

  final double width;
  final Animation<double> fade;
  final Animation<double> spring;
  final Animation<double> shine;

  @override
  Widget build(BuildContext context) {
    final logo = Image.asset(
      'assets/images/logo.png',
      width: width,
      semanticLabel: 'DMV Soldiers logo',
    );

    return AnimatedBuilder(
      animation: Listenable.merge([
        fade,
        spring,
        shine,
      ]),
      child: logo,
      builder: (context, child) {
        final s = spring.value;
        final scale = 0.25 + 0.75 * s;
        final tilt = (1 - s) * -0.18;

        return Opacity(
          opacity: fade.value,
          child: Transform.rotate(
            angle: tilt,
            child: Transform.scale(
              scale: scale,
              child: _Shine(
                progress: shine.value,
                child: child!,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Paints a soft white band across the child, only where the child is drawn.
class _Shine extends StatelessWidget {
  const _Shine({
    required this.progress,
    required this.child,
  });

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (progress <= 0 || progress >= 1) {
      return child;
    }

    final center = -0.4 + 1.8 * progress;

    return ShaderMask(
      blendMode: BlendMode.srcATop,
      shaderCallback: (bounds) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0),
          Colors.white.withValues(alpha: 0.65),
          Colors.white.withValues(alpha: 0),
        ],
        stops: [
          (center - 0.15).clamp(0.0, 1.0),
          center.clamp(0.0, 1.0),
          (center + 0.15).clamp(0.0, 1.0),
        ],
      ).createShader(bounds),
      child: child,
    );
  }
}

/// "SOLDIER NATION" rising in, letters drawing together,
/// over a filling bar.
class _Tagline extends StatelessWidget {
  const _Tagline({
    required this.reveal,
    required this.bar,
  });

  final Animation<double> reveal;
  final Animation<double> bar;

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).textTheme.displayLarge;

    return AnimatedBuilder(
      animation: Listenable.merge([
        reveal,
        bar,
      ]),
      builder: (context, _) {
        final t = reveal.value;

        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - t)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'SOLDIER NATION',
                  style: base?.copyWith(
                    fontSize: 20,
                    height: 1,
                    color: AppPalette.light.onSurface,
                    letterSpacing: 4 + 8 * (1 - t),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  width: 120,
                  height: 4,
                  alignment: Alignment.centerLeft,
                  decoration: BoxDecoration(
                    color: AppPalette.light.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: FractionallySizedBox(
                    widthFactor: bar.value,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppPalette.light.primaryContainer,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Three rings, alternating brand orange and capital blue,
/// that grow out of the centre one after another and fade as they go.
class _RipplePainter extends CustomPainter {
  _RipplePainter({
    required this.progress,
    required this.base,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final double base;

  static List<Color> get _colors => [
    AppPalette.light.primaryContainer,
    AppPalette.light.tertiaryContainer,
    AppPalette.light.primaryFixedDim,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final p = progress.value;

    if (p <= 0 || p >= 1) return;

    final center = size.center(Offset.zero);
    final maxRadius = math.max(size.width, size.height) * 0.75;

    for (var i = 0; i < _colors.length; i++) {
      final local = ((p - i * 0.12) / (1 - i * 0.12))
          .clamp(0.0, 1.0);

      if (local <= 0) continue;

      final radius =
          base * 0.2 + (maxRadius - base * 0.2) * local;

      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10 * (1 - local) + 1
        ..color = _colors[i].withValues(
          alpha: 0.55 * (1 - local),
        );

      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_RipplePainter old) {
    return old.base != base;
  }
}