import 'package:dmv_soldiers/app/theme/app_colors.dart';
import 'package:dmv_soldiers/app/theme/app_theme.dart';
import 'package:dmv_soldiers/shared/widgets/settings_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('settings rows fit a 320px phone with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    AppColors.use(AppPalette.dark);
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        builder: (context, c) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.6)),
          child: c!,
        ),
        home: Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              SettingsGroup(
                title: 'Personal info',
                children: [
                  const SettingsRow(
                    icon: Icons.email_outlined,
                    title: 'Email',
                    value: 'a.very.long.email.address@example.com',
                  ),
                  SettingsRow(
                    icon: Icons.logout,
                    title: 'Sign out',
                    destructive: true,
                    onTap: () => tapped = true,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('PERSONAL INFO'), findsOneWidget);
    await tester.tap(find.text('Sign out'));
    expect(tapped, isTrue);
  });
}
