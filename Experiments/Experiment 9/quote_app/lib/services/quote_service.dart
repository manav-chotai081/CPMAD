import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/quote.dart';

class QuoteService {
  final http.Client? client;

  QuoteService({this.client});

  Future<Quote> fetchRandomQuote({String category = 'all'}) async {
    // If a custom client is provided (such as in tests), use it
    final httpClient = client ?? http.Client();
    
    try {
      // Quotable API endpoint
      String url = 'https://api.quotable.io/random';
      if (category.isNotEmpty && category.toLowerCase() != 'all') {
        url += '?tags=${category.toLowerCase()}';
      }

      final response = await httpClient.get(Uri.parse(url)).timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          throw Exception('Connection timed out. Please try again.');
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return Quote.fromJson(data);
      } else {
        throw Exception('Failed to load quote. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      // If network fails (e.g. offline testing or API down), provide an educational fallback
      if (client == null) {
        // Return a fallback quote so app remains completely functional even offline
        return Quote(
          id: 'local_1',
          content: 'The only way to do great work is to love what you do.',
          author: 'Steve Jobs',
        );
      }
      rethrow;
    }
  }
}

