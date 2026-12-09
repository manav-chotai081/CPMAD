import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_checker/main.dart';
import 'package:number_checker/screens/number_checker_screen.dart';

void main() {
  group('NumberChecker Logic Unit Tests', () {
    test('isEven correctly identifies even and odd', () {
      expect(NumberChecker.isEven(4), true);
      expect(NumberChecker.isEven(7), false);
      expect(NumberChecker.isEven(0), true);
    });

    test('isPrime correctly identifies prime numbers', () {
      expect(NumberChecker.isPrime(1), false);
      expect(NumberChecker.isPrime(2), true);
      expect(NumberChecker.isPrime(7), true);
      expect(NumberChecker.isPrime(9), false);
      expect(NumberChecker.isPrime(13), true);
    });

    test('isPalindrome correctly identifies palindromes', () {
      expect(NumberChecker.isPalindrome(121), true);
      expect(NumberChecker.isPalindrome(123), false);
      expect(NumberChecker.isPalindrome(7), true);
      expect(NumberChecker.isPalindrome(1221), true);
      expect(NumberChecker.isPalindrome(-121), false);
    });

    test('isArmstrong correctly identifies armstrong numbers', () {
      expect(NumberChecker.isArmstrong(153), true);
      expect(NumberChecker.isArmstrong(370), true);
      expect(NumberChecker.isArmstrong(371), true);
      expect(NumberChecker.isArmstrong(407), true);
      expect(NumberChecker.isArmstrong(123), false);
      expect(NumberChecker.isArmstrong(9), true);
    });
  });

  group('NumberChecker Widget UI Tests', () {
    testWidgets('Validation error for empty/invalid input', (WidgetTester tester) async {
      await tester.pumpWidget(const NumberCheckerApp());

      await tester.tap(find.byKey(const Key('checkButton')));
      await tester.pump();

      expect(find.text('Please enter a valid integer.'), findsOneWidget);
    });

    testWidgets('Entering 153 checks all properties correctly', (WidgetTester tester) async {
      await tester.pumpWidget(const NumberCheckerApp());

      await tester.enterText(find.byKey(const Key('numberInput')), '153');
      await tester.tap(find.byKey(const Key('checkButton')));
      await tester.pump();

      expect(find.byKey(const Key('resultCard')), findsOneWidget);
      expect(find.text('Results for Number: 153'), findsOneWidget);
      expect(find.text('Odd'), findsOneWidget);
      expect(find.text('No, Not Prime'), findsOneWidget);
      expect(find.text('No, Not Palindrome'), findsOneWidget);
      expect(find.text('Yes, Armstrong'), findsOneWidget);

      await tester.tap(find.byKey(const Key('clearButton')));
      await tester.pump();

      expect(find.byKey(const Key('resultCard')), findsNothing);
    });
  });
}
