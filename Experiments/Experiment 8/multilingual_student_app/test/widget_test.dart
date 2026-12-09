import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:multilingual_student_app/main.dart';
import 'package:multilingual_student_app/localization/app_translations.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Multilingual Student App Tests', () {
    test('AppTranslations number and date formatting works for all locales', () {
      expect(AppTranslations.formatNumber('12345', 'en'), '12345');
      expect(AppTranslations.formatNumber('12345', 'gu'), '૧૨૩૪૫');
      expect(AppTranslations.formatNumber('12345', 'hi'), '१२३४५');

      DateTime dt = DateTime(2026, 11, 20);
      expect(AppTranslations.formatDate(dt, 'en'), '2026-11-20');
      expect(AppTranslations.formatDate(dt, 'gu'), '૨૦-૧૧-૨૦૨૬');
      expect(AppTranslations.formatDate(dt, 'hi'), '२०-११-२०२६');
    });

    testWidgets('App renders English by default and switches to Gujarati and Hindi with persistence', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(const MultilingualStudentApp());
      await tester.pumpAndSettle();

      // 1. Verify Default English UI
      expect(find.text('Student Utility Portal'), findsOneWidget);
      expect(find.text('Student Information'), findsOneWidget);
      expect(find.text('Name: Manav Chotai'), findsOneWidget);

      // 2. Switch to Gujarati
      await tester.tap(find.byKey(const Key('lang_gu')));
      await tester.pumpAndSettle();

      // Verify Gujarati Localized strings
      expect(find.text('વિદ્યાર્થી માહિતી પોર્ટલ'), findsOneWidget);
      expect(find.text('વિદ્યાર્થી માહિતી'), findsOneWidget);
      expect(find.text('નામ: માનવ ચોટાઈ'), findsOneWidget);
      expect(find.text('રોલ નંબર: ૦૮૧'), findsOneWidget);

      // 3. Switch to Hindi
      await tester.tap(find.byKey(const Key('lang_hi')));
      await tester.pumpAndSettle();

      // Verify Hindi Localized strings
      expect(find.text('छात्र सूचना पोर्टल'), findsOneWidget);
      expect(find.text('छात्र विवरण'), findsOneWidget);
      expect(find.text('नाम: मानव चोटाई'), findsOneWidget);
      expect(find.text('रोल नंबर: ०८१'), findsOneWidget);

      // Verify persistence saved
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('app_language'), 'hi');
    });
  });
}
