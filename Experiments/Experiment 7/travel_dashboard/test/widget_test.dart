import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_dashboard/main.dart';

void main() {
  group('Travel Dashboard Tests', () {
    testWidgets('Renders Travel SliverAppBar, Featured Destination and Packages', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(const TravelDashboardApp());
      await tester.pumpAndSettle();

      // Check header
      expect(find.text('Explore Destinations'), findsOneWidget);

      // Check featured banner
      expect(find.byKey(const Key('featuredTravelCard')), findsOneWidget);
      expect(find.text('Leh-Ladakh Scenic Expedition'), findsOneWidget);

      // Check categories
      expect(find.text('Mountains'), findsWidgets);
      expect(find.text('Beaches'), findsWidgets);

      // Check packages
      expect(find.text('Manali, Himachal Pradesh'), findsOneWidget);
      expect(find.text('Goa Coastal Paradise'), findsOneWidget);
    });
  });
}
