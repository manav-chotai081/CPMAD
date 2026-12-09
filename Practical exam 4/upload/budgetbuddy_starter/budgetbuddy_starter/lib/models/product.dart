/// A product of the web API (no image is used in this app).
class Product {
  const Product({
    this.id,
    required this.title,
    this.description = '',
    this.category = '',
    this.price = 0,
  });

  /// Null for a product that is not saved yet.
  final int? id;
  final String title;
  final String description;
  final String category;
  final double price;

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int?,
      title: (json['title'] ?? '') as String,
      description: (json['description'] ?? '') as String,
      category: (json['category'] ?? '') as String,
      price: ((json['price'] ?? 0) as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'category': category,
        'price': price,
      };
}
