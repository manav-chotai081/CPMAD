import 'dart:async';
import '../models/event.dart';
import '../models/note.dart';

class CampusDataService {
  final List<Event> _defaultEvents = [
    Event(
      id: 'e1',
      title: 'Annual Tech Symposium 2026',
      description: 'AI, Mobile Computing, and Cloud Architecture keynote sessions.',
      location: 'Main Auditorium, Campus A',
      eventDate: DateTime(2026, 12, 10, 10, 0),
      category: 'Tech',
      isRsvp: false,
    ),
    Event(
      id: 'e2',
      title: 'Inter-College Sports Fest',
      description: 'Cricket, Football, Badminton and Table Tennis tournaments.',
      location: 'Sports Arena, Ground 2',
      eventDate: DateTime(2026, 12, 15, 8, 30),
      category: 'Sports',
      isRsvp: false,
    ),
    Event(
      id: 'e3',
      title: 'Acoustic Music Night',
      description: 'Live musical performances by university student bands.',
      location: 'Open Air Amphitheatre',
      eventDate: DateTime(2026, 12, 22, 18, 0),
      category: 'Cultural',
      isRsvp: true,
    ),
  ];

  final List<Note> _defaultNotes = [
    Note(
      id: 'n1',
      title: 'CPMAD Lab Exam Checklist',
      content: 'Review Flutter widget tests, StreamBuilder, and Firestore collections.',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      tag: 'Academic',
    ),
    Note(
      id: 'n2',
      title: 'Project Presentation Topics',
      content: 'CampusConnect architecture, Dart extension helpers, and multi-theming.',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      tag: 'Project',
    ),
  ];

  /// Simulates an asynchronous cloud/network fetch with delay using Future and async/await
  Future<List<Event>> fetchEventsAsync({int delayMilliseconds = 800}) async {
    await Future.delayed(Duration(milliseconds: delayMilliseconds));
    return List<Event>.from(_defaultEvents);
  }

  /// Simulates an asynchronous notes fetch
  Future<List<Note>> fetchNotesAsync({int delayMilliseconds = 800}) async {
    await Future.delayed(Duration(milliseconds: delayMilliseconds));
    return List<Note>.from(_defaultNotes);
  }
}

