class AppUser {
  final String uid;
  final String email;
  final String role; // 'Teacher' or 'Student'

  AppUser({
    required this.uid,
    required this.email,
    required this.role,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'role': role,
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map, String docId) {
    return AppUser(
      uid: docId,
      email: (map['email'] ?? '').toString(),
      role: (map['role'] ?? 'Student').toString(),
    );
  }
}

class StudentRecord {
  final String id;
  final String rollNo;
  final String name;
  final String course;
  final double cgpa;

  StudentRecord({
    required this.id,
    required this.rollNo,
    required this.name,
    required this.course,
    required this.cgpa,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'rollNo': rollNo,
      'name': name,
      'course': course,
      'cgpa': cgpa,
    };
  }

  factory StudentRecord.fromMap(Map<String, dynamic> map, String docId) {
    return StudentRecord(
      id: docId,
      rollNo: (map['rollNo'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      course: (map['course'] ?? '').toString(),
      cgpa: map['cgpa'] is num ? (map['cgpa'] as num).toDouble() : double.tryParse(map['cgpa'].toString()) ?? 0.0,
    );
  }
}

