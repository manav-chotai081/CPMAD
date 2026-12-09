import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:book_search_app/models/book.dart';
import 'package:book_search_app/services/book_service.dart';
import 'package:book_search_app/screens/book_search_screen.dart';

void main() {
  test('Book model parses JSON properly', () {
    final Map<String, dynamic> json = {
      'title': 'Clean Architecture',
      'author_name': ['Robert C. Martin'],
      'first_publish_year': 2017,
    };

    final book = Book.fromJson(json);
    expect(book.title, 'Clean Architecture');
    expect(book.author, 'Robert C. Martin');
    expect(book.firstPublishYear, '2017');
  });

  testWidgets('BookSearchScreen performs search and renders list', (WidgetTester tester) async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'docs': [
            {
              'title': 'The Pragmatic Programmer',
              'author_name': ['Andy Hunt', 'Dave Thomas'],
              'first_publish_year': 1999,
            },
            {
              'title': 'Refactoring',
              'author_name': ['Martin Fowler'],
              'first_publish_year': 1999,
            }
          ]
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final mockService = BookService(client: mockClient);

    await tester.pumpWidget(
      MaterialApp(
        home: BookSearchScreen(bookService: mockService),
      ),
    );

    expect(find.text('Type a book name or author to start searching.'), findsOneWidget);

    // Enter query
    await tester.enterText(find.byKey(const Key('search_input_field')), 'programming');
    // Tap search
    await tester.tap(find.byKey(const Key('search_button')));
    await tester.pumpAndSettle();

    // Verify results
    expect(find.byKey(const Key('books_list_view')), findsOneWidget);
    expect(find.text('The Pragmatic Programmer'), findsOneWidget);
    expect(find.text('Author: Andy Hunt'), findsOneWidget);
    expect(find.text('Refactoring'), findsOneWidget);
  });

  testWidgets('BookSearchScreen shows empty message when no books match', (WidgetTester tester) async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({'docs': []}),
        200,
        headers: {'content-type': 'application/json'},
      );
    });

    final mockService = BookService(client: mockClient);

    await tester.pumpWidget(
      MaterialApp(
        home: BookSearchScreen(bookService: mockService),
      ),
    );

    await tester.enterText(find.byKey(const Key('search_input_field')), 'nonexistentqueryxyz');
    await tester.tap(find.byKey(const Key('search_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('empty_results')), findsOneWidget);
    expect(find.text('No books found matching your query.'), findsOneWidget);
  });
}
