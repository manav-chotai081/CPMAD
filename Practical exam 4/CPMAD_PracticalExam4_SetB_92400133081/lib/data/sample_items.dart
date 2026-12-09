import '../models/local_item.dart';

/// Items shown on the first start.
List<LocalItem> sampleItems() => [
      LocalItem(name: 'Groceries', category: 'Food', unitPrice: 2400, done: true),
      LocalItem(name: 'Train Ticket', category: 'Travel', unitPrice: 640, done: false),
      LocalItem(name: 'Electricity', category: 'Bills', unitPrice: 1850, done: false),
      LocalItem(name: 'Dinner Out', category: 'Food', unitPrice: 1200, done: true),
      LocalItem(name: 'Phone Bill', category: 'Bills', unitPrice: 599, done: false),
    ];
