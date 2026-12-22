import 'package:flutter/material.dart';
import '../../services/auth_state.dart';
import 'admin_analytics_page.dart';
import 'admin_categories_page.dart';
import 'admin_coupons_page.dart';
import 'admin_customers_page.dart';
import 'admin_dashboard_page.dart';
import 'admin_inventory_page.dart';
import 'admin_orders_page.dart';
import 'admin_payments_page.dart';
import 'admin_products_page.dart';
import 'admin_profile_page.dart';
import 'admin_reviews_page.dart';
import 'admin_settings_page.dart';
import 'admin_verification_gate.dart';

class AdminShellPage extends StatefulWidget {
  const AdminShellPage({super.key});

  @override
  State<AdminShellPage> createState() => _AdminShellPageState();
}

class _AdminShellPageState extends State<AdminShellPage> {
  static const Color navyBlue = Color(0xFF001F54);
  int _selectedIndex = 0;
  final List<int> _tabHistory = [0];

  void _selectTab(int index) {
    if (index == _selectedIndex) return;
    setState(() {
      _selectedIndex = index;
      _tabHistory.add(index);
    });
  }

  void _handleBack() {
    if (_tabHistory.length > 1) {
      setState(() {
        _tabHistory.removeLast();
        _selectedIndex = _tabHistory.last;
      });
      return;
    }
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(context, '/');
    }
  }

  static const List<Map<String, dynamic>> _navItems = [
    {'label': 'Dashboard', 'icon': Icons.pie_chart_outline},
    {'label': 'Products', 'icon': Icons.inventory_2_outlined},
    {'label': 'Inventory', 'icon': Icons.warehouse_outlined},
    {'label': 'Categories', 'icon': Icons.local_offer_outlined},
    {'label': 'Orders', 'icon': Icons.shopping_cart_outlined},
    {'label': 'Customers', 'icon': Icons.people_outline},
    {'label': 'Reviews', 'icon': Icons.star_outline},
    {'label': 'Coupons', 'icon': Icons.percent},
    {'label': 'Analytics', 'icon': Icons.insights_outlined},
    {'label': 'Payments', 'icon': Icons.payments_outlined},
    {'label': 'Settings', 'icon': Icons.settings_outlined},
    {'label': 'Profile', 'icon': Icons.admin_panel_settings_outlined},
  ];

  final List<Widget> _pages = const [
    AdminDashboardPage(),
    AdminProductsPage(),
    AdminInventoryPage(),
    AdminCategoriesPage(),
    AdminOrdersPage(),
    AdminCustomersPage(),
    AdminReviewsPage(),
    AdminCouponsPage(),
    AdminAnalyticsPage(),
    AdminPaymentsPage(),
    AdminSettingsPage(),
    AdminProfilePage(),
  ];

  Widget _buildSidebar({bool inDrawer = false}) {
    final fg = Theme.of(context).colorScheme.onSurface;
    return Material(
      color: Theme.of(context).cardColor,
      child: Container(
        width: 230,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.bolt, color: fg, size: 28),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Jalaram Admin',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: fg,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.separated(
                itemCount: _navItems.length,
                separatorBuilder: (_, _) => const SizedBox(height: 4),
                itemBuilder: (context, index) {
                  final item = _navItems[index];
                  final active = _selectedIndex == index;
                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () {
                      _selectTab(index);
                      if (inDrawer) Navigator.pop(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: active ? navyBlue : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            item['icon'] as IconData,
                            size: 20,
                            color: active
                                ? Colors.white
                                : fg.withValues(alpha: 0.75),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              item['label'] as String,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: active
                                    ? Colors.white
                                    : fg.withValues(alpha: 0.85),
                                fontWeight: active
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const Divider(),
            ListTile(
              leading: Icon(
                Icons.storefront_outlined,
                color: fg.withValues(alpha: 0.8),
              ),
              title: Text('Back to Store', style: TextStyle(color: fg)),
              onTap: () =>
                  Navigator.pushNamedAndRemoveUntil(context, '/', (r) => false),
            ),
            ListTile(
              leading: Icon(
                Icons.logout,
                color: fg.withValues(alpha: 0.8),
              ),
              title: Text('Logout', style: TextStyle(color: fg)),
              onTap: () async {
                await signOutUser();
                if (!mounted) return;
                Navigator.pushNamedAndRemoveUntil(context, '/', (r) => false);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: currentUserRole,
      builder: (context, role, _) {
        if (!isStaffOrAbove) {
          return Scaffold(
            appBar: AppBar(title: const Text('Restricted Area')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.gpp_bad_outlined,
                      size: 72,
                      color: Colors.red.shade700,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Access Denied',
                      style: TextStyle(
                        color: navyBlue,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Owner, Admin, or Staff authorization is required.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: navyBlue.withValues(alpha: 0.75)),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/',
                        (r) => false,
                      ),
                      child: const Text('Return to Home'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return ValueListenableBuilder<bool>(
          valueListenable: adminSecondFactorVerified,
          builder: (context, verified, _) {
            if (!verified) {
              return Scaffold(
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                body: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: AdminVerificationCard(
                      onVerified: () {},
                      onCancel: () => Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/',
                        (r) => false,
                      ),
                    ),
                  ),
                ),
              );
            }
            return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 820;
            return Scaffold(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              appBar: isWide
                  ? null
                  : AppBar(
                      titleSpacing: 0,
                      leading: IconButton(
                        tooltip: 'Back',
                        onPressed: _handleBack,
                        icon: const Icon(Icons.arrow_back),
                      ),
                      title: Text(
                        _navItems[_selectedIndex]['label'] as String,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                      actions: [
                        Builder(
                          builder: (ctx) => IconButton(
                            tooltip: 'Menu',
                            onPressed: () => Scaffold.of(ctx).openDrawer(),
                            icon: const Icon(Icons.menu),
                          ),
                        ),
                      ],
                    ),
              drawer: isWide
                  ? null
                  : Drawer(
                      child: SafeArea(child: _buildSidebar(inDrawer: true)),
                    ),
              body: Row(
                children: [
                  if (isWide) _buildSidebar(),
                  Expanded(
                    child: Container(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      padding: const EdgeInsets.all(24),
                      child: _pages[_selectedIndex],
                    ),
                  ),
                ],
              ),
            );
          },
        );
          },
        );
      },
    );
  }
}
