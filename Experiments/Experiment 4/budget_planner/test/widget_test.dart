import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:budget_planner/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Budget Planner Widget Tests', () {
    testWidgets('Displays categories, highest category, and updates budget', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(const BudgetPlannerApp());
      await tester.pumpAndSettle();

      // Verify Screen Title
      expect(find.text('Category Budget Planner'), findsOneWidget);

      // Verify Highest Expense Category (Shopping: Rs. 3500.00)
      expect(find.byKey(const Key('highestCategoryText')), findsOneWidget);
      expect(find.text('Shopping: Rs. 3500.00'), findsOneWidget);

      // Verify initial Food budget is 5000
      expect(find.text('Budget: Rs. 5000'), findsOneWidget);

      // Update Food budget to 6000
      await tester.enterText(find.byKey(const Key('budgetAmountField')), '6000');
      await tester.tap(find.byKey(const Key('setBudgetButton')));
      await tester.pumpAndSettle();

      // Check updated Food budget is 6000
      expect(find.text('Budget: Rs. 6000'), findsOneWidget);
    });
  });
}
