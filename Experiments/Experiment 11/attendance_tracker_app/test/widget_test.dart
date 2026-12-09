import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:attendance_tracker_app/models/student_attendance.dart';
import 'package:attendance_tracker_app/services/attendance_service.dart';
import 'package:attendance_tracker_app/screens/attendance_screen.dart';

void main() {
  test('StudentAttendance model serializes correctly', () {
    final item = StudentAttendance(id: 'att_1', studentName: 'Rohan', rollNo: '101', isPresent: true);
    final map = item.toMap();
    expect(map['studentName'], 'Rohan');
    expect(map['isPresent'], true);

    final parsed = StudentAttendance.fromMap(map, 'att_1');
    expect(parsed.id, 'att_1');
    expect(parsed.rollNo, '101');
  });

  testWidgets('AttendanceScreen renders stream and toggles presence', (WidgetTester tester) async {
    final service = MockAttendanceService();

    await tester.pumpWidget(
      MaterialApp(
        home: AttendanceScreen(service: service),
      ),
    );

    await tester.pumpAndSettle();

    // Verify initial counts: 3 present, 1 absent (Total: 4)
    expect(find.text('Present: 3 / 4'), findsOneWidget);
    expect(find.text('Aarav Patel'), findsOneWidget);

    // Tap All Present button
    await tester.tap(find.byKey(const Key('mark_all_present_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Present: 4 / 4'), findsOneWidget);

    // Tap switch for Aarav to toggle absent
    await tester.tap(find.byKey(const Key('switch_a1')));
    await tester.pumpAndSettle();

    expect(find.text('Present: 3 / 4'), findsOneWidget);
  });
}
