import '../models/event.dart';
import '../models/note.dart';

extension DateFormatter on DateTime {
  String toFormattedString() {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final dayStr = day.toString().padLeft(2, '0');
    final monthStr = months[month - 1];
    final yearStr = year.toString();
    final hourStr = hour.toString().padLeft(2, '0');
    final minuteStr = minute.toString().padLeft(2, '0');

    return '$dayStr $monthStr $yearStr at $hourStr:$minuteStr';
  }

  String toShortDate() {
    return '${day.toString().padLeft(2, '0')}/${month.toString().padLeft(2, '0')}/$year';
  }
}

class SearchHelper {
  static List<Event> filterEvents(List<Event> events, String query, {String? category}) {
    final cleanQuery = query.trim().toLowerCase();
    return events.where((e) {
      final matchesQuery = cleanQuery.isEmpty ||
          e.title.toLowerCase().contains(cleanQuery) ||
          e.description.toLowerCase().contains(cleanQuery) ||
          e.location.toLowerCase().contains(cleanQuery);

      final matchesCategory = category == null ||
          category == 'All' ||
          e.category.toLowerCase() == category.toLowerCase();

      return matchesQuery && matchesCategory;
    }).toList();
  }

  static List<Note> filterNotes(List<Note> notes, String query) {
    final cleanQuery = query.trim().toLowerCase();
    if (cleanQuery.isEmpty) return notes;

    return notes.where((n) {
      return n.title.toLowerCase().contains(cleanQuery) ||
          n.content.toLowerCase().contains(cleanQuery) ||
          n.tag.toLowerCase().contains(cleanQuery);
    }).toList();
  }
}

