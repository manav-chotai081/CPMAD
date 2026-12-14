import 'package:flutter/material.dart';
import '../services/shop_state.dart';

class AddressManagementPage extends StatelessWidget {
  const AddressManagementPage({super.key});

  static const Color navyBlue = Color(0xFF001F54);

  void _showAddressDialog(BuildContext context, [DeliveryAddress? existing]) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final streetCtrl = TextEditingController(text: existing?.street ?? '');
    final cityCtrl = TextEditingController(text: existing?.city ?? '');
    final stateCtrl = TextEditingController(text: existing?.state ?? '');
    final pinCtrl = TextEditingController(text: existing?.pinCode ?? '');
    bool isDefault = existing?.isDefault ?? addresses.value.isEmpty;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDlgState) => AlertDialog(
          title: Text(
            existing == null ? 'Add Address' : 'Edit Address',
            style: const TextStyle(
              color: navyBlue,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: phoneCtrl,
                  decoration: const InputDecoration(labelText: 'Phone'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: streetCtrl,
                  decoration: const InputDecoration(labelText: 'Street / Area'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: cityCtrl,
                  decoration: const InputDecoration(labelText: 'City'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: stateCtrl,
                  decoration: const InputDecoration(labelText: 'State'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: pinCtrl,
                  decoration: const InputDecoration(labelText: 'PIN Code'),
                ),
                CheckboxListTile(
                  title: const Text(
                    'Default Address',
                    style: TextStyle(color: navyBlue),
                  ),
                  value: isDefault,
                  activeColor: navyBlue,
                  onChanged: (v) => setDlgState(() => isDefault = v ?? false),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                saveAddress(
                  DeliveryAddress(
                    id:
                        existing?.id ??
                        DateTime.now().millisecondsSinceEpoch.toString(),
                    name: nameCtrl.text.trim(),
                    phone: phoneCtrl.text.trim(),
                    street: streetCtrl.text.trim(),
                    city: cityCtrl.text.trim(),
                    state: stateCtrl.text.trim(),
                    pinCode: pinCtrl.text.trim(),
                    isDefault: isDefault,
                  ),
                );
                Navigator.pop(context);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Manage Addresses')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: navyBlue,
        foregroundColor: Colors.white,
        onPressed: () => _showAddressDialog(context),
        child: const Icon(Icons.add),
      ),
      body: ValueListenableBuilder<List<DeliveryAddress>>(
        valueListenable: addresses,
        builder: (context, list, _) {
          if (list.isEmpty) {
            return const Center(
              child: Text(
                'No saved addresses. Tap + to add one.',
                style: TextStyle(color: navyBlue),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final addr = list[index];
              return Card(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: navyBlue.withValues(alpha: 0.2)),
                ),
                child: ListTile(
                  title: Text(
                    '${addr.name} ${addr.isDefault ? "(Default)" : ""}',
                    style: const TextStyle(
                      color: navyBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    '${addr.formatted}\nPhone: ${addr.phone}',
                    style: TextStyle(color: navyBlue.withValues(alpha: 0.75)),
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, color: navyBlue),
                        onPressed: () => _showAddressDialog(context, addr),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.delete_outline,
                          color: Colors.red.shade700,
                        ),
                        onPressed: () => deleteAddress(addr.id),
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
