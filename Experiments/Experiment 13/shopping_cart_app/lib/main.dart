import 'package:flutter/material.dart';
import 'state/cart_state.dart';
import 'services/product_api_service.dart';
import 'screens/product_catalog_screen.dart';

void main() {
  runApp(const ShoppingCartApp());
}

class ShoppingCartApp extends StatefulWidget {
  final ProductApiService? apiService;

  const ShoppingCartApp({super.key, this.apiService});

  @override
  State<ShoppingCartApp> createState() => _ShoppingCartAppState();
}

class _ShoppingCartAppState extends State<ShoppingCartApp> {
  final CartState _cartState = CartState();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shopping Cart App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: ProductCatalogScreen(
        apiService: widget.apiService,
        cartState: _cartState,
      ),
    );
  }
}
