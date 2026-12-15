import 'package:dmv_soldiers/app/theme/app_colors.dart';
import 'package:dmv_soldiers/app/theme/app_theme.dart';
import 'package:dmv_soldiers/features/games/models/game.dart';
import 'package:dmv_soldiers/features/games/screens/games_screen.dart';
import 'package:dmv_soldiers/features/games/widgets/game_tiles.dart';
import 'package:dmv_soldiers/features/home/widgets/next_game_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime.now();

final _games = [
  Game(
    opponent: 'Baltimore Hawks',
    tipOff: _now.add(const Duration(days: 3)),
    venue: 'Entertainment & Sports Arena',
  ),
  Game(
    opponent: 'Richmond Kings',
    tipOff: _now.add(const Duration(days: 40)),
    venue: 'Siegel Center',
    isHome: false,
  ),
  Game(
    opponent: 'Philly Flight',
    tipOff: _now.subtract(const Duration(days: 4)),
    venue: 'Home court',
    dmvScore: 98,
    opponentScore: 91,
  ),
  Game(
    opponent: 'Jersey Shore',
    tipOff: _now.subtract(const Duration(days: 11)),
    venue: 'Away court',
    isHome: false,
    dmvScore: 84,
    opponentScore: 88,
  ),
];

Future<void> _pump(WidgetTester tester, Widget child, double width) async {
  tester.view.physicalSize = Size(width, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  AppColors.use(AppPalette.dark);
  await tester.pumpWidget(MaterialApp(theme: AppTheme.dark(), home: child));
  await tester.pumpAndSettle();
}

void main() {
  for (final width in [320.0, 390.0]) {
    testWidgets('schedule and results fit a ${width.toInt()}px phone', (
      tester,
    ) async {
      await _pump(tester, GamesScreen(games: _games), width);

      // Schedule: next game featured, the rest listed.
      expect(find.byType(NextGameCard), findsOneWidget);
      expect(find.byType(ScheduleGameTile), findsOneWidget);
      expect(find.text('@ Richmond Kings'), findsOneWidget);

      // Results: record and both games, newest first.
      await tester.tap(find.text('Results (2)'));
      await tester.pumpAndSettle();
      expect(find.byType(ResultGameTile), findsNWidgets(2));
      expect(find.text('.500'), findsOneWidget);
      expect(find.text('W1'), findsOneWidget);
    });
  }

  testWidgets('shows friendly empty states with no games yet', (tester) async {
    await _pump(tester, const GamesScreen(), 390);
    expect(find.text('Schedule coming soon'), findsOneWidget);
    expect(find.text('Get game reminders'), findsOneWidget);

    await tester.tap(find.text('Results'));
    await tester.pumpAndSettle();
    expect(find.text('No results yet'), findsOneWidget);
  });

  test('dates and times use US formats', () {
    final d = DateTime(2026, 12, 18, 19, 30);
    expect(GameFormat.longDate(d), 'Friday, December 18, 2026');
    expect(GameFormat.time(d), '7:30 PM');
    expect(GameFormat.time(DateTime(2026, 1, 1, 0, 5)), '12:05 AM');
  });
}
