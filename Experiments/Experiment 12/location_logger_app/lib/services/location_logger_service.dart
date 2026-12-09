import 'dart:async';
import '../models/location_log.dart';

abstract class LocationLoggerService {
  Stream<List<LocationLog>> getLogsStream();
  Future<void> recordCurrentLocation(String label);
  Future<void> clearLogs();
}

class MockLocationLoggerService implements LocationLoggerService {
  final List<LocationLog> _logs = [
    LocationLog(
      id: 'l1',
      latitude: 23.0225,
      longitude: 72.5714,
      label: 'Campus Library',
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    LocationLog(
      id: 'l2',
      latitude: 23.0338,
      longitude: 72.5850,
      label: 'Computer Lab 4',
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
    ),
  ];

  final StreamController<List<LocationLog>> _controller =
      StreamController<List<LocationLog>>.broadcast();

  void _emit() {
    _controller.add(List<LocationLog>.from(_logs));
  }

  @override
  Stream<List<LocationLog>> getLogsStream() async* {
    yield List<LocationLog>.from(_logs);
    yield* _controller.stream;
  }

  @override
  Future<void> recordCurrentLocation(String label) async {
    final newLog = LocationLog(
      id: 'log_${DateTime.now().millisecondsSinceEpoch}',
      latitude: 23.0250 + (_logs.length * 0.001),
      longitude: 72.5720 + (_logs.length * 0.001),
      label: label.isEmpty ? 'Recorded Spot #${_logs.length + 1}' : label,
      timestamp: DateTime.now(),
    );
    _logs.insert(0, newLog);
    _emit();
  }

  @override
  Future<void> clearLogs() async {
    _logs.clear();
    _emit();
  }
}

