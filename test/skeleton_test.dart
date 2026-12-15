import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dmv_soldiers/features/home/widgets/home_skeleton.dart';
import 'package:dmv_soldiers/shared/widgets/skeleton.dart';

void main() {
  Widget host(Widget child, {bool reduceMotion = false}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: Scaffold(body: Center(child: child)),
    ),
  );

  testWidgets('skeleton tells screen readers it is loading', (tester) async {
    await tester.pumpWidget(
      host(const Shimmer(child: SkeletonBox(width: 200, height: 100))),
    );
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
  });

  testWidgets('skeleton keeps shining, and stays still with Reduce Motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(const Shimmer(child: SkeletonLine(width: 120))),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.hasRunningAnimations, isTrue);

    await tester.pumpWidget(
      host(const Shimmer(child: SkeletonLine(width: 120)), reduceMotion: true),
    );
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('internet picture shows a skeleton while it downloads', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const SizedBox(
          width: 200,
          height: 120,
          child: SkeletonNetworkImage('https://example.com/photo.jpg'),
        ),
      ),
    );
    expect(find.byType(Shimmer), findsOneWidget);
  });

  for (final width in [320.0, 390.0, 768.0]) {
    testWidgets('Home skeleton fits a ${width.toInt()}px screen', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 900) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: HomeSkeleton(),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      expect(find.byType(Shimmer), findsOneWidget);
    });
  }
}
