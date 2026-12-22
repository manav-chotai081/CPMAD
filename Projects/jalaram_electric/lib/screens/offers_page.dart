import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/app_settings.dart';
import '../services/shop_state.dart';
import '../widgets/app_footer.dart';
import 'product_detail_page.dart';

class OffersPage extends StatelessWidget {
  const OffersPage({super.key});
  static const Color navyBlue = Color(0xFF001F54);
  static const Color electricBlue = Color(0xFF0077FF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('offers'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [navyBlue, electricBlue],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.local_offer, color: Colors.amber, size: 24),
                    SizedBox(width: 8),
                    Text(
                      'Active Promo Codes',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6),
                Text(
                  'Tap Apply to use a coupon directly in your cart.',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ValueListenableBuilder<List<CouponModel>>(
            valueListenable: availableCoupons,
            builder: (context, coupons, _) {
              final active = coupons.where((c) => c.active).toList();
              if (active.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'No active promo codes at the moment.',
                      style: TextStyle(color: navyBlue),
                    ),
                  ),
                );
              }
              return Column(
                children: active.map((c) {
                  final desc = c.type == 'percent'
                      ? '${c.value}% OFF (max ₹${c.maxDiscount})'
                      : 'Flat ₹${c.value} OFF';
                  return Card(
                    color: Colors.white,
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: navyBlue.withValues(alpha: 0.15)),
                    ),
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: navyBlue,
                        child: Icon(Icons.percent, color: Colors.amber),
                      ),
                      title: Text(
                        c.code,
                        style: const TextStyle(
                          color: navyBlue,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),
                      subtitle: Text(
                        '$desc • Min order ₹${c.minOrder}',
                        style: TextStyle(
                          color: navyBlue.withValues(alpha: 0.75),
                        ),
                      ),
                      trailing: Wrap(
                        spacing: 6,
                        children: [
                          IconButton(
                            tooltip: 'Copy code',
                            icon: const Icon(Icons.copy, color: navyBlue),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: c.code));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Copied ${c.code}'),
                                  backgroundColor: navyBlue,
                                ),
                              );
                            },
                          ),
                          ElevatedButton(
                            onPressed: () {
                              appliedCoupon.value = c.code;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('${c.code} applied to cart'),
                                  backgroundColor: navyBlue,
                                ),
                              );
                              Navigator.pushNamed(context, '/cart');
                            },
                            child: const Text('Apply'),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 16),
          const Text(
            'Top Discounted Electricals',
            style: TextStyle(
              color: navyBlue,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          ValueListenableBuilder<List<Product>>(
            valueListenable: catalogProducts,
            builder: (context, products, _) {
              final discounted = products
                  .where((p) => !p.archived && p.discount.isNotEmpty)
                  .take(8)
                  .toList();
              if (discounted.isEmpty) {
                return const Text('No discounted products available.');
              }
              return Column(
                children: discounted
                    .map(
                      (p) => Card(
                        color: Colors.white,
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: navyBlue.withValues(alpha: 0.12),
                          ),
                        ),
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              p.imageUrl,
                              width: 52,
                              height: 52,
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => const Icon(
                                Icons.bolt,
                                color: navyBlue,
                                size: 32,
                              ),
                            ),
                          ),
                          title: Text(
                            p.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: navyBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text('${p.price} • ${p.discount}'),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: navyBlue,
                          ),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProductDetailPage(product: p),
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
          const AppFooter(),
        ],
      ),
    );
  }
}

