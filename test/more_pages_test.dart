import 'package:dmv_soldiers/app/theme/app_colors.dart';
import 'package:dmv_soldiers/app/theme/app_theme.dart';
import 'package:dmv_soldiers/features/coach/screens/ask_coach_screen.dart';
import 'package:dmv_soldiers/features/legal/screens/privacy_screen.dart';
import 'package:dmv_soldiers/features/legal/screens/terms_screen.dart';
import 'package:dmv_soldiers/features/notifications/models/fan_notification.dart';
import 'package:dmv_soldiers/features/notifications/screens/notifications_screen.dart';
import 'package:dmv_soldiers/features/sponsors/models/sponsor.dart';
import 'package:dmv_soldiers/features/sponsors/screens/sponsors_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> show(WidgetTester tester, Widget page) async {
  tester.view.physicalSize = const Size(320, 700) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  AppColors.use(AppPalette.light);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      builder: (context, c) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: const TextScaler.linear(1.4)),
        child: c!,
      ),
      home: page,
    ),
  );
  await tester.pump();
  expect(tester.takeException(), isNull);
}

void main() {
  test('notification times read naturally', () {
    final now = DateTime(2026, 12, 15, 18);
    FanNotification at(DateTime t) => FanNotification(
      title: 't',
      body: 'b',
      sentAt: t,
      kind: NotificationKind.news,
    );
    expect(at(now).timeAgo(now), 'Just now');
    expect(at(DateTime(2026, 12, 15, 17, 55)).timeAgo(now), '5m ago');
    expect(at(DateTime(2026, 12, 15, 9)).timeAgo(now), '9h ago');
    expect(at(DateTime(2026, 12, 14, 23)).timeAgo(now), 'Yesterday');
    expect(at(DateTime(2026, 12, 2)).timeAgo(now), 'Dec 2');
  });

  testWidgets('notifications: empty and filled', (tester) async {
    await show(tester, const NotificationsScreen());
    expect(find.text('You are all caught up'), findsOneWidget);

    await show(
      tester,
      NotificationsScreen(
        notifications: [
          FanNotification(
            title: 'Game tonight at 7:30 PM',
            body: 'DMV Soldiers vs Capital City. Doors open at 6:30 PM.',
            sentAt: DateTime.now(),
            kind: NotificationKind.game,
          ),
          FanNotification(
            title: 'Final: Soldiers win 98–91',
            body: 'What a finish.',
            sentAt: DateTime.now().subtract(const Duration(days: 3)),
            kind: NotificationKind.score,
            isRead: true,
          ),
        ],
      ),
    );
    expect(find.text('TODAY'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('EARLIER'), 200);
    expect(find.text('EARLIER'), findsOneWidget);
  });

  testWidgets('sponsors: empty and filled', (tester) async {
    await show(tester, const SponsorsScreen());
    expect(find.text('Partners coming soon'), findsOneWidget);

    await show(
      tester,
      const SponsorsScreen(
        sponsors: [
          Sponsor(
            name: 'Capitol Auto Group',
            tier: 'Official Partner',
            blurb: 'Proud to back DMV basketball.',
            websiteUrl: 'https://example.com',
          ),
        ],
      ),
    );
    expect(find.text('CA'), findsOneWidget);
  });

  testWidgets('ask the coach asks for a topic and a real question', (
    tester,
  ) async {
    await show(tester, const AskCoachScreen());
    await tester.ensureVisible(find.text('Send question'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send question'));
    await tester.pumpAndSettle();
    expect(find.text('Pick a topic.', skipOffstage: false), findsOneWidget);
    expect(
      find.text('Write at least 10 characters.', skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('legal pages cover age limit and California rights', (
    tester,
  ) async {
    await show(tester, const PrivacyScreen());
    expect(find.textContaining('13', findRichText: true), findsWidgets);
    await tester.scrollUntilVisible(
      find.textContaining('California Consumer Privacy Act'),
      300,
    );
    await show(tester, const TermsScreen());
    expect(find.textContaining('13 or older'), findsOneWidget);
  });
}
