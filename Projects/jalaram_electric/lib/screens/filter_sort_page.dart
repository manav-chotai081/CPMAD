import 'package:flutter/material.dart';

class FilterSortPage extends StatefulWidget {
  const FilterSortPage({super.key});

  @override
  State<FilterSortPage> createState() => _FilterSortPageState();
}

class _FilterSortPageState extends State<FilterSortPage> {
  static const Color navyBlue = Color(0xFF001F54);
  String _selectedCategory = 'All';
  String _selectedSort = 'Popularity';
  double _maxPrice = 5000;
  bool _inStockOnly = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Filter & Sort')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Sort By',
            style: TextStyle(color: navyBlue, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children:
                [
                      'Popularity',
                      'Price: Low to High',
                      'Price: High to Low',
                      'Newest',
                    ]
                    .map(
                      (s) => ChoiceChip(
                        label: Text(s),
                        selected: _selectedSort == s,
                        selectedColor: navyBlue,
                        labelStyle: TextStyle(
                          color: _selectedSort == s ? Colors.white : navyBlue,
                        ),
                        onSelected: (_) => setState(() => _selectedSort = s),
                      ),
                    )
                    .toList(),
          ),
          const SizedBox(height: 20),
          const Text(
            'Category',
            style: TextStyle(color: navyBlue, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children:
                [
                      'All',
                      'Wires & Cables',
                      'Lighting',
                      'Switches',
                      'Appliances',
                      'Protection',
                    ]
                    .map(
                      (c) => ChoiceChip(
                        label: Text(c),
                        selected: _selectedCategory == c,
                        selectedColor: navyBlue,
                        labelStyle: TextStyle(
                          color: _selectedCategory == c
                              ? Colors.white
                              : navyBlue,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedCategory = c),
                      ),
                    )
                    .toList(),
          ),
          const SizedBox(height: 20),
          Text(
            'Max Price: ₹${_maxPrice.round()}',
            style: const TextStyle(
              color: navyBlue,
              fontWeight: FontWeight.bold,
            ),
          ),
          Slider(
            value: _maxPrice,
            min: 200,
            max: 5000,
            divisions: 24,
            activeColor: navyBlue,
            onChanged: (v) => setState(() => _maxPrice = v),
          ),
          SwitchListTile(
            title: const Text(
              'In Stock Only',
              style: TextStyle(color: navyBlue),
            ),
            value: _inStockOnly,
            activeThumbColor: navyBlue,
            onChanged: (v) => setState(() => _inStockOnly = v),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Apply Filters'),
            ),
          ),
        ],
      ),
    );
  }
}
