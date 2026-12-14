import 'package:flutter/material.dart';
import '../../services/shop_state.dart';

class AdminCategoriesPage extends StatelessWidget {
  const AdminCategoriesPage({super.key});
  static const Color navyBlue = Color(0xFF001F54);

  void _showAddCategoryDialog(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add New Category', style: TextStyle(color: navyBlue)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Category Name',
            hintText: 'e.g. Solar Panels',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = ctrl.text.trim();
              if (name.isNotEmpty) {
                addAppCategory(name);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Categories',
                  style: TextStyle(
                    color: navyBlue,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Organize shop product categories and brands.',
                  style: TextStyle(color: navyBlue.withValues(alpha: 0.7)),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () => _showAddCategoryDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Category'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: navyBlue.withValues(alpha: 0.12)),
            ),
            child: ValueListenableBuilder<List<String>>(
              valueListenable: appCategories,
              builder: (context, categories, _) {
                return ListView.separated(
                  itemCount: categories.length,
                  separatorBuilder: (_, _) =>
                      Divider(height: 1, color: navyBlue.withValues(alpha: 0.1)),
                  itemBuilder: (context, index) => ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: navyBlue,
                      child: Icon(
                        Icons.local_offer_outlined,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    title: Text(
                      categories[index],
                      style: const TextStyle(
                        color: navyBlue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: const Text(
                      'Active',
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

