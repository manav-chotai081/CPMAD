import 'package:flutter/material.dart';
import '../models/student_attendance.dart';
import '../services/attendance_service.dart';

class AttendanceScreen extends StatefulWidget {
  final AttendanceService? service;

  const AttendanceScreen({super.key, this.service});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  late AttendanceService _service;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? MockAttendanceService();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Attendance Tracker'),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Date & Quick Actions Banner
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.teal.shade50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Class Date', style: TextStyle(color: Colors.grey, fontSize: 12)),
                    Text(
                      '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
                Row(
                  children: [
                    ElevatedButton(
                      key: const Key('mark_all_present_btn'),
                      onPressed: () => _service.markAll(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('All Present'),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      key: const Key('mark_all_absent_btn'),
                      onPressed: () => _service.markAll(false),
                      child: const Text('All Absent'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // StreamBuilder for real-time attendance list
          Expanded(
            child: StreamBuilder<List<StudentAttendance>>(
              stream: _service.getAttendanceStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final list = snapshot.data ?? [];
                final presentCount = list.where((s) => s.isPresent).length;
                final total = list.length;

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total: $total Students', style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text(
                            'Present: $presentCount / $total',
                            key: const Key('present_summary_text'),
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal),
                          ),
                        ],
                      ),
                    ),
                    const Divider(),
                    Expanded(
                      child: ListView.builder(
                        key: const Key('attendance_list_view'),
                        itemCount: list.length,
                        itemBuilder: (context, index) {
                          final item = list[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            child: SwitchListTile(
                              key: Key('switch_${item.id}'),
                              title: Text(item.studentName, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text(item.rollNo),
                              value: item.isPresent,
                              activeColor: Colors.teal,
                              secondary: CircleAvatar(
                                backgroundColor: item.isPresent ? Colors.teal : Colors.red,
                                child: Icon(
                                  item.isPresent ? Icons.check : Icons.close,
                                  color: Colors.white,
                                ),
                              ),
                              onChanged: (_) => _service.toggleAttendance(item.id),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

