import '../models/local_item.dart';

// >>> Q1 START
/// The [n] most expensive items, most expensive first. The input list is not
/// changed; [n] larger than the list gives all items, [n] <= 0 gives none.

// TODO (Q1-a): copy, sort, take
List<LocalItem> topExpensive(List<LocalItem> items, int n) {
  // TODO (Q1-a): copy, sort, take
  if (n <= 0) {
    return [];
  }

  final sortedItems = List<LocalItem>.from(items);
  sortedItems.sort((a, b) => b.unitPrice.compareTo(a.unitPrice));

  if (n >= sortedItems.length) {
    return sortedItems;
  }
  return sortedItems.sublist(0, n);
}

/// Average of the prices delivered by [loader] (0 for an empty list).
/// An error of the loader is passed on to the caller.
// TODO (Q1-b): await the loader, then a loop
Future<double> averagePrice(Future<List<double>> Function() loader) async {
  // TODO (Q1-b): await the loader, then a loop
  final prices = await loader();
  if (prices.isEmpty) {
    return 0;
  }

  double total = 0;
  for (final price in prices) {
    total += price;
  }
  return total / prices.length;
}
// <<< Q1 END
