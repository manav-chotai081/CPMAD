import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/event.dart';

class CampusApiService {
  final http.Client _client;

  CampusApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Event>> fetchEvents() async {
    final target = Uri.parse('https://jsonplaceholder.typicode.com/posts?_limit=4');
    try {
      final res = await _client.get(target).timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final List<dynamic> raw = jsonDecode(res.body) as List<dynamic>;
        final categories = ['Tech', 'Sports', 'Cultural', 'Academic'];
        final venues = ['Hall A', 'Arena 1', 'Media Center', 'Auditorium'];

        return raw.asMap().entries.map((entry) {
          final index = entry.key;
          final map = entry.value as Map<String, dynamic>;
          final rawTitle = map['title'] as String? ?? 'Campus Activity';
          final title = rawTitle.length > 28 ? '${rawTitle.substring(0, 25)}...' : rawTitle;

          return Event(
            id: 'api_${map['id']}',
            title: title,
            description: map['body'] as String? ?? 'Interactive campus session for all departments.',
            location: venues[index % venues.length],
            eventDate: DateTime.now().add(Duration(days: index + 2)),
            category: categories[index % categories.length],
            isRsvp: false,
          );
        }).toList();
      } else {
        throw Exception('Server responded with HTTP code ${res.statusCode}');
      }
    } catch (err) {
      throw Exception('Failed to load events: $err');
    }
  }
}

