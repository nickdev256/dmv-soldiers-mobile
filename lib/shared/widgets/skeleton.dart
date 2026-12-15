import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

/// Skeleton loading kit: grey placeholder shapes with a moving shine,
/// shown in place of content while it loads.
///
/// Wrap any group of [SkeletonBox] / [SkeletonLine] / [SkeletonCircle]
/// in one [Shimmer] so they all shine together:
///
/// ```dart
/// Shimmer(
///   child: Column(children: [
///     SkeletonBox(height: 155),
///     SkeletonLine(width: 200),
///   ]),
/// )
/// ```
class Shimmer extends StatefulWidget {
  const Shimmer({super.key, required this.child});

  final Widget child;

  static Color get base => AppColors.surfaceContainerHigh;
  static Color get shine => AppColors.shimmerShine;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // People who turn on "Reduce Motion" get still grey shapes.
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading',
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          child: widget.child,
          builder: (context, child) {
            // Slide a soft band of light from left to right across the shapes.
            final centre =
                _controller.value * 4 - 2; // -2 (off left) → 2 (off right)
            return ShaderMask(
              blendMode: BlendMode.srcATop,
              shaderCallback: (bounds) => LinearGradient(
                colors: [Shimmer.base, Shimmer.shine, Shimmer.base],
                stops: const [0.35, 0.5, 0.65],
                begin: Alignment(centre - 1, -0.3),
                end: Alignment(centre + 1, 0.3),
              ).createShader(bounds),
              child: child,
            );
          },
        ),
      ),
    );
  }
}

/// A rounded grey rectangle. Leave [width] or [height] empty to fill the space.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.width, this.height, this.radius = 10});

  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Shimmer.base,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// A short bar standing in for one line of text.
class SkeletonLine extends StatelessWidget {
  const SkeletonLine({super.key, this.width, this.height = 12});

  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SkeletonBox(width: width, height: height, radius: height / 2);
  }
}

/// A grey circle, e.g. for a profile photo.
class SkeletonCircle extends StatelessWidget {
  const SkeletonCircle({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: Shimmer.base, shape: BoxShape.circle),
    );
  }
}

/// A picture from the internet that shows a shimmering skeleton while it
/// downloads, then fades the picture in.
class SkeletonNetworkImage extends StatelessWidget {
  const SkeletonNetworkImage(
    this.url, {
    super.key,
    this.fit = BoxFit.cover,
    this.circle = false,
    this.errorBuilder,
  });

  final String url;
  final BoxFit fit;

  /// Use a round skeleton (for profile photos).
  final bool circle;
  final ImageErrorWidgetBuilder? errorBuilder;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      fit: fit,
      // If the picture can't load, show a calm grey shape instead of an error.
      errorBuilder:
          errorBuilder ??
          (context, error, stack) =>
              circle ? const _FillCircle() : const SkeletonBox(radius: 0),
      frameBuilder: (context, child, frame, loadedAtOnce) {
        if (loadedAtOnce) return child;
        final loaded = frame != null;
        return Stack(
          fit: StackFit.passthrough,
          children: [
            // The skeleton shows from the very first moment until the
            // picture is ready, then the picture fades in over it.
            if (!loaded)
              Positioned.fill(
                child: Shimmer(
                  child: circle
                      ? const _FillCircle()
                      : const SkeletonBox(radius: 0),
                ),
              ),
            AnimatedOpacity(
              opacity: loaded ? 1 : 0,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              child: child,
            ),
          ],
        );
      },
    );
  }
}

class _FillCircle extends StatelessWidget {
  const _FillCircle();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: Shimmer.base, shape: BoxShape.circle),
    );
  }
}
