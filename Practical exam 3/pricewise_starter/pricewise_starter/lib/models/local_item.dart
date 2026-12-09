/// One entry of the local list (name, category, price and a counter).
class LocalItem {
  LocalItem({
    required this.name,
    required this.category,
    required this.unitPrice,
    this.count = 1,
  });

  final String name;
  final String category;
  final double unitPrice;

  /// Quantity / units shown with the + and - buttons.
  int count;
}
