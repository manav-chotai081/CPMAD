import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:news_dashboard/main.dart';

void main() {
  group('News Dashboard Tests', () {
    testWidgets('Renders SliverAppBar, Featured Stack Card, Categories Grid, and Articles List', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(const NewsDashboardApp());
      await tester.pumpAndSettle();

      // 1. Verify SliverAppBar Title
      expect(find.text('News Dashboard'), findsOneWidget);

      // 2. Verify Featured Article Stack
      expect(find.byKey(const Key('featuredArticleCard')), findsOneWidget);
      expect(find.text('FEATURED'), findsOneWidget);
      expect(find.text('Global Summit 2026: Sustainable Future & Technology'), findsOneWidget);

      // 3. Verify Categories in SliverGrid
      expect(find.text('Tech'), findsWidgets);
      expect(find.text('Business'), findsWidgets);
      expect(find.text('Sports'), findsWidgets);
      expect(find.text('Science'), findsWidgets);

      // 4. Verify Articles in SliverList
      expect(find.text('Flutter 3.x Revolutionizes Cross-Platform Performance'), findsOneWidget);
      expect(find.text('Global Tech Giants Announce Breakthrough in AI & Quantum Computing'), findsOneWidget);
    });

    testWidgets('RefreshIndicator and CustomScrollView exist and render', (WidgetTester tester) async {
      await tester.pumpWidget(const NewsDashboardApp());
      await tester.pumpAndSettle();

      expect(find.byType(RefreshIndicator), findsOneWidget);
      expect(find.byType(CustomScrollView), findsOneWidget);
      expect(find.byType(SliverAppBar), findsOneWidget);
    });
  });
}
