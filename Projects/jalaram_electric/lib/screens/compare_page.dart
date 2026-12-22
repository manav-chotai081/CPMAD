import 'package:flutter/material.dart';
import '../services/shop_state.dart';

class ComparePage extends StatelessWidget {
  const ComparePage({super.key});

  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Compare Products'),
        actions: [
          ValueListenableBuilder<List<Product>>(
            valueListenable: compareItems,
            builder: (context, items, _) {
              if (items.isEmpty) return const SizedBox.shrink();
              return TextButton(
                onPressed: () => compareItems.value = [],
                child: const Text(
                  'Clear',
                  style: TextStyle(color: Colors.white),
                ),
              );
            },
          ),
        ],
      ),
      body: ValueListenableBuilder<List<Product>>(
        valueListenable: compareItems,
        builder: (context, items, _) {
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.compare_arrows,
                      size: 56,
                      color: cs.onSurface.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No products selected to compare.',
                      style: TextStyle(
                        color: cs.onSurface,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Open any product and tap "Compare Product" to compare items in the same category.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: cs.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          final list = items;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(
                cs.onSurface.withValues(alpha: 0.08),
              ),
              columns: [
                DataColumn(
                  label: Text(
                    'Feature',
                    style: TextStyle(
                      color: cs.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ...list.map(
                  (p) => DataColumn(
                    label: SizedBox(
                      width: 140,
                      child: Text(
                        p.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: cs.onSurface,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              rows: [
                DataRow(
                  cells: [
                    DataCell(
                      Text('Price', style: TextStyle(color: cs.onSurface)),
                    ),
                    ...list.map(
                      (p) => DataCell(
                        Text(
                          p.price,
                          style: TextStyle(
                            color: cs.onSurface,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                DataRow(
                  cells: [
                    DataCell(
                      Text('Category', style: TextStyle(color: cs.onSurface)),
                    ),
                    ...list.map(
                      (p) => DataCell(
                        Text(
                          p.category,
                          style: TextStyle(color: cs.onSurface),
                        ),
                      ),
                    ),
                  ],
                ),
                DataRow(
                  cells: [
                    DataCell(
                      Text('Brand', style: TextStyle(color: cs.onSurface)),
                    ),
                    ...list.map(
                      (p) => DataCell(
                        Text(p.brand, style: TextStyle(color: cs.onSurface)),
                      ),
                    ),
                  ],
                ),
                DataRow(
                  cells: [
                    DataCell(
                      Text('Rating', style: TextStyle(color: cs.onSurface)),
                    ),
                    ...list.map(
                      (p) => DataCell(
                        Text(
                          '${p.rating} ★',
                          style: TextStyle(color: cs.onSurface),
                        ),
                      ),
                    ),
                  ],
                ),
                DataRow(
                  cells: [
                    DataCell(
                      Text(
                        'Availability',
                        style: TextStyle(color: cs.onSurface),
                      ),
                    ),
                    ...list.map(
                      (p) => DataCell(
                        Text(
                          p.inStock ? 'In Stock' : 'Out of Stock',
                          style: TextStyle(color: cs.onSurface),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
