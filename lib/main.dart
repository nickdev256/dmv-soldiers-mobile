import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'app/theme/theme_controller.dart';
import 'shared/language/app_language.dart';
import 'core/config/supabase_config.dart';
import 'features/onboarding/onboarding_status.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.projectUrl,
    publishableKey: SupabaseConfig.publishableKey,
  );

  // Quick read (a few milliseconds) so the router knows whether the
  // onboarding has already been shown on this device.
  await OnboardingStatus.load();

  runApp(const DmvSoldiersApp());

  // Restore the saved theme without delaying the first screen.
  themeController.load();
  languageController.load();
}
