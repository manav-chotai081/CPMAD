import 'package:flutter/material.dart';
import '../models/user_and_student.dart';
import '../services/auth_and_db_service.dart';

class StudentListScreen extends StatefulWidget {
  final AppUser user;
  final AuthService authService;
  final StudentDatabaseService dbService;

  const StudentListScreen({
    super.key,
    required this.user,
    required this.authService,
    required this.dbService,
  });

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showStudentDialog({StudentRecord? student}) {
    final rollCtrl = TextEditingController(text: student?.rollNo ?? '');
    final nameCtrl = TextEditingController(text: student?.name ?? '');
    final courseCtrl = TextEditingController(text: student?.course ?? '');
    final cgpaCtrl = TextEditingController(text: student != null ? student.cgpa.toString() : '');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(student == null ? 'Add Student' : 'Edit Student'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  key: const Key('input_roll'),
                  controller: rollCtrl,
                  decoration: const InputDecoration(labelText: 'Roll Number'),
                  validator: (v) => v!.isEmpty ? 'Enter roll number' : null,
                ),
                TextFormField(
                  key: const Key('input_name'),
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Student Name'),
                  validator: (v) => v!.isEmpty ? 'Enter name' : null,
                ),
                TextFormField(
                  key: const Key('input_course'),
                  controller: courseCtrl,
                  decoration: const InputDecoration(labelText: 'Course'),
                  validator: (v) => v!.isEmpty ? 'Enter course' : null,
                ),
                TextFormField(
                  key: const Key('input_cgpa'),
                  controller: cgpaCtrl,
                  decoration: const InputDecoration(labelText: 'CGPA'),
                  keyboardType: TextInputType.number,
                  validator: (v) => double.tryParse(v ?? '') == null ? 'Enter valid CGPA' : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            key: const Key('save_student_button'),
            onPressed: () {
              if (formKey.currentState!.validate()) {
                final newRecord = StudentRecord(
                  id: student?.id ?? 's_${DateTime.now().millisecondsSinceEpoch}',
                  rollNo: rollCtrl.text.trim(),
                  name: nameCtrl.text.trim(),
                  course: courseCtrl.text.trim(),
                  cgpa: double.parse(cgpaCtrl.text.trim()),
                );

                if (student == null) {
                  widget.dbService.addStudent(newRecord);
                } else {
                  widget.dbService.updateStudent(newRecord);
                }
                Navigator.pop(ctx);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Management'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            key: const Key('logout_button'),
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () => widget.authService.signOut(),
          ),
        ],
      ),
      floatingActionButton: widget.user.role == 'Teacher'
          ? FloatingActionButton(
              key: const Key('add_student_fab'),
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
              onPressed: () => _showStudentDialog(),
              child: const Icon(Icons.add),
            )
          : null,
      body: Column(
        children: [
          // Authenticated User Info Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: Colors.indigo.shade50,
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Colors.indigo,
                  child: Icon(Icons.person, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Logged in as: ${widget.user.email}',
                        key: const Key('logged_in_email'),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Role: ${widget.user.role}',
                        style: const TextStyle(color: Colors.indigo, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Search Field
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              key: const Key('search_student_field'),
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by name, roll no, or course...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              ),
              onChanged: (val) {
                setState(() {
                  _searchQuery = val;
                });
              },
            ),
          ),

          // StreamBuilder for real-time Firestore student records
          Expanded(
            child: StreamBuilder<List<StudentRecord>>(
              stream: widget.dbService.getStudentsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final allStudents = snapshot.data ?? [];
                final displayed = widget.dbService.searchStudents(allStudents, _searchQuery);

                if (displayed.isEmpty) {
                  return const Center(
                    child: Text('No student records found.'),
                  );
                }

                return ListView.builder(
                  key: const Key('students_list_view'),
                  itemCount: displayed.length,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemBuilder: (context, index) {
                    final student = displayed[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      elevation: 2,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.indigo.shade100,
                          child: Text(
                            student.rollNo.length > 2 ? student.rollNo.substring(0, 2) : 'ST',
                            style: const TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(student.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${student.rollNo} • ${student.course}\nCGPA: ${student.cgpa}'),
                        isThreeLine: true,
                        trailing: widget.user.role == 'Teacher'
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    key: Key('edit_${student.id}'),
                                    icon: const Icon(Icons.edit, color: Colors.blue),
                                    onPressed: () => _showStudentDialog(student: student),
                                  ),
                                  IconButton(
                                    key: Key('delete_${student.id}'),
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => widget.dbService.deleteStudent(student.id),
                                  ),
                                ],
                              )
                            : null,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

