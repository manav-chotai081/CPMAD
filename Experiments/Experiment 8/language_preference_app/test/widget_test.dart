import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:language_preference_app/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Language Preference App Tests', () {
    testWidgets('Selects and persists language preferences', (WidgetTester tester) async {
      await tester.pumpWidget(const LanguagePreferenceApp());
      await tester.pumpAndSettle();

      // Verify Screen Title and initial default language
      expect(find.text('Language Preference Manager'), findsOneWidget);
      expect(find.text('English'), findsWidgets);

      // Select Gujarati
      await tester.tap(find.byKey(const Key('radio_gu')));
      await tester.pumpAndSettle();

      // Check current preference updated to Gujarati
      expect(
        find.descendant(of: find.byKey(const Key('activePrefCard')), matching: find.text('Gujarati')),
        findsOneWidget,
      );

      // Verify saved in SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('user_preferred_language'), 'Gujarati');

      // Select Hindi
      await tester.tap(find.byKey(const Key('radio_hi')));
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: find.byKey(const Key('activePrefCard')), matching: find.text('Hindi')),
        findsOneWidget,
      );
      expect(prefs.getString('user_preferred_language'), 'Hindi');
    });
  });
}
