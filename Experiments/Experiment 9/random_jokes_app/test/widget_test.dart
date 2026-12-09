import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:random_jokes_app/models/joke.dart';
import 'package:random_jokes_app/services/joke_service.dart';
import 'package:random_jokes_app/screens/joke_screen.dart';

void main() {
  test('Joke model parses JSON properly', () {
    final Map<String, dynamic> json = {
      'id': 10,
      'type': 'general',
      'setup': 'What do you call a fake noodle?',
      'punchline': 'An impasta!',
    };

    final joke = Joke.fromJson(json);
    expect(joke.id, 10);
    expect(joke.type, 'general');
    expect(joke.setup, 'What do you call a fake noodle?');
    expect(joke.punchline, 'An impasta!');
  });

  testWidgets('JokeScreen displays joke and reveals punchline', (WidgetTester tester) async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'id': 42,
          'type': 'programming',
          'setup': 'Why do Java developers wear glasses?',
          'punchline': 'Because they don\'t C#!',
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final mockService = JokeService(client: mockClient);

    await tester.pumpWidget(
      MaterialApp(
        home: JokeScreen(jokeService: mockService),
      ),
    );

    // Initial pump shows loading
    expect(find.byKey(const Key('loading_indicator')), findsOneWidget);

    await tester.pumpAndSettle();

    // Verify joke setup is visible
    expect(find.byKey(const Key('joke_card')), findsOneWidget);
    expect(find.text('Why do Java developers wear glasses?'), findsOneWidget);
    expect(find.byKey(const Key('reveal_punchline_button')), findsOneWidget);

    // Tap reveal button
    await tester.tap(find.byKey(const Key('reveal_punchline_button')));
    await tester.pumpAndSettle();

    // Verify punchline is now visible
    expect(find.text('Because they don\'t C#!'), findsOneWidget);
  });
}
