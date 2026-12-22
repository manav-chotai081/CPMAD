import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../services/app_settings.dart';
import '../services/auth_state.dart';
import '../services/shop_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_footer.dart';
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
  bool _showingPopup = false;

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
    pendingPopupNotifications.addListener(_checkPendingPopup);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkPendingPopup());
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

  Future<void> _checkPendingPopup() async {
    if (!mounted || _showingPopup || Firebase.apps.isEmpty || !isLoggedIn.value) {
      return;
    }
    if (ModalRoute.of(context)?.isCurrent != true) return;
    final items = List<Map<String, dynamic>>.from(
      pendingPopupNotifications.value,
    );
    if (items.isEmpty) return;

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || uid.isEmpty) return;

    _showingPopup = true;
    final ids = items
        .map((e) => (e['id'] as String?) ?? '')
        .where((id) => id.isNotEmpty)
        .toList();
    pendingPopupNotifications.value = [];
    await markNotificationsPopupShown(uid, ids);
    if (!mounted) {
      _showingPopup = false;
      return;
    }

    final preview = items.take(3).toList();
    final hasOrderUpdate = preview.any((e) => e['type'] == 'order_status');
    final targetRoute = (preview.length == 1 && hasOrderUpdate)
        ? '/orders'
        : '/notifications';

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Row(
          children: [
            Icon(
              hasOrderUpdate
                  ? Icons.local_shipping_outlined
                  : Icons.new_releases_outlined,
              color: navyBlue,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                preview.length == 1
                    ? (preview.first['title'] as String?) ?? 'New Update'
                    : '${items.length} New Updates',
                style: const TextStyle(
                  color: navyBlue,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: preview
              .map(
                (n) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (preview.length > 1)
                        Text(
                          (n['title'] as String?) ?? '',
                          style: const TextStyle(
                            color: navyBlue,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      Text(
                        (n['body'] as String?) ?? '',
                        style: TextStyle(
                          color: navyBlue.withValues(alpha: 0.8),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Dismiss'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: navyBlue,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              markNotificationsPopupShown(uid, ids, markRead: true);
              Navigator.pop(ctx);
              Navigator.pushNamed(context, targetRoute);
            },
            child: Text(
              targetRoute == '/orders' ? 'View Orders' : 'View Notifications',
            ),
          ),
        ],
      ),
    );
    _showingPopup = false;
  }

  @override
  void dispose() {
    pendingPopupNotifications.removeListener(_checkPendingPopup);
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
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      drawer: Drawer(
        backgroundColor: Theme.of(context).cardColor,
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
                      child: Image.asset(
                        'assets/images/app_logo.png',
                        width: 42,
                        height: 42,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tr('app_title'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: Icon(Icons.category_outlined, color: cs.onSurface),
              title: Text(
                tr('categories'),
                style: TextStyle(color: cs.onSurface),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/categories');
              },
            ),
            ListTile(
              leading: Icon(Icons.receipt_long_outlined, color: cs.onSurface),
              title: Text(tr('my_orders'), style: TextStyle(color: cs.onSurface)),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/orders');
              },
            ),
            ListTile(
              leading: Icon(Icons.location_on_outlined, color: cs.onSurface),
              title: Text(
                tr('addresses'),
                style: TextStyle(color: cs.onSurface),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/addresses');
              },
            ),
            ListTile(
              leading: Icon(Icons.notifications_none, color: cs.onSurface),
              title: Text(
                tr('notifications'),
                style: TextStyle(color: cs.onSurface),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/notifications');
              },
            ),
            ListTile(
              leading: Icon(Icons.local_offer_outlined, color: cs.onSurface),
              title: Text(
                tr('offers'),
                style: TextStyle(color: cs.onSurface),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/offers');
              },
            ),
            ListTile(
              leading: Icon(Icons.history, color: cs.onSurface),
              title: Text(
                tr('recently_viewed'),
                style: TextStyle(color: cs.onSurface),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/recently-viewed');
              },
            ),
            ListTile(
              leading: Icon(Icons.help_outline, color: cs.onSurface),
              title: Text(
                tr('help_support'),
                style: TextStyle(color: cs.onSurface),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/help');
              },
            ),
            ListTile(
              leading: Icon(Icons.phone_outlined, color: cs.onSurface),
              title: Text(
                tr('contact_us'),
                style: TextStyle(color: cs.onSurface),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/contact');
              },
            ),
            ListTile(
              leading: Icon(Icons.quiz_outlined, color: cs.onSurface),
              title: Text(tr('faqs'), style: TextStyle(color: cs.onSurface)),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/faq');
              },
            ),
            ListTile(
              leading: Icon(Icons.info_outline, color: cs.onSurface),
              title: Text(tr('about_us'), style: TextStyle(color: cs.onSurface)),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/about');
              },
            ),
            ListTile(
              leading: Icon(Icons.policy_outlined, color: cs.onSurface),
              title: Text(tr('policies'), style: TextStyle(color: cs.onSurface)),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/policies');
              },
            ),
            ListTile(
              leading: Icon(Icons.settings_outlined, color: cs.onSurface),
              title: Text(tr('settings'), style: TextStyle(color: cs.onSurface)),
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
                  leading: Icon(
                    Icons.admin_panel_settings_outlined,
                    color: cs.onSurface,
                  ),
                  title: Text(
                    tr('admin_portal'),
                    style: TextStyle(
                      color: cs.onSurface,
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
        title: Text(
          tr('app_title'),
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        actions: [
          IconButton(
            tooltip: 'Search products',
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
            tooltip: tr('wishlist'),
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            icon: const Icon(Icons.favorite_border, size: 22),
            onPressed: () => Navigator.pushNamed(context, '/wishlist'),
          ),
          IconButton(
            tooltip: tr('cart'),
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            icon: const Icon(Icons.shopping_cart_outlined, size: 22),
            onPressed: () => Navigator.pushNamed(context, '/cart'),
          ),
          IconButton(
            tooltip: tr('account'),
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
            // Quick Search Bar
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => Navigator.pushNamed(context, '/search'),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: cs.onSurface.withValues(alpha: 0.14),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search, color: cs.onSurface, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        tr('search_hint'),
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: cs.onSurface.withValues(alpha: 0.65),
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.tune,
                      color: AppColors.electricBlue,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Promotional Hero Banner Slider
            LayoutBuilder(
              builder: (context, constraints) {
                final bannerHeight = (constraints.maxWidth * 0.45).clamp(
                  220.0,
                  480.0,
                );
                return ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    height: bannerHeight,
                    width: double.infinity,
                    color: Theme.of(context).cardColor,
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
                              onTap: () =>
                                  Navigator.pushNamed(context, '/products'),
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
                                final prev =
                                    (_bannerIndex -
                                        1 +
                                        _dashboardBanners.length) %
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
                                    (_bannerIndex + 1) %
                                    _dashboardBanners.length;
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
                            children: List.generate(_dashboardBanners.length, (
                              i,
                            ) {
                              final active = i == _bannerIndex;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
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
                Expanded(
                  child: Text(
                    tr('shop_by_category'),
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: cs.onSurface,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/categories'),
                  child: Text(
                    tr('all'),
                    style: TextStyle(
                      color: cs.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 44,
              child: ValueListenableBuilder<List<String>>(
                valueListenable: appCategories,
                builder: (context, cats, _) {
                  final list = cats.isNotEmpty
                      ? cats
                      : const [
                          'Wires & Cables',
                          'Switches',
                          'Lighting',
                          'Appliances',
                          'Protection',
                          'Tools',
                        ];
                  return ListView(
                    scrollDirection: Axis.horizontal,
                    children: list
                        .map(
                          (c) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ActionChip(
                              backgroundColor: Theme.of(context).cardColor,
                              side: BorderSide(
                                color: cs.onSurface.withValues(alpha: 0.22),
                              ),
                              label: Text(
                                c,
                                style: TextStyle(color: cs.onSurface),
                              ),
                              onPressed: () => Navigator.pushNamed(
                                context,
                                '/products',
                                arguments: {'category': c},
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            // Trending Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    tr('trending_now'),
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: cs.onSurface,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/products'),
                  child: Text(
                    tr('view_all'),
                    style: TextStyle(
                      color: cs.primary,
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
                        Expanded(
                          child: Text(
                            tr('best_deals'),
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: cs.onSurface,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              Navigator.pushNamed(context, '/products'),
                          child: Text(
                            tr('view_all'),
                            style: TextStyle(
                              color: cs.primary,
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
            // Special Offers Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.navyBlue, AppColors.electricBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) => Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: constraints.maxWidth,
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.local_offer,
                                color: AppColors.highlightYellow,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'Special Electrical Offers',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Save up to 15% with promo codes & special deals',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.highlightYellow,
                        foregroundColor: AppColors.navyBlue,
                      ),
                      onPressed: () => Navigator.pushNamed(context, '/offers'),
                      child: const Text(
                        'View Offers →',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ValueListenableBuilder<List<Product>>(
              valueListenable: recentlyViewedProducts,
              builder: (context, viewed, _) {
                if (viewed.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    SectionHeader(
                      title: 'Recently Viewed',
                      actionLabel: 'View All',
                      onAction: () =>
                          Navigator.pushNamed(context, '/recently-viewed'),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 332,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: viewed.take(6).length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, i) {
                          final product = viewed[i];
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
            const SectionHeader(title: 'Featured Brands'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  ['Havells', 'Philips', 'Anchor', 'Crompton', 'Schneider']
                      .map(
                        (b) => Chip(
                          backgroundColor: cs.onSurface.withValues(alpha: 0.08),
                          label: Text(
                            b,
                            style: TextStyle(
                              color: cs.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                      .toList(),
            ),
            const AppFooter(),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex.clamp(0, 2),
        onTap: (index) {
          setState(() => _selectedIndex = index);
          switch (index) {
            case 0:
              break;
            case 1:
              Navigator.pushNamed(context, '/products');
              break;
            case 2:
              Navigator.pushNamed(context, '/account');
              break;
          }
        },
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.home), label: tr('home')),
          BottomNavigationBarItem(
            icon: const Icon(Icons.inventory_2_outlined),
            label: tr('products'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            label: tr('account'),
          ),
        ],
      ),
    );
  }
}
