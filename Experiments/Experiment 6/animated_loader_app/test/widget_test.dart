import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:animated_loader_app/main.dart';

void main() {
  group('Custom Animated Loader Tests', () {
    testWidgets('Loader displays and toggles to completed state', (WidgetTester tester) async {
      await tester.pumpWidget(const AnimatedLoaderApp());

      // Advance initial 100ms
      await tester.pump(const Duration(milliseconds: 100));

      // Verify custom animated loader is visible
      expect(find.byKey(const Key('customLoaderWidget')), findsOneWidget);
      expect(find.text('Loading student records...'), findsOneWidget);

      // Tap button to toggle loading state
      await tester.tap(find.byKey(const Key('toggleLoaderButton')));
      await tester.pumpAndSettle();

      // Verify Completed state card is displayed
      expect(find.byKey(const Key('loadedContentCard')), findsOneWidget);
      expect(find.text('Data Loaded Successfully!'), findsOneWidget);
      expect(find.byKey(const Key('customLoaderWidget')), findsNothing);
    });
  });
}
