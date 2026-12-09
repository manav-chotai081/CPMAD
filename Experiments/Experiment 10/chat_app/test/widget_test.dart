import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chat_app/models/chat_message.dart';
import 'package:chat_app/services/chat_service.dart';
import 'package:chat_app/screens/chat_screen.dart';

void main() {
  test('ChatMessage model serializes to and from Map', () {
    final now = DateTime.now();
    final msg = ChatMessage(
      id: '123',
      text: 'Test firestore message',
      sender: 'Alice',
      timestamp: now,
    );

    final map = msg.toMap();
    expect(map['text'], 'Test firestore message');
    expect(map['sender'], 'Alice');

    final parsed = ChatMessage.fromMap(map, '123');
    expect(parsed.id, '123');
    expect(parsed.text, 'Test firestore message');
    expect(parsed.sender, 'Alice');
  });

  testWidgets('ChatScreen displays streamed messages, sends new message, and edits message',
      (WidgetTester tester) async {
    final service = MockFirestoreChatService();

    await tester.pumpWidget(
      MaterialApp(
        home: ChatScreen(chatService: service),
      ),
    );

    await tester.pumpAndSettle();

    // Verify initial messages
    expect(find.text('Hello, welcome to the real-time chat app!'), findsOneWidget);
    expect(find.text('Good morning! Excited for Cloud Firestore.'), findsOneWidget);

    // Send a new message
    await tester.enterText(find.byKey(const Key('message_input_field')), 'Testing real-time update!');
    await tester.tap(find.byKey(const Key('send_button')));
    await tester.pumpAndSettle();

    expect(find.text('Testing real-time update!'), findsOneWidget);

    // Edit message msg_2 (sent by Student)
    expect(find.byKey(const Key('edit_msg_2')), findsOneWidget);
    await tester.tap(find.byKey(const Key('edit_msg_2')));
    await tester.pumpAndSettle();

    // Dialog appears
    expect(find.text('Edit Message'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('edit_message_field')), 'Updated message content!');
    await tester.tap(find.byKey(const Key('confirm_edit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Updated message content!'), findsOneWidget);
  });
}
