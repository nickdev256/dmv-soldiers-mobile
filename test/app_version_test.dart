import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:dmv_soldiers/shared/widgets/app_version_text.dart';

void main() {
  test('version label reads the way fans expect', () {
    expect(AppVersionText.label('0.3.0', '3'), 'Version 0.3.0 (3)');
    expect(AppVersionText.label('1.0.0', ''), 'Version 1.0.0');
    expect(AppVersionText.label('1.0.0', '1.0.0'), 'Version 1.0.0');
  });

  testWidgets('shows the installed version', (tester) async {
    PackageInfo.setMockInitialValues(
      appName: 'DMV Soldiers',
      packageName: 'com.dmvsoldiers.dmv_soldiers',
      version: '1.0.0',
      buildNumber: '3',
      buildSignature: '',
    );
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: AppVersionText())),
    );
    await tester.pumpAndSettle();
    expect(find.text('Version 1.0.0 (3)'), findsOneWidget);
  });
}
