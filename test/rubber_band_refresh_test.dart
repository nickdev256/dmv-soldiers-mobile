import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dmv_soldiers/shared/widgets/rubber_band_loader.dart';
import 'package:dmv_soldiers/shared/widgets/rubber_band_refresh.dart';

void main() {
  Future<Completer<void>?> pullAndLetGo(
    WidgetTester tester,
    double distance,
  ) async {
    Completer<void>? refresh;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RubberBandRefresh(
            onRefresh: () {
              refresh = Completer<void>();
              return refresh!.future;
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              children: const [SizedBox(height: 2000, child: Text('page'))],
            ),
          ),
        ),
      ),
    );

    // Start near the top of the screen and drag down.
    final gesture = await tester.startGesture(const Offset(200, 100));
    for (var i = 0; i < 20; i++) {
      await gesture.moveBy(Offset(0, distance / 20));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    return refresh;
  }

  testWidgets('a long pull stretches, snaps and loads', (tester) async {
    final refresh = await pullAndLetGo(tester, 400);

    expect(refresh, isNotNull, reason: 'letting go should start a refresh');
    expect(find.byType(RubberBandLoader), findsOneWidget);

    refresh!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(RubberBandLoader), findsNothing);
  });

  testWidgets('a short pull just springs back', (tester) async {
    final refresh = await pullAndLetGo(tester, 40);
    await tester.pumpAndSettle();

    expect(refresh, isNull);
    expect(find.byType(RubberBandLoader), findsNothing);
  });
}
