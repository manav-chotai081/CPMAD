import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';

class ProductApiService {
  final http.Client? client;

  ProductApiService({this.client});

  Future<List<Product>> fetchProducts() async {
    final httpClient = client ?? http.Client();

    try {
      final response = await httpClient.get(
        Uri.parse('https://fakestoreapi.com/products'),
      ).timeout(
        const Duration(seconds: 5),
        onTimeout: () => throw Exception('Connection timeout. Please retry.'),
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((json) => Product.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load products: ${response.statusCode}');
      }
    } catch (e) {
      if (client == null) {
        // Fallback simulated list for offline safety
        return [
          Product(
            id: 1,
            title: 'Wireless Bluetooth Headphones',
            price: 79.99,
            category: 'Electronics',
            description: 'High-fidelity audio with active noise cancellation.',
          ),
          Product(
            id: 2,
            title: 'Cotton Crewneck T-Shirt',
            price: 24.50,
            category: 'Clothing',
            description: '100% breathable organic cotton daily wear.',
          ),
          Product(
            id: 3,
            title: 'Stainless Steel Water Bottle',
            price: 18.00,
            category: 'Accessories',
            description: 'Double-walled vacuum insulated thermal flask.',
          ),
          Product(
            id: 4,
            title: 'Mechanical Gaming Keyboard',
            price: 110.00,
            category: 'Electronics',
            description: 'RGB backlit mechanical switches for gamers.',
          ),
        ];
      }
      rethrow;
    }
  }
}

