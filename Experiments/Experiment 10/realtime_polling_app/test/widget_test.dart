import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:realtime_polling_app/models/poll_option.dart';
import 'package:realtime_polling_app/services/polling_service.dart';
import 'package:realtime_polling_app/screens/polling_screen.dart';

void main() {
  test('PollOption model serializes to and from Map', () {
    final option = PollOption(id: 'opt_1', title: 'Flutter', votes: 15);
    final map = option.toMap();
    expect(map['title'], 'Flutter');
    expect(map['votes'], 15);

    final parsed = PollOption.fromMap(map, 'opt_1');
    expect(parsed.id, 'opt_1');
    expect(parsed.title, 'Flutter');
    expect(parsed.votes, 15);
  });

  testWidgets('PollingScreen displays options, streams updates, and increments vote count',
      (WidgetTester tester) async {
    final service = MockFirestorePollingService();

    await tester.pumpWidget(
      MaterialApp(
        home: PollingScreen(pollingService: service),
      ),
    );

    await tester.pumpAndSettle();

    // Verify initial options exist
    expect(find.text('Flutter / Dart'), findsOneWidget);
    expect(find.text('React Native'), findsOneWidget);
    expect(find.text('Total Real-Time Votes:'), findsOneWidget);
    expect(find.text('31 votes'), findsOneWidget); // 12 + 8 + 5 + 6 = 31

    // Tap vote on Flutter / Dart
    await tester.tap(find.byKey(const Key('vote_button_opt_1')));
    await tester.pumpAndSettle();

    // Vote count should now be 32, and button text changes to 'Voted'
    expect(find.text('32 votes'), findsOneWidget);
    expect(find.text('13 votes'), findsOneWidget);
    expect(find.text('Voted'), findsOneWidget);
  });
}
