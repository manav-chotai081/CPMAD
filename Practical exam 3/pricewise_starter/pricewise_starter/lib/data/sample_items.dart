import '../models/local_item.dart';

/// Items shown on the first start.
List<LocalItem> sampleItems() => [
      LocalItem(name: 'Earbuds', category: 'Budget', unitPrice: 499, count: 1),
      LocalItem(name: 'Smart Watch', category: 'Standard', unitPrice: 1999, count: 1),
      LocalItem(name: 'Laptop Stand', category: 'Standard', unitPrice: 899, count: 1),
      LocalItem(name: 'Camera', category: 'Premium', unitPrice: 24999, count: 1),
    ];
