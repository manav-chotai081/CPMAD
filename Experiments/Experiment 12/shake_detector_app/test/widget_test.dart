import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shake_detector_app/services/shake_service.dart';
import 'package:shake_detector_app/screens/shake_detector_screen.dart';

void main() {
  test('ShakeEvent holds acceleration data', () {
    final now = DateTime.now();
    final event = ShakeEvent(acceleration: 16.2, timestamp: now);
    expect(event.acceleration, 16.2);
    expect(event.timestamp, now);
  });

  testWidgets('ShakeDetectorScreen detects shake and updates UI counter', (WidgetTester tester) async {
    final service = MockShakeSensorService();

    await tester.pumpWidget(
      MaterialApp(
        home: ShakeDetectorScreen(service: service),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Total Shakes Detected:'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);

    // Simulate Shake
    await tester.tap(find.byKey(const Key('simulate_shake_button')));
    await tester.pumpAndSettle();

    // Verify shake counter incremented
    expect(find.text('1'), findsOneWidget);
    expect(find.textContaining('⚡ Device Shaken Detected! Count: 1'), findsOneWidget);
  });
}
