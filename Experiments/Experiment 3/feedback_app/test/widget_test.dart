import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:feedback_app/main.dart';

void main() {
  group('Feedback App Widget Tests', () {
    testWidgets('Validation error when comments are empty', (WidgetTester tester) async {
      await tester.pumpWidget(const FeedbackApp());

      await tester.tap(find.byKey(const Key('submitFeedbackButton')));
      await tester.pump();

      expect(find.text('Please enter comments'), findsOneWidget);
    });

    testWidgets('Entering valid comments submits feedback and shows summary card', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(const FeedbackApp());

      await tester.enterText(find.byKey(const Key('commentsField')), 'The mobile development course is excellent!');
      await tester.tap(find.byKey(const Key('submitFeedbackButton')));
      await tester.pump();

      expect(find.byKey(const Key('feedbackCard')), findsOneWidget);
      expect(find.text('FEEDBACK SUBMITTED'), findsOneWidget);
      expect(find.text('Rating: 4 / 5'), findsOneWidget);
      expect(find.text('Category: Teaching'), findsOneWidget);
      expect(find.text('Recommended: Yes'), findsOneWidget);
      expect(find.text('Comments: The mobile development course is excellent!'), findsOneWidget);

      // Reset
      await tester.tap(find.byKey(const Key('resetFeedbackButton')));
      await tester.pump();

      expect(find.byKey(const Key('feedbackCard')), findsNothing);
    });
  });
}
