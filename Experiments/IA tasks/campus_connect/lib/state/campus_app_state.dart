import 'package:flutter/foundation.dart';
import '../models/event.dart';
import '../models/note.dart';
import '../services/campus_api_service.dart';
import '../services/campus_data_service.dart';
import '../services/local_storage_service.dart';
import '../services/realtime_event_service.dart';

class CampusAppState extends ChangeNotifier {
  final CampusDataService _service;
  final LocalStorageService _storageService;
  final CampusApiService _apiService;
  final RealtimeEventService _realtimeService;

  List<Event> _events = [];
  List<Event> _apiEvents = [];
  List<Note> _notes = [];
  bool _isLoading = false;
  bool _isApiLoading = false;
  String? _apiError;

  CampusAppState({
    CampusDataService? service,
    LocalStorageService? storageService,
    CampusApiService? apiService,
    RealtimeEventService? realtimeService,
  })  : _service = service ?? CampusDataService(),
        _storageService = storageService ?? LocalStorageService(),
        _apiService = apiService ?? CampusApiService(),
        _realtimeService = realtimeService ?? RealtimeEventService() {
    _initDefaultData();
    initLocalStorage();
    fetchApiEvents();
  }

  void _initDefaultData() {
    _events = [
      Event(
        id: 'e1',
        title: 'Annual Tech Symposium 2026',
        description: 'AI, Mobile Computing, and Cloud Architecture keynote sessions.',
        location: 'Main Auditorium, Campus A',
        eventDate: DateTime(2026, 12, 10, 10, 0),
        category: 'Tech',
        isRsvp: false,
      ),
      Event(
        id: 'e2',
        title: 'Inter-College Sports Fest',
        description: 'Cricket, Football, Badminton and Table Tennis tournaments.',
        location: 'Sports Arena, Ground 2',
        eventDate: DateTime(2026, 12, 15, 8, 30),
        category: 'Sports',
        isRsvp: false,
      ),
      Event(
        id: 'e3',
        title: 'Acoustic Music Night',
        description: 'Live musical performances by university student bands.',
        location: 'Open Air Amphitheatre',
        eventDate: DateTime(2026, 12, 22, 18, 0),
        category: 'Cultural',
        isRsvp: true,
      ),
    ];

    _notes = [
      Note(
        id: 'n1',
        title: 'CPMAD Lab Exam Checklist',
        content: 'Review Flutter widget tests, StreamBuilder, and Firestore collections.',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        tag: 'Academic',
      ),
      Note(
        id: 'n2',
        title: 'Project Presentation Topics',
        content: 'CampusConnect architecture, Dart extension helpers, and multi-theming.',
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
        tag: 'Project',
      ),
    ];
  }

  List<Event> get allKnownEvents {
    final Map<String, Event> map = {};
    for (final e in _events) {
      map[e.id] = e;
    }
    for (final e in _realtimeService.currentEvents) {
      map[e.id] = e;
    }
    for (final e in _apiEvents) {
      map[e.id] = e;
    }
    return map.values.toList();
  }

  List<Event> get events => List.unmodifiable(_events);
  List<Event> get apiEvents => List.unmodifiable(_apiEvents);
  List<Event> get rsvpEvents => List.unmodifiable(allKnownEvents.where((e) => e.isRsvp));
  List<Note> get notes => List.unmodifiable(_notes);
  bool get isLoading => _isLoading;
  bool get isApiLoading => _isApiLoading;
  String? get apiError => _apiError;

  RealtimeEventService get realtimeService => _realtimeService;

  Future<void> fetchApiEvents() async {
    _isApiLoading = true;
    _apiError = null;
    notifyListeners();

    try {
      _apiEvents = await _apiService.fetchEvents();
      // Re-apply saved RSVPs from storage
      final rsvpIds = await _storageService.loadRsvpIds();
      if (rsvpIds.isNotEmpty) {
        _apiEvents = _apiEvents.map((e) {
          return e.copyWith(isRsvp: rsvpIds.contains(e.id));
        }).toList();
      }
      _isApiLoading = false;
      notifyListeners();
    } catch (e) {
      _isApiLoading = false;
      _apiError = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  Future<void> initLocalStorage() async {
    try {
      final rsvpIds = await _storageService.loadRsvpIds();
      if (rsvpIds.isNotEmpty) {
        _events = _events.map((e) {
          if (rsvpIds.contains(e.id)) {
            return e.copyWith(isRsvp: true);
          }
          return e;
        }).toList();
      }

      final loadedNotes = await _storageService.loadNotesFromJson();
      if (loadedNotes.isNotEmpty) {
        _notes = loadedNotes;
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Local storage init error: $e');
    }
  }

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    _events = await _service.fetchEventsAsync(delayMilliseconds: 100);
    _notes = await _service.fetchNotesAsync(delayMilliseconds: 100);

    final rsvpIds = await _storageService.loadRsvpIds();
    if (rsvpIds.isNotEmpty) {
      _events = _events.map((e) {
        return e.copyWith(isRsvp: rsvpIds.contains(e.id));
      }).toList();
    }

    _isLoading = false;
    notifyListeners();
  }

  void addEvent(Event event) {
    _events.insert(0, event);
    notifyListeners();
    // Also push to Real-time Firestore stream
    _realtimeService.publishEvent(event);
  }

  void toggleRsvp(String eventId) {
    bool found = false;

    // 1. Check local events
    final index = _events.indexWhere((e) => e.id == eventId);
    if (index != -1) {
      final current = _events[index];
      _events[index] = current.copyWith(isRsvp: !current.isRsvp);
      found = true;
    }

    // 2. Check public API events
    final apiIdx = _apiEvents.indexWhere((e) => e.id == eventId);
    if (apiIdx != -1) {
      final currentApi = _apiEvents[apiIdx];
      _apiEvents[apiIdx] = currentApi.copyWith(isRsvp: !currentApi.isRsvp);
      found = true;
    }

    // 3. Notify real-time service
    _realtimeService.toggleRsvp(eventId);

    // Persist all RSVP'd IDs
    final activeRsvpIds = allKnownEvents.where((e) => e.isRsvp).map((e) => e.id).toSet();
    _storageService.saveRsvpIds(activeRsvpIds);

    notifyListeners();
  }

  void saveNote(Note note) {
    final index = _notes.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      _notes[index] = note;
    } else {
      _notes.insert(0, note);
    }
    notifyListeners();
    _storageService.saveNotesToJson(_notes);
  }

  void deleteNote(String noteId) {
    _notes.removeWhere((n) => n.id == noteId);
    notifyListeners();
    _storageService.saveNotesToJson(_notes);
  }

  Future<void> clearAllData() async {
    await _storageService.clearAllStorage();
    _notes.clear();
    _events = _events.map((e) => e.copyWith(isRsvp: false)).toList();
    _apiEvents = _apiEvents.map((e) => e.copyWith(isRsvp: false)).toList();
    for (final ev in _realtimeService.currentEvents.where((e) => e.isRsvp)) {
      _realtimeService.toggleRsvp(ev.id);
    }
    notifyListeners();
  }
}
