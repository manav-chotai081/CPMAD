import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:location_logger_app/models/location_log.dart';
import 'package:location_logger_app/services/location_logger_service.dart';
import 'package:location_logger_app/screens/location_logger_screen.dart';

void main() {
  test('LocationLog model instantiates properly', () {
    final now = DateTime.now();
    final log = LocationLog(id: '1', latitude: 23.0, longitude: 72.0, label: 'Hostel', timestamp: now);
    expect(log.label, 'Hostel');
    expect(log.latitude, 23.0);
    expect(log.longitude, 72.0);
  });

  testWidgets('LocationLoggerScreen displays logs and records new location with timestamp',
      (WidgetTester tester) async {
    final service = MockLocationLoggerService();

    await tester.pumpWidget(
      MaterialApp(
        home: LocationLoggerScreen(service: service),
      ),
    );

    await tester.pumpAndSettle();

    // Verify initial mock logs
    expect(find.text('Campus Library'), findsOneWidget);
    expect(find.text('Computer Lab 4'), findsOneWidget);

    // Enter new location label
    await tester.enterText(find.byKey(const Key('location_label_field')), 'Auditorium Hall');
    await tester.tap(find.byKey(const Key('record_location_button')));
    await tester.pumpAndSettle();

    // Verify new spot added to list
    expect(find.text('Auditorium Hall'), findsOneWidget);
  });
}
