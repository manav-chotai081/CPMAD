import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class Product {
  final String id;
  final String title;
  final String category;
  final String imageUrl;
  final List<String> images;
  final String? badge;
  final double rating;
  final String reviews;
  final String boughtText;
  final String price;
  final String mrp;
  final String discount;
  final String deliveryText;
  final String description;
  final bool inStock;

  const Product({
    required this.id,
    required this.title,
    required this.category,
    required this.imageUrl,
    required this.images,
    this.badge,
    required this.rating,
    required this.reviews,
    required this.boughtText,
    required this.price,
    required this.mrp,
    required this.discount,
    required this.deliveryText,
    required this.description,
    this.inStock = true,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'category': category,
        'imageUrl': imageUrl,
        'images': images,
        'badge': badge,
        'rating': rating,
        'reviews': reviews,
        'boughtText': boughtText,
        'price': price,
        'mrp': mrp,
        'discount': discount,
        'deliveryText': deliveryText,
        'description': description,
        'inStock': inStock,
      };

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: (map['id'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      category: (map['category'] as String?) ?? '',
      imageUrl: (map['imageUrl'] as String?) ?? '',
      images: List<String>.from(map['images'] ?? [map['imageUrl'] ?? '']),
      badge: map['badge'] as String?,
      rating: (map['rating'] as num?)?.toDouble() ?? 4.0,
      reviews: (map['reviews'] as String?) ?? '0',
      boughtText: (map['boughtText'] as String?) ?? '',
      price: (map['price'] as String?) ?? '₹0',
      mrp: (map['mrp'] as String?) ?? '₹0',
      discount: (map['discount'] as String?) ?? '0%',
      deliveryText: (map['deliveryText'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      inStock: (map['inStock'] as bool?) ?? true,
    );
  }
}

const List<Product> sampleProducts = [
  Product(
    id: 'wire_90m',
    title: 'Havells Copper House Wire 90m Flame Retardant',
    category: 'Wires & Cables',
    imageUrl: 'https://res.cloudinary.com/dbyrxmnjo/image/upload/v1796813682/wire_1mm_2_core_1_3_qjrohr.jpg',
    images: [
      'https://res.cloudinary.com/dbyrxmnjo/image/upload/v1796813682/wire_1mm_2_core_1_3_qjrohr.jpg',
      'https://res.cloudinary.com/dbyrxmnjo/image/upload/v1796813614/wire_1.5mm_2_core_4_ewnw7v.jpg',
      'https://res.cloudinary.com/dbyrxmnjo/image/upload/v1796813614/wire_1mm_4_xwox21.avif',
      'https://res.cloudinary.com/dbyrxmnjo/image/upload/v1796813683/wire_1mm_2_xjvfs6.jpg',
      'https://res.cloudinary.com/dbyrxmnjo/image/upload/v1796813613/wire_0.75mm_2_zs3tip.jpg',
    ],
    badge: 'Best seller',
    rating: 4.5,
    reviews: '12.4K',
    boughtText: '2K+ bought in past month',
    price: '₹1,450',
    mrp: '₹2,100',
    discount: '31%',
    deliveryText: 'FREE delivery Tomorrow',
    description:
        'High-purity electrolytic grade copper conductor with flame retardant PVC insulation. Ideal for residential and commercial concealed wiring.',
  ),
  Product(
    id: 'led_12w',
    title: 'Philips 12W Smart LED Bulb Cool Daylight (Pack of 4)',
    category: 'Lighting',
    imageUrl: 'https://images.unsplash.com/photo-1513506003901-1e6a229e2d15?w=400',
    images: [
      'https://images.unsplash.com/photo-1513506003901-1e6a229e2d15?w=600',
      'https://images.unsplash.com/photo-1565814329452-e1efa11c5b89?w=600',
    ],
    badge: 'Trending',
    rating: 4.4,
    reviews: '8.9K',
    boughtText: '5K+ bought in past month',
    price: '₹499',
    mrp: '₹899',
    discount: '44%',
    deliveryText: 'FREE delivery Tomorrow',
    description:
        'Energy-saving 12W LED bulbs with B22 base, 6500K cool daylight, and surge protection up to 4kV.',
  ),
  Product(
    id: 'switch_6a',
    title: 'Anchor Modular Switchboard 6A Socket & Switch Set',
    category: 'Switches',
    imageUrl: 'https://images.unsplash.com/photo-1544724569-5f546fd6f2b5?w=400',
    images: [
      'https://images.unsplash.com/photo-1544724569-5f546fd6f2b5?w=600',
      'https://images.unsplash.com/photo-1558002038-1055907df827?w=600',
    ],
    badge: 'Top rated',
    rating: 4.3,
    reviews: '4.2K',
    boughtText: '1K+ bought in past month',
    price: '₹349',
    mrp: '₹550',
    discount: '37%',
    deliveryText: 'FREE delivery Fri, 11 Dec',
    description:
        'Fire-resistant polycarbonate modular switchboard with brass terminals and smooth soft-touch switches.',
  ),
  Product(
    id: 'fan_1200mm',
    title: 'Crompton High Speed Ceiling Fan 1200mm Energy Saver',
    category: 'Appliances',
    imageUrl: 'https://images.unsplash.com/photo-1585338107529-13afc5f02586?w=400',
    images: [
      'https://images.unsplash.com/photo-1585338107529-13afc5f02586?w=600',
      'https://images.unsplash.com/photo-1617104678098-de229db51175?w=600',
    ],
    badge: 'Limited deal',
    rating: 4.2,
    reviews: '6.1K',
    boughtText: '3K+ bought in past month',
    price: '₹2,199',
    mrp: '₹3,499',
    discount: '37%',
    deliveryText: 'FREE delivery Tomorrow',
    description:
        'High-speed 380 RPM ceiling fan with double ball bearing, 100% copper motor, and anti-dust blades.',
  ),
  Product(
    id: 'mcb_32a',
    title: 'Schneider Electric MCB 32A Single Pole Circuit Breaker',
    category: 'Protection',
    imageUrl: 'https://images.unsplash.com/photo-1581092160607-ee22621dd758?w=400',
    images: [
      'https://images.unsplash.com/photo-1581092160607-ee22621dd758?w=600',
      'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?w=600',
    ],
    badge: null,
    rating: 4.6,
    reviews: '2.8K',
    boughtText: '800+ bought in past month',
    price: '₹280',
    mrp: '₹420',
    discount: '33%',
    deliveryText: 'FREE delivery Fri, 11 Dec',
    description:
        '10kA breaking capacity C-curve MCB for reliable overload and short-circuit protection.',
  ),
];

class CartItem {
  final Product product;
  final int quantity;

  const CartItem({required this.product, this.quantity = 1});

  CartItem copyWith({int? quantity}) =>
      CartItem(product: product, quantity: quantity ?? this.quantity);
}

final ValueNotifier<List<CartItem>> cartItems = ValueNotifier<List<CartItem>>([]);
final ValueNotifier<List<Product>> wishlistItems = ValueNotifier<List<Product>>([]);

final FirebaseFirestore _db = FirebaseFirestore.instance;
final FirebaseAuth _auth = FirebaseAuth.instance;

Future<bool> addToCart(Product product) async {
  final uid = _auth.currentUser?.uid;
  if (uid == null) return false;

  final list = List<CartItem>.from(cartItems.value);
  final index = list.indexWhere((c) => c.product.id == product.id);
  int newQty = 1;
  if (index >= 0) {
    newQty = list[index].quantity + 1;
    list[index] = list[index].copyWith(quantity: newQty);
  } else {
    list.add(CartItem(product: product, quantity: 1));
  }
  cartItems.value = list;
  await _db.collection('users').doc(uid).collection('cart').doc(product.id).set({
    ...product.toMap(),
    'quantity': newQty,
  });
  return true;
}

Future<void> incrementCartQty(String productId) async {
  final list = List<CartItem>.from(cartItems.value);
  final index = list.indexWhere((c) => c.product.id == productId);
  if (index < 0) return;
  final newQty = list[index].quantity + 1;
  list[index] = list[index].copyWith(quantity: newQty);
  cartItems.value = list;
  final uid = _auth.currentUser?.uid;
  if (uid != null) {
    await _db.collection('users').doc(uid).collection('cart').doc(productId).update({'quantity': newQty});
  }
}

Future<void> decrementCartQty(String productId) async {
  final list = List<CartItem>.from(cartItems.value);
  final index = list.indexWhere((c) => c.product.id == productId);
  if (index < 0) return;
  final newQty = list[index].quantity - 1;
  if (newQty <= 0) {
    await removeFromCart(productId);
    return;
  }
  list[index] = list[index].copyWith(quantity: newQty);
  cartItems.value = list;
  final uid = _auth.currentUser?.uid;
  if (uid != null) {
    await _db.collection('users').doc(uid).collection('cart').doc(productId).update({'quantity': newQty});
  }
}

Future<void> updateCartQuantity(String productId, int delta) async {
  final list = List<CartItem>.from(cartItems.value);
  final index = list.indexWhere((item) => item.product.id == productId);
  if (index < 0) return;

  final newQty = list[index].quantity + delta;
  if (newQty <= 0) {
    await removeFromCart(productId);
    return;
  }

  final updated = list[index].copyWith(quantity: newQty);
  list[index] = updated;
  cartItems.value = list;

  final uid = _auth.currentUser?.uid;
  if (uid != null) {
    await _db.collection('users').doc(uid).collection('cart').doc(productId).set({
      ...updated.product.toMap(),
      'quantity': newQty,
    });
  }
}

Future<void> removeFromCart(String productId) async {
  cartItems.value = cartItems.value.where((c) => c.product.id != productId).toList();
  final uid = _auth.currentUser?.uid;
  if (uid != null) {
    await _db.collection('users').doc(uid).collection('cart').doc(productId).delete();
  }
}

bool isInWishlist(String productId) {
  return wishlistItems.value.any((p) => p.id == productId);
}

Future<void> toggleWishlist(Product product) async {
  final uid = _auth.currentUser?.uid;
  if (isInWishlist(product.id)) {
    wishlistItems.value = wishlistItems.value.where((p) => p.id != product.id).toList();
    if (uid != null) {
      await _db.collection('users').doc(uid).collection('wishlist').doc(product.id).delete();
    }
  } else {
    wishlistItems.value = [...wishlistItems.value, product];
    if (uid != null) {
      await _db.collection('users').doc(uid).collection('wishlist').doc(product.id).set(product.toMap());
    }
  }
}

