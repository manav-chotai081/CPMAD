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
    return [];
  }
  // <<< Q5K1 END

  // >>> Q5K2 START
  Future<Product> addProduct(Product product) async {
    // TODO (Q5-A): POST $baseUrl/products/add with the JSON body
    return product;
  }
  // <<< Q5K2 END

  // >>> Q5K3 START
  Future<Product> updateProduct(Product product) async {
    // TODO (Q5-B): PUT $baseUrl/products/${product.id} with the JSON body
    return product;
  }
  // <<< Q5K3 END
}
