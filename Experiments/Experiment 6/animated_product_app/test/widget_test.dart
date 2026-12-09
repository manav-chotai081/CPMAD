import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:animated_product_app/main.dart';
import 'package:animated_product_app/screens/animated_product_details_screen.dart';

void main() {
  group('Animated Product App Tests', () {
    testWidgets('Renders catalogue, tests AnimatedContainer selection and navigation', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(const AnimatedProductApp());
      await tester.pumpAndSettle();

      // Check Catalogue title
      expect(find.text('Animated Product Catalogue'), findsOneWidget);
      expect(find.text('Gaming Laptop'), findsOneWidget);
      expect(find.text('Wireless Earbuds'), findsOneWidget);

      // Tap on 'Gaming Laptop' card (key: productCard_0) to trigger AnimatedContainer
      await tester.tap(find.byKey(const Key('productCard_0')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('selectedLabel')), findsOneWidget);
      expect(find.text('Selected • Tap forward to view'), findsOneWidget);

      // Tap arrow forward icon on first item to navigate with custom page transition
      await tester.tap(find.byKey(const Key('detailsButton_0')));
      await tester.pumpAndSettle();

      // Verify Details Screen rendered with Hero & animated details
      expect(find.byType(AnimatedProductDetailsScreen), findsOneWidget);
      expect(find.text('Gaming Laptop'), findsWidgets);
      expect(find.text('Rs. 65999.00'), findsOneWidget);
      expect(find.byKey(const Key('animatedFavButton')), findsOneWidget);

      // Tap Animated Favorite button
      await tester.tap(find.byKey(const Key('animatedFavButton')));
      await tester.pump();
      await tester.pumpAndSettle();

      // Verify favorite toggled to active red heart
      expect(find.byIcon(Icons.favorite), findsOneWidget);
    });
  });
}
