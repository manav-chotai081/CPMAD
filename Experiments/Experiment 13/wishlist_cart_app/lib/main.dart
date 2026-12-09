import 'package:flutter/material.dart';
import 'state/wishlist_state.dart';
import 'screens/wishlist_catalog_screen.dart';

void main() {
  runApp(const WishlistCartApp());
}

class WishlistCartApp extends StatefulWidget {
  final WishlistState? state;

  const WishlistCartApp({super.key, this.state});

  @override
  State<WishlistCartApp> createState() => _WishlistCartAppState();
}

class _WishlistCartAppState extends State<WishlistCartApp> {
  late WishlistState _state;

  @override
  void initState() {
    super.initState();
    _state = widget.state ?? WishlistState();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wishlist & Cart App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple),
        useMaterial3: true,
      ),
      home: WishlistCatalogScreen(state: _state),
    );
  }
}
