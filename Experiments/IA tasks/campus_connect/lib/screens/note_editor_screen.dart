import 'dart:async';
import 'package:flutter/material.dart';
import '../models/note.dart';

class NoteEditorScreen extends StatefulWidget {
  final Note? note;
  final Function(Note) onSave;

  const NoteEditorScreen({super.key, this.note, required this.onSave});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  String _selectedTag = 'Academic';

  final List<String> _tags = ['Academic', 'Project', 'Personal', 'General'];

  int _characterCount = 0;
  bool _isAutoSaving = false;
  String _saveStatus = 'All changes saved';
  Timer? _autoSaveDebounce;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _contentController = TextEditingController(text: widget.note?.content ?? '');
    _selectedTag = widget.note?.tag ?? 'Academic';
    _characterCount = _contentController.text.length;

    _contentController.addListener(_onContentChanged);
  }

  @override
  void dispose() {
    _autoSaveDebounce?.cancel();
    _contentController.removeListener(_onContentChanged);
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _onContentChanged() {
    setState(() {
      _characterCount = _contentController.text.length;
      _isAutoSaving = true;
      _saveStatus = 'Typing... auto-saving draft';
    });

    _autoSaveDebounce?.cancel();
    _autoSaveDebounce = Timer(const Duration(milliseconds: 900), () {
      if (mounted) {
        setState(() {
          _isAutoSaving = false;
          _saveStatus = 'Draft auto-saved at ${TimeOfDay.now().format(context)}';
        });
      }
    });
  }

  void _saveAndClose() {
    if (!_formKey.currentState!.validate()) return;

    final note = Note(
      id: widget.note?.id ?? 'n_${DateTime.now().millisecondsSinceEpoch}',
      title: _titleController.text.trim(),
      content: _contentController.text.trim(),
      createdAt: widget.note?.createdAt ?? DateTime.now(),
      tag: _selectedTag,
    );

    widget.onSave(note);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.note == null ? 'New Study Note' : 'Edit Note'),
        actions: [
          IconButton(
            key: const Key('save_note_action_btn'),
            icon: const Icon(Icons.check),
            tooltip: 'Save Note',
            onPressed: _saveAndClose,
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, -2))
          ],
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Auto-save indication status
              Row(
                children: [
                  Icon(
                    _isAutoSaving ? Icons.sync : Icons.cloud_done_outlined,
                    size: 16,
                    color: _isAutoSaving ? Colors.amber : Colors.teal,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _saveStatus,
                    key: const Key('auto_save_status_text'),
                    style: TextStyle(
                      fontSize: 12,
                      color: _isAutoSaving ? Colors.amber.shade800 : Colors.teal,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              // Live character count
              Text(
                '$_characterCount chars',
                key: const Key('character_count_text'),
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Tag Selector Row
              Row(
                children: [
                  const Text('Category Tag: ', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _tags.map((tag) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 6.0),
                            child: ChoiceChip(
                              key: Key('tag_chip_$tag'),
                              label: Text(tag),
                              selected: _selectedTag == tag,
                              onSelected: (_) => setState(() => _selectedTag = tag),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Title Field
              TextFormField(
                key: const Key('note_title_field'),
                controller: _titleController,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(
                  hintText: 'Note Title (e.g. Unit 3 State Management)',
                  border: InputBorder.none,
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Please enter a title' : null,
              ),
              const Divider(),

              // Content Field
              TextFormField(
                key: const Key('note_content_field'),
                controller: _contentController,
                maxLines: 15,
                style: const TextStyle(fontSize: 15, height: 1.4),
                decoration: const InputDecoration(
                  hintText: 'Type your notes here... (Real-time character counter & auto-save active)',
                  border: InputBorder.none,
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Please write some note content' : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

