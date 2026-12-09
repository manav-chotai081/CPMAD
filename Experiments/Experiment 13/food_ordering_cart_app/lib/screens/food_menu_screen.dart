import 'package:flutter/material.dart';
import '../models/food_item.dart';
import '../state/food_cart_state.dart';

class FoodMenuScreen extends StatefulWidget {
  final FoodCartState state;

  const FoodMenuScreen({super.key, required this.state});

  @override
  State<FoodMenuScreen> createState() => _FoodMenuScreenState();
}

class _FoodMenuScreenState extends State<FoodMenuScreen> {
  String _selectedCategory = 'All';

  final List<FoodItem> _menu = [
    FoodItem(id: 'f1', name: 'Veggie Supreme Pizza', price: 12.99, category: 'Pizza'),
    FoodItem(id: 'f2', name: 'Paneer Tikka Burger', price: 7.49, category: 'Burgers'),
    FoodItem(id: 'f3', name: 'Crispy French Fries', price: 3.99, category: 'Sides'),
    FoodItem(id: 'f4', name: 'Mango Berry Smoothie', price: 4.50, category: 'Beverages'),
    FoodItem(id: 'f5', name: 'Cheese Burst Pizza', price: 14.50, category: 'Pizza'),
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = _selectedCategory == 'All'
        ? _menu
        : _menu.where((m) => m.category == _selectedCategory).toList();

    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Campus Food Ordering'),
            backgroundColor: Colors.deepOrange,
            foregroundColor: Colors.white,
          ),
          bottomNavigationBar: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, -2))
              ],
            ),
            child: SafeArea(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Cart: ${widget.state.totalQuantity} items',
                          style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      Text(
                        'Total: \$${widget.state.grandTotal.toStringAsFixed(2)}',
                        key: const Key('food_cart_total'),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.deepOrange),
                      ),
                    ],
                  ),
                  ElevatedButton(
                    key: const Key('order_now_button'),
                    onPressed: widget.state.totalQuantity > 0
                        ? () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Order sent to kitchen!')),
                            );
                            widget.state.clearCart();
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepOrange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Place Order'),
                  ),
                ],
              ),
            ),
          ),
          body: Column(
            children: [
              // Category Bar
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: ['All', 'Pizza', 'Burgers', 'Sides', 'Beverages'].map((cat) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        key: Key('food_chip_$cat'),
                        label: Text(cat),
                        selected: _selectedCategory == cat,
                        onSelected: (_) => setState(() => _selectedCategory = cat),
                      ),
                    );
                  }).toList(),
                ),
              ),

              // Menu List
              Expanded(
                child: ListView.builder(
                  key: const Key('food_menu_list'),
                  itemCount: filtered.length,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemBuilder: (context, index) {
                    final food = filtered[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.deepOrange.shade100,
                          child: const Icon(Icons.fastfood, color: Colors.deepOrange),
                        ),
                        title: Text(food.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${food.category} • \$${food.price.toStringAsFixed(2)}'),
                        trailing: ElevatedButton(
                          key: Key('add_food_${food.id}'),
                          onPressed: () => widget.state.addItem(food),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepOrange,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('+ Add'),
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
}

