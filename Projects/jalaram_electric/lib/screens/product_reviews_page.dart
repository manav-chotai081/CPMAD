import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/auth_state.dart';
import '../services/shop_state.dart';

class ProductReviewsPage extends StatefulWidget {
  const ProductReviewsPage({super.key});

  @override
  State<ProductReviewsPage> createState() => _ProductReviewsPageState();
}

class _ProductReviewsPageState extends State<ProductReviewsPage> {
  static const Color navyBlue = Color(0xFF0B1F45);
  final _reviewCtrl = TextEditingController();
  late String _selectedProductId = catalogProducts.value.first.id;
  int _selectedRating = 5;
  bool _submitting = false;

  @override
  void dispose() {
    _reviewCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    if (_submitting) return;
    if (!isLoggedIn.value) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please sign in to submit a product review.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
      Navigator.pushNamed(context, '/signin');
      return;
    }

    final text = _reviewCtrl.text.trim();
    if (text.length < 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Review must be at least 5 characters.'),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final userName = (currentUser.value?.name.isNotEmpty ?? false)
          ? currentUser.value!.name
          : 'Customer';
      final err = await submitProductReview(
        productId: _selectedProductId,
        userName: userName,
        rating: _selectedRating,
        comment: text,
      );
      if (!mounted) return;
      if (err != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(err), backgroundColor: Colors.red.shade700),
        );
        return;
      }
      _reviewCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Review submitted successfully!'),
          backgroundColor: navyBlue,
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final products = catalogProducts.value;
    return Scaffold(
      appBar: AppBar(title: const Text('Product Reviews')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _selectedProductId,
            decoration: const InputDecoration(labelText: 'Select Product'),
            items: products
                .map(
                  (p) => DropdownMenuItem(
                    value: p.id,
                    child: Text(p.title, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _selectedProductId = v);
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text(
                'Your Rating: ',
                style: TextStyle(color: navyBlue, fontWeight: FontWeight.w600),
              ),
              ...List.generate(5, (i) {
                final star = i + 1;
                return IconButton(
                  tooltip: '$star star',
                  onPressed: () => setState(() => _selectedRating = star),
                  icon: Icon(
                    star <= _selectedRating ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                  ),
                );
              }),
            ],
          ),
          TextField(
            controller: _reviewCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Write your verified product review *',
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 46,
            child: ElevatedButton(
              onPressed: _submitting ? null : _submitReview,
              child: _submitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Submit Review'),
            ),
          ),
          const Divider(height: 28),
          const Text(
            'Customer Reviews',
            style: TextStyle(
              color: navyBlue,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('reviews')
                .where('productId', isEqualTo: _selectedProductId)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return ValueListenableBuilder<List<ProductReview>>(
                  valueListenable: productReviews,
                  builder: (context, localList, _) {
                    final list = localList
                        .where((r) => r.productId == _selectedProductId)
                        .toList();
                    if (list.isEmpty) {
                      return const Text('No reviews yet for this product.');
                    }
                    return Column(
                      children: list
                          .map(
                            (r) => Card(
                              child: ListTile(
                                title: Text(
                                  '${r.userName} • ${r.rating} ★',
                                  style: const TextStyle(
                                    color: navyBlue,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(r.comment),
                              ),
                            ),
                          )
                          .toList(),
                    );
                  },
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final docs = snapshot.data!.docs;
              if (docs.isEmpty) {
                return const Text('No reviews yet for this product.');
              }
              return Column(
                children: docs.map((d) {
                  final data = d.data();
                  return Card(
                    child: ListTile(
                      title: Text(
                        '${data['userName'] ?? 'Customer'} • ${data['rating'] ?? 5} ★',
                        style: const TextStyle(
                          color: navyBlue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text((data['comment'] as String?) ?? ''),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
