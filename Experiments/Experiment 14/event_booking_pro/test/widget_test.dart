import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:event_booking_pro/models/event_models.dart';
import 'package:event_booking_pro/state/event_booking_state.dart';
import 'package:event_booking_pro/main.dart';

void main() {
  test('EventItem and BookingRecord model serialization', () {
    final event = EventItem(
      id: 'e1',
      title: 'DevFest',
      category: 'Tech',
      location: 'Hall A',
      date: '10 Dec',
      ticketPrice: 150.0,
      description: 'DevFest 2026',
      totalSeats: 100,
      availableSeats: 50,
    );

    final map = event.toMap();
    expect(map['title'], 'DevFest');
    expect(map['ticketPrice'], 150.0);

    final parsed = EventItem.fromMap(map);
    expect(parsed.id, 'e1');
    expect(parsed.availableSeats, 50);
  });

  test('EventBookingState login, createBooking, and analytics calculation', () async {
    final state = EventBookingState();
    await state.login('test@college.edu', 'secret123');

    expect(state.isLoggedIn, isTrue);
    expect(state.currentUserEmail, 'test@college.edu');

    // Create a booking
    final booked = await state.createBooking(
      eventId: 'ev_1',
      userName: 'Alex',
      userEmail: 'alex@college.edu',
      ticketsCount: 2,
    );

    expect(booked, isTrue);
    expect(state.totalBookingsCount, 1);
    expect(state.totalTicketsSold, 2);
    expect(state.totalRevenue, 499.0 * 2);

    // Filter events
    final techEvents = state.filterEvents(category: 'Tech');
    expect(techEvents.length, 2);
  });

  testWidgets('Complete production flow: Login -> Browse Events -> Book Ticket -> View Ticket & Dashboard',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    SharedPreferences.setMockInitialValues({});
    final state = EventBookingState();

    await tester.pumpWidget(
      EventBookingProApp(state: state),
    );

    await tester.pumpAndSettle();

    // 1. Login Screen
    expect(find.text('EventPass Pro'), findsOneWidget);
    await tester.tap(find.byKey(const Key('sign_in_button')));
    await tester.pumpAndSettle();

    // 2. Main Navigation Hub - Event Catalog Screen
    expect(find.text('Featured Campus Events'), findsOneWidget);
    expect(find.text('Global Tech Summit 2026'), findsOneWidget);

    // Tap on first event to view Details
    await tester.tap(find.text('Global Tech Summit 2026'));
    await tester.pumpAndSettle();

    // 3. Event Details Screen
    expect(find.text('Event Details'), findsOneWidget);
    expect(find.text('About the Event'), findsOneWidget);
    await tester.tap(find.byKey(const Key('book_now_button')));
    await tester.pumpAndSettle();

    // 4. Booking Form Screen
    expect(find.text('Confirm Reservation'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('attendee_name_field')), 'Rohan Sharma');
    await tester.tap(find.byKey(const Key('terms_checkbox')));
    await tester.pumpAndSettle();

    // Submit booking
    await tester.tap(find.byKey(const Key('confirm_booking_submit_btn')));
    await tester.pumpAndSettle();

    // Confirmation dialog
    expect(find.text('Booking Confirmed!'), findsOneWidget);
    await tester.tap(find.byKey(const Key('booking_success_ok_button')));
    await tester.pumpAndSettle();

    // 5. Navigate to My Tickets Tab (index 1)
    await tester.tap(find.text('My Tickets'));
    await tester.pumpAndSettle();

    expect(find.text('My E-Tickets'), findsOneWidget);
    expect(find.text('Attendee: Rohan Sharma (student@campus.edu)'), findsOneWidget);
    expect(find.text('CONFIRMED'), findsOneWidget);

    // 6. Navigate to Dashboard Tab (index 2)
    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();

    expect(find.text('User Analytics & Dashboard'), findsOneWidget);
    expect(find.text('Total Bookings'), findsOneWidget);
    expect(find.text('1'), findsOneWidget); // 1 booking
  });
}
