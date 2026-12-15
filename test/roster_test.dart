import 'package:dmv_soldiers/app/theme/app_colors.dart';
import 'package:dmv_soldiers/app/theme/app_theme.dart';
import 'package:dmv_soldiers/features/roster/models/team_member.dart';
import 'package:dmv_soldiers/features/roster/screens/player_profile_screen.dart';
import 'package:dmv_soldiers/features/roster/screens/roster_screen.dart';
import 'package:dmv_soldiers/features/roster/widgets/roster_tiles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _members = [
  TeamMember(
    name: 'Marcus Reed',
    number: 3,
    position: Position.guard,
    height: '6\'2"',
    hometown: 'Washington, DC',
    college: 'Howard',
    bio: 'Floor general.',
    pointsPerGame: 18.4,
    reboundsPerGame: 4.1,
    assistsPerGame: 7.2,
  ),
  TeamMember(name: 'Jalen Brooks', number: 23, position: Position.forward),
  TeamMember(name: 'Andre Walker', number: 50, position: Position.center),
  TeamMember(name: 'Tyrese Hall', number: 11, position: Position.guard),
  TeamMember(name: 'Coach Davis', role: 'Head Coach', bio: '20 years.'),
];

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double width = 390,
  double textScale = 1,
}) async {
  tester.view.physicalSize = Size(width, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  AppColors.use(AppPalette.light);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      builder: (context, c) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: c!,
      ),
      home: child,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final (width, scale) in [(320.0, 1.0), (390.0, 1.0), (390.0, 1.6)]) {
    testWidgets('roster fits ${width.toInt()}px at text size $scale', (
      tester,
    ) async {
      await _pump(
        tester,
        const RosterScreen(members: _members),
        width: width,
        textScale: scale,
      );
      expect(find.byType(PlayerCard), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('position filter and player profile', (tester) async {
    await _pump(tester, const RosterScreen(members: _members));
    expect(find.byType(PlayerCard), findsNWidgets(4));

    await tester.tap(find.text('Guards'));
    await tester.pumpAndSettle();
    expect(find.byType(PlayerCard), findsNWidgets(2));

    await tester.tap(find.text('Marcus Reed'));
    await tester.pumpAndSettle();
    expect(find.byType(PlayerProfileScreen), findsOneWidget);
    expect(find.text('18.4'), findsOneWidget);
    expect(find.text('Howard'), findsOneWidget);
  });

  testWidgets('coaches tab and empty states', (tester) async {
    await _pump(tester, const RosterScreen(members: _members));
    await tester.tap(find.text('Coaches'));
    await tester.pumpAndSettle();
    expect(find.byType(CoachTile), findsOneWidget);

    await _pump(tester, const RosterScreen(key: ValueKey('empty')));
    expect(find.text('Roster coming soon'), findsOneWidget);
    await tester.tap(find.text('Coaches'));
    await tester.pumpAndSettle();
    expect(find.text('Coaching staff coming soon'), findsOneWidget);
  });
}
