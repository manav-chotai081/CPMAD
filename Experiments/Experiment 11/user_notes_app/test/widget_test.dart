import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_notes_app/models/user_note.dart';
import 'package:user_notes_app/services/notes_service.dart';
import 'package:user_notes_app/screens/notes_list_screen.dart';

void main() {
  test('UserNote model serializes to and from Map', () {
    final now = DateTime.now();
    final note = UserNote(id: '1', title: 'Plan', description: 'Study Flutter', createdAt: now);
    final map = note.toMap();
    expect(map['title'], 'Plan');
    expect(map['description'], 'Study Flutter');

    final parsed = UserNote.fromMap(map, '1');
    expect(parsed.id, '1');
    expect(parsed.title, 'Plan');
  });

  testWidgets('NotesListScreen displays notes and allows adding note', (WidgetTester tester) async {
    final service = MockNotesService();

    await tester.pumpWidget(
      MaterialApp(
        home: NotesListScreen(notesService: service),
      ),
    );

    await tester.pumpAndSettle();

    // Verify initial notes
    expect(find.text('CPMAD Study Notes'), findsOneWidget);
    expect(find.text('Lab Submission Checklist'), findsOneWidget);

    // Add note
    await tester.tap(find.byKey(const Key('add_note_fab')));
    await tester.pumpAndSettle();

    expect(find.text('New Personal Note'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('note_title_input')), 'Viva Questions');
    await tester.enterText(find.byKey(const Key('note_desc_input')), 'Review StreamBuilder vs FutureBuilder');
    await tester.tap(find.byKey(const Key('save_note_btn')));
    await tester.pumpAndSettle();

    // Verify added note is displayed in the list
    expect(find.text('Viva Questions'), findsOneWidget);
  });
}
