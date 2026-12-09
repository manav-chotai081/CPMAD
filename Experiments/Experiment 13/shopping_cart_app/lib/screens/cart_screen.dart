import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../state/cart_state.dart';

class CartScreen extends StatelessWidget {
  final CartState cartState;

  const CartScreen({super.key, required this.cartState});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: cartState,
      builder: (context, _) {
        final items = cartState.items;
        final total = cartState.totalAmount;
        final count = cartState.totalItemCount;

        return Scaffold(
          appBar: AppBar(
            title: const Text('My Shopping Cart'),
            centerTitle: true,
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
            actions: [
              if (items.isNotEmpty)
                IconButton(
                  key: const Key('clear_cart_btn'),
                  icon: const Icon(Icons.delete_sweep),
                  onPressed: () => cartState.clearCart(),
                ),
            ],
          ),
          body: items.isEmpty
              ? const Center(
                  key: Key('empty_cart_text'),
                  child: Text(
                    'Your cart is empty. Add products to get started!',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        key: const Key('cart_items_list'),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            elevation: 2,
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: Colors.indigo.shade100,
                                    child: Text('${index + 1}'),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.product.title,
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '\$${item.product.price.toStringAsFixed(2)} x ${item.quantity} = \$${item.subtotal.toStringAsFixed(2)}',
                                          style: const TextStyle(color: Colors.indigo, fontWeight: FontWeight.w600),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      IconButton(
                                        key: Key('decrease_${item.product.id}'),
                                        icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                                        onPressed: () => cartState.removeFromCart(item.product),
                                      ),
                                      Text(
                                        '${item.quantity}',
                                        key: Key('qty_${item.product.id}'),
                                        style: const TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                      IconButton(
                                        key: Key('increase_${item.product.id}'),
                                        icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                                        onPressed: () => cartState.addToCart(item.product),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // Order Summary & Checkout Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 6,
                            offset: const Offset(0, -2),
                          ),
                        ],
                      ),
                      child: SafeArea(
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text('Total Items: $count', style: const TextStyle(fontWeight: FontWeight.bold)),
                                ),
                                Text(
                                  'Total: \$${total.toStringAsFixed(2)}',
                                  key: const Key('cart_total_amount'),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.indigo,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              height: 46,
                              child: ElevatedButton(
                                key: const Key('checkout_button'),
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Order placed successfully!')),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.indigo,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                child: const Text('Proceed to Checkout'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

