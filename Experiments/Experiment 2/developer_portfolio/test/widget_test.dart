import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:developer_portfolio/main.dart';
import 'package:developer_portfolio/widgets/portfolio_widgets.dart';

void main() {
  group('Developer Portfolio Widget Tests', () {
    testWidgets('App renders AppBar, Profile Info, Skills, and Contacts', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(const DeveloperPortfolioApp());

      // 1. Verify AppBar
      expect(find.text('Developer Portfolio'), findsOneWidget);

      // 2. Verify Profile Information
      expect(find.text('Manav Chotai'), findsOneWidget);
      expect(find.text('Flutter & Mobile App Developer'), findsOneWidget);
      expect(find.text('B.Tech in Information & Communication Technology'), findsOneWidget);

      // 3. Verify Stats section
      expect(find.text('10+'), findsOneWidget);
      expect(find.text('Projects'), findsOneWidget);
      expect(find.text('5th Sem'), findsOneWidget);

      // 4. Verify About Me
      expect(find.text('About Me'), findsOneWidget);

      // 5. Verify Reusable Skill Widgets
      expect(find.byType(SkillItem), findsWidgets);
      expect(find.text('Flutter'), findsOneWidget);
      expect(find.text('Dart'), findsOneWidget);
      expect(find.text('Mobile UI/UX'), findsOneWidget);

      // 6. Verify Reusable Contact Widgets
      expect(find.byType(ContactItem), findsWidgets);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('manav.chotai@example.com'), findsOneWidget);
      expect(find.text('Phone'), findsOneWidget);
      expect(find.text('+91 98765 43210'), findsOneWidget);
    });

    testWidgets('SkillItem widget displays correct icon and name', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SkillItem(skillName: 'Dart', icon: Icons.code),
          ),
        ),
      );

      expect(find.text('Dart'), findsOneWidget);
      expect(find.byIcon(Icons.code), findsOneWidget);
    });

    testWidgets('ContactItem widget displays correct label and value', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ContactItem(
              icon: Icons.email,
              label: 'Test Label',
              value: 'test@example.com',
            ),
          ),
        ),
      );

      expect(find.text('Test Label'), findsOneWidget);
      expect(find.text('test@example.com'), findsOneWidget);
      expect(find.byIcon(Icons.email), findsOneWidget);
    });
  });
}
