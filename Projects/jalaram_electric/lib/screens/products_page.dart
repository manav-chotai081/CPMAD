import 'package:flutter/material.dart';
import '../services/shop_state.dart';
import '../widgets/product_card.dart';
import 'product_detail_page.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  static const Color navyBlue = Color(0xFF001F54);

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _selectedBrand = 'All';
  double? _maxPrice;
  bool _inStockOnly = false;
  String _selectedSort = 'Popularity';
  int _currentPage = 0;
  static const int _pageSize = 12;

  static const List<String> _brands = [
    'All',
    'Havells',
    'Philips',
    'Anchor',
    'Crompton',
    'Schneider',
  ];

  static const List<Map<String, dynamic>> _sortOptions = [
    {'label': 'Popularity', 'icon': Icons.star_outline},
    {'label': 'Price Low to High', 'icon': Icons.arrow_downward},
    {'label': 'Price High to Low', 'icon': Icons.arrow_upward},
    {'label': 'Newest First', 'icon': Icons.calendar_today_outlined},
    {'label': 'Best Rated', 'icon': Icons.star},
    {'label': 'Discount', 'icon': Icons.percent},
  ];

  bool _routeCategoryLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_routeCategoryLoaded) return;
    _routeCategoryLoaded = true;
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final category = args?['category'] as String?;
    if (category != null && category.isNotEmpty) {
      setState(() => _selectedCategory = category);
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Product> _applyFiltersAndSort(List<Product> source) {
    final q = _searchQuery.trim().toLowerCase();
    final filtered = source.where((p) {
      if (p.archived) return false;
      if (q.isNotEmpty &&
          !p.title.toLowerCase().contains(q) &&
          !p.brand.toLowerCase().contains(q) &&
          !p.sku.toLowerCase().contains(q) &&
          !p.category.toLowerCase().contains(q)) {
        return false;
      }
      if (_selectedCategory != 'All' && p.category != _selectedCategory) {
        return false;
      }
      if (_selectedBrand != 'All' && p.brand != _selectedBrand) return false;
      if (_maxPrice != null && p.numericPrice > _maxPrice!) return false;
      if (_inStockOnly && !p.inStock) return false;
      return true;
    }).toList();

    switch (_selectedSort) {
      case 'Price Low to High':
        filtered.sort((a, b) => a.numericPrice.compareTo(b.numericPrice));
      case 'Price High to Low':
        filtered.sort((a, b) => b.numericPrice.compareTo(a.numericPrice));
      case 'Best Rated':
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
      case 'Discount':
        filtered.sort((a, b) {
          final da =
              int.tryParse(a.discount.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
          final db =
              int.tryParse(b.discount.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
          return db.compareTo(da);
        });
      default:
        break;
    }
    return filtered;
  }

  Widget _buildFilterDrawer() {
    final highestPrice = catalogProducts.value.fold<int>(
      10000,
      (maxP, p) => p.numericPrice > maxP ? p.numericPrice : maxP,
    );
    final double catalogMax = (((highestPrice + 499) ~/ 500) * 500).toDouble();
    String tempCat = _selectedCategory;
    String tempBrand = _selectedBrand;
    double tempMax = (_maxPrice ?? catalogMax).clamp(200.0, catalogMax);
    bool tempInStock = _inStockOnly;

    return Drawer(
      backgroundColor: Colors.white,
      width: 320,
      child: SafeArea(
        child: StatefulBuilder(
          builder: (context, setDrawerState) => Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.filter_alt_outlined, color: navyBlue),
                              SizedBox(width: 8),
                              Text(
                                'Filter Products',
                                style: TextStyle(
                                  color: navyBlue,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          TextButton.icon(
                            onPressed: () => setDrawerState(() {
                              tempCat = 'All';
                              tempBrand = 'All';
                              tempMax = catalogMax;
                              tempInStock = false;
                            }),
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 18,
                              color: navyBlue,
                            ),
                            label: const Text(
                              'Clear All',
                              style: TextStyle(color: navyBlue),
                            ),
                          ),
                        ],
                      ),
                      const Divider(),
                      const Text(
                        'Category',
                        style: TextStyle(
                          color: navyBlue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ValueListenableBuilder<List<String>>(
                        valueListenable: appCategories,
                        builder: (context, cats, _) {
                          final allCats = ['All', ...cats];
                          return Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: allCats.map((c) {
                              final selected = tempCat == c;
                              return ChoiceChip(
                                label: Text(c),
                                selected: selected,
                                selectedColor: navyBlue,
                                backgroundColor: Colors.white,
                                labelStyle: TextStyle(
                                  color: selected ? Colors.white : navyBlue,
                                ),
                                side: BorderSide(
                                  color: navyBlue.withValues(alpha: 0.25),
                                ),
                                onSelected: (_) =>
                                    setDrawerState(() => tempCat = c),
                              );
                            }).toList(),
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Brand',
                        style: TextStyle(
                          color: navyBlue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _brands.map((b) {
                          final selected = tempBrand == b;
                          return ChoiceChip(
                            label: Text(b),
                            selected: selected,
                            selectedColor: navyBlue,
                            backgroundColor: Colors.white,
                            labelStyle: TextStyle(
                              color: selected ? Colors.white : navyBlue,
                            ),
                            side: BorderSide(
                              color: navyBlue.withValues(alpha: 0.25),
                            ),
                            onSelected: (_) =>
                                setDrawerState(() => tempBrand = b),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Price Range',
                            style: TextStyle(
                              color: navyBlue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '₹0 – ₹${tempMax.round()}',
                            style: const TextStyle(color: navyBlue),
                          ),
                        ],
                      ),
                      Slider(
                        value: tempMax,
                        min: 200,
                        max: catalogMax,
                        divisions: 49,
                        activeColor: navyBlue,
                        onChanged: (v) => setDrawerState(() => tempMax = v),
                      ),
                      CheckboxListTile(
                        value: tempInStock,
                        activeColor: navyBlue,
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'In Stock Only',
                          style: TextStyle(
                            color: navyBlue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onChanged: (v) =>
                            setDrawerState(() => tempInStock = v ?? false),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _selectedCategory = tempCat;
                        _selectedBrand = tempBrand;
                        _maxPrice = tempMax;
                        _inStockOnly = tempInStock;
                        _currentPage = 0;
                      });
                      Navigator.pop(context);
                    },
                    child: const Text('Apply Filters'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      drawer: _buildFilterDrawer(),
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Navigator.pushReplacementNamed(context, '/');
            }
          },
        ),
        title: const Text('All Products'),
        actions: [
          IconButton(
            tooltip: 'Wishlist',
            icon: const Icon(Icons.favorite_border),
            onPressed: () => Navigator.pushNamed(context, '/wishlist'),
          ),
          IconButton(
            tooltip: 'Cart',
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () => Navigator.pushNamed(context, '/cart'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      hintText: 'Search wires, switches, brand, SKU...',
                      prefixIcon: const Icon(Icons.search, color: navyBlue),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: navyBlue),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() {
                                  _searchQuery = '';
                                  _currentPage = 0;
                                });
                              },
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    onChanged: (v) => setState(() {
                      _searchQuery = v;
                      _currentPage = 0;
                    }),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: navyBlue),
                  onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                  icon: const Icon(Icons.filter_alt_outlined, size: 18),
                  label: const Text('Filter'),
                ),
                const SizedBox(width: 6),
                PopupMenuButton<String>(
                  initialValue: _selectedSort,
                  color: Colors.white,
                  onSelected: (val) => setState(() {
                    _selectedSort = val;
                    _currentPage = 0;
                  }),
                  itemBuilder: (context) => _sortOptions.map((opt) {
                    final label = opt['label'] as String;
                    final icon = opt['icon'] as IconData;
                    final selected = _selectedSort == label;
                    return PopupMenuItem<String>(
                      value: label,
                      child: Row(
                        children: [
                          Icon(icon, size: 18, color: navyBlue),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              label,
                              style: TextStyle(
                                color: navyBlue,
                                fontWeight: selected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                          if (selected)
                            const Icon(Icons.check, size: 16, color: navyBlue),
                        ],
                      ),
                    );
                  }).toList(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: navyBlue.withValues(alpha: 0.4),
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.swap_vert, size: 18, color: navyBlue),
                        SizedBox(width: 6),
                        Text(
                          'Sort',
                          style: TextStyle(
                            color: navyBlue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(width: 2),
                        Icon(Icons.arrow_drop_down, size: 18, color: navyBlue),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ValueListenableBuilder<List<Product>>(
              valueListenable: catalogProducts,
              builder: (context, products, _) {
                final active = _applyFiltersAndSort(products);
                if (active.isEmpty) {
                  return const Center(
                    child: Text(
                      'No products match your search or filters.',
                      style: TextStyle(color: navyBlue),
                    ),
                  );
                }
                final totalPages = (active.length / _pageSize).ceil();
                final safePage = _currentPage.clamp(0, totalPages - 1);
                final start = safePage * _pageSize;
                final pageItems = active.skip(start).take(_pageSize).toList();
                return Column(
                  children: [
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 230,
                          mainAxisExtent: 356,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: pageItems.length,
                        itemBuilder: (context, index) {
                          final product = pageItems[index];
                    return ProductCard(
                      product: product,
                      title: product.title,
                      imageUrl: product.imageUrl,
                      badge: product.badge,
                      rating: product.rating,
                      reviews: product.reviews,
                      boughtText: product.boughtText,
                      price: product.price,
                      mrp: product.mrp,
                      discount: product.discount,
                      deliveryText: product.deliveryText,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductDetailPage(product: product),
                        ),
                      ),
                      onAddToCart: () async {
                        final added = await addToCart(product);
                        if (!context.mounted) return;
                        if (!added) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Please sign in first'),
                              backgroundColor: Colors.red.shade700,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                          Navigator.pushNamed(context, '/signin');
                          return;
                        }
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${product.title} added to cart'),
                            backgroundColor: navyBlue,
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                    );
                  },
                ),
                    ),
                    if (totalPages > 1)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            OutlinedButton(
                              onPressed: safePage > 0
                                  ? () => setState(() => _currentPage = safePage - 1)
                                  : null,
                              child: const Text('Previous'),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              child: Text(
                                'Page ${safePage + 1} of $totalPages',
                                style: const TextStyle(
                                  color: navyBlue,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            OutlinedButton(
                              onPressed: safePage < totalPages - 1
                                  ? () => setState(() => _currentPage = safePage + 1)
                                  : null,
                              child: const Text('Next'),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
