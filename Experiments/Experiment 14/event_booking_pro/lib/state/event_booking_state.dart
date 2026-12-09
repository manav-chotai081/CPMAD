import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/event_models.dart';

class EventBookingState extends ChangeNotifier {
  final SharedPreferences? _prefs;

  List<EventItem> _events = [];
  final List<BookingRecord> _bookings = [];
  String? _currentUserEmail;
  bool _isLoading = false;
  String? _errorMessage;

  EventBookingState({SharedPreferences? prefs}) : _prefs = prefs {
    _initDefaultData();
  }

  List<EventItem> get events => List.unmodifiable(_events);
  List<BookingRecord> get bookings => List.unmodifiable(_bookings);
  String? get currentUserEmail => _currentUserEmail;
  bool get isLoggedIn => _currentUserEmail != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Analytics & Dashboard Statistics
  int get totalBookingsCount => _bookings.length;
  double get totalRevenue => _bookings.fold(0.0, (sum, b) => sum + b.totalAmount);
  int get totalTicketsSold => _bookings.fold(0, (sum, b) => sum + b.ticketsCount);

  void _initDefaultData() {
    _events = [
      EventItem(
        id: 'ev_1',
        title: 'Global Tech Summit 2026',
        category: 'Tech',
        location: 'Silicon Convention Center, Bengaluru',
        date: '15 Dec 2026',
        ticketPrice: 499.0,
        description: 'Keynotes on Flutter 3.5, On-device AI, and Cloud Architecture.',
        totalSeats: 150,
        availableSeats: 48,
      ),
      EventItem(
        id: 'ev_2',
        title: 'Echoes of Symphony: Live Concert',
        category: 'Music',
        location: 'Grand Amphitheatre, Mumbai',
        date: '20 Dec 2026',
        ticketPrice: 799.0,
        description: 'An acoustic night featuring classical fusion masters.',
        totalSeats: 200,
        availableSeats: 82,
      ),
      EventItem(
        id: 'ev_3',
        title: 'National Inter-College Hackathon',
        category: 'Tech',
        location: 'ICT Innovation Hub, Ahmedabad',
        date: '28 Dec 2026',
        ticketPrice: 199.0,
        description: '36-hour hackathon solving real-world mobility challenges.',
        totalSeats: 100,
        availableSeats: 15,
      ),
      EventItem(
        id: 'ev_4',
        title: 'City Marathon & Fitness Gala',
        category: 'Sports',
        location: 'Riverfront Park, Ahmedabad',
        date: '05 Jan 2027',
        ticketPrice: 250.0,
        description: '10K and 21K half-marathon with commemorative medals.',
        totalSeats: 300,
        availableSeats: 160,
      ),
    ];
    _loadFromLocalPersistence();
  }

  Future<void> login(String email, String password) async {
    if (email.isEmpty || !email.contains('@')) {
      throw Exception('Please provide a valid email address.');
    }
    if (password.length < 6) {
      throw Exception('Password must be at least 6 characters.');
    }

    _currentUserEmail = email;
    if (_prefs != null) {
      await _prefs.setString('saved_user_email', email);
    }
    notifyListeners();
  }

  Future<void> logout() async {
    _currentUserEmail = null;
    if (_prefs != null) {
      await _prefs.remove('saved_user_email');
    }
    notifyListeners();
  }

  Future<bool> createBooking({
    required String eventId,
    required String userName,
    required String userEmail,
    required int ticketsCount,
  }) async {
    final eventIndex = _events.indexWhere((e) => e.id == eventId);
    if (eventIndex == -1) return false;

    final event = _events[eventIndex];
    if (event.availableSeats < ticketsCount) {
      throw Exception('Only ${event.availableSeats} seats remaining.');
    }

    // Deduct seats
    event.availableSeats -= ticketsCount;

    final booking = BookingRecord(
      bookingId: 'BK-${DateTime.now().millisecondsSinceEpoch}',
      eventId: event.id,
      eventTitle: event.title,
      userName: userName,
      userEmail: userEmail,
      ticketsCount: ticketsCount,
      totalAmount: event.ticketPrice * ticketsCount,
      bookedAt: DateTime.now(),
    );

    _bookings.insert(0, booking);
    await _saveToLocalPersistence();
    notifyListeners();
    return true;
  }

  Future<void> cancelBooking(String bookingId) async {
    final idx = _bookings.indexWhere((b) => b.bookingId == bookingId);
    if (idx != -1) {
      final b = _bookings[idx];
      // Restore seats
      final evIdx = _events.indexWhere((e) => e.id == b.eventId);
      if (evIdx != -1) {
        _events[evIdx].availableSeats += b.ticketsCount;
      }
      _bookings.removeAt(idx);
      await _saveToLocalPersistence();
      notifyListeners();
    }
  }

  Future<void> _saveToLocalPersistence() async {
    if (_prefs == null) return;
    final listJson = _bookings.map((b) => jsonEncode(b.toMap())).toList();
    await _prefs.setStringList('cached_bookings', listJson);
  }

  void _loadFromLocalPersistence() {
    if (_prefs == null) return;
    final savedEmail = _prefs.getString('saved_user_email');
    if (savedEmail != null && savedEmail.isNotEmpty) {
      _currentUserEmail = savedEmail;
    }

    final cachedList = _prefs.getStringList('cached_bookings');
    if (cachedList != null) {
      _bookings.clear();
      for (final item in cachedList) {
        try {
          final Map<String, dynamic> map = jsonDecode(item);
          _bookings.add(BookingRecord.fromMap(map));
        } catch (_) {}
      }
    }
  }

  // Multi-condition filtering (Category + Search query + Max budget)
  List<EventItem> filterEvents({
    String query = '',
    String category = 'All',
    double? maxPrice,
  }) {
    return _events.where((e) {
      final matchesQuery = query.isEmpty ||
          e.title.toLowerCase().contains(query.toLowerCase()) ||
          e.location.toLowerCase().contains(query.toLowerCase());
      final matchesCat = category == 'All' || e.category.toLowerCase() == category.toLowerCase();
      final matchesPrice = maxPrice == null || e.ticketPrice <= maxPrice;
      return matchesQuery && matchesCat && matchesPrice;
    }).toList();
  }
}

