import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers, on this device, that the onboarding has been shown, so it
/// appears only once in the app's whole life on the device.
///
/// It counts as seen as soon as it opens (not only when finished), and
/// also once a fan is signed in. Deleting and reinstalling the app starts
/// fresh, like any new install.
abstract final class OnboardingStatus {
  /// Same key as before, so phones that already finished keep their answer.
  static const _key = 'has_completed_onboarding';

  static bool _seen = false;

  /// Whether onboarding has been shown on this device. Read by the router,
  /// so call [load] before the first screen.
  static bool get seen => _seen;

  /// Reads the saved answer. If it can't be read, onboarding counts as
  /// seen: better to skip it than to show it a second time.
  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _seen = prefs.getBool(_key) ?? false;
    } catch (error) {
      debugPrint('Could not read onboarding status: $error');
      _seen = true;
    }
  }

  /// Records that onboarding has been shown. Safe to call more than once.
  static Future<void> markSeen() async {
    if (_seen) return;
    _seen = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_key, true);
    } catch (error) {
      debugPrint('Could not save onboarding status: $error');
    }
  }

  /// For tests only: forget the in-memory answer.
  @visibleForTesting
  static void resetForTest() => _seen = false;
}
