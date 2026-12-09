class StudentAttendance {
  final String id;
  final String studentName;
  final String rollNo;
  bool isPresent;

  StudentAttendance({
    required this.id,
    required this.studentName,
    required this.rollNo,
    this.isPresent = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'studentName': studentName,
      'rollNo': rollNo,
      'isPresent': isPresent,
    };
  }

  factory StudentAttendance.fromMap(Map<String, dynamic> map, String docId) {
    return StudentAttendance(
      id: docId,
      studentName: (map['studentName'] ?? '').toString(),
      rollNo: (map['rollNo'] ?? '').toString(),
      isPresent: map['isPresent'] == true,
    );
  }
}

