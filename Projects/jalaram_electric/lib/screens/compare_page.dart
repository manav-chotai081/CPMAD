import 'package:flutter/material.dart';
import '../services/shop_state.dart';

class ComparePage extends StatelessWidget {
  const ComparePage({super.key});

  static const Color navyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Compare Products')),
      body: ValueListenableBuilder<List<Product>>(
        valueListenable: compareItems,
        builder: (context, items, _) {
          final list = items.isEmpty ? sampleProducts.take(3).toList() : items;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(
                navyBlue.withValues(alpha: 0.08),
              ),
              columns: [
                const DataColumn(
                  label: Text(
                    'Feature',
                    style: TextStyle(
                      color: navyBlue,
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
                        style: const TextStyle(
                          color: navyBlue,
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
                    const DataCell(
                      Text('Price', style: TextStyle(color: navyBlue)),
                    ),
                    ...list.map(
                      (p) => DataCell(
                        Text(
                          p.price,
                          style: const TextStyle(
                            color: navyBlue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                DataRow(
                  cells: [
                    const DataCell(
                      Text('Category', style: TextStyle(color: navyBlue)),
                    ),
                    ...list.map(
                      (p) => DataCell(
                        Text(
                          p.category,
                          style: const TextStyle(color: navyBlue),
                        ),
                      ),
                    ),
                  ],
                ),
                DataRow(
                  cells: [
                    const DataCell(
                      Text('Brand', style: TextStyle(color: navyBlue)),
                    ),
                    ...list.map(
                      (p) => DataCell(
                        Text(p.brand, style: const TextStyle(color: navyBlue)),
                      ),
                    ),
                  ],
                ),
                DataRow(
                  cells: [
                    const DataCell(
                      Text('Rating', style: TextStyle(color: navyBlue)),
                    ),
                    ...list.map(
                      (p) => DataCell(
                        Text(
                          '${p.rating} ★',
                          style: const TextStyle(color: navyBlue),
                        ),
                      ),
                    ),
                  ],
                ),
                DataRow(
                  cells: [
                    const DataCell(
                      Text('Availability', style: TextStyle(color: navyBlue)),
                    ),
                    ...list.map(
                      (p) => DataCell(
                        Text(
                          p.inStock ? 'In Stock' : 'Out of Stock',
                          style: const TextStyle(color: navyBlue),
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
