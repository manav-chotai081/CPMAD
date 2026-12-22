import 'package:flutter/material.dart';
import '../services/auth_state.dart';
import '../services/shop_state.dart';

class ProductReviewsSection extends StatefulWidget {
  final Product product;
  const ProductReviewsSection({super.key, required this.product});

  @override
  State<ProductReviewsSection> createState() => _ProductReviewsSectionState();
}

class _ProductReviewsSectionState extends State<ProductReviewsSection> {
  static const Color navyBlue = Color(0xFF001F54);
  int _selectedRating = 5;
  final _reviewCtrl = TextEditingController();

  @override
  void dispose() {
    _reviewCtrl.dispose();
    super.dispose();
  }

  String _ratingLabel(int r) {
    switch (r) {
      case 5:
        return 'Excellent';
      case 4:
        return 'Very Good';
      case 3:
        return 'Good';
      case 2:
        return 'Fair';
      default:
        return 'Poor';
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<ProductReview>>(
      valueListenable: productReviews,
      builder: (context, allReviews, _) {
        final list = allReviews
            .where((r) => r.productId == widget.product.id)
            .toList();
        final totalCount = list.length;
        final avg = totalCount == 0
            ? widget.product.rating
            : list.fold<int>(0, (s, r) => s + r.rating) / totalCount;

        final counts = <int, int>{5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
        for (final r in list) {
          counts[r.rating] = (counts[r.rating] ?? 0) + 1;
        }
        final maxCount = counts.values.fold<int>(1, (a, b) => a > b ? a : b);
        final canReview =
            isLoggedIn.value && hasUserPurchasedProduct(widget.product.id);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Divider(height: 32),
            const Text(
              'Ratings and Reviews',
              style: TextStyle(
                color: navyBlue,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Row(
                      children: [
                        Text(
                          avg.toStringAsFixed(1),
                          style: const TextStyle(
                            color: navyBlue,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.star, color: navyBlue, size: 26),
                      ],
                    ),
                    Text(
                      '$totalCount Ratings &\n$totalCount Reviews',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: navyBlue.withValues(alpha: 0.7),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    children: [5, 4, 3, 2, 1].map((star) {
                      final count = counts[star] ?? 0;
                      final ratio = totalCount == 0 ? 0.0 : count / maxCount;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 26,
                              child: Text(
                                '$star ★',
                                style: const TextStyle(
                                  color: navyBlue,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: ratio,
                                  minHeight: 6,
                                  backgroundColor: navyBlue.withValues(
                                    alpha: 0.12,
                                  ),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    star >= 3
                                        ? Colors.green.shade600
                                        : Colors.orange.shade600,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 28,
                              child: Text(
                                '$count',
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  color: navyBlue.withValues(alpha: 0.75),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (list.isEmpty)
              Text(
                'No customer reviews yet.',
                style: TextStyle(color: navyBlue.withValues(alpha: 0.7)),
              ),
            ...list.map(
              (r) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: navyBlue.withValues(alpha: 0.1),
                      child: const Icon(Icons.person, color: navyBlue),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: List.generate(
                              5,
                              (i) => Icon(
                                i < r.rating ? Icons.star : Icons.star_border,
                                size: 15,
                                color: navyBlue,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${r.userName} – ${r.date}',
                            style: const TextStyle(
                              color: navyBlue,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            r.comment,
                            style: TextStyle(
                              color: navyBlue.withValues(alpha: 0.85),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 24),
            const Text(
              'Add a review',
              style: TextStyle(
                color: navyBlue,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            if (!canReview)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: navyBlue.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: navyBlue.withValues(alpha: 0.15)),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      color: navyBlue,
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Only verified purchasers of this product can submit a rating and review.',
                        style: TextStyle(color: navyBlue, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              Row(
                children: [
                  const Text(
                    'Your rating * ',
                    style: TextStyle(color: navyBlue, fontSize: 13),
                  ),
                  ...List.generate(
                    5,
                    (i) => IconButton(
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        i < _selectedRating ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                      ),
                      onPressed: () => setState(() => _selectedRating = i + 1),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _ratingLabel(_selectedRating),
                    style: TextStyle(
                      color: Colors.green.shade700,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _reviewCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Your review *'),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () async {
                  final err = await submitProductReview(
                    productId: widget.product.id,
                    userName: currentUser.value?.name ?? '',
                    rating: _selectedRating,
                    comment: _reviewCtrl.text,
                  );
                  if (!context.mounted) return;
                  if (err != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(err),
                        backgroundColor: Colors.red.shade700,
                      ),
                    );
                    return;
                  }
                  _reviewCtrl.clear();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Review submitted!'),
                      backgroundColor: navyBlue,
                    ),
                  );
                },
                child: const Text('Submit Review'),
              ),
            ],
          ],
        );
      },
    );
  }
}
