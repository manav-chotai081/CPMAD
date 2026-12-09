/// One entry of the local list (expense).
class LocalItem {
  LocalItem({
    required this.name,
    required this.category,
    required this.unitPrice,
    this.done = false,
  });

  final String name;
  final String category;
  final double unitPrice;

  /// True when the item is paid.
  bool done;
}
