import '../models/local_item.dart';

// >>> Q1 START
/// Sum of unitPrice per category; the categories keep the order of their first appearance.
Map<String, double> totalsByCategory(List<LocalItem> items) {
  // TODO (Q1-a): use a loop and a Map
  return {};
}

/// Runs [action] up to [attempts] times. Returns the first result; when every
/// attempt fails the error of the last attempt is thrown.
Future<T> retry<T>(Future<T> Function() action, {int attempts = 3}) async {
  // TODO (Q1-b): loop, try / catch, await
  return action();
}
// <<< Q1 END
