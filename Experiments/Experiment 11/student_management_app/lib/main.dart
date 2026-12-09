import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'models/user_and_student.dart';
import 'services/auth_and_db_service.dart';
import 'screens/auth_screen.dart';
import 'screens/student_list_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AuthService authService;
  StudentDatabaseService dbService;

  try {
    // Initialize Real Firebase with platform options
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    authService = RealFirebaseAuthService();
    dbService = RealFirestoreStudentService();
  } catch (e) {
    debugPrint('Firebase initialization notice: Running with local fallback service ($e)');
    authService = MockAuthService();
    dbService = MockStudentDatabaseService();
  }

  runApp(StudentManagementApp(
    authService: authService,
    dbService: dbService,
  ));
}

class StudentManagementApp extends StatefulWidget {
  final AuthService? authService;
  final StudentDatabaseService? dbService;

  const StudentManagementApp({super.key, this.authService, this.dbService});

  @override
  State<StudentManagementApp> createState() => _StudentManagementAppState();
}

class _StudentManagementAppState extends State<StudentManagementApp> {
  late AuthService _authService;
  late StudentDatabaseService _dbService;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? MockAuthService();
    _dbService = widget.dbService ?? MockStudentDatabaseService();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student Management System',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      // Auth Guard: Listens directly to Firebase authStateChanges
      home: StreamBuilder<AppUser?>(
        stream: _authService.authStateChanges,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final user = snapshot.data;
          if (user == null) {
            return AuthScreen(authService: _authService);
          } else {
            return StudentListScreen(
              user: user,
              authService: _authService,
              dbService: _dbService,
            );
          }
        },
      ),
    );
  }
}
