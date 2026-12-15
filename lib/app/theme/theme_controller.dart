import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds the fan's chosen look: follow the phone (default), light or dark.
/// The choice is saved on the phone and restored at the next launch.
class ThemeController extends ValueNotifier<ThemeMode> {
  ThemeController() : super(ThemeMode.system);

  static const _key = 'theme_mode';

  /// Loads the saved choice. Call once before the app starts.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      value =
          ThemeMode.values.asNameMap()[prefs.getString(_key)] ??
          ThemeMode.system;
    } catch (_) {
      // Storage unavailable: keep following the phone.
    }
  }

  /// Switches the look straight away and saves it.
  Future<void> setMode(ThemeMode mode) async {
    if (mode == value) return;
    value = mode;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, mode.name);
    } catch (_) {
      // Not saved; the switch still applies until the app closes.
    }
  }
}

/// The one theme controller for the whole app.
final themeController = ThemeController();
