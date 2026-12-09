import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_registration_app/main.dart';

void main() {
  group('Student Registration App Tests', () {
    testWidgets('Validation triggers when fields are empty', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(const StudentRegistrationApp());

      // Tap Register without filling details
      await tester.tap(find.byKey(const Key('submitButton')));
      await tester.pump();

      // Expect validation error texts
      expect(find.text('Please enter student name'), findsOneWidget);
      expect(find.text('Please enter email'), findsOneWidget);
      expect(find.text('Please enter phone number'), findsOneWidget);
      expect(find.text('Please enter password'), findsOneWidget);
    });

    testWidgets('Entering valid details successfully registers and shows submitted card', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(const StudentRegistrationApp());

      // Enter valid fields
      await tester.enterText(find.byKey(const Key('nameField')), 'Manav Chotai');
      await tester.enterText(find.byKey(const Key('emailField')), 'manav@test.com');
      await tester.enterText(find.byKey(const Key('phoneField')), '9876543210');
      await tester.enterText(find.byKey(const Key('passwordField')), 'secure123');

      // Select Female radio
      await tester.tap(find.byKey(const Key('genderFemale')));
      await tester.pump();

      // Toggle Hostel Switch
      await tester.tap(find.byKey(const Key('hostelSwitch')));
      await tester.pump();

      // Submit Form
      await tester.tap(find.byKey(const Key('submitButton')));
      await tester.pump();

      // Verify Submitted Card
      expect(find.byKey(const Key('submittedCard')), findsOneWidget);
      expect(find.text('SUBMITTED REGISTRATION DETAILS'), findsOneWidget);
      expect(find.text('Name: Manav Chotai'), findsOneWidget);
      expect(find.text('Email: manav@test.com'), findsOneWidget);
      expect(find.text('Phone: 9876543210'), findsOneWidget);
      expect(find.text('Gender: Female'), findsOneWidget);
      expect(find.text('Hostel Required: Yes'), findsOneWidget);
      expect(find.text('Transport Required: No'), findsOneWidget);

      // Reset
      await tester.tap(find.byKey(const Key('resetButton')));
      await tester.pump();

      expect(find.byKey(const Key('submittedCard')), findsNothing);
    });
  });
}
