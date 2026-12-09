import 'package:flutter/material.dart';
import '../models/location_log.dart';
import '../services/location_logger_service.dart';

class LocationLoggerScreen extends StatefulWidget {
  final LocationLoggerService? service;

  const LocationLoggerScreen({super.key, this.service});

  @override
  State<LocationLoggerScreen> createState() => _LocationLoggerScreenState();
}

class _LocationLoggerScreenState extends State<LocationLoggerScreen> {
  late LocationLoggerService _service;
  final TextEditingController _labelController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? MockLocationLoggerService();
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  void _recordSpot() {
    final label = _labelController.text.trim();
    _service.recordCurrentLocation(label);
    _labelController.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GPS Location Logger'),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            key: const Key('clear_logs_button'),
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Clear All Logs',
            onPressed: () => _service.clearLogs(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Input and record button card
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      key: const Key('location_label_field'),
                      controller: _labelController,
                      decoration: InputDecoration(
                        labelText: 'Location Name / Label (e.g. Canteen)',
                        prefixIcon: const Icon(Icons.place, color: Colors.teal),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      key: const Key('record_location_button'),
                      onPressed: _recordSpot,
                      icon: const Icon(Icons.add_location_alt),
                      label: const Text('Record Current Location & Timestamp'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Log header
            const Row(
              children: [
                Icon(Icons.history, color: Colors.teal),
                SizedBox(width: 8),
                Text(
                  'Recorded Location Logs',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Real-time location logs via StreamBuilder
            Expanded(
              child: StreamBuilder<List<LocationLog>>(
                stream: _service.getLogsStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final logs = snapshot.data ?? [];
                  if (logs.isEmpty) {
                    return const Center(
                      child: Text(
                        'No location records yet. Tap record to log your GPS coordinates.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    );
                  }

                  return ListView.builder(
                    key: const Key('locations_list_view'),
                    itemCount: logs.length,
                    itemBuilder: (context, index) {
                      final item = logs[index];
                      final timeStr =
                          '${item.timestamp.day}/${item.timestamp.month}/${item.timestamp.year} • ${item.timestamp.hour.toString().padLeft(2, '0')}:${item.timestamp.minute.toString().padLeft(2, '0')}:${item.timestamp.second.toString().padLeft(2, '0')}';

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        elevation: 2,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.teal.shade100,
                            child: const Icon(Icons.my_location, color: Colors.teal),
                          ),
                          title: Text(item.label, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('Lat: ${item.latitude.toStringAsFixed(4)}, Lon: ${item.longitude.toStringAsFixed(4)}\n$timeStr'),
                          isThreeLine: true,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

