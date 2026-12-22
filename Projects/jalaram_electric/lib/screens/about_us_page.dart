import 'package:flutter/material.dart';
import '../config/store_config.dart';
import '../services/shop_state.dart';
import '../widgets/app_footer.dart';

class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  static const Color navyBlue = Color(0xFF0B1F45);
  static const Color electricBlue = Color(0xFF1677E8);
  static const Color highlightYellow = Color(0xFFFFC107);
  static const Color bgGrey = Color(0xFFF5F7FA);
  static const Color borderGrey = Color(0xFFE2E6ED);

  static IconData _categoryIcon(String name) {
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
    return Icons.electrical_services_outlined;
  }

  static String _categorySummary(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('wire') || lower.contains('cable')) {
      return 'House wiring, multi-core, and heavy-duty electrical cables.';
    }
    if (lower.contains('switch')) {
      return 'Modular switches and plates built for everyday reliability.';
    }
    if (lower.contains('socket')) {
      return 'Power sockets and modular outlets for residential and commercial use.';
    }
    if (lower.contains('light') || lower.contains('led')) {
      return 'Energy-efficient LED bulbs, battens, and indoor lighting.';
    }
    if (lower.contains('fan') || lower.contains('appliance')) {
      return 'Ceiling fans and essential electrical appliances.';
    }
    if (lower.contains('mcb') || lower.contains('protect')) {
      return 'Circuit breakers and distribution protection components.';
    }
    if (lower.contains('tool')) {
      return 'Practical tools for electrical installation and maintenance.';
    }
    if (lower.contains('conduit')) {
      return 'Pipes, channels, and fittings for organized wiring.';
    }
    return 'Dependable electrical hardware and accessories for daily needs.';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageBg = isDark ? const Color(0xFF0B1220) : Colors.white;
    final sectionBg = isDark ? const Color(0xFF10192D) : bgGrey;
    final cardBg = isDark ? const Color(0xFF131D33) : Colors.white;
    final headingColor = isDark ? Colors.white : navyBlue;
    final bodyColor = isDark
        ? Colors.white70
        : navyBlue.withValues(alpha: 0.78);
    final cardBorder = isDark ? const Color(0xFF26344E) : borderGrey;

    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        backgroundColor: navyBlue,
        foregroundColor: Colors.white,
        title: const Text('About Us'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeroSection(
              context,
              sectionBg: sectionBg,
              cardBg: cardBg,
              cardBorder: cardBorder,
              headingColor: headingColor,
              bodyColor: bodyColor,
            ),
            _buildWhoWeAreSection(
              context,
              cardBg: cardBg,
              cardBorder: cardBorder,
              headingColor: headingColor,
              bodyColor: bodyColor,
            ),
            _buildMissionVisionSection(
              sectionBg: sectionBg,
              cardBg: cardBg,
              cardBorder: cardBorder,
              headingColor: headingColor,
              bodyColor: bodyColor,
            ),
            _buildWhyChooseSection(
              cardBg: cardBg,
              cardBorder: cardBorder,
              headingColor: headingColor,
              bodyColor: bodyColor,
            ),
            _buildCategoriesSection(
              context,
              sectionBg: sectionBg,
              cardBg: cardBg,
              cardBorder: cardBorder,
              headingColor: headingColor,
              bodyColor: bodyColor,
            ),
            _buildCommitmentSection(),
            _buildCtaSection(
              context,
              cardBg: cardBg,
              cardBorder: cardBorder,
              headingColor: headingColor,
              bodyColor: bodyColor,
            ),
            const AppFooter(margin: EdgeInsets.zero),
          ],
        ),
      ),
    );
  }

  Widget _sectionWrapper({
    required Widget child,
    Color? backgroundColor,
    EdgeInsetsGeometry padding = const EdgeInsets.symmetric(
      horizontal: 20,
      vertical: 42,
    ),
  }) {
    return Container(
      width: double.infinity,
      color: backgroundColor,
      padding: padding,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: child,
        ),
      ),
    );
  }

  Widget _buildHeroSection(
    BuildContext context, {
    required Color sectionBg,
    required Color cardBg,
    required Color cardBorder,
    required Color headingColor,
    required Color bodyColor,
  }) {
    return _sectionWrapper(
      backgroundColor: sectionBg,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 860;
          final textCol = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                children: [
                  InkWell(
                    onTap: () => Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/',
                      (r) => false,
                    ),
                    child: Text(
                      'Home',
                      style: TextStyle(
                        color: electricBlue,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text('/', style: TextStyle(color: bodyColor, fontSize: 13)),
                  Text(
                    'About Us',
                    style: TextStyle(
                      color: headingColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: electricBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: electricBlue.withValues(alpha: 0.25),
                  ),
                ),
                child: const Text(
                  'ABOUT JALARAM ELECTRIC',
                  style: TextStyle(
                    color: electricBlue,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Powering Connections with Quality and Trust',
                style: TextStyle(
                  color: headingColor,
                  fontSize: isWide ? 34 : 26,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 14),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Text(
                  '${StoreConfig.brandName} brings reliable electrical wires, switches, lighting, fans, and protection hardware together in one convenient shopping experience for homes, electricians, and businesses.',
                  style: TextStyle(
                    color: bodyColor,
                    fontSize: 15,
                    height: 1.6,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: navyBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                    ),
                    onPressed: () => Navigator.pushNamed(context, '/products'),
                    icon: const Icon(
                      Icons.bolt,
                      size: 18,
                      color: highlightYellow,
                    ),
                    label: const Text('Explore Products'),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: headingColor,
                      side: BorderSide(color: electricBlue),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                    ),
                    onPressed: () => Navigator.pushNamed(context, '/contact'),
                    icon: const Icon(
                      Icons.support_agent_outlined,
                      size: 18,
                      color: electricBlue,
                    ),
                    label: const Text('Contact Us'),
                  ),
                ],
              ),
            ],
          );

          final visualCol = Semantics(
            label: 'Jalaram Electric electrical hardware showcase',
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: cardBorder),
                boxShadow: [
                  BoxShadow(
                    color: navyBlue.withValues(alpha: 0.08),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: 16 / 10,
                  child: Image.asset(
                    'assets/images/auth_banner.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: navyBlue,
                      alignment: Alignment.center,
                      child: Image.asset(
                        'assets/images/app_logo.png',
                        height: 84,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );

          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 6, child: textCol),
                const SizedBox(width: 36),
                Expanded(flex: 5, child: visualCol),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              textCol,
              const SizedBox(height: 24),
              visualCol,
            ],
          );
        },
      ),
    );
  }

  Widget _buildWhoWeAreSection(
    BuildContext context, {
    required Color cardBg,
    required Color cardBorder,
    required Color headingColor,
    required Color bodyColor,
  }) {
    return _sectionWrapper(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 820;

          final brandPanel = Semantics(
            label: 'Jalaram Electric store identity and contact summary',
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cardBorder),
                boxShadow: [
                  BoxShadow(
                    color: navyBlue.withValues(alpha: 0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: bgGrey,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: borderGrey),
                        ),
                        child: Image.asset(
                          'assets/images/app_logo.png',
                          width: 44,
                          height: 44,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.bolt,
                            color: navyBlue,
                            size: 36,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              StoreConfig.brandName,
                              style: TextStyle(
                                color: headingColor,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Electrical Products & Hardware Store',
                              style: TextStyle(
                                color: electricBlue,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _infoLine(
                    Icons.location_on_outlined,
                    StoreConfig.address,
                    bodyColor,
                  ),
                  const SizedBox(height: 10),
                  _infoLine(Icons.phone_outlined, StoreConfig.phone, bodyColor),
                  const SizedBox(height: 10),
                  _infoLine(Icons.email_outlined, StoreConfig.email, bodyColor),
                  const SizedBox(height: 10),
                  _infoLine(
                    Icons.schedule_outlined,
                    StoreConfig.businessHours,
                    bodyColor,
                  ),
                ],
              ),
            ),
          );

          final textPanel = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Who We Are',
                style: TextStyle(
                  color: headingColor,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: 48,
                height: 3,
                decoration: BoxDecoration(
                  color: electricBlue,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '${StoreConfig.brandName} is an electrical products store focused on making essential wiring, switchgear, lighting, and electrical hardware easy to discover and order.',
                style: TextStyle(color: bodyColor, fontSize: 15, height: 1.65),
              ),
              const SizedBox(height: 12),
              Text(
                'We prioritize dependable product quality, transparent pricing, and attentive customer support so homeowners, contractors, and everyday shoppers can buy with confidence.',
                style: TextStyle(color: bodyColor, fontSize: 15, height: 1.65),
              ),
              const SizedBox(height: 12),
              Text(
                'From choosing the right wire gauge to checking stock availability and placing Cash on Delivery orders, our platform is designed for a straightforward, convenient shopping experience.',
                style: TextStyle(color: bodyColor, fontSize: 15, height: 1.65),
              ),
            ],
          );

          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 5, child: brandPanel),
                const SizedBox(width: 36),
                Expanded(flex: 6, child: textPanel),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              textPanel,
              const SizedBox(height: 24),
              brandPanel,
            ],
          );
        },
      ),
    );
  }

  Widget _infoLine(IconData icon, String text, Color textColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: electricBlue),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: textColor, fontSize: 13.5, height: 1.4),
          ),
        ),
      ],
    );
  }

  Widget _buildMissionVisionSection({
    required Color sectionBg,
    required Color cardBg,
    required Color cardBorder,
    required Color headingColor,
    required Color bodyColor,
  }) {
    return _sectionWrapper(
      backgroundColor: sectionBg,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 700;
          final missionCard = _HoverFeatureCard(
            cardBg: cardBg,
            cardBorder: cardBorder,
            icon: Icons.bolt,
            iconBg: navyBlue,
            iconColor: highlightYellow,
            title: 'Our Mission',
            titleColor: headingColor,
            description:
                'To supply dependable electrical products with transparent pricing, reliable service, and a convenient online ordering experience for every customer.',
            bodyColor: bodyColor,
          );
          final visionCard = _HoverFeatureCard(
            cardBg: cardBg,
            cardBorder: cardBorder,
            icon: Icons.visibility_outlined,
            iconBg: electricBlue,
            iconColor: Colors.white,
            title: 'Our Vision',
            titleColor: headingColor,
            description:
                'To become a trusted destination for electrical hardware and lighting through consistent product quality, responsive support, and continuous improvement.',
            bodyColor: bodyColor,
          );

          if (isWide) {
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: missionCard),
                  const SizedBox(width: 20),
                  Expanded(child: visionCard),
                ],
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              missionCard,
              const SizedBox(height: 16),
              visionCard,
            ],
          );
        },
      ),
    );
  }

  Widget _buildWhyChooseSection({
    required Color cardBg,
    required Color cardBorder,
    required Color headingColor,
    required Color bodyColor,
  }) {
    const items = [
      (
        icon: Icons.verified_outlined,
        title: 'Quality Products',
        desc:
            'Carefully curated electrical items designed for dependable everyday performance.',
      ),
      (
        icon: Icons.thumb_up_alt_outlined,
        title: 'Customer Satisfaction',
        desc:
            'Focused on clear product details and responsive assistance at every step.',
      ),
      (
        icon: Icons.shopping_bag_outlined,
        title: 'Convenient Shopping',
        desc:
            'Browse, compare specifications, save to wishlist, and order with Cash on Delivery.',
      ),
      (
        icon: Icons.local_shipping_outlined,
        title: 'Reliable Service',
        desc:
            'Structured order tracking, store pickup, and straightforward home delivery.',
      ),
      (
        icon: Icons.category_outlined,
        title: 'Wide Product Selection',
        desc:
            'Wires, switches, sockets, lighting, fans, MCBs, conduits, and tools in one place.',
      ),
      (
        icon: Icons.headset_mic_outlined,
        title: 'Customer Support',
        desc:
            'Direct contact options and dedicated order help.',
      ),
    ];

    return _sectionWrapper(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Why Choose Jalaram Electric?',
            style: TextStyle(
              color: headingColor,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: 48,
            height: 3,
            decoration: BoxDecoration(
              color: electricBlue,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final cols = w >= 960
                  ? 3
                  : w >= 600
                  ? 2
                  : 1;
              const spacing = 16.0;
              final cardWidth = (w - (cols - 1) * spacing) / cols;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: items
                    .map(
                      (item) => SizedBox(
                        width: cardWidth,
                        child: _HoverFeatureCard(
                          cardBg: cardBg,
                          cardBorder: cardBorder,
                          icon: item.icon,
                          iconBg: electricBlue.withValues(alpha: 0.12),
                          iconColor: electricBlue,
                          title: item.title,
                          titleColor: headingColor,
                          description: item.desc,
                          bodyColor: bodyColor,
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesSection(
    BuildContext context, {
    required Color sectionBg,
    required Color cardBg,
    required Color cardBorder,
    required Color headingColor,
    required Color bodyColor,
  }) {
    return _sectionWrapper(
      backgroundColor: sectionBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Our Product Categories',
            style: TextStyle(
              color: headingColor,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: 48,
            height: 3,
            decoration: BoxDecoration(
              color: electricBlue,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Browse our electrical product categories directly.',
            style: TextStyle(color: bodyColor, fontSize: 14.5),
          ),
          const SizedBox(height: 22),
          ValueListenableBuilder<List<String>>(
            valueListenable: appCategories,
            builder: (context, categories, _) {
              if (categories.isEmpty) {
                return Text(
                  'Categories will appear here shortly.',
                  style: TextStyle(color: bodyColor),
                );
              }
              return LayoutBuilder(
                builder: (context, constraints) {
                  final w = constraints.maxWidth;
                  final cols = w >= 960
                      ? 3
                      : w >= 600
                      ? 2
                      : 1;
                  const spacing = 16.0;
                  final cardWidth = (w - (cols - 1) * spacing) / cols;

                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: categories
                        .map(
                          (cat) => SizedBox(
                            width: cardWidth,
                            child: _CategoryShowcaseCard(
                              name: cat,
                              summary: _categorySummary(cat),
                              icon: _categoryIcon(cat),
                              cardBg: cardBg,
                              cardBorder: cardBorder,
                              headingColor: headingColor,
                              bodyColor: bodyColor,
                              onExplore: () => Navigator.pushNamed(
                                context,
                                '/products',
                                arguments: {'category': cat},
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCommitmentSection() {
    const commitments = [
      (
        icon: Icons.check_circle_outline,
        title: 'Product Quality',
        desc: 'Electrical products selected for consistent utility and value.',
      ),
      (
        icon: Icons.people_outline,
        title: 'Customer-First Approach',
        desc: 'Clear information and helpful guidance before and after purchase.',
      ),
      (
        icon: Icons.receipt_long_outlined,
        title: 'Transparent Shopping',
        desc: 'Clear pricing, tax invoices, and order summaries with no surprises.',
      ),
      (
        icon: Icons.local_mall_outlined,
        title: 'Convenient Ordering',
        desc: 'Simple cart, saved addresses, and Cash on Delivery checkout.',
      ),
      (
        icon: Icons.support_agent_outlined,
        title: 'Reliable Assistance',
        desc: 'Accessible support for order tracking, quotes, and inquiries.',
      ),
    ];

    return _sectionWrapper(
      backgroundColor: navyBlue,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Our Commitment to You',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: 48,
            height: 3,
            decoration: BoxDecoration(
              color: highlightYellow,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 22),
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final cols = w >= 960
                  ? 3
                  : w >= 600
                  ? 2
                  : 1;
              const spacing = 16.0;
              final cardWidth = (w - (cols - 1) * spacing) / cols;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: commitments
                    .map(
                      (c) => SizedBox(
                        width: cardWidth,
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.14),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(c.icon, color: highlightYellow, size: 22),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      c.title,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      c.desc,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 13,
                                        height: 1.45,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCtaSection(
    BuildContext context, {
    required Color cardBg,
    required Color cardBorder,
    required Color headingColor,
    required Color bodyColor,
  }) {
    return _sectionWrapper(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cardBorder),
          boxShadow: [
            BoxShadow(
              color: navyBlue.withValues(alpha: 0.05),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              'Looking for the Right Electrical Products?',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: headingColor,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Text(
                'Explore our product collection and find the electrical products you need.',
                textAlign: TextAlign.center,
                style: TextStyle(color: bodyColor, fontSize: 15, height: 1.5),
              ),
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: navyBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 14,
                    ),
                  ),
                  onPressed: () => Navigator.pushNamed(context, '/products'),
                  icon: const Icon(
                    Icons.storefront_outlined,
                    size: 18,
                    color: highlightYellow,
                  ),
                  label: const Text('Explore Products'),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: headingColor,
                    side: const BorderSide(color: electricBlue),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 14,
                    ),
                  ),
                  onPressed: () => Navigator.pushNamed(context, '/contact'),
                  icon: const Icon(
                    Icons.phone_outlined,
                    size: 18,
                    color: electricBlue,
                  ),
                  label: const Text('Contact Us'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HoverFeatureCard extends StatefulWidget {
  final Color cardBg;
  final Color cardBorder;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final Color titleColor;
  final String description;
  final Color bodyColor;

  const _HoverFeatureCard({
    required this.cardBg,
    required this.cardBorder,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.titleColor,
    required this.description,
    required this.bodyColor,
  });

  @override
  State<_HoverFeatureCard> createState() => _HoverFeatureCardState();
}

class _HoverFeatureCardState extends State<_HoverFeatureCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: widget.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _hovered
                ? const Color(0xFF1677E8).withValues(alpha: 0.7)
                : widget.cardBorder,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(
                0xFF0B1F45,
              ).withValues(alpha: _hovered ? 0.09 : 0.03),
              blurRadius: _hovered ? 14 : 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: widget.iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(widget.icon, color: widget.iconColor, size: 22),
            ),
            const SizedBox(height: 14),
            Text(
              widget.title,
              style: TextStyle(
                color: widget.titleColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.description,
              style: TextStyle(
                color: widget.bodyColor,
                fontSize: 13.5,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryShowcaseCard extends StatefulWidget {
  final String name;
  final String summary;
  final IconData icon;
  final Color cardBg;
  final Color cardBorder;
  final Color headingColor;
  final Color bodyColor;
  final VoidCallback onExplore;

  const _CategoryShowcaseCard({
    required this.name,
    required this.summary,
    required this.icon,
    required this.cardBg,
    required this.cardBorder,
    required this.headingColor,
    required this.bodyColor,
    required this.onExplore,
  });

  @override
  State<_CategoryShowcaseCard> createState() => _CategoryShowcaseCardState();
}

class _CategoryShowcaseCardState extends State<_CategoryShowcaseCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: InkWell(
        onTap: widget.onExplore,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: widget.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _hovered
                  ? const Color(0xFF1677E8).withValues(alpha: 0.7)
                  : widget.cardBorder,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(
                  0xFF0B1F45,
                ).withValues(alpha: _hovered ? 0.09 : 0.03),
                blurRadius: _hovered ? 14 : 6,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: const Color(0xFF0B1F45),
                    child: Icon(widget.icon, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: widget.headingColor,
                        fontSize: 15.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                widget.summary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: widget.bodyColor,
                  fontSize: 13,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  foregroundColor: const Color(0xFF1677E8),
                ),
                onPressed: widget.onExplore,
                icon: const Icon(Icons.arrow_forward, size: 16),
                label: const Text(
                  'Explore Products',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
