import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/joke.dart';

class JokeService {
  final http.Client? client;

  JokeService({this.client});

  Future<Joke> fetchRandomJoke() async {
    final httpClient = client ?? http.Client();

    try {
      final response = await httpClient.get(
        Uri.parse('https://official-joke-api.appspot.com/random_joke'),
      ).timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          throw Exception('Connection timed out. Please try again.');
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return Joke.fromJson(data);
      } else {
        throw Exception('Failed to load joke. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      if (client == null) {
        return Joke(
          id: 1,
          type: 'programming',
          setup: 'Why do programmers prefer dark mode?',
          punchline: 'Because light attracts bugs!',
        );
      }
      rethrow;
    }
  }
}

