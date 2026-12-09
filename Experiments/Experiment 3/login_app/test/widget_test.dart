import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:login_app/main.dart';

void main() {
  group('Login App Widget Tests', () {
    testWidgets('Validation error for empty credentials', (WidgetTester tester) async {
      await tester.pumpWidget(const LoginApp());

      await tester.tap(find.byKey(const Key('loginButton')));
      await tester.pump();

      expect(find.text('Please enter your email'), findsOneWidget);
      expect(find.text('Please enter your password'), findsOneWidget);
    });

    testWidgets('Validation error for invalid email and short password', (WidgetTester tester) async {
      await tester.pumpWidget(const LoginApp());

      await tester.enterText(find.byKey(const Key('loginEmailField')), 'invalidemail');
      await tester.enterText(find.byKey(const Key('loginPasswordField')), '123');

      await tester.tap(find.byKey(const Key('loginButton')));
      await tester.pump();

      expect(find.text('Please enter a valid email'), findsOneWidget);
      expect(find.text('Password must be at least 6 characters'), findsOneWidget);
    });

    testWidgets('Valid login displays welcome screen and logout resets', (WidgetTester tester) async {
      await tester.pumpWidget(const LoginApp());

      await tester.enterText(find.byKey(const Key('loginEmailField')), 'student@uni.edu');
      await tester.enterText(find.byKey(const Key('loginPasswordField')), 'password123');

      await tester.tap(find.byKey(const Key('loginButton')));
      await tester.pump();

      expect(find.byKey(const Key('welcomeCard')), findsOneWidget);
      expect(find.text('Login Successful!'), findsOneWidget);
      expect(find.text('Welcome, student@uni.edu'), findsOneWidget);

      // Logout
      await tester.tap(find.byKey(const Key('logoutButton')));
      await tester.pump();

      expect(find.byKey(const Key('welcomeCard')), findsNothing);
      expect(find.byKey(const Key('loginButton')), findsOneWidget);
    });
  });
}
