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

  // >>> Q4K1 START
  Future<List<Product>> fetchProducts({int limit = 20}) async {
    // TODO (Q4): GET $baseUrl/products?limit=$limit -> list of Product
    final uri = Uri.parse('$baseUrl/products?limit=$limit');
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Failed to load products');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final list = data['products'] as List<dynamic>;
    final result = <Product>[];
    for (final item in list) {
      result.add(Product.fromJson(item as Map<String, dynamic>));
    }
    return result;
  }
  // <<< Q4K1 END

  // >>> Q4K2 START
  Future<Product> addProduct(Product product) async {
    // TODO (Q4-A): POST $baseUrl/products/add with the JSON body
    final uri = Uri.parse('$baseUrl/products/add');
    final response = await _client.post(
      uri,
      headers: _jsonHeaders,
      body: jsonEncode(product.toJson()),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to add product');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return Product.fromJson(data);
  }
  // <<< Q4K2 END

  // >>> Q4K3 START
  Future<Product> updateProduct(Product product) async {
    // TODO (Q4-B): PUT $baseUrl/products/${product.id} with the JSON body
    return product;
  }
  // <<< Q4K3 END
}
