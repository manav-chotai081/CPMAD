import 'package:flutter/material.dart';
import 'package:animated_product_app/models/product_item.dart';

class AnimatedProductDetailsScreen extends StatefulWidget {
  final ProductItem product;

  const AnimatedProductDetailsScreen({super.key, required this.product});

  @override
  State<AnimatedProductDetailsScreen> createState() => _AnimatedProductDetailsScreenState();
}

// SingleTickerProviderStateMixin required for AnimationController
class _AnimatedProductDetailsScreenState extends State<AnimatedProductDetailsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _favController;
  late Animation<double> _scaleAnimation;
  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
    // 1. Explicit Animation: AnimationController and Tween
    _favController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    // 2. Tween scaling from 1.0 to 1.5 with Curves.bounceOut
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.5).animate(
      CurvedAnimation(parent: _favController, curve: Curves.bounceOut),
    );
  }

  void _toggleFavorite() {
    setState(() {
      isFavorite = !isFavorite;
    });

    if (isFavorite) {
      _favController.forward().then((_) => _favController.reverse());
    }
  }

  @override
  void dispose() {
    _favController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product.title),
        actions: [
          // Animated Favorite Button using ScaleTransition
          ScaleTransition(
            scale: _scaleAnimation,
            child: IconButton(
              key: const Key('animatedFavButton'),
              icon: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? Colors.red : Colors.grey,
                size: 28,
              ),
              onPressed: _toggleFavorite,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hero Animation matched with catalogue tag
            Hero(
              tag: 'product_hero_${widget.product.id}',
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.purple.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.purple.shade200, width: 2),
                ),
                child: Center(
                  child: Icon(
                    widget.product.icon,
                    size: 100,
                    color: Colors.purple,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              widget.product.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Rs. ${widget.product.price.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 22, color: Colors.purple, fontWeight: FontWeight.bold),
            ),
            const Divider(height: 24),
            const Text(
              'Description',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              widget.product.description,
              style: const TextStyle(fontSize: 15, height: 1.4, color: Colors.black87),
            ),
            const Spacer(),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${widget.product.title} added to cart!')),
                );
              },
              child: const Text('Add to Cart', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}

