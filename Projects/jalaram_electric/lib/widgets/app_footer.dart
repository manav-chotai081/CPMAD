import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/store_config.dart';
import '../services/app_settings.dart';

class AppFooter extends StatelessWidget {
  final EdgeInsetsGeometry margin;

  const AppFooter({
    super.key,
    this.margin = const EdgeInsets.only(top: 24),
  });

  static const Color navyBlue = Color(0xFF0B1F45);
  static const Color electricBlue = Color(0xFF1677E8);

  Future<void> _launchContact(String url) async {
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  Widget _columnHeading(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: 44,
          height: 2,
          decoration: BoxDecoration(
            color: electricBlue,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final year = DateTime.now().year;
    return Container(
      width: double.infinity,
      color: navyBlue,
      margin: margin,
      child: Column(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 34,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = constraints.maxWidth >= 820
                        ? 4
                        : constraints.maxWidth >= 520
                        ? 2
                        : 1;
                    final colWidth =
                        (constraints.maxWidth - (cols - 1) * 24) / cols;

                    return Wrap(
                      spacing: 24,
                      runSpacing: 24,
                      children: [
                        SizedBox(
                          width: colWidth,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Image.asset(
                                    'assets/images/app_logo.png',
                                    height: 26,
                                    errorBuilder: (_, _, _) => const Icon(
                                      Icons.bolt,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Expanded(
                                    child: Text(
                                      StoreConfig.brandUpper,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Container(
                                width: 44,
                                height: 2,
                                decoration: BoxDecoration(
                                  color: electricBlue,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Trusted supplier of certified wires, switchgear, LED lighting, fans, and electrical hardware.',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12.5,
                                  height: 1.55,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: colWidth,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _columnHeading(tr('quick_links')),
                              const SizedBox(height: 12),
                              _FooterNavLink(tr('home'), '/'),
                              _FooterNavLink(tr('about_us'), '/about'),
                              _FooterNavLink(tr('contact_us'), '/contact'),
                              _FooterNavLink(tr('faqs'), '/faq'),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: colWidth,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _columnHeading(tr('shop_now')),
                              const SizedBox(height: 12),
                              _FooterNavLink(tr('all_products'), '/products'),
                              _FooterNavLink(tr('categories'), '/categories'),
                              _FooterNavLink(
                                tr('featured_products'),
                                '/products',
                              ),
                              _FooterNavLink(tr('new_arrivals'), '/products'),
                              _FooterNavLink(tr('offers_short'), '/offers'),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: colWidth,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _columnHeading(tr('reach_us')),
                              const SizedBox(height: 12),
                              InkWell(
                                onTap: () =>
                                    _launchContact(StoreConfig.googleMapsUrl),
                                child: const Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.location_on_outlined,
                                      color: electricBlue,
                                      size: 16,
                                    ),
                                    SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        StoreConfig.address,
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12.5,
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              InkWell(
                                onTap: () =>
                                    _launchContact(StoreConfig.phoneTel),
                                child: const Row(
                                  children: [
                                    Icon(
                                      Icons.phone_outlined,
                                      color: electricBlue,
                                      size: 16,
                                    ),
                                    SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        StoreConfig.phone,
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              InkWell(
                                onTap: () =>
                                    _launchContact(StoreConfig.emailMailto),
                                child: const Row(
                                  children: [
                                    Icon(
                                      Icons.email_outlined,
                                      color: electricBlue,
                                      size: 16,
                                    ),
                                    SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        StoreConfig.email,
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              const Row(
                                children: [
                                  Icon(
                                    Icons.schedule_outlined,
                                    color: electricBlue,
                                    size: 16,
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      StoreConfig.businessHours,
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            color: const Color(0xFF071530),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    Text(
                      '© $year ${StoreConfig.brandName}. All rights reserved.',
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                    Wrap(
                      spacing: 14,
                      children: [
                        _BottomPolicyLink(tr('privacy_policy'), 0),
                        _BottomPolicyLink(tr('terms_conditions'), 1),
                        _BottomPolicyLink(tr('return_policy'), 3),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterNavLink extends StatefulWidget {
  final String label;
  final String route;
  const _FooterNavLink(this.label, this.route);

  @override
  State<_FooterNavLink> createState() => _FooterNavLinkState();
}

class _FooterNavLinkState extends State<_FooterNavLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, widget.route),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(
            widget.label,
            style: TextStyle(
              color: _hovered ? const Color(0xFF1677E8) : Colors.white70,
              fontSize: 12.5,
              fontWeight: _hovered ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomPolicyLink extends StatelessWidget {
  final String label;
  final int sectionIndex;
  const _BottomPolicyLink(this.label, this.sectionIndex);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.pushNamed(
        context,
        '/policies',
        arguments: {'section': sectionIndex},
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white70, fontSize: 12),
      ),
    );
  }
}
