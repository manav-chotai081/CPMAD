import 'package:flutter/material.dart';
import '../services/app_settings.dart';
import '../services/shop_state.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  static const Color navyBlue = Color(0xFF001F54);

  static IconData _iconForCategory(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('wire') || lower.contains('cable')) return Icons.cable;
    if (lower.contains('switch')) return Icons.toggle_on_outlined;
    if (lower.contains('socket')) return Icons.power_outlined;
    if (lower.contains('light') || lower.contains('led')) {
      return Icons.lightbulb_outline;
    }
    if (lower.contains('fan') || lower.contains('appliance')) {
      return Icons.wind_power;
    }
    if (lower.contains('mcb') || lower.contains('protect')) {
      return Icons.security;
    }
    if (lower.contains('tool')) return Icons.handyman_outlined;
    if (lower.contains('conduit')) return Icons.linear_scale;
    return Icons.category_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: Text(tr('all_products') == 'All Products' ? 'All Categories' : tr('categories'))),
      body: ValueListenableBuilder<List<String>>(
        valueListenable: appCategories,
        builder: (context, cats, _) {
          final categories = cats.isNotEmpty
              ? cats
              : const [
                  'Wires & Cables',
                  'Switches',
                  'Lighting',
                  'Appliances',
                  'Protection',
                  'Tools',
                ];
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 190,
              mainAxisExtent: 130,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final catName = categories[index];
              return InkWell(
                onTap: () => Navigator.pushNamed(
                  context,
                  '/products',
                  arguments: {'category': catName},
                ),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: cs.onSurface.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        backgroundColor: navyBlue,
                        child: Icon(
                          _iconForCategory(catName),
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        catName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: cs.onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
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
