import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:expense_manager/main.dart';
import 'package:expense_manager/screens/expense_manager_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Expense Manager CRUD and State Tests', () {
    test('Expense model toMap and fromMap works correctly', () {
      Expense exp = Expense(
        id: '1',
        amount: 150.0,
        category: 'Food',
        description: 'Lunch',
        date: '2026-11-19',
      );

      Map<String, dynamic> map = exp.toMap();
      expect(map['amount'], 150.0);
      expect(map['description'], 'Lunch');

      Expense restored = Expense.fromMap(map);
      expect(restored.id, '1');
      expect(restored.amount, 150.0);
      expect(restored.category, 'Food');
    });

    testWidgets('Add, Edit, Calculate Total, and Delete Expense in UI', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(const ExpenseManagerApp());
      await tester.pumpAndSettle();

      // Check initial total text widget inside total card
      expect(
        find.descendant(of: find.byKey(const Key('totalCard')), matching: find.text('Rs. 0.00')),
        findsOneWidget,
      );

      // 1. ADD EXPENSE: 250 for Pizza
      await tester.enterText(find.byKey(const Key('amountInput')), '250');
      await tester.enterText(find.byKey(const Key('descInput')), 'Pizza');
      await tester.tap(find.byKey(const Key('saveExpenseButton')));
      await tester.pumpAndSettle();

      // Verify Total card updated to 250.00
      expect(
        find.descendant(of: find.byKey(const Key('totalCard')), matching: find.text('Rs. 250.00')),
        findsOneWidget,
      );
      expect(find.text('Pizza'), findsOneWidget);

      // 2. ADD SECOND EXPENSE: 50 for Bus Ticket
      await tester.enterText(find.byKey(const Key('amountInput')), '50');
      await tester.enterText(find.byKey(const Key('descInput')), 'Bus Ticket');
      await tester.tap(find.byKey(const Key('saveExpenseButton')));
      await tester.pumpAndSettle();

      // Total card should show 300.00
      expect(
        find.descendant(of: find.byKey(const Key('totalCard')), matching: find.text('Rs. 300.00')),
        findsOneWidget,
      );
      expect(find.text('Bus Ticket'), findsOneWidget);

      // 3. EDIT EXPENSE: Edit 'Pizza' (first item) to 300
      final editButtons = find.byIcon(Icons.edit);
      await tester.tap(editButtons.first);
      await tester.pumpAndSettle();

      expect(find.text('Update Expense'), findsOneWidget);

      // Change amount to 300
      await tester.enterText(find.byKey(const Key('amountInput')), '300');
      await tester.tap(find.byKey(const Key('saveExpenseButton')));
      await tester.pumpAndSettle();

      // Total card should now show 350.00 (300 + 50)
      expect(
        find.descendant(of: find.byKey(const Key('totalCard')), matching: find.text('Rs. 350.00')),
        findsOneWidget,
      );

      // 4. DELETE EXPENSE: Delete first item
      final deleteButtons = find.byIcon(Icons.delete);
      await tester.tap(deleteButtons.first);
      await tester.pumpAndSettle();

      // Total card should reduce back to 50.00
      expect(
        find.descendant(of: find.byKey(const Key('totalCard')), matching: find.text('Rs. 50.00')),
        findsOneWidget,
      );
    });
  });
}
