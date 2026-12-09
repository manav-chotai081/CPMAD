import '../models/local_item.dart';

/// Items shown on the first start.
List<LocalItem> sampleItems() => [
      LocalItem(name: 'Mechanical Keyboard', category: 'Gadgets', unitPrice: 3499, done: false),
      LocalItem(name: 'Clean Code', category: 'Books', unitPrice: 650, done: true),
      LocalItem(name: 'Desk Lamp', category: 'Home', unitPrice: 899, done: false),
      LocalItem(name: 'Noise Earbuds', category: 'Gadgets', unitPrice: 1499, done: false),
      LocalItem(name: 'Atomic Habits', category: 'Books', unitPrice: 499, done: true),
    ];
