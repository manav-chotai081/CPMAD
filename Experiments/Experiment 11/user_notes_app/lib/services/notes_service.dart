import 'dart:async';
import '../models/user_note.dart';

abstract class NotesService {
  Stream<List<UserNote>> getNotesStream();
  Future<void> addNote(String title, String description);
  Future<void> updateNote(String id, String title, String description);
  Future<void> deleteNote(String id);
}

class MockNotesService implements NotesService {
  final List<UserNote> _notes = [
    UserNote(
      id: 'n1',
      title: 'CPMAD Study Notes',
      description: 'Prepare Firebase Auth, Firestore streams, and State Management concepts.',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    UserNote(
      id: 'n2',
      title: 'Lab Submission Checklist',
      description: 'Format tests and separate screens into lib/screens/.',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
  ];

  final StreamController<List<UserNote>> _controller =
      StreamController<List<UserNote>>.broadcast();

  void _emit() {
    _controller.add(List<UserNote>.from(_notes));
  }

  @override
  Stream<List<UserNote>> getNotesStream() async* {
    yield List<UserNote>.from(_notes);
    yield* _controller.stream;
  }

  @override
  Future<void> addNote(String title, String description) async {
    final note = UserNote(
      id: 'n_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      description: description,
      createdAt: DateTime.now(),
    );
    _notes.insert(0, note);
    _emit();
  }

  @override
  Future<void> updateNote(String id, String title, String description) async {
    final index = _notes.indexWhere((n) => n.id == id);
    if (index != -1) {
      final old = _notes[index];
      _notes[index] = UserNote(
        id: old.id,
        title: title,
        description: description,
        createdAt: old.createdAt,
      );
      _emit();
    }
  }

  @override
  Future<void> deleteNote(String id) async {
    _notes.removeWhere((n) => n.id == id);
    _emit();
  }
}

