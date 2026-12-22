import 'package:flutter/material.dart';
import '../widgets/app_footer.dart';

class FaqPage extends StatefulWidget {
  const FaqPage({super.key});

  @override
  State<FaqPage> createState() => _FaqPageState();
}

class _FaqPageState extends State<FaqPage> {
  static const Color navyBlue = Color(0xFF0B1F45);
  static const Color electricBlue = Color(0xFF1677E8);
  static const Color bgGrey = Color(0xFFF5F7FA);
  static const Color borderGrey = Color(0xFFE2E6ED);

  int? _expandedIndex = 0;

  static const List<_FaqItem> _faqs = [
    _FaqItem(
      question: 'How do I track my order?',
      answer:
          'Open the My Orders section from the navigation menu, select your order to open Order Details, and tap Track Order to view live order progress.',
      actionLabel: 'Go to My Orders',
      actionRoute: '/orders',
    ),
    _FaqItem(
      question: 'What payment methods are supported?',
      answer:
          'Jalaram Electric currently supports Cash on Delivery (COD) only. Payment is collected at the time of delivery and remains Pending until recorded.',
    ),
    _FaqItem(
      question: 'How do I cancel an order?',
      answer:
          'Open My Orders, select an eligible order before dispatch, tap Cancel Order, choose a cancellation reason, and confirm. Orders that are already dispatched cannot be cancelled online.',
      actionLabel: 'View My Orders',
      actionRoute: '/orders',
    ),
    _FaqItem(
      question: 'What is the return policy?',
      answer:
          'Eligible delivered orders can submit a return request from Order Details → Returns & Refunds. For specific return conditions or assistance, please review our Policies or reach out via Contact Us.',
      actionLabel: 'Contact Us',
      actionRoute: '/contact',
      secondaryActionLabel: 'View Policies',
      secondaryActionRoute: '/policies',
    ),
    _FaqItem(
      question: 'Is GST included in product prices?',
      answer:
          'Applicable GST is calculated according to the store’s GST-inclusive pricing configuration and verified server-side during checkout and on your Tax Invoice.',
    ),
    _FaqItem(
      question: 'When is delivery free?',
      answer:
          'Store Pickup is always free. For Home Delivery, applicable delivery charges or free-delivery eligibility are calculated automatically and shown in your Cart and Checkout summary.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageBg = isDark ? const Color(0xFF0B1220) : Colors.white;
    final cardBg = isDark ? const Color(0xFF131D33) : Colors.white;
    final expandedBg = isDark
        ? const Color(0xFF192744)
        : electricBlue.withValues(alpha: 0.05);
    final headingColor = isDark ? Colors.white : navyBlue;
    final bodyColor = isDark
        ? Colors.white70
        : navyBlue.withValues(alpha: 0.78);
    final dividerColor = isDark ? const Color(0xFF26344E) : borderGrey;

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
        title: const Text(
          'Frequently Asked Questions',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: double.infinity,
              color: isDark ? const Color(0xFF10192D) : bgGrey,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Frequently Asked Questions',
                        style: TextStyle(
                          color: headingColor,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Clear answers about order tracking, Cash on Delivery, cancellations, returns, GST, and delivery.',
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
                      children: List.generate(_faqs.length, (index) {
                        final item = _faqs[index];
                        final isExpanded = _expandedIndex == index;
                        return Column(
                          children: [
                            _FaqAccordionTile(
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
                            if (index < _faqs.length - 1)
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

class _FaqItem {
  final String question;
  final String answer;
  final String? actionLabel;
  final String? actionRoute;
  final String? secondaryActionLabel;
  final String? secondaryActionRoute;

  const _FaqItem({
    required this.question,
    required this.answer,
    this.actionLabel,
    this.actionRoute,
    this.secondaryActionLabel,
    this.secondaryActionRoute,
  });
}

class _FaqAccordionTile extends StatefulWidget {
  final _FaqItem item;
  final bool isExpanded;
  final Color headingColor;
  final Color bodyColor;
  final Color expandedBg;
  final bool isDark;
  final VoidCallback onToggle;

  const _FaqAccordionTile({
    required this.item,
    required this.isExpanded,
    required this.headingColor,
    required this.bodyColor,
    required this.expandedBg,
    required this.isDark,
    required this.onToggle,
  });

  @override
  State<_FaqAccordionTile> createState() => _FaqAccordionTileState();
}

class _FaqAccordionTileState extends State<_FaqAccordionTile> {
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
      label: widget.item.question,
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
                      Expanded(
                        child: Text(
                          widget.item.question,
                          style: TextStyle(
                            color: widget.isExpanded
                                ? (widget.isDark
                                      ? Colors.white
                                      : const Color(0xFF0B1F45))
                                : widget.headingColor,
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
                  padding: const EdgeInsets.fromLTRB(36, 0, 20, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.item.answer,
                        style: TextStyle(
                          color: widget.bodyColor,
                          fontSize: 14,
                          height: 1.55,
                        ),
                      ),
                      if (widget.item.actionLabel != null &&
                          widget.item.actionRoute != null) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 12,
                          runSpacing: 6,
                          children: [
                            TextButton.icon(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                foregroundColor: electricBlue,
                              ),
                              onPressed: () => Navigator.pushNamed(
                                context,
                                widget.item.actionRoute!,
                              ),
                              icon: const Icon(Icons.arrow_forward, size: 16),
                              label: Text(
                                widget.item.actionLabel!,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (widget.item.secondaryActionLabel != null &&
                                widget.item.secondaryActionRoute != null)
                              TextButton.icon(
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  foregroundColor: electricBlue,
                                ),
                                onPressed: () => Navigator.pushNamed(
                                  context,
                                  widget.item.secondaryActionRoute!,
                                ),
                                icon: const Icon(
                                  Icons.description_outlined,
                                  size: 16,
                                ),
                                label: Text(
                                  widget.item.secondaryActionLabel!,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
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
