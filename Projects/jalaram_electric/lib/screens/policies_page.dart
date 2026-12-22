import 'package:flutter/material.dart';
import '../config/store_config.dart';
import '../services/app_settings.dart';
import '../widgets/app_footer.dart';

class PoliciesPage extends StatefulWidget {
  const PoliciesPage({super.key});

  @override
  State<PoliciesPage> createState() => _PoliciesPageState();
}

class _PoliciesPageState extends State<PoliciesPage> {
  static const Color navyBlue = Color(0xFF0B1F45);
  static const Color electricBlue = Color(0xFF1677E8);
  static const Color bgGrey = Color(0xFFF5F7FA);
  static const Color borderGrey = Color(0xFFE2E6ED);

  int? _expandedIndex = 0;
  bool _routeArgLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_routeArgLoaded) return;
    _routeArgLoaded = true;
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final section = args?['section'] as int?;
    if (section != null && section >= 0 && section < 5) {
      _expandedIndex = section;
    }
  }

  List<_PolicySection> _buildPolicies() => [
    _PolicySection(
      title: tr('privacy_policy'),
      icon: Icons.lock_outline,
      summary:
          'Your personal data is encrypted and used only for order fulfillment.',
      points: [
        'We collect only the account, contact, and delivery address details needed to process and deliver your orders.',
        'Customer records, carts, wishlists, and order histories are isolated per authenticated account.',
        'For privacy or account inquiries, reach us at ${StoreConfig.email} or ${StoreConfig.phone}.',
      ],
    ),
    _PolicySection(
      title: tr('terms_conditions'),
      icon: Icons.gavel_outlined,
      summary: 'All purchases are subject to standard shop terms and GST billing.',
      points: [
        'All orders placed on ${StoreConfig.brandName} use Cash on Delivery (COD) with payment collected upon delivery.',
        'Order prices, applicable discounts, delivery fees, and GST-inclusive totals are validated server-side during checkout.',
        'Invoices are issued with applicable GST details for completed purchases.',
      ],
    ),
    _PolicySection(
      title: tr('shipping_policy'),
      icon: Icons.local_shipping_outlined,
      summary:
          'Free delivery on orders ₹999+. Standard delivery within 1–3 business days.',
      points: [
        'Store Pickup is available at zero delivery charge during ${StoreConfig.businessHours}.',
        'Home Delivery is free on qualifying orders of ₹999 or above; standard delivery charges apply below the threshold.',
        'Track active shipments from My Orders → Order Details → Track Order.',
      ],
    ),
    _PolicySection(
      title: tr('cancellation_returns'),
      icon: Icons.assignment_return_outlined,
      summary:
          'Orders can be cancelled before dispatch. 7-day return on unused items.',
      points: [
        'Pre-dispatch orders can be cancelled from My Orders → Order Details → Cancel Order.',
        'Unused electrical items in original packaging are eligible for a 7-day return request via Order Details → Return / Refund.',
        'For collected COD orders approved for return, refund records are tracked under Payment & Refund Status.',
      ],
    ),
    _PolicySection(
      title: tr('warranty_policy'),
      icon: Icons.verified_user_outlined,
      summary:
          'Manufacturer warranty applies as per brand terms on all electricals.',
      points: [
        'Brand warranty coverage, duration, and service terms depend on the respective product manufacturer.',
        'Keep your Tax Invoice from Order Details handy when requesting manufacturer warranty support.',
        'Contact ${StoreConfig.brandName} via Contact Us if you need assistance locating brand service details.',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageBg = isDark ? const Color(0xFF0B1220) : Colors.white;
    final bannerBg = isDark ? const Color(0xFF10192D) : bgGrey;
    final cardBg = isDark ? const Color(0xFF131D33) : Colors.white;
    final expandedBg = isDark
        ? const Color(0xFF192744)
        : electricBlue.withValues(alpha: 0.05);
    final headingColor = isDark ? Colors.white : navyBlue;
    final bodyColor = isDark
        ? Colors.white70
        : navyBlue.withValues(alpha: 0.78);
    final dividerColor = isDark ? const Color(0xFF26344E) : borderGrey;

    final policies = _buildPolicies();

    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        backgroundColor: navyBlue,
        foregroundColor: Colors.white,
        elevation: 0,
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
        title: Text(
          tr('policies'),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: double.infinity,
              color: bannerBg,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr('policies'),
                        style: TextStyle(
                          color: headingColor,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        tr('policies_subtitle'),
                        style: TextStyle(color: bodyColor, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 28,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: dividerColor),
                      boxShadow: [
                        BoxShadow(
                          color: navyBlue.withValues(alpha: 0.04),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: List.generate(policies.length, (index) {
                        final item = policies[index];
                        final isExpanded = _expandedIndex == index;
                        return Column(
                          children: [
                            _PolicyAccordionTile(
                              item: item,
                              isExpanded: isExpanded,
                              headingColor: headingColor,
                              bodyColor: bodyColor,
                              expandedBg: expandedBg,
                              isDark: isDark,
                              onToggle: () {
                                setState(() {
                                  _expandedIndex = isExpanded ? null : index;
                                });
                              },
                            ),
                            if (index < policies.length - 1)
                              Divider(height: 1, color: dividerColor),
                          ],
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),
            const AppFooter(margin: EdgeInsets.only(top: 12)),
          ],
        ),
      ),
    );
  }
}

class _PolicySection {
  final String title;
  final IconData icon;
  final String summary;
  final List<String> points;

  const _PolicySection({
    required this.title,
    required this.icon,
    required this.summary,
    required this.points,
  });
}

class _PolicyAccordionTile extends StatefulWidget {
  final _PolicySection item;
  final bool isExpanded;
  final Color headingColor;
  final Color bodyColor;
  final Color expandedBg;
  final bool isDark;
  final VoidCallback onToggle;

  const _PolicyAccordionTile({
    required this.item,
    required this.isExpanded,
    required this.headingColor,
    required this.bodyColor,
    required this.expandedBg,
    required this.isDark,
    required this.onToggle,
  });

  @override
  State<_PolicyAccordionTile> createState() => _PolicyAccordionTileState();
}

class _PolicyAccordionTileState extends State<_PolicyAccordionTile> {
  static const Color electricBlue = Color(0xFF1677E8);
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final hoverColor = widget.isDark
        ? Colors.white.withValues(alpha: 0.04)
        : const Color(0xFFF5F7FA);

    return Semantics(
      button: true,
      expanded: widget.isExpanded,
      label: widget.item.title,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          color: widget.isExpanded
              ? widget.expandedBg
              : (_hovered ? hoverColor : Colors.transparent),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                onTap: widget.onToggle,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 18,
                  ),
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        width: 4,
                        height: 20,
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          color: widget.isExpanded
                              ? electricBlue
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      Icon(
                        widget.item.icon,
                        size: 20,
                        color: widget.isExpanded
                            ? electricBlue
                            : widget.headingColor,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          widget.item.title,
                          style: TextStyle(
                            color: widget.headingColor,
                            fontSize: 15.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      AnimatedRotation(
                        turns: widget.isExpanded ? 0.5 : 0.0,
                        duration: const Duration(milliseconds: 180),
                        child: Icon(
                          Icons.keyboard_arrow_down,
                          color: widget.isExpanded
                              ? electricBlue
                              : widget.headingColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedCrossFade(
                firstChild: const SizedBox.shrink(),
                secondChild: Padding(
                  padding: const EdgeInsets.fromLTRB(52, 0, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.item.summary,
                        style: TextStyle(
                          color: widget.headingColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...widget.item.points.map(
                        (pt) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 6),
                                child: Icon(
                                  Icons.circle,
                                  size: 6,
                                  color: electricBlue,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  pt,
                                  style: TextStyle(
                                    color: widget.bodyColor,
                                    fontSize: 13.5,
                                    height: 1.55,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          foregroundColor: electricBlue,
                        ),
                        onPressed: () =>
                            Navigator.pushNamed(context, '/contact'),
                        icon: const Icon(Icons.support_agent_outlined, size: 16),
                        label: Text(
                          tr('contact_us'),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
                crossFadeState: widget.isExpanded
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 180),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
