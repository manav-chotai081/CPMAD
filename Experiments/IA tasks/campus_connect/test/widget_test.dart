import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campus_connect/models/note.dart';
import 'package:campus_connect/state/campus_app_state.dart';
import 'package:campus_connect/screens/settings_screen.dart';
import 'package:campus_connect/widgets/empty_state_widget.dart';

void main() {
  test('CampusAppState Clear Data functionality', () async {
    final state = CampusAppState();

    state.saveNote(
      Note(
        id: 'n_temp',
        title: 'Temp Note',
        content: 'Testing clear all data',
        createdAt: DateTime.now(),
        tag: 'Study',
      ),
    );
    expect(state.notes.any((n) => n.id == 'n_temp'), isTrue);

    await state.clearAllData();
    expect(state.notes.isEmpty, isTrue);
    expect(state.rsvpEvents.isEmpty, isTrue);
  });

  testWidgets('Task 5: SettingsScreen profile and clear data display',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final state = CampusAppState();

    await tester.pumpWidget(
      MaterialApp(
        home: SettingsScreen(
          state: state,
          onToggleTheme: () {},
          isDarkMode: false,
        ),
      ),
    );

    expect(find.text('Profile & Settings'), findsOneWidget);
    expect(find.text('Manav Chotai'), findsOneWidget);
    expect(find.text('Enrollment: 92400133081'), findsOneWidget);
    expect(find.byKey(const Key('clear_data_btn')), findsOneWidget);
  });

  testWidgets('Task 5: EmptyStateWidget renders correctly',
      (WidgetTester tester) async {
    bool tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyStateWidget(
            icon: Icons.note_alt_outlined,
            title: 'No notes saved yet',
            message: 'Write your first note to get started.',
            actionLabel: 'Create Note',
            onAction: () {
              tapped = true;
            },
          ),
        ),
      ),
    );

    expect(find.text('No notes saved yet'), findsOneWidget);
    expect(find.text('Create Note'), findsOneWidget);

    await tester.tap(find.text('Create Note'));
    expect(tapped, isTrue);
  });
}
