import 'package:flutter/foundation.dart';
import '../models/food_item.dart';

class FoodCartState extends ChangeNotifier {
  final List<FoodCartOrder> _orders = [];

  List<FoodCartOrder> get orders => List.unmodifiable(_orders);

  int get totalQuantity {
    int total = 0;
    for (final o in _orders) {
      total += o.quantity;
    }
    return total;
  }

  double get grandTotal {
    double sum = 0.0;
    for (final o in _orders) {
      sum += o.subtotal;
    }
    return sum;
  }

  void addItem(FoodItem item) {
    final idx = _orders.indexWhere((o) => o.item.id == item.id);
    if (idx != -1) {
      _orders[idx].quantity += 1;
    } else {
      _orders.add(FoodCartOrder(item: item, quantity: 1));
    }
    notifyListeners();
  }

  void removeItem(FoodItem item) {
    final idx = _orders.indexWhere((o) => o.item.id == item.id);
    if (idx != -1) {
      if (_orders[idx].quantity > 1) {
        _orders[idx].quantity -= 1;
      } else {
        _orders.removeAt(idx);
      }
      notifyListeners();
    }
  }

  void clearCart() {
    _orders.clear();
    notifyListeners();
  }
}

