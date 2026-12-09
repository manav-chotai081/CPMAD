import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

/// Talks to the product web API with the `http` package only
/// (default server: https://dummyjson.com).
///
/// GET  /products?limit=N  -> {"products": [ ... ]}
/// POST /products/add      -> the new product (the server only simulates)
/// PUT  /products/{id}     -> the updated product (simulated as well)
class ProductApi {
  ProductApi({http.Client? client, this.baseUrl = 'https://dummyjson.com'})
      : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json',
  };

  // >>> Q5K1 START
  Future<List<Product>> fetchProducts({int limit = 20}) async {
    // TODO (Q5): GET $baseUrl/products?limit=$limit -> list of Product
    final response = await _client.get(
      Uri.parse('$baseUrl/products?limit=$limit'),
    );
    if (response.statusCode != 200) {
      throw Exception('Could not load products');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final products = data['products'] as List;
    return products
        .map((item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
  }
  // <<< Q5K1 END

  // >>> Q5K2 START
  Future<Product> addProduct(Product product) async {
    // TODO (Q5-A): POST $baseUrl/products/add with the JSON body
    final response = await _client.post(
      Uri.parse('$baseUrl/products/add'),
      headers: _jsonHeaders,
      body: jsonEncode(product.toJson()),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Could not save product');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return Product.fromJson(data);
  }
  // <<< Q5K2 END

  // >>> Q5K3 START
  Future<Product> updateProduct(Product product) async {
    // TODO (Q5-B): PUT $baseUrl/products/${product.id} with the JSON body
    final response = await _client.put(
      Uri.parse('$baseUrl/products/${product.id}'),
      headers: _jsonHeaders,
      body: jsonEncode(product.toJson()),
    );
    if (response.statusCode != 200) {
      throw Exception('Could not save product');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return Product.fromJson(data);
  }
  // <<< Q5K3 END
}
