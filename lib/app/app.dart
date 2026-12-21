import 'package:flutter/material.dart';

import 'router.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';
import '../shared/widgets/logo_flight.dart';

class DmvSoldiersApp extends StatelessWidget {
  const DmvSoldiersApp({super.key});

  static final _lightTheme = AppTheme.light();
  static final _darkTheme = AppTheme.dark();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeController,
      builder: (context, mode, _) => MaterialApp.router(
        title: 'DMV Soldiers',
        debugShowCheckedModeBanner: false,
        theme: _lightTheme,
        darkTheme: _darkTheme,
        themeMode: mode,
        // No cross-fade: screens switch palettes in one go.
        themeAnimationDuration: Duration.zero,
        routerConfig: appRouter,
        builder: (context, child) {
          final palette = Theme.of(context).brightness == Brightness.dark
              ? AppPalette.dark
              : AppPalette.light;
          if (AppColors.use(palette)) _redrawEverything();
          // The launch logo flies above every screen.
          return Stack(
            alignment: Alignment.topLeft,
            fit: StackFit.expand,
            children: [child!, const LogoFlightLayer()],
          );
        },
      ),
    );
  }

  /// Screens read [AppColors] directly, so after a theme change every
  /// screen is asked to redraw (keeping scroll positions and typed text).
  static void _redrawEverything() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      void visit(Element element) {
        element.markNeedsBuild();
        element.visitChildren(visit);
      }

      WidgetsBinding.instance.rootElement?.visitChildren(visit);
    });
  }
}
