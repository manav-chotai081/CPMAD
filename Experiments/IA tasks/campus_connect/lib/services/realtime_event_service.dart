import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/event.dart';

class RealtimeEventService {
  static final RealtimeEventService _instance = RealtimeEventService._internal();
  factory RealtimeEventService() => _instance;

  RealtimeEventService._internal() {
    _streamController = StreamController<List<Event>>.broadcast();
    _initFirestoreListener();
  }

  late final StreamController<List<Event>> _streamController;
  List<Event> _cachedEvents = [];
  bool _offline = false;
  final List<Event> _offlineSyncQueue = [];
  StreamSubscription? _firestoreSub;

  Stream<List<Event>> get eventStream => _streamController.stream;
  List<Event> get currentEvents => List.unmodifiable(_cachedEvents);
  bool get isOffline => _offline;
  int get queueCount => _offlineSyncQueue.length;

  void _initFirestoreListener() {
    try {
      final collection = FirebaseFirestore.instance.collection('campus_events');
      _firestoreSub = collection.orderBy('eventDate').snapshots().listen(
        (snapshot) {
          if (snapshot.docs.isNotEmpty) {
            _cachedEvents = snapshot.docs.map((doc) {
              final data = doc.data();
              return Event(
                id: doc.id,
                title: data['title'] ?? 'Campus Event',
                description: data['description'] ?? '',
                location: data['location'] ?? 'Campus',
                eventDate: (data['eventDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
                category: data['category'] ?? 'Tech',
                isRsvp: data['isRsvp'] ?? false,
              );
            }).toList();
            _streamController.add(List.unmodifiable(_cachedEvents));
          } else {
            _seedDefaultIfEmpty();
          }
        },
        onError: (err) {
          debugPrint('Firestore real-time listener fallback: $err');
          _seedDefaultIfEmpty();
        },
      );
    } catch (e) {
      debugPrint('Firestore initialization notice: $e');
      _seedDefaultIfEmpty();
    }
  }

  void _seedDefaultIfEmpty() {
    if (_cachedEvents.isEmpty) {
      _cachedEvents = [
        Event(
          id: 'rt_1',
          title: 'Campus Hackathon 2026',
          description: '24-hour university coding competition with exciting prizes.',
          location: 'Computer Center Lab 2',
          eventDate: DateTime.now().add(const Duration(days: 3)),
          category: 'Tech',
          isRsvp: false,
        ),
        Event(
          id: 'rt_2',
          title: 'Spring Badminton Championship',
          description: 'Inter-department badminton tournament for singles and doubles.',
          location: 'Indoor Sports Hall',
          eventDate: DateTime.now().add(const Duration(days: 6)),
          category: 'Sports',
          isRsvp: true,
        ),
        Event(
          id: 'rt_3',
          title: 'Student Photography Exhibition',
          description: 'Showcasing campus memories and creative visual arts.',
          location: 'Central Library Gallery',
          eventDate: DateTime.now().add(const Duration(days: 10)),
          category: 'Cultural',
          isRsvp: false,
        ),
      ];
      _streamController.add(List.unmodifiable(_cachedEvents));
    }
  }

  void toggleNetwork(bool isOffline) {
    _offline = isOffline;
    if (!_offline && _offlineSyncQueue.isNotEmpty) {
      _syncPendingToFirestore();
    }
    try {
      if (_offline) {
        FirebaseFirestore.instance.disableNetwork();
      } else {
        FirebaseFirestore.instance.enableNetwork();
      }
    } catch (_) {}
    _streamController.add(List.unmodifiable(_cachedEvents));
  }

  Future<void> publishEvent(Event event) async {
    // 1. Optimistic UI update immediately
    _cachedEvents.insert(0, event);
    _streamController.add(List.unmodifiable(_cachedEvents));

    if (_offline) {
      _offlineSyncQueue.add(event);
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('campus_events').doc(event.id).set({
        'title': event.title,
        'description': event.description,
        'location': event.location,
        'eventDate': Timestamp.fromDate(event.eventDate),
        'category': event.category,
        'isRsvp': event.isRsvp,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Firestore write queued or local fallback: $e');
    }
  }

  Future<void> _syncPendingToFirestore() async {
    for (final ev in List<Event>.from(_offlineSyncQueue)) {
      try {
        await FirebaseFirestore.instance.collection('campus_events').doc(ev.id).set({
          'title': ev.title,
          'description': ev.description,
          'location': ev.location,
          'eventDate': Timestamp.fromDate(ev.eventDate),
          'category': ev.category,
          'isRsvp': ev.isRsvp,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (_) {}
    }
    _offlineSyncQueue.clear();
  }

  void toggleRsvp(String eventId) {
    final idx = _cachedEvents.indexWhere((item) => item.id == eventId);
    if (idx != -1) {
      final current = _cachedEvents[idx];
      final newRsvp = !current.isRsvp;
      _cachedEvents[idx] = current.copyWith(isRsvp: newRsvp);
      _streamController.add(List.unmodifiable(_cachedEvents));

      try {
        FirebaseFirestore.instance
            .collection('campus_events')
            .doc(eventId)
            .update({'isRsvp': newRsvp});
      } catch (_) {}
    }
  }

  void dispose() {
    _firestoreSub?.cancel();
    _streamController.close();
  }
}
