import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_delivery_app/main.dart';

void main() {
  group('Food Delivery Multi-Screen Flow Tests', () {
    testWidgets('Full flow: Category -> Restaurant -> Details -> Cart', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(const FoodDeliveryApp());
      await tester.pumpAndSettle();

      // 1. Verify Category Screen
      expect(find.text('Food Categories'), findsOneWidget);
      expect(find.text('Pizza & Italian'), findsOneWidget);

      // Tap on 'Pizza & Italian'
      await tester.tap(find.text('Pizza & Italian'));
      await tester.pumpAndSettle();

      // 2. Verify Restaurant Screen
      expect(find.text('Pizza & Italian'), findsWidgets);
      expect(find.text('Farmhouse Margherita Pizza'), findsOneWidget);

      // Tap on 'Farmhouse Margherita Pizza'
      await tester.tap(find.text('Farmhouse Margherita Pizza'));
      await tester.pumpAndSettle();

      // 3. Verify Food Details Screen
      expect(find.text('Farmhouse Margherita Pizza'), findsWidgets);
      expect(find.text('From: Mario Italian Bistro'), findsOneWidget);
      expect(find.text('Price: Rs. 299.00'), findsOneWidget);
      expect(find.byKey(const Key('proceedToCartButton')), findsOneWidget);

      // Tap Add & View Cart
      await tester.tap(find.byKey(const Key('proceedToCartButton')));
      await tester.pumpAndSettle();

      // 4. Verify Cart Screen
      expect(find.text('My Cart'), findsOneWidget);
      expect(find.byKey(const Key('cartItemCard')), findsOneWidget);
      expect(find.text('Item: Farmhouse Margherita Pizza'), findsOneWidget);
      expect(find.text('Restaurant: Mario Italian Bistro'), findsOneWidget);
      expect(find.text('Total Payable: Rs. 299.00'), findsOneWidget);

      // Verify Checkout Button
      expect(find.byKey(const Key('checkoutButton')), findsOneWidget);
    });
  });
}
