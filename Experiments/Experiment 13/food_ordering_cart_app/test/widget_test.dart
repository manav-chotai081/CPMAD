import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_ordering_cart_app/models/food_item.dart';
import 'package:food_ordering_cart_app/state/food_cart_state.dart';
import 'package:food_ordering_cart_app/main.dart';

void main() {
  test('FoodCartState calculates quantity and grand total properly', () {
    final state = FoodCartState();
    final f1 = FoodItem(id: '1', name: 'Pizza', price: 10.0, category: 'Pizza');
    final f2 = FoodItem(id: '2', name: 'Burger', price: 5.0, category: 'Burgers');

    state.addItem(f1);
    state.addItem(f1);
    state.addItem(f2);

    expect(state.totalQuantity, 3);
    expect(state.grandTotal, 25.0);

    state.removeItem(f1);
    expect(state.totalQuantity, 2);
    expect(state.grandTotal, 15.0);
  });

  testWidgets('FoodMenuScreen displays menu, filters category, and updates cart total',
      (WidgetTester tester) async {
    final state = FoodCartState();

    await tester.pumpWidget(
      FoodOrderingCartApp(state: state),
    );

    await tester.pumpAndSettle();

    expect(find.text('Campus Food Ordering'), findsOneWidget);
    expect(find.text('Veggie Supreme Pizza'), findsOneWidget);
    expect(find.text('Total: \$0.00'), findsOneWidget);

    // Add Veggie Supreme Pizza
    await tester.tap(find.byKey(const Key('add_food_f1')));
    await tester.pumpAndSettle();

    expect(find.text('Total: \$12.99'), findsOneWidget);
    expect(find.text('Cart: 1 items'), findsOneWidget);

    // Filter category by Burgers
    await tester.tap(find.byKey(const Key('food_chip_Burgers')));
    await tester.pumpAndSettle();

    expect(find.text('Paneer Tikka Burger'), findsOneWidget);
    expect(find.text('Veggie Supreme Pizza'), findsNothing);
  });
}
