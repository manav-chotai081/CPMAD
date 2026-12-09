import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_management_app/models/user_and_student.dart';
import 'package:student_management_app/services/auth_and_db_service.dart';
import 'package:student_management_app/main.dart';

void main() {
  test('StudentRecord and AppUser serialize correctly', () {
    final user = AppUser(uid: 'u1', email: 'test@school.edu', role: 'Teacher');
    final map = user.toMap();
    expect(map['email'], 'test@school.edu');
    expect(map['role'], 'Teacher');

    final student = StudentRecord(id: 's1', rollNo: 'CS01', name: 'Alice', course: 'CS', cgpa: 9.0);
    final sMap = student.toMap();
    expect(sMap['name'], 'Alice');
    expect(sMap['cgpa'], 9.0);
  });

  testWidgets('Authentication flow: Login, view student list, search, and logout',
      (WidgetTester tester) async {
    final authService = MockAuthService();
    final dbService = MockStudentDatabaseService();

    await tester.pumpWidget(
      StudentManagementApp(
        authService: authService,
        dbService: dbService,
      ),
    );

    await tester.pumpAndSettle();

    // 1. Should be at Login Screen initially
    expect(find.text('Student Management Portal'), findsOneWidget);
    expect(find.byKey(const Key('email_field')), findsOneWidget);

    // 2. Perform Login
    await tester.enterText(find.byKey(const Key('email_field')), 'prof.sharma@college.edu');
    await tester.enterText(find.byKey(const Key('password_field')), 'secret123');
    await tester.tap(find.byKey(const Key('auth_submit_button')));
    await tester.pumpAndSettle();

    // 3. User should now be on Student List Screen
    expect(find.text('Logged in as: prof.sharma@college.edu'), findsOneWidget);
    expect(find.text('John Doe'), findsOneWidget);
    expect(find.text('Alice Smith'), findsOneWidget);

    // 4. Test Search filter
    await tester.enterText(find.byKey(const Key('search_student_field')), 'Alice');
    await tester.pumpAndSettle();
    expect(find.text('Alice Smith'), findsOneWidget);
    expect(find.text('John Doe'), findsNothing);

    // Clear search
    await tester.enterText(find.byKey(const Key('search_student_field')), '');
    await tester.pumpAndSettle();

    // 5. Test Logout
    await tester.tap(find.byKey(const Key('logout_button')));
    await tester.pumpAndSettle();

    // Verify back to Auth screen
    expect(find.text('Student Management Portal'), findsOneWidget);
  });
}
