import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:quote_app/models/quote.dart';
import 'package:quote_app/services/quote_service.dart';
import 'package:quote_app/screens/quote_screen.dart';

void main() {
  test('Quote model parses JSON correctly', () {
    final Map<String, dynamic> json = {
      '_id': '101',
      'content': 'Be the change you wish to see in the world.',
      'author': 'Mahatma Gandhi',
    };

    final quote = Quote.fromJson(json);
    expect(quote.id, '101');
    expect(quote.content, 'Be the change you wish to see in the world.');
    expect(quote.author, 'Mahatma Gandhi');
  });

  testWidgets('QuoteScreen displays loading indicator and then quote on success', (WidgetTester tester) async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          '_id': '123',
          'content': 'Knowledge is power.',
          'author': 'Francis Bacon',
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final mockService = QuoteService(client: mockClient);

    await tester.pumpWidget(
      MaterialApp(
        home: QuoteScreen(quoteService: mockService),
      ),
    );

    // Initial pump shows loading state
    expect(find.byKey(const Key('loading_indicator')), findsOneWidget);

    // Settle async future
    await tester.pumpAndSettle();

    // Verify quote card and text appear
    expect(find.byKey(const Key('quote_card')), findsOneWidget);
    expect(find.text('"Knowledge is power."'), findsOneWidget);
    expect(find.text('- Francis Bacon'), findsOneWidget);
  });

  testWidgets('QuoteScreen fetches new quote when button tapped', (WidgetTester tester) async {
    int callCount = 0;
    final mockClient = MockClient((request) async {
      callCount++;
      return http.Response(
        jsonEncode({
          '_id': '$callCount',
          'content': 'Quote #$callCount',
          'author': 'Author $callCount',
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final mockService = QuoteService(client: mockClient);

    await tester.pumpWidget(
      MaterialApp(
        home: QuoteScreen(quoteService: mockService),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('"Quote #1"'), findsOneWidget);

    // Tap fetch new quote button
    await tester.tap(find.byKey(const Key('new_quote_button')));
    await tester.pumpAndSettle();

    expect(find.text('"Quote #2"'), findsOneWidget);
    expect(find.text('- Author 2'), findsOneWidget);
  });
}
