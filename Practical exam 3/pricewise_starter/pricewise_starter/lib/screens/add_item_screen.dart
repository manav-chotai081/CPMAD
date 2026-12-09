import 'package:flutter/material.dart';

import '../models/local_item.dart';

/// Form that creates a new [LocalItem] and returns it to the previous screen.
class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final TextEditingController _nameCtrl = TextEditingController();
  String _category = 'Budget';

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    // >>> Q3A2 START
    // TODO (Q3-A): validate the name, then return a LocalItem
    // <<< Q3A2 END
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Item')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                key: const Key('itemNameField'),
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Offer name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              // >>> Q3A1 START
              // TODO (Q3-A): 'Category' label + three Radio buttons
              // <<< Q3A1 END
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  child: const Text('Add Offer'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
