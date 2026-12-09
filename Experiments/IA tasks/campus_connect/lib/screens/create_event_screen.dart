import 'package:flutter/material.dart';
import '../models/event.dart';
import '../utils/date_and_search_helpers.dart';

class CreateEventScreen extends StatefulWidget {
  final Function(Event) onEventCreated;

  const CreateEventScreen({super.key, required this.onEventCreated});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _locationController = TextEditingController();

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 7));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 10, minute: 0);
  String _selectedCategory = 'Tech';
  String? _selectedImageName;

  final List<String> _categories = ['Tech', 'Sports', 'Cultural', 'Academic'];

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (pickedDate != null) {
      setState(() => _selectedDate = pickedDate);
    }
  }

  Future<void> _pickTime() async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );

    if (pickedTime != null) {
      setState(() => _selectedTime = pickedTime);
    }
  }

  void _simulateGalleryPick() {
    // Demonstrates Gallery image selection without external native plugin crashes
    setState(() {
      _selectedImageName = 'banner_poster_${DateTime.now().millisecondsSinceEpoch}.jpg';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Selected image from Gallery: $_selectedImageName'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;

    final combinedDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final newEvent = Event(
      id: 'e_${DateTime.now().millisecondsSinceEpoch}',
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      location: _locationController.text.trim(),
      eventDate: combinedDateTime,
      category: _selectedCategory,
      isRsvp: false,
    );

    widget.onEventCreated(newEvent);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create New Event'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Gallery Image Picker Card
              InkWell(
                key: const Key('gallery_picker_btn'),
                onTap: _simulateGalleryPick,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  height: 140,
                  decoration: BoxDecoration(
                    color: Colors.teal.shade50,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.teal.shade200, width: 1.5),
                  ),
                  child: Center(
                    child: _selectedImageName != null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.check_circle, color: Colors.teal, size: 40),
                              const SizedBox(height: 8),
                              Text(
                                _selectedImageName!,
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal),
                              ),
                              const Text('Tap to change image', style: TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_photo_alternate, size: 48, color: Colors.teal),
                              SizedBox(height: 6),
                              Text('Select Event Poster from Gallery', style: TextStyle(fontWeight: FontWeight.bold)),
                              Text('Supports PNG, JPG (Simulated)', style: TextStyle(color: Colors.grey, fontSize: 12)),
                            ],
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Title Field
              TextFormField(
                key: const Key('event_title_input'),
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Event Title',
                  prefixIcon: Icon(Icons.title),
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Please enter event title';
                  if (val.trim().length < 4) return 'Title must be at least 4 characters';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Category Dropdown
              DropdownButtonFormField<String>(
                key: const Key('event_category_dropdown'),
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Event Category',
                  prefixIcon: Icon(Icons.category),
                  border: OutlineInputBorder(),
                ),
                items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedCategory = val);
                },
              ),
              const SizedBox(height: 14),

              // Location Field
              TextFormField(
                key: const Key('event_location_input'),
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Venue / Location',
                  prefixIcon: Icon(Icons.location_on),
                  border: OutlineInputBorder(),
                ),
                validator: (val) =>
                    (val == null || val.trim().isEmpty) ? 'Please enter event location' : null,
              ),
              const SizedBox(height: 14),

              // Date & Time Picker Row
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('pick_date_btn'),
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_month),
                      label: Text(_selectedDate.toShortDate()),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('pick_time_btn'),
                      onPressed: _pickTime,
                      icon: const Icon(Icons.access_time),
                      label: Text('${_selectedTime.hour}:${_selectedTime.minute.toString().padLeft(2, '0')}'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Description Field
              TextFormField(
                key: const Key('event_desc_input'),
                controller: _descController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Event Description',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                validator: (val) =>
                    (val == null || val.trim().isEmpty) ? 'Please provide a brief description' : null,
              ),
              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  key: const Key('submit_event_btn'),
                  onPressed: _submitForm,
                  icon: const Icon(Icons.publish),
                  label: const Text('Publish Event', style: TextStyle(fontSize: 16)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

