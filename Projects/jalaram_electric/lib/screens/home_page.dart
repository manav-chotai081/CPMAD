import 'dart:async';
import 'package:flutter/material.dart';
import '../services/auth_state.dart';
import '../services/shop_state.dart';
import '../widgets/product_card.dart';
import 'product_detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  int _bannerIndex = 0;
  late final PageController _bannerController;
  Timer? _bannerTimer;

  static const Color navyBlue = Color(0xFF001F54);

  static const List<String> _dashboardBanners = [
    'https://res.cloudinary.com/dbyrxmnjo/image/upload/v1797052118/dashborad_5_fj9cei.webp',
    'https://res.cloudinary.com/dbyrxmnjo/image/upload/v1797052365/dashborad_4_pvbnbi.webp',
    'https://res.cloudinary.com/dbyrxmnjo/image/upload/v1797052609/dashborad_1_ru82d9.webp',
    'https://res.cloudinary.com/dbyrxmnjo/image/upload/v1797052609/dashborad_2_chp2c6.webp',
    'https://res.cloudinary.com/dbyrxmnjo/image/upload/v1797052610/dashborad_3_lw6agj.webp',
  ];

  @override
  void initState() {
    super.initState();
    _bannerController = PageController();
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_bannerController.hasClients) return;
      final next = (_bannerIndex + 1) % _dashboardBanners.length;
      _bannerController.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    super.dispose();
  }

  Future<void> _onAddToCart(Product product) async {
    final added = await addToCart(product);
    if (!mounted) return;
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
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: navyBlue),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white,
                    child: ClipOval(
                      child: Image.asset('assets/images/app_logo.png', width: 42, height: 42),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Jalaram Electric',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.category_outlined, color: navyBlue),
              title: const Text(
                'All Categories',
                style: TextStyle(color: navyBlue),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/categories');
              },
            ),
            ListTile(
              leading: const Icon(Icons.compare_arrows, color: navyBlue),
              title: const Text(
                'Compare Products',
                style: TextStyle(color: navyBlue),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/compare');
              },
            ),
            ListTile(
              leading: const Icon(Icons.receipt_long_outlined, color: navyBlue),
              title: const Text('My Orders', style: TextStyle(color: navyBlue)),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/orders');
              },
            ),
            ListTile(
              leading: const Icon(Icons.location_on_outlined, color: navyBlue),
              title: const Text(
                'Manage Addresses',
                style: TextStyle(color: navyBlue),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/addresses');
              },
            ),
            ListTile(
              leading: const Icon(Icons.notifications_none, color: navyBlue),
              title: const Text(
                'Notifications',
                style: TextStyle(color: navyBlue),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/notifications');
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.request_quote_outlined,
                color: navyBlue,
              ),
              title: const Text(
                'Request a Quote',
                style: TextStyle(color: navyBlue),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/quote');
              },
            ),
            ListTile(
              leading: const Icon(Icons.help_outline, color: navyBlue),
              title: const Text(
                'Help & Support',
                style: TextStyle(color: navyBlue),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/help');
              },
            ),
            ListTile(
              leading: const Icon(Icons.phone_outlined, color: navyBlue),
              title: const Text(
                'Contact Us',
                style: TextStyle(color: navyBlue),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/contact');
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline, color: navyBlue),
              title: const Text('About Us', style: TextStyle(color: navyBlue)),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/about');
              },
            ),
            ListTile(
              leading: const Icon(Icons.policy_outlined, color: navyBlue),
              title: const Text('Policies', style: TextStyle(color: navyBlue)),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/policies');
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined, color: navyBlue),
              title: const Text('Settings', style: TextStyle(color: navyBlue)),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/settings');
              },
            ),
            ValueListenableBuilder<String>(
              valueListenable: currentUserRole,
              builder: (context, role, _) {
                if (role != 'owner' && role != 'admin' && role != 'staff') {
                  return const SizedBox.shrink();
                }
                return ListTile(
                  leading: const Icon(
                    Icons.admin_panel_settings_outlined,
                    color: navyBlue,
                  ),
                  title: const Text(
                    'Admin & POS Portal',
                    style: TextStyle(
                      color: navyBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/admin');
                  },
                );
              },
            ),
          ],
        ),
      ),
      appBar: AppBar(
        titleSpacing: 4,
        title: const Text(
          'Jalaram Electric',
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        actions: [
          IconButton(
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            icon: const Icon(Icons.search, size: 22),
            onPressed: () => Navigator.pushNamed(context, '/search'),
          ),
          ValueListenableBuilder<bool>(
            valueListenable: isLoggedIn,
            builder: (context, loggedIn, _) {
              if (loggedIn) return const SizedBox.shrink();
              return TextButton(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  minimumSize: const Size(0, 36),
                ),
                onPressed: () => Navigator.pushNamed(context, '/signin'),
                child: const Text(
                  'Sign In / Up',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              );
            },
          ),
          IconButton(
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            icon: const Icon(Icons.favorite_border, size: 22),
            onPressed: () => Navigator.pushNamed(context, '/wishlist'),
          ),
          IconButton(
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            icon: const Icon(Icons.shopping_cart_outlined, size: 22),
            onPressed: () => Navigator.pushNamed(context, '/cart'),
          ),
          IconButton(
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            icon: const Icon(Icons.person_outline, size: 22),
            onPressed: () => Navigator.pushNamed(context, '/account'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Promotional Hero Banner Slider
            LayoutBuilder(
              builder: (context, constraints) {
                final bannerHeight =
                    (constraints.maxWidth * 0.45).clamp(220.0, 480.0);
                return ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    height: bannerHeight,
                    width: double.infinity,
                    color: Colors.white,
                child: Stack(
                  children: [
                    PageView.builder(
                      controller: _bannerController,
                      itemCount: _dashboardBanners.length,
                      onPageChanged: (idx) {
                        if (mounted) setState(() => _bannerIndex = idx);
                      },
                      itemBuilder: (context, idx) {
                        return GestureDetector(
                          onTap: () => Navigator.pushNamed(context, '/products'),
                          child: Image.network(
                            _dashboardBanners[idx],
                            fit: BoxFit.contain,
                            width: double.infinity,
                            height: double.infinity,
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return Container(
                                color: navyBlue.withValues(alpha: 0.08),
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    color: navyBlue,
                                  ),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      navyBlue,
                                      navyBlue.withValues(alpha: 0.85),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                padding: const EdgeInsets.all(22),
                                child: const Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Premium Electrical Products',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          SizedBox(height: 6),
                                          Text(
                                            'for a Brighter Tomorrow',
                                            style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      Icons.bolt,
                                      size: 64,
                                      color: Colors.white24,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                    // Previous / Next arrows
                    Positioned(
                      left: 8,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: IconButton(
                          onPressed: () {
                            final prev = (_bannerIndex - 1 + _dashboardBanners.length) %
                                _dashboardBanners.length;
                            _bannerController.animateToPage(
                              prev,
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeInOut,
                            );
                          },
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black38,
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.chevron_left),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 8,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: IconButton(
                          onPressed: () {
                            final next =
                                (_bannerIndex + 1) % _dashboardBanners.length;
                            _bannerController.animateToPage(
                              next,
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeInOut,
                            );
                          },
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black38,
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.chevron_right),
                        ),
                      ),
                    ),
                    // Dot indicators
                    Positioned(
                      bottom: 10,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_dashboardBanners.length, (i) {
                          final active = i == _bannerIndex;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: active ? 20 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: active ? Colors.white : Colors.white54,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),
                );
              },
            ),
            const SizedBox(height: 20),

            // Categories Quick Strip
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Shop by Category',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: navyBlue,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/categories'),
                  child: const Text(
                    'All',
                    style: TextStyle(
                      color: navyBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children:
                    [
                          'Wires & Cables',
                          'Switches',
                          'Lighting',
                          'Appliances',
                          'Protection',
                          'Tools',
                        ]
                        .map(
                          (c) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ActionChip(
                              backgroundColor: Colors.white,
                              side: BorderSide(
                                color: navyBlue.withValues(alpha: 0.25),
                              ),
                              label: Text(
                                c,
                                style: const TextStyle(color: navyBlue),
                              ),
                              onPressed: () =>
                                  Navigator.pushNamed(context, '/products'),
                            ),
                          ),
                        )
                        .toList(),
              ),
            ),
            const SizedBox(height: 20),

            // Trending Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Trending Now',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: navyBlue,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/products'),
                  child: const Text(
                    'See all',
                    style: TextStyle(
                      color: navyBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ValueListenableBuilder<List<Product>>(
              valueListenable: catalogProducts,
              builder: (context, products, _) {
                final active = products.where((p) => !p.archived).toList();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 356,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: active.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final product = active[index];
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
                                builder: (_) =>
                                    ProductDetailPage(product: product),
                              ),
                            ),
                            onAddToCart: () => _onAddToCart(product),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Best Deals',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: navyBlue,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              Navigator.pushNamed(context, '/products'),
                          child: const Text(
                            'See all',
                            style: TextStyle(
                              color: navyBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 356,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: active.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final product = active[active.length - 1 - index];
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
                                builder: (_) =>
                                    ProductDetailPage(product: product),
                              ),
                            ),
                            onAddToCart: () => _onAddToCart(product),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            const Text(
              'Featured Brands',
              style: TextStyle(
                color: navyBlue,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  ['Havells', 'Philips', 'Anchor', 'Crompton', 'Schneider']
                      .map(
                        (b) => Chip(
                          backgroundColor: navyBlue.withValues(alpha: 0.06),
                          label: Text(
                            b,
                            style: const TextStyle(
                              color: navyBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                      .toList(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() => _selectedIndex = index);
          switch (index) {
            case 0:
              break;
            case 1:
              Navigator.pushNamed(context, '/products');
              break;
            case 2:
              Navigator.pushNamed(context, '/services');
              break;
            case 3:
              Navigator.pushNamed(context, '/account');
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2_outlined),
            label: 'Products',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.build_outlined),
            label: 'Services',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}
