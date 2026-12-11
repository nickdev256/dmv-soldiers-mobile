import 'package:flutter/material.dart';

import 'router.dart';
import 'theme/app_theme.dart';

class DmvSoldiersApp extends StatelessWidget {
  const DmvSoldiersApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'DMV Soldiers',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: appRouter,
    );
  }
}
