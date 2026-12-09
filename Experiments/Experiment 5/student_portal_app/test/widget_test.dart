import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_portal_app/main.dart';

void main() {
  group('Student Portal Named Routes Tests', () {
    testWidgets('Navigate Home -> Student List -> Details with route arguments', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(const StudentPortalApp());
      await tester.pumpAndSettle();

      // Verify Home Screen
      expect(find.text('Student Portal Home'), findsOneWidget);
      expect(find.text('Welcome to Student Management Portal'), findsOneWidget);

      // Navigate to Students
      await tester.tap(find.byKey(const Key('viewStudentsButton')));
      await tester.pumpAndSettle();

      // Verify Student List Screen
      expect(find.text('Students Directory'), findsOneWidget);
      expect(find.text('Manav Chotai'), findsOneWidget);

      // Tap Manav Chotai to view details
      await tester.tap(find.text('Manav Chotai'));
      await tester.pumpAndSettle();

      // Verify Student Details Screen
      expect(find.byKey(const Key('studentDetailsCard')), findsOneWidget);
      expect(find.text('Roll Number: 081'), findsOneWidget);
      expect(find.text('Branch: Information & Communication Technology'), findsOneWidget);
      expect(find.text('CPI: 9.2'), findsOneWidget);

      // Pop back to list and home
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Navigate to Settings
      await tester.tap(find.byKey(const Key('settingsButton')));
      await tester.pumpAndSettle();

      expect(find.text('Portal Settings'), findsOneWidget);
      expect(find.byKey(const Key('notifSwitch')), findsOneWidget);
      expect(find.byKey(const Key('darkThemeSwitch')), findsOneWidget);
    });
  });
}
