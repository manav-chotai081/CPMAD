import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:multilingual_calculator/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Multilingual Calculator Tests', () {
    testWidgets('Performs calculation and switches language dynamically', (WidgetTester tester) async {
      await tester.pumpWidget(const MultilingualCalculatorApp());
      await tester.pumpAndSettle();

      // Check title in English
      expect(find.text('Multilingual Calculator'), findsOneWidget);
      expect(find.text('Add (+)'), findsOneWidget);

      // Perform 50 + 25 = 75
      await tester.enterText(find.byKey(const Key('calcNum1Field')), '50');
      await tester.enterText(find.byKey(const Key('calcNum2Field')), '25');
      await tester.tap(find.byKey(const Key('btnAdd')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('calcResultCard')), findsOneWidget);
      expect(find.text('75.00'), findsOneWidget);

      // Switch language to Gujarati
      await tester.tap(find.byKey(const Key('calc_lang_gu')));
      await tester.pumpAndSettle();

      // Check Gujarati labels
      expect(find.text('બહુભાષી કેલ્ક્યુલેટર'), findsOneWidget);
      expect(find.text('સરવાળો (+)'), findsOneWidget);
      expect(find.text('ગણતરી પરિણામ:'), findsOneWidget);

      // Switch language to Hindi
      await tester.tap(find.byKey(const Key('calc_lang_hi')));
      await tester.pumpAndSettle();

      expect(find.text('बहुभाषी कैलकुलेटर'), findsOneWidget);
      expect(find.text('जोड़ (+)'), findsOneWidget);
      expect(find.text('गणना परिणाम:'), findsOneWidget);
    });
  });
}
