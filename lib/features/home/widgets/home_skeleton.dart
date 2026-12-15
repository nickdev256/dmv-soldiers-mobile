import 'package:flutter/material.dart';

import '../../../shared/widgets/skeleton.dart';

/// The Home screen's shape in grey, shown while the dashboard data loads.
/// It mirrors the real layout (header, photo, next game, quick access, news)
/// so nothing jumps when the content arrives.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Header(),
          const SizedBox(height: 18),
          // Photo hero (same shape as the real one)
          LayoutBuilder(
            builder: (context, c) => SkeletonBox(
              height:
                  c.maxWidth /
                  (MediaQuery.sizeOf(context).width < 360 ? 0.8 : 0.92),
              radius: 20,
            ),
          ),
          const SizedBox(height: 20),
          // Next game card
          const SkeletonBox(height: _nextGameHeight, radius: 20),
          const SizedBox(height: 32),
          const SkeletonLine(width: 150, height: 22),
          const SizedBox(height: 12),
          const _QuickActions(),
          const SizedBox(height: 32),
          const _NewsHeading(),
          const SizedBox(height: 12),
          const _NewsRow(),
        ],
      ),
    );
  }

  /// Height of the real next-game card at normal text size.
  static const double _nextGameHeight = 450;
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        SkeletonCircle(size: 44),
        SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonLine(width: 140, height: 16),
              SizedBox(height: 7),
              SkeletonLine(width: 100, height: 11),
            ],
          ),
        ),
        SizedBox(width: 12),
        SkeletonCircle(size: 46),
      ],
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < 4; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          const Expanded(child: SkeletonBox(height: 112, radius: 16)),
        ],
      ],
    );
  }
}

class _NewsHeading extends StatelessWidget {
  const _NewsHeading();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: SkeletonLine(width: 140, height: 22)),
        SkeletonLine(width: 56, height: 12),
      ],
    );
  }
}

/// Two news cards side by side, the second one cut off at the edge
/// like the real swipeable row.
class _NewsRow extends StatelessWidget {
  const _NewsRow();

  @override
  Widget build(BuildContext context) {
    final cardWidth = MediaQuery.sizeOf(context).width * 0.78;
    return SizedBox(
      height: 290,
      child: OverflowBox(
        alignment: Alignment.centerLeft,
        maxWidth: double.infinity,
        child: Row(
          children: [
            _NewsCard(width: cardWidth.clamp(0, 300)),
            const SizedBox(width: 14),
            _NewsCard(width: cardWidth.clamp(0, 300)),
          ],
        ),
      ),
    );
  }
}

class _NewsCard extends StatelessWidget {
  const _NewsCard({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(height: 155, radius: 14),
          SizedBox(height: 16),
          SkeletonBox(width: 70, height: 18, radius: 5),
          SizedBox(height: 14),
          SkeletonLine(height: 16),
          SizedBox(height: 8),
          SkeletonLine(width: 200, height: 16),
          SizedBox(height: 14),
          SkeletonLine(height: 11),
          SizedBox(height: 7),
          SkeletonLine(width: 180, height: 11),
        ],
      ),
    );
  }
}
