import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:realtime_comments_app/models/comment_item.dart';
import 'package:realtime_comments_app/services/comments_service.dart';
import 'package:realtime_comments_app/screens/post_comments_screen.dart';

void main() {
  test('CommentItem model serializes correctly', () {
    final now = DateTime.now();
    final comment = CommentItem(
      id: 'c101',
      userName: 'Aarav',
      content: 'Great demonstration of real-time streams!',
      createdAt: now,
    );

    final map = comment.toMap();
    expect(map['userName'], 'Aarav');
    expect(map['content'], 'Great demonstration of real-time streams!');

    final parsed = CommentItem.fromMap(map, 'c101');
    expect(parsed.id, 'c101');
    expect(parsed.userName, 'Aarav');
  });

  testWidgets('PostCommentsScreen streams comments and allows posting new comments',
      (WidgetTester tester) async {
    final service = MockFirestoreCommentsService();

    await tester.pumpWidget(
      MaterialApp(
        home: PostCommentsScreen(commentsService: service),
      ),
    );

    await tester.pumpAndSettle();

    // Verify initial comments
    expect(find.text('This Flutter + Firebase architecture is awesome!'), findsOneWidget);
    expect(find.text('StreamBuilder makes real-time updates so simple to build.'), findsOneWidget);

    // Enter new comment
    await tester.enterText(find.byKey(const Key('comment_input_field')), 'Love the real-time UI!');
    await tester.tap(find.byKey(const Key('post_comment_button')));
    await tester.pumpAndSettle();

    // Verify newly added comment rendered in stream
    expect(find.text('Love the real-time UI!'), findsOneWidget);
  });
}
