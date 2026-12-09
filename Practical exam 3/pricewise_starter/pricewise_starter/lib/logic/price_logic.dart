// >>> Q1 START
/// Price after a percentage discount (percent is limited to 0-100).
double discountedPrice(double price, double percent) {
  // TODO (Q1-a)
  return 0;
}

/// Lowest price of the list using a loop; null for an empty list.
double? bestDeal(List<double> prices) {
  // TODO (Q1-b): use a loop
  return null;
}
// <<< Q1 END

/// Money saved: original - discounted, never negative.
double savings(double original, double discounted) {
  final difference = original - discounted;
  return difference > 0 ? difference : 0;
}

/// below 500 -> 'Budget', below 2000 -> 'Standard', otherwise 'Premium'.
String priceTier(double price) {
  if (price < 500) return 'Budget';
  if (price < 2000) return 'Standard';
  return 'Premium';
}
