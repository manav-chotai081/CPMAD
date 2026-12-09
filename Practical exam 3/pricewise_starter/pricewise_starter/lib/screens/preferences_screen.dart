import 'package:flutter/material.dart';

/// Preferences form (name and alerts).
class PreferencesScreen extends StatefulWidget {
  const PreferencesScreen({super.key});

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  final TextEditingController _nameCtrl = TextEditingController();
  String _greetingName = 'Shopper';
  bool _alertA = false;
  bool _alertB = false;
  bool _alertC = false;
  String _summary = '';

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _save() {
    // >>> Q3B2 START
    // TODO (Q3-B): validate the name, update greeting and summary
    // <<< Q3B2 END
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Preferences')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, $_greetingName!',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              // >>> Q3B1 START
              // TODO (Q3-B): name TextField + three CheckboxListTiles
              // <<< Q3B1 END
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  child: const Text('Save Preferences'),
                ),
              ),
              if (_summary.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(_summary),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
