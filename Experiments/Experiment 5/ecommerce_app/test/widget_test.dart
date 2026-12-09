import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ecommerce_app/main.dart';
import 'package:ecommerce_app/models/product.dart';

void main() {
  group('E-Commerce Multi-Screen App Tests', () {
    testWidgets('Home renders with BottomNavigationBar and Drawer navigation', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(const ECommerceApp());

      // 1. Verify Home Screen title & Welcome banner
      expect(find.text('Shopping App'), findsOneWidget);
      expect(find.text('Welcome to E-Shop!'), findsOneWidget);

      // 2. Verify BottomNavigationBar exists
      expect(find.byKey(const Key('bottomNavBar')), findsOneWidget);

      // 3. Switch to Products tab via BottomNavigationBar
      await tester.tap(find.text('Products'));
      await tester.pumpAndSettle();

      // Check App bar title of Product Catalog
      expect(find.text('Product Catalog'), findsOneWidget);

      // Verify Electronics products listed
      expect(find.text('Wireless Headphones'), findsOneWidget);
      expect(find.text('Smart Watch'), findsOneWidget);

      // 4. Switch to Profile tab
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();

      expect(find.text('My Profile'), findsOneWidget);
      expect(find.text('Manav Chotai'), findsOneWidget);
      expect(find.text('My Orders'), findsOneWidget);
    });

    testWidgets('Tapping product navigates to Product Details via named route and arguments', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(const ECommerceApp());

      // Go to Products
      await tester.tap(find.text('Products'));
      await tester.pumpAndSettle();

      // Tap 'Wireless Headphones'
      await tester.tap(find.text('Wireless Headphones'));
      await tester.pumpAndSettle();

      // Verify Product Details Screen
      expect(find.text('Wireless Headphones'), findsWidgets);
      expect(find.text('Rs. 2499.00'), findsOneWidget);
      expect(find.text('High-quality sound with deep bass and 20 hours battery life.'), findsOneWidget);
      expect(find.byKey(const Key('addToCartButton')), findsOneWidget);

      // Favorite toggle gesture
      await tester.tap(find.byKey(const Key('favoriteButton')));
      await tester.pumpAndSettle();
      expect(find.text('Added to favorites!'), findsOneWidget);
    });
  });
}
