import '../models/local_item.dart';

// >>> Q1 START
/// 10 % discount from 2000, 5 % from 1000, otherwise 0.
int discountPercent(double subtotal) {
  // TODO (Q1-a)
  return 0;
}

/// Sum of unitPrice × count of all items; items with count 0 or less are ignored.
double cartSubtotal(List<LocalItem> items) {
  // TODO (Q1-b): use a loop
  return 0;
}
// <<< Q1 END

/// Price of one cart line (0 when the quantity is 0 or less).
double lineTotal(double unitPrice, int qty) => qty <= 0 ? 0 : unitPrice * qty;

/// 0 for an empty cart, 40 below 500, free from 500.
double deliveryFee(double subtotal) {
  if (subtotal <= 0) return 0;
  return subtotal < 500 ? 40 : 0;
}

/// 0 items -> 'Empty cart', 1-3 -> 'Few items', 4 or more -> 'Full cart'.
String cartLabel(int count) {
  if (count <= 0) return 'Empty cart';
  if (count <= 3) return 'Few items';
  return 'Full cart';
}
