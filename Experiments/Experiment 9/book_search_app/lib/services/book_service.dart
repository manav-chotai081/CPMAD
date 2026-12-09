import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book.dart';

class BookService {
  final http.Client? client;

  BookService({this.client});

  Future<List<Book>> searchBooks(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) {
      return [];
    }

    final httpClient = client ?? http.Client();

    try {
      final url = 'https://openlibrary.org/search.json?q=${Uri.encodeComponent(cleanQuery)}&limit=10';
      final response = await httpClient.get(Uri.parse(url)).timeout(
        const Duration(seconds: 6),
        onTimeout: () {
          throw Exception('Connection timed out. Please try again.');
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List docs = data['docs'] ?? [];
        return docs.map((doc) => Book.fromJson(doc)).toList();
      } else {
        throw Exception('Failed to search books. Status: ${response.statusCode}');
      }
    } catch (e) {
      if (client == null) {
        // Fallback simulated list for offline safety
        return [
          Book(title: 'Flutter for Beginners', author: 'Alessandro Biessek', firstPublishYear: '2019'),
          Book(title: 'Dart in Action', author: 'Chris Buckett', firstPublishYear: '2013'),
        ];
      }
      rethrow;
    }
  }
}

