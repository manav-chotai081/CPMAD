import 'dart:async';
import '../models/student_attendance.dart';

abstract class AttendanceService {
  Stream<List<StudentAttendance>> getAttendanceStream();
  Future<void> toggleAttendance(String recordId);
  Future<void> markAll(bool isPresent);
}

class MockAttendanceService implements AttendanceService {
  final List<StudentAttendance> _records = [
    StudentAttendance(id: 'a1', studentName: 'Aarav Patel', rollNo: '21CS01', isPresent: true),
    StudentAttendance(id: 'a2', studentName: 'Bhavna Shah', rollNo: '21CS02', isPresent: true),
    StudentAttendance(id: 'a3', studentName: 'Chetan Mehta', rollNo: '21CS03', isPresent: false),
    StudentAttendance(id: 'a4', studentName: 'Deepa Dave', rollNo: '21CS04', isPresent: true),
  ];

  final StreamController<List<StudentAttendance>> _controller =
      StreamController<List<StudentAttendance>>.broadcast();

  void _emit() {
    _controller.add(List<StudentAttendance>.from(_records));
  }

  @override
  Stream<List<StudentAttendance>> getAttendanceStream() async* {
    yield List<StudentAttendance>.from(_records);
    yield* _controller.stream;
  }

  @override
  Future<void> toggleAttendance(String recordId) async {
    final index = _records.indexWhere((r) => r.id == recordId);
    if (index != -1) {
      _records[index].isPresent = !_records[index].isPresent;
      _emit();
    }
  }

  @override
  Future<void> markAll(bool isPresent) async {
    for (final r in _records) {
      r.isPresent = isPresent;
    }
    _emit();
  }
}

