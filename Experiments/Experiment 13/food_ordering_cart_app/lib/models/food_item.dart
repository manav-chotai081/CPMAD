class FoodItem {
  final String id;
  final String name;
  final double price;
  final String category;

  FoodItem({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
  });
}

class FoodCartOrder {
  final FoodItem item;
  int quantity;

  FoodCartOrder({required this.item, this.quantity = 1});

  double get subtotal => item.price * quantity;
}

