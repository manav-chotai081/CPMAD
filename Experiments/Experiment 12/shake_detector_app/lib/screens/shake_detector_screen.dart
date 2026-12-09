import 'package:flutter/material.dart';
import '../services/shake_service.dart';

class ShakeDetectorScreen extends StatefulWidget {
  final ShakeSensorService? service;

  const ShakeDetectorScreen({super.key, this.service});

  @override
  State<ShakeDetectorScreen> createState() => _ShakeDetectorScreenState();
}

class _ShakeDetectorScreenState extends State<ShakeDetectorScreen> {
  late ShakeSensorService _service;
  int _shakeCount = 0;
  String _lastShakeTime = 'None';
  Color _backgroundColor = Colors.blueGrey.shade50;

  final List<Color> _colors = [
    Colors.amber.shade100,
    Colors.lightGreen.shade100,
    Colors.lightBlue.shade100,
    Colors.purple.shade100,
    Colors.orange.shade100,
  ];

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? MockShakeSensorService();
    _service.shakeStream.listen((event) {
      if (mounted) {
        setState(() {
          _shakeCount++;
          _lastShakeTime =
              '${event.timestamp.hour.toString().padLeft(2, '0')}:${event.timestamp.minute.toString().padLeft(2, '0')}:${event.timestamp.second.toString().padLeft(2, '0')}';
          _backgroundColor = _colors[_shakeCount % _colors.length];
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('⚡ Device Shaken Detected! Count: $_shakeCount'),
            backgroundColor: Colors.deepPurple,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: const Text('Shake Sensor Detector'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.vibration, size: 80, color: Colors.deepPurple),
              const SizedBox(height: 16),
              const Text(
                'Shake your device to detect movement!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      const Text('Total Shakes Detected:', style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 8),
                      Text(
                        '$_shakeCount',
                        key: const Key('shake_count_text'),
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),
                      const Divider(height: 24),
                      Text(
                        'Last Detected At: $_lastShakeTime',
                        key: const Key('last_shake_time_text'),
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                key: const Key('simulate_shake_button'),
                onPressed: () => _service.simulateShake(),
                icon: const Icon(Icons.touch_app),
                label: const Text('Simulate Device Shake'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

