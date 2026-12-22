import 'package:flutter/material.dart';
import '../services/shop_state.dart';
import 'product_detail_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();
  String _query = '';
  static const Color navyBlue = Color(0xFF001F54);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<Product> get _results {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return [];
    return catalogProducts.value.where((p) {
      return p.title.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q) ||
          p.brand.toLowerCase().contains(q) ||
          p.sku.toLowerCase().contains(q);
    }).toList();
  }

  List<Product> get _suggestions {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return [];
    return catalogProducts.value
        .where(
          (p) =>
              p.title.toLowerCase().contains(q) ||
              p.brand.toLowerCase().contains(q) ||
              p.category.toLowerCase().contains(q) ||
              p.sku.toLowerCase().contains(q),
        )
        .take(6)
        .toList();
  }

  void _runSearch(String text) {
    setState(() => _query = text);
    final trimmed = text.trim();
    if (trimmed.isNotEmpty && !recentSearches.value.contains(trimmed)) {
      recentSearches.value = [trimmed, ...recentSearches.value.take(5)];
    }
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    final suggestions = _suggestions;
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          cursorColor: Colors.white,
          decoration: const InputDecoration(
            hintText: 'Search wires, switches, SKU, brand...',
            hintStyle: TextStyle(color: Colors.white70),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
          ),
          onChanged: (v) => setState(() => _query = v),
          onSubmitted: _runSearch,
        ),
        actions: [
          if (_query.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _controller.clear();
                setState(() => _query = '');
              },
            ),
        ],
      ),
      body: _query.trim().isEmpty
          ? ValueListenableBuilder<List<String>>(
              valueListenable: recentSearches,
              builder: (context, searches, _) {
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const Text(
                      'Recent Searches',
                      style: TextStyle(
                        color: navyBlue,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: searches
                          .map(
                            (s) => ActionChip(
                              label: Text(
                                s,
                                style: const TextStyle(color: navyBlue),
                              ),
                              backgroundColor: Colors.white,
                              side: BorderSide(
                                color: navyBlue.withValues(alpha: 0.3),
                              ),
                              onPressed: () {
                                _controller.text = s;
                                _runSearch(s);
                              },
                            ),
                          )
                          .toList(),
                    ),
                  ],
                );
              },
            )
          : results.isEmpty
          ? const Center(
              child: Text(
                'No matching products found',
                style: TextStyle(color: navyBlue),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: suggestions.isEmpty ? 0 : 74,
                  child: suggestions.isEmpty
                      ? null
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                          scrollDirection: Axis.horizontal,
                          itemCount: suggestions.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final p = suggestions[index];
                            return ActionChip(
                              label: Text(p.title),
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ProductDetailPage(product: p),
                                ),
                              ),
                            );
                          },
                        ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: results.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final p = results[index];
                      return ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: navyBlue.withValues(alpha: 0.2),
                          ),
                        ),
                        leading: Image.network(
                          p.imageUrl,
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.electrical_services,
                            color: navyBlue,
                          ),
                        ),
                        title: Text(
                          p.title,
                          style: const TextStyle(color: navyBlue),
                        ),
                        subtitle: Text(
                          '${p.brand} • ${p.price}',
                          style: TextStyle(
                            color: navyBlue.withValues(alpha: 0.7),
                          ),
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductDetailPage(product: p),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
