import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_result_calculator/main.dart';
import 'package:student_result_calculator/screens/student_result_screen.dart';

void main() {
  group('Student Class Unit Tests', () {
    test('calculateTotal correctly sums 5 marks', () {
      Student s = Student(
        name: 'John',
        rollNumber: '101',
        marks: [80, 85, 90, 75, 70],
      );
      expect(s.calculateTotal(), 400.0);
    });

    test('calculatePercentage correctly calculates percentage', () {
      Student s = Student(
        name: 'John',
        rollNumber: '101',
        marks: [80, 85, 90, 75, 70],
      );
      expect(s.calculatePercentage(), 80.0);
    });

    test('calculateGrade returns A for >= 80%', () {
      Student s = Student(
        name: 'Alice',
        rollNumber: '102',
        marks: [85, 80, 90, 88, 82],
      );
      expect(s.calculateGrade(), 'A');
    });

    test('calculateGrade returns B for 60% to 79%', () {
      Student s = Student(
        name: 'Bob',
        rollNumber: '103',
        marks: [65, 70, 60, 68, 72],
      );
      expect(s.calculateGrade(), 'B');
    });

    test('calculateGrade returns C for 40% to 59%', () {
      Student s = Student(
        name: 'Charlie',
        rollNumber: '104',
        marks: [45, 50, 40, 48, 52],
      );
      expect(s.calculateGrade(), 'C');
    });

    test('calculateGrade returns Fail if any subject mark is below 35', () {
      Student s = Student(
        name: 'Dave',
        rollNumber: '105',
        marks: [90, 95, 20, 85, 80],
      );
      expect(s.calculateGrade(), 'Fail');
    });
  });

  group('Student Result Calculator Widget Tests', () {
    testWidgets('UI elements render properly and validation works', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(const MyApp());

      expect(find.text('Student Result Calculator'), findsOneWidget);

      await tester.tap(find.byKey(const Key('calculateButton')));
      await tester.pump();

      expect(find.text('Please enter student name and roll number.'), findsOneWidget);
    });

    testWidgets('Entering valid data calculates and displays result card', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(const MyApp());

      await tester.enterText(find.byKey(const Key('nameField')), 'Rahul Sharma');
      await tester.enterText(find.byKey(const Key('rollField')), '12');

      List<String> testMarks = ['80', '85', '90', '75', '70'];
      for (int i = 0; i < 5; i++) {
        await tester.enterText(find.byKey(Key('markField_$i')), testMarks[i]);
      }

      await tester.tap(find.byKey(const Key('calculateButton')));
      await tester.pump();

      expect(find.text('Calculating result...'), findsOneWidget);

      await tester.pumpAndSettle(const Duration(seconds: 1));

      expect(find.byKey(const Key('resultCard')), findsOneWidget);
      expect(find.text('RESULT CARD'), findsOneWidget);
      expect(find.text('Name: Rahul Sharma'), findsOneWidget);
      expect(find.text('Roll No: 12'), findsOneWidget);
      expect(find.text('Total Marks: 400.0 / 500'), findsOneWidget);
      expect(find.text('Percentage: 80.00%'), findsOneWidget);
      expect(find.text('Grade: A'), findsOneWidget);

      await tester.tap(find.byKey(const Key('resetButton')));
      await tester.pump();

      expect(find.byKey(const Key('resultCard')), findsNothing);
    });
  });
}
