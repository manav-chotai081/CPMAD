import 'package:flutter/material.dart';
import '../models/user_note.dart';
import '../services/notes_service.dart';

class NotesListScreen extends StatefulWidget {
  final NotesService? notesService;

  const NotesListScreen({super.key, this.notesService});

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  late NotesService _notesService;

  @override
  void initState() {
    super.initState();
    _notesService = widget.notesService ?? MockNotesService();
  }

  void _showNoteDialog({UserNote? note}) {
    final titleCtrl = TextEditingController(text: note?.title ?? '');
    final descCtrl = TextEditingController(text: note?.description ?? '');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(note == null ? 'New Personal Note' : 'Edit Note'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('note_title_input'),
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) => v!.trim().isEmpty ? 'Enter title' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('note_desc_input'),
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
                validator: (v) => v!.trim().isEmpty ? 'Enter description' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            key: const Key('save_note_btn'),
            onPressed: () {
              if (formKey.currentState!.validate()) {
                if (note == null) {
                  _notesService.addNote(titleCtrl.text.trim(), descCtrl.text.trim());
                } else {
                  _notesService.updateNote(note.id, titleCtrl.text.trim(), descCtrl.text.trim());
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
        title: const Text('My Secure Notes'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('add_note_fab'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        onPressed: () => _showNoteDialog(),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<UserNote>>(
        stream: _notesService.getNotesStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final notes = snapshot.data ?? [];
          if (notes.isEmpty) {
            return const Center(
              child: Text(
                'No notes yet. Tap + to create one!',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            key: const Key('notes_list_view'),
            padding: const EdgeInsets.all(12),
            itemCount: notes.length,
            itemBuilder: (context, index) {
              final item = notes[index];
              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.deepPurple,
                    child: Icon(Icons.note_alt, color: Colors.white, size: 20),
                  ),
                  title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(item.description),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        key: Key('edit_${item.id}'),
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showNoteDialog(note: item),
                      ),
                      IconButton(
                        key: Key('delete_${item.id}'),
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _notesService.deleteNote(item.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

