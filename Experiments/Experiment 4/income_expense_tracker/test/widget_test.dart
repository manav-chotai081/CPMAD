import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:income_expense_tracker/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Income Expense Tracker Tests', () {
    testWidgets('Add income and expense, verify balance calculation', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(const IncomeExpenseApp());
      await tester.pumpAndSettle();

      // Initial checks
      expect(find.text('Rs. 0.00'), findsNWidgets(3)); // Income, Expense, Balance all 0

      // 1. Add Income: 1000 for Salary
      await tester.enterText(find.byKey(const Key('titleInput')), 'Salary');
      await tester.enterText(find.byKey(const Key('amountInput')), '1000');
      // Income radio is default
      await tester.tap(find.byKey(const Key('addTransactionButton')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('incomeTotalText')), findsOneWidget);
      expect(find.text('+ Rs. 1000.00'), findsOneWidget);

      // 2. Add Expense: 400 for Groceries
      await tester.enterText(find.byKey(const Key('titleInput')), 'Groceries');
      await tester.enterText(find.byKey(const Key('amountInput')), '400');
      await tester.tap(find.byKey(const Key('typeExpenseRadio')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('addTransactionButton')));
      await tester.pumpAndSettle();

      // Check Income: 1000.00, Expense: 400.00, Balance: 600.00
      expect(find.text('Rs. 1000.00'), findsOneWidget);
      expect(find.text('Rs. 400.00'), findsOneWidget);
      expect(find.text('Rs. 600.00'), findsOneWidget);
    });
  });
}
