import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dmv_soldiers/features/onboarding/SplashScreen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:dmv_soldiers/app/app.dart';
import 'package:dmv_soldiers/app/router.dart';
import 'package:dmv_soldiers/app/theme/app_colors.dart';
import 'package:dmv_soldiers/app/theme/theme_controller.dart';
import 'package:dmv_soldiers/features/onboarding/onboarding_status.dart';
import 'package:dmv_soldiers/shared/widgets/logo_flight.dart';
import 'package:dmv_soldiers/features/auth/screens/login_screen.dart';
import 'package:dmv_soldiers/features/games/screens/games_screen.dart';
import 'package:dmv_soldiers/features/home/screens/home_screen.dart';
import 'package:dmv_soldiers/features/roster/screens/roster_screen.dart';

void main() {
  // Hold the Home photo slideshow still (as with the phone's "reduce
  // motion" setting) so pumpAndSettle can finish.
  setUp(() {
    // Every test starts as a fresh install: no saved settings, so the
    // splash sends a signed-out first-timer to onboarding.
    SharedPreferences.setMockInitialValues({});
    OnboardingStatus.resetForTest();
    TestWidgetsFlutterBinding
        .instance
        .platformDispatcher
        .accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
  });
  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearAccessibilityFeaturesTestValue();
  });

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    // Nico's sign-in screen needs Supabase; a dummy one is enough for tests.
    await Supabase.initialize(
      url: 'https://test.supabase.co',
      anonKey: 'test-anon-key',
      authOptions: FlutterAuthClientOptions(
        localStorage: const EmptyLocalStorage(),
        pkceAsyncStorage: _MemoryStorage(),
        detectSessionInUri: false,
      ),
    );
  });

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

  testWidgets('splash shows the logo, then opens onboarding by itself', (
    tester,
  ) async {
    await startApp(tester);
    expect(find.bySemanticsLabel('DMV Soldiers logo'), findsOneWidget);
    await passSplash(tester);
    expect(find.text('LACE UP.'), findsOneWidget);
  });

  testWidgets('photo + video screens lead to Home (guests welcome)', (tester) async {
    await startApp(tester);
    await passSplash(tester);
    await tapText(tester, 'NEXT');
    expect(find.text('ONE TEAM.'), findsOneWidget);
    await tapText(tester, 'NEXT');
    expect(find.text('FEEL THE'), findsOneWidget);
    await tapText(tester, 'NEXT');
    expect(find.text('DMV SOLDIERS.'), findsOneWidget);
    await tapText(tester, 'GET STARTED');
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('photo screens: SKIP goes to Home', (tester) async {
    await startApp(tester);
    await passSplash(tester);
    await tapText(tester, 'SKIP');
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('photo screens fit a small 320px phone', (tester) async {
    await startApp(tester, size: const Size(320, 568));
    await passSplash(tester);
    expect(tester.takeException(), isNull);
    for (var i = 0; i < 3; i++) {
      await tapText(tester, 'NEXT');
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('onboarding is shown only once on a device', (tester) async {
    await startApp(tester);
    await passSplash(tester);
    expect(find.text('LACE UP.'), findsOneWidget);

    // Saved on the device straight away, before finishing.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('has_completed_onboarding'), isTrue);

    // Close the app halfway and open it again: straight to Home.
    await tester.pumpWidget(const SizedBox());
    await OnboardingStatus.load();
    await startApp(tester);
    await passSplash(tester);
    expect(find.text('LACE UP.'), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('a link to onboarding goes to Home once seen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'has_completed_onboarding': true});
    await OnboardingStatus.load();
    await startApp(tester);
    appRouter.go(Routes.onboarding);
    await tester.pumpAndSettle();
    expect(find.text('LACE UP.'), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    await tester.pump(SplashScreen.duration);
    await tester.pumpAndSettle();
  });

  testWidgets('on a return visit the logo flies into the Home header', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'has_completed_onboarding': true});
    await OnboardingStatus.load();
    // This test needs motion on (the others turn it off).
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures();
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    appRouter.go(Routes.splash);
    await tester.pumpWidget(const DmvSoldiersApp());
    // Step through the splash frame by frame until it leaves.
    for (var i = 0; i < 80 && !LogoFlight.flying.value; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(LogoFlight.flying.value, isTrue, reason: 'logo is in the air');
    await tester.pump(const Duration(milliseconds: 300));
    expect(LogoFlight.flying.value, isTrue, reason: 'still flying');
    // Home's card light keeps moving, so wait a set time, not until still.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 100));
    expect(LogoFlight.flying.value, isFalse, reason: 'logo has landed');
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('guests who open Profile are asked to sign in', (tester) async {
    SharedPreferences.setMockInitialValues({'has_completed_onboarding': true});
    await OnboardingStatus.load();
    await startApp(tester);
    appRouter.go(Routes.profile);
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    await tester.pump(SplashScreen.duration);
    await tester.pumpAndSettle();
  });

  testWidgets('tapping the splash skips the wait', (tester) async {
    await startApp(tester);
    await tester.tap(find.byType(SplashScreen));
    await tester.pumpAndSettle();
    expect(find.text('LACE UP.'), findsOneWidget);
    await tester.pump(SplashScreen.duration);
  });

  testWidgets('tab bar stays on screen when switching tabs', (tester) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    appRouter.go(Routes.home);
    await tester.pumpWidget(const DmvSoldiersApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(5));

    await tester.tap(find.text('Games'));
    await tester.pumpAndSettle();
    expect(find.byType(GamesScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('Team'));
    await tester.pumpAndSettle();
    expect(find.byType(RosterScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('switching theme recolours screens straight away', (
    tester,
  ) async {
    addTearDown(() => themeController.value = ThemeMode.system);
    appRouter.go(Routes.home);
    themeController.value = ThemeMode.light;
    await tester.pumpWidget(const DmvSoldiersApp());
    await tester.pumpAndSettle();

    Color background() =>
        tester.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor ??
        Theme.of(
          tester.element(find.byType(Scaffold).last),
        ).scaffoldBackgroundColor;

    expect(AppColors.isDark, isFalse);
    expect(background(), AppPalette.light.surface);

    themeController.value = ThemeMode.dark;
    await tester.pumpAndSettle();
    expect(AppColors.isDark, isTrue);
    expect(background(), AppPalette.dark.surface);
  });

  test('theme choice is remembered after a restart', () async {
    SharedPreferences.setMockInitialValues({});
    await ThemeController().setMode(ThemeMode.dark);

    final afterRestart = ThemeController();
    await afterRestart.load();
    expect(afterRestart.value, ThemeMode.dark);
  });
}

class _MemoryStorage extends GotrueAsyncStorage {
  final _values = <String, String>{};

  @override
  Future<String?> getItem({required String key}) async => _values[key];

  @override
  Future<void> removeItem({required String key}) async => _values.remove(key);

  @override
  Future<void> setItem({required String key, required String value}) async =>
      _values[key] = value;
}
