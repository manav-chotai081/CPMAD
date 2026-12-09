import 'package:shared_preferences/shared_preferences.dart';

import '../models/local_item.dart';

/// Remembers which items are done (key-value pairs, SharedPreferences).
class ItemStorage {
  static const String doneKey = 'done';

  // >>> Q2B1 START
  Future<void> saveDone(List<LocalItem> items) async {
    // TODO (Q2-B): write the names of the done items under doneKey
    final prefs = await SharedPreferences.getInstance();
    final names = <String>[];
    for (final item in items) {
      if (item.done) {
        names.add(item.name);
      }
    }
    await prefs.setStringList(doneKey, names);
  }

  Future<void> loadDone(List<LocalItem> items) async {
    // TODO (Q2-B): read the names; no saved data -> items stay unchanged
    final prefs = await SharedPreferences.getInstance();
    final names = prefs.getStringList(doneKey);
    if (names == null) return;
    for (final item in items) {
      item.done = names.contains(item.name);
    }
  }
  // <<< Q2B1 END
}
