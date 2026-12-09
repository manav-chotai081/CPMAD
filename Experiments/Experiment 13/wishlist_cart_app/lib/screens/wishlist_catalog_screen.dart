import 'package:flutter/material.dart';
import '../models/wishlist_item.dart';
import '../state/wishlist_state.dart';

class WishlistCatalogScreen extends StatelessWidget {
  final WishlistState state;

  WishlistCatalogScreen({super.key, required this.state});

  final List<WishlistItem> _availableItems = [
    WishlistItem(id: 'w1', name: 'Smart Fitness Band', price: 45.0, imageUrl: ''),
    WishlistItem(id: 'w2', name: 'Noise Cancelling Earbuds', price: 89.99, imageUrl: ''),
    WishlistItem(id: 'w3', name: 'Leather Laptop Backpack', price: 65.0, imageUrl: ''),
    WishlistItem(id: 'w4', name: 'Ceramic Coffee Mug Set', price: 22.0, imageUrl: ''),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Wishlist & Cart Store'),
            backgroundColor: Colors.purple,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                key: const Key('open_cart_view_btn'),
                icon: Badge(
                  label: Text('${state.cart.length}'),
                  isLabelVisible: state.cart.isNotEmpty,
                  child: const Icon(Icons.shopping_cart),
                ),
                onPressed: () {
                  _showCartSheet(context);
                },
              ),
            ],
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                color: Colors.purple.shade50,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('❤️ Wishlist Items: ${state.wishlist.length}',
                        key: const Key('wishlist_summary_count'),
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text('🛒 Cart Items: ${state.cart.length}',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.purple)),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  key: const Key('catalog_list_view'),
                  itemCount: _availableItems.length,
                  padding: const EdgeInsets.all(12),
                  itemBuilder: (context, index) {
                    final item = _availableItems[index];
                    final isFavorited = state.isInWishlist(item.id);

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.purple.shade100,
                          child: const Icon(Icons.store, color: Colors.purple),
                        ),
                        title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('\$${item.price.toStringAsFixed(2)}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              key: Key('fav_${item.id}'),
                              icon: Icon(
                                isFavorited ? Icons.favorite : Icons.favorite_border,
                                color: isFavorited ? Colors.red : Colors.grey,
                              ),
                              onPressed: () => state.toggleWishlist(item),
                            ),
                            ElevatedButton(
                              key: Key('move_cart_${item.id}'),
                              onPressed: () => state.moveToCart(item),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.purple,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Add Cart'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showCartSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return AnimatedBuilder(
          animation: state,
          builder: (ctx, _) {
            final cart = state.cart;
            return Container(
              padding: const EdgeInsets.all(16),
              height: 350,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Cart Items', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const Divider(),
                  if (cart.isEmpty)
                    const Center(child: Text('No items in cart.'))
                  else
                    Expanded(
                      child: ListView.builder(
                        itemCount: cart.length,
                        itemBuilder: (context, idx) {
                          final c = cart[idx];
                          return ListTile(
                            title: Text(c.name),
                            subtitle: Text('\$${c.price.toStringAsFixed(2)}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => state.removeFromCart(c.id),
                            ),
                          );
                        },
                      ),
                    ),
                  Text('Total: \$${state.cartTotal.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.purple)),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

