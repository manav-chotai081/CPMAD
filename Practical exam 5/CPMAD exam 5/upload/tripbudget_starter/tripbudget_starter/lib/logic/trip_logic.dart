import '../models/local_item.dart';

// >>> Q1 START
/// The cheapest item that is not done yet; null when every item is done
/// (or the list is empty). Use a loop; the list is not changed.
LocalItem? cheapestOpen(List<LocalItem> items) {
  // TODO (Q1-a): loop, skip done items, remember the cheapest
  LocalItem? cheapest;
  for (final item in items) {
    if (item.done) continue;
    if (cheapest == null || item.unitPrice < cheapest.unitPrice) {
      cheapest = item;
    }
  }
  return cheapest;
}
// <<< Q1 END
