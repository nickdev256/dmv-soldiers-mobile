import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dmv_soldiers/shared/widgets/press_effect.dart';

void main() {
  double scaleOf(WidgetTester tester) {
    final transform = tester.widget<Transform>(
      find.descendant(
        of: find.byType(PressEffect),
        matching: find.byType(Transform),
      ),
    );
    // Horizontal scale (the matrix's top-left entry).
    return transform.transform.storage[0];
  }

  testWidgets('sinks while pressed, springs back, and still taps', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: PressEffect(
            child: OutlinedButton(
              onPressed: () => taps++,
              child: const Text('Edit profile'),
            ),
          ),
        ),
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Edit profile')),
    );
    await tester.pump(); // the animation starts on this frame
    await tester.pump(const Duration(milliseconds: 200));
    expect(scaleOf(tester), lessThan(0.95));

    await gesture.up();
    await tester.pumpAndSettle();
    expect(scaleOf(tester), closeTo(1, 0.001));
    expect(taps, 1);
  });
}
