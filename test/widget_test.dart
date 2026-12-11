import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dmv_soldiers/features/onboarding/splash_screen.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:dmv_soldiers/app/app.dart';
import 'package:dmv_soldiers/app/router.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<void> startApp(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    appRouter.go(Routes.splash);
    await tester.pumpWidget(const DmvSoldiersApp());
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String label) async {
    final target = find.text(label);
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> passSplash(WidgetTester tester) async {
    await tester.pump(SplashScreen.duration);
    await tester.pumpAndSettle();
  }

  /// Splash -> photo 1 -> photo 2 -> video -> intro step 1.
  Future<void> reachIntro(WidgetTester tester) async {
    await passSplash(tester);
    await tapText(tester, 'NEXT');
    await tapText(tester, 'NEXT');
    await tapText(tester, 'NEXT');
  }

  testWidgets('splash shows the logo, then opens the intro by itself', (
    tester,
  ) async {
    await startApp(tester);
    expect(find.bySemanticsLabel('DMV Soldiers logo'), findsOneWidget);
    await passSplash(tester);
    expect(find.text('LACE UP.'), findsOneWidget);
  });

  testWidgets('photo + video screens lead to the intro', (tester) async {
    await startApp(tester);
    await passSplash(tester);
    await tapText(tester, 'NEXT');
    expect(find.text('THE COURT'), findsOneWidget);
    await tapText(tester, 'NEXT');
    expect(find.text('FEEL THE'), findsOneWidget);
    await tapText(tester, 'NEXT');
    expect(find.text('STEP 1 OF 2 • IDENTITY'), findsOneWidget);
  });

  testWidgets('photo screens: SKIP goes to sign in', (tester) async {
    await startApp(tester);
    await passSplash(tester);
    await tapText(tester, 'SKIP');
    expect(find.text('SIGN IN'), findsOneWidget);
  });

  testWidgets('photo screens fit a small 320px phone', (tester) async {
    await startApp(tester, size: const Size(320, 568));
    await passSplash(tester);
    expect(tester.takeException(), isNull);
    await tapText(tester, 'NEXT');
    expect(tester.takeException(), isNull);
    await tapText(tester, 'NEXT');
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping the splash skips the wait', (tester) async {
    await startApp(tester);
    await tester.tap(find.byType(SplashScreen));
    await tester.pumpAndSettle();
    expect(find.text('LACE UP.'), findsOneWidget);
    await tester.pump(SplashScreen.duration);
  });

  testWidgets('new fan intro: splash -> step 1 -> step 2 -> sign in', (
    tester,
  ) async {
    await startApp(tester);

    await reachIntro(tester);
    expect(find.text('STEP 1 OF 2 • IDENTITY'), findsOneWidget);

    await tapText(tester, 'NEXT');
    expect(find.text('GET STARTED'), findsOneWidget);

    await tapText(tester, 'GET STARTED');
    expect(find.text('SIGN IN'), findsOneWidget);
  });

  testWidgets('skip goes straight to sign in', (tester) async {
    await startApp(tester);
    await reachIntro(tester);
    await tapText(tester, 'SKIP TO APP');
    expect(find.text('SIGN IN'), findsOneWidget);
  });

  testWidgets('intro fits a small 320px phone without overflow', (
    tester,
  ) async {
    await startApp(tester, size: const Size(320, 568));
    await reachIntro(tester);
    expect(tester.takeException(), isNull);
    await tapText(tester, 'NEXT');
    expect(tester.takeException(), isNull);
    expect(find.byType(Scaffold), findsOneWidget);
  });
}
