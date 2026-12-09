import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_app/main.dart';

void main() {
  group('Recipe App Tests', () {
    testWidgets('Renders Recipe App with SliverAppBar, Featured Recipe, Categories and Recipe List', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(const RecipeApp());
      await tester.pumpAndSettle();

      // Check header
      expect(find.text('Chef Recipe Book'), findsOneWidget);

      // Check featured banner
      expect(find.byKey(const Key('featuredRecipeCard')), findsOneWidget);
      expect(find.text('Creamy Garlic Butter Mushroom Risotto'), findsOneWidget);

      // Check categories
      expect(find.text('Breakfast'), findsWidgets);
      expect(find.text('Lunch'), findsWidgets);
      expect(find.text('Desserts'), findsWidgets);

      // Check recipes
      expect(find.text('Paneer Butter Masala'), findsOneWidget);
      expect(find.text('Classic Italian Pasta'), findsOneWidget);
    });
  });
}
