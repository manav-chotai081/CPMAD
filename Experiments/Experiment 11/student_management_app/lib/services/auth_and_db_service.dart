import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:cloud_firestore/cloud_firestore.dart' as fb_store;
import '../models/user_and_student.dart';

abstract class AuthService {
  Stream<AppUser?> get authStateChanges;
  AppUser? get currentUser;
  Future<AppUser> signIn(String email, String password);
  Future<AppUser> register(String email, String password, String role);
  Future<void> signOut();
}

abstract class StudentDatabaseService {
  Stream<List<StudentRecord>> getStudentsStream();
  Future<void> addStudent(StudentRecord student);
  Future<void> updateStudent(StudentRecord student);
  Future<void> deleteStudent(String studentId);
  List<StudentRecord> searchStudents(List<StudentRecord> list, String query);
}

/// ==========================================
/// REAL FIREBASE AUTHENTICATION IMPLEMENTATION
/// Connects directly to Firebase Auth & Firestore
/// ==========================================
class RealFirebaseAuthService implements AuthService {
  final fb_auth.FirebaseAuth _auth = fb_auth.FirebaseAuth.instance;
  final fb_store.FirebaseFirestore _firestore = fb_store.FirebaseFirestore.instance;

  @override
  Stream<AppUser?> get authStateChanges {
    return _auth.authStateChanges().asyncMap((fbUser) async {
      if (fbUser == null) return null;
      try {
        final doc = await _firestore.collection('users').doc(fbUser.uid).get();
        final role = doc.data()?['role']?.toString() ?? 'Student';
        return AppUser(uid: fbUser.uid, email: fbUser.email ?? '', role: role);
      } catch (_) {
        return AppUser(uid: fbUser.uid, email: fbUser.email ?? '', role: 'Student');
      }
    });
  }

  @override
  AppUser? get currentUser {
    final u = _auth.currentUser;
    if (u == null) return null;
    return AppUser(uid: u.uid, email: u.email ?? '', role: 'Teacher');
  }

  @override
  Future<AppUser> signIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
    final user = cred.user;
    if (user == null) throw Exception('Authentication failed.');

    String role = 'Student';
    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists && doc.data() != null) {
        role = doc.data()!['role']?.toString() ?? 'Student';
      }
    } catch (_) {}

    return AppUser(uid: user.uid, email: user.email ?? email, role: role);
  }

  @override
  Future<AppUser> register(String email, String password, String role) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    final user = cred.user;
    if (user == null) throw Exception('Registration failed.');

    // Save user role profile to Cloud Firestore 'users' collection
    await _firestore.collection('users').doc(user.uid).set({
      'email': email,
      'role': role,
      'createdAt': fb_store.FieldValue.serverTimestamp(),
    });

    return AppUser(uid: user.uid, email: email, role: role);
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }
}

/// ==========================================
/// REAL CLOUD FIRESTORE STUDENT DATABASE
/// Connects directly to Firestore 'students' collection
/// ==========================================
class RealFirestoreStudentService implements StudentDatabaseService {
  final fb_store.FirebaseFirestore _firestore = fb_store.FirebaseFirestore.instance;

  @override
  Stream<List<StudentRecord>> getStudentsStream() {
    return _firestore.collection('students').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return StudentRecord.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  @override
  Future<void> addStudent(StudentRecord student) async {
    await _firestore.collection('students').doc(student.id).set(student.toMap());
  }

  @override
  Future<void> updateStudent(StudentRecord student) async {
    await _firestore.collection('students').doc(student.id).update(student.toMap());
  }

  @override
  Future<void> deleteStudent(String studentId) async {
    await _firestore.collection('students').doc(studentId).delete();
  }

  @override
  List<StudentRecord> searchStudents(List<StudentRecord> list, String query) {
    if (query.trim().isEmpty) return list;
    final lower = query.toLowerCase();
    return list.where((s) {
      return s.name.toLowerCase().contains(lower) ||
          s.rollNo.toLowerCase().contains(lower) ||
          s.course.toLowerCase().contains(lower);
    }).toList();
  }
}

/// ==========================================
/// MOCK SERVICE (Used in widget tests or fallback)
/// ==========================================
class MockAuthService implements AuthService {
  AppUser? _user;
  final StreamController<AppUser?> _controller = StreamController<AppUser?>.broadcast();

  MockAuthService({AppUser? initialUser}) : _user = initialUser;

  @override
  Stream<AppUser?> get authStateChanges async* {
    yield _user;
    yield* _controller.stream;
  }

  @override
  AppUser? get currentUser => _user;

  @override
  Future<AppUser> signIn(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      throw Exception('Email and password cannot be empty.');
    }
    _user = AppUser(uid: 'uid_${email.hashCode}', email: email, role: 'Teacher');
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<AppUser> register(String email, String password, String role) async {
    if (email.isEmpty || password.isEmpty) {
      throw Exception('Email and password cannot be empty.');
    }
    _user = AppUser(uid: 'uid_${email.hashCode}', email: email, role: role);
    _controller.add(_user);
    return _user!;
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _controller.add(null);
  }
}

class MockStudentDatabaseService implements StudentDatabaseService {
  final List<StudentRecord> _students = [
    StudentRecord(id: 's1', rollNo: 'CS101', name: 'John Doe', course: 'Computer Science', cgpa: 8.8),
    StudentRecord(id: 's2', rollNo: 'IT102', name: 'Alice Smith', course: 'Information Technology', cgpa: 9.2),
  ];

  final StreamController<List<StudentRecord>> _controller =
      StreamController<List<StudentRecord>>.broadcast();

  void _emit() {
    _controller.add(List<StudentRecord>.from(_students));
  }

  @override
  Stream<List<StudentRecord>> getStudentsStream() async* {
    yield List<StudentRecord>.from(_students);
    yield* _controller.stream;
  }

  @override
  Future<void> addStudent(StudentRecord student) async {
    _students.add(student);
    _emit();
  }

  @override
  Future<void> updateStudent(StudentRecord student) async {
    final index = _students.indexWhere((s) => s.id == student.id);
    if (index != -1) {
      _students[index] = student;
      _emit();
    }
  }

  @override
  Future<void> deleteStudent(String studentId) async {
    _students.removeWhere((s) => s.id == studentId);
    _emit();
  }

  @override
  List<StudentRecord> searchStudents(List<StudentRecord> list, String query) {
    if (query.trim().isEmpty) return list;
    final lower = query.toLowerCase();
    return list.where((s) {
      return s.name.toLowerCase().contains(lower) ||
          s.rollNo.toLowerCase().contains(lower) ||
          s.course.toLowerCase().contains(lower);
    }).toList();
  }
}
