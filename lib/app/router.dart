
import 'package:go_router/go_router.dart';

import '../features/onboarding/intro_screen.dart';
import '../features/onboarding/photo_onboarding_screen.dart';
import '../features/onboarding/splash_screen.dart';

import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/auth/screens/forgot_password_screen.dart';
import '../features/auth/screens/otp_verification_screen.dart';
import '../features/auth/screens/reset_password_screen.dart';

import '../features/home/screens/home_screen.dart';

import '../shared/widgets/coming_soon_screen.dart';

// All screen paths in one place.
abstract final class Routes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const intro = '/intro';

  // Authentication
  static const signIn = '/sign-in';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const verifyOtp = '/verify-otp';
  static const resetPassword = '/reset-password';

  // Main application screens
  static const home = '/home';
  static const notifications = '/notifications';
  static const roster = '/roster';
  static const privacy = '/privacy';
  static const terms = '/terms';
}

// Reusable placeholder for screens still under development.
GoRoute _placeholder(String path, String title) {
  return GoRoute(
    path: path,
    builder: (context, state) => ComingSoonScreen(
      title: title,
    ),
  );
}

final appRouter = GoRouter(
  initialLocation: Routes.splash,

  routes: [
    // ------------------------------------------
    // ONBOARDING
    // ------------------------------------------

    GoRoute(
      path: Routes.splash,
      builder: (context, state) => const SplashScreen(),
    ),

    GoRoute(
      path: Routes.onboarding,
      builder: (context, state) => const PhotoOnboardingScreen(),
    ),

    GoRoute(
      path: Routes.intro,
      builder: (context, state) => const IntroScreen(),
    ),

    // ------------------------------------------
    // AUTHENTICATION
    // ------------------------------------------

    GoRoute(
      path: Routes.signIn,
      builder: (context, state) => const LoginScreen(),
    ),

    GoRoute(
      path: Routes.register,
      builder: (context, state) => const RegisterScreen(),
    ),

    GoRoute(
      path: Routes.forgotPassword,
      builder: (context, state) => const ForgotPasswordScreen(),
    ),

    GoRoute(
      path: Routes.verifyOtp,
      builder: (context, state) {
        final email =
            state.uri.queryParameters['email'] ?? '';

        final purpose =
            state.uri.queryParameters['purpose'] ??
                'password-reset';

        return OtpVerificationScreen(
          email: email,
          purpose: purpose,
        );
      },
    ),

    GoRoute(
      path: Routes.resetPassword,
      builder: (context, state) {
        final email =
            state.uri.queryParameters['email'] ?? '';

        return ResetPasswordScreen(
          email: email,
        );
      },
    ),

    // ------------------------------------------
    // MAIN APPLICATION
    // ------------------------------------------

    GoRoute(
      path: Routes.home,
      builder: (context, state) => const HomeScreen(),
    ),

    // ------------------------------------------
    // SCREENS STILL UNDER DEVELOPMENT
    // ------------------------------------------

    _placeholder(
      Routes.notifications,
      'Notifications',
    ),

    _placeholder(
      Routes.roster,
      'Team & Roster',
    ),

    _placeholder(
      Routes.privacy,
      'Privacy Policy',
    ),

    _placeholder(
      Routes.terms,
      'Terms of Service',
    ),
  ],
);
