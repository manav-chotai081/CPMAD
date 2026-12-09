import '../models/local_item.dart';

/// Items shown on the first start.
List<LocalItem> sampleItems() => [
      LocalItem(name: 'Hotel Booking', category: 'Stay', unitPrice: 5200, done: true),
      LocalItem(name: 'Street Food Tour', category: 'Food', unitPrice: 900, done: false),
      LocalItem(name: 'Metro Pass', category: 'Travel', unitPrice: 450, done: true),
      LocalItem(name: 'Airport Cab', category: 'Travel', unitPrice: 1100, done: false),
      LocalItem(name: 'Welcome Dinner', category: 'Food', unitPrice: 1600, done: false),
    ];
