import 'package:flutter/foundation.dart';
import '../models/wishlist_item.dart';

class WishlistState extends ChangeNotifier {
  final List<WishlistItem> _wishlist = [];
  final List<WishlistItem> _cart = [];

  List<WishlistItem> get wishlist => List.unmodifiable(_wishlist);
  List<WishlistItem> get cart => List.unmodifiable(_cart);

  bool isInWishlist(String id) => _wishlist.any((item) => item.id == id);
  bool isInCart(String id) => _cart.any((item) => item.id == id);

  void toggleWishlist(WishlistItem item) {
    if (isInWishlist(item.id)) {
      _wishlist.removeWhere((i) => i.id == item.id);
    } else {
      _wishlist.add(item);
    }
    notifyListeners();
  }

  void moveToCart(WishlistItem item) {
    _wishlist.removeWhere((i) => i.id == item.id);
    if (!isInCart(item.id)) {
      _cart.add(item);
    }
    notifyListeners();
  }

  void removeFromCart(String id) {
    _cart.removeWhere((i) => i.id == id);
    notifyListeners();
  }

  double get cartTotal {
    double total = 0;
    for (final i in _cart) {
      total += i.price;
    }
    return total;
  }
}

