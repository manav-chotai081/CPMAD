import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:animated_counter_app/main.dart';

void main() {
  group('Animated Counter App Tests', () {
    testWidgets('Counter increments, decrements, and triggers animation', (WidgetTester tester) async {
      await tester.pumpWidget(const AnimatedCounterApp());
      await tester.pumpAndSettle();

      // Initial count is 0
      expect(find.text('0'), findsOneWidget);

      // Increment
      await tester.tap(find.byKey(const Key('incrementButton')));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('1'), findsOneWidget);

      // Increment again
      await tester.tap(find.byKey(const Key('incrementButton')));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('2'), findsOneWidget);

      // Decrement
      await tester.tap(find.byKey(const Key('decrementButton')));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('1'), findsOneWidget);

      // Reset
      await tester.tap(find.byKey(const Key('resetCounterButton')));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('0'), findsOneWidget);
    });
  });
}
