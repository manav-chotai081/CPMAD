import '../models/local_item.dart';

/// Items shown on the first start.
List<LocalItem> sampleItems() => [
      LocalItem(name: 'Rice 5 kg', category: 'Food', unitPrice: 320, count: 1),
      LocalItem(name: 'Desk Lamp', category: 'Home', unitPrice: 899, count: 2),
      LocalItem(name: 'USB Cable', category: 'Tech', unitPrice: 199, count: 3),
      LocalItem(name: 'Notebook', category: 'Home', unitPrice: 60, count: 4),
    ];
