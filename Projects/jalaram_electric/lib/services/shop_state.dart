import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class Product {
  final String id;
  final String title;
  final String category;
  final String subcategory;
  final String brand;
  final String sku;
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
  final int stockQty;
  final int lowStockThreshold;
  final int minOrderQty;
  final int maxOrderQty;
  final bool archived;
  final Map<String, String> specs;

  const Product({
    required this.id,
    required this.title,
    required this.category,
    this.subcategory = 'General',
    this.brand = 'Jalaram',
    this.sku = 'JE-100',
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
    this.stockQty = 25,
    this.lowStockThreshold = 5,
    this.minOrderQty = 1,
    this.maxOrderQty = 10,
    this.archived = false,
    this.specs = const {},
  });

  bool get inStock => stockQty > 0 && !archived;
  bool get isLowStock => stockQty > 0 && stockQty <= lowStockThreshold;

  int get numericPrice =>
      int.tryParse(price.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  Product copyWith({
    String? title,
    String? category,
    String? subcategory,
    String? brand,
    String? sku,
    String? imageUrl,
    List<String>? images,
    String? price,
    String? mrp,
    String? discount,
    int? stockQty,
    bool? archived,
  }) {
    return Product(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      subcategory: subcategory ?? this.subcategory,
      brand: brand ?? this.brand,
      sku: sku ?? this.sku,
      imageUrl: imageUrl ?? this.imageUrl,
      images: images ?? this.images,
      badge: badge,
      rating: rating,
      reviews: reviews,
      boughtText: boughtText,
      price: price ?? this.price,
      mrp: mrp ?? this.mrp,
      discount: discount ?? this.discount,
      deliveryText: deliveryText,
      description: description,
      stockQty: stockQty ?? this.stockQty,
      lowStockThreshold: lowStockThreshold,
      archived: archived ?? this.archived,
      specs: specs,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'category': category,
    'subcategory': subcategory,
    'brand': brand,
    'sku': sku,
    'imageUrl': imageUrl,
    'images': images,
    'badge': badge,
    'rating': rating,
    'reviews': reviews,
    'boughtText': boughtText,
    'price': price,
    'numericPrice': numericPrice,
    'mrp': mrp,
    'discount': discount,
    'deliveryText': deliveryText,
    'description': description,
    'stockQty': stockQty,
    'lowStockThreshold': lowStockThreshold,
    'minOrderQty': minOrderQty,
    'maxOrderQty': maxOrderQty,
    'inStock': inStock,
    'archived': archived,
    'specs': specs,
  };

  factory Product.fromMap(Map<String, dynamic> map) {
    final stock =
        (map['stockQty'] as num?)?.toInt() ??
        (((map['inStock'] as bool?) ?? true) ? 25 : 0);
    return Product(
      id: (map['id'] as String?) ?? (map['productId'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      category: (map['category'] as String?) ?? '',
      subcategory: (map['subcategory'] as String?) ?? 'General',
      brand: (map['brand'] as String?) ?? 'Jalaram',
      sku: (map['sku'] as String?) ?? 'JE-100',
      imageUrl: (map['imageUrl'] as String?) ?? '',
      images: List<String>.from(map['images'] ?? [map['imageUrl'] ?? '']),
      badge: map['badge'] as String?,
      rating: (map['rating'] as num?)?.toDouble() ?? 4.0,
      reviews: (map['reviews'] as String?) ?? '0',
      boughtText: (map['boughtText'] as String?) ?? '',
      price:
          (map['price'] as String?) ??
          '₹${(map['unitPrice'] as num?)?.toInt() ?? 0}',
      mrp: (map['mrp'] as String?) ?? '₹0',
      discount: (map['discount'] as String?) ?? '0%',
      deliveryText: (map['deliveryText'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      stockQty: stock,
      lowStockThreshold: (map['lowStockThreshold'] as num?)?.toInt() ?? 5,
      minOrderQty: (map['minOrderQty'] as num?)?.toInt() ?? 1,
      maxOrderQty: (map['maxOrderQty'] as num?)?.toInt() ?? 10,
      archived: (map['archived'] as bool?) ?? false,
      specs: Map<String, String>.from(map['specs'] ?? {}),
    );
  }
}

const List<Product> sampleProducts = [
  Product(
    id: 'wire_90m',
    title: 'Havells Copper House Wire 90m Flame Retardant',
    category: 'Wires & Cables',
    subcategory: 'House Wiring',
    brand: 'Havells',
    sku: 'HAV-WR-90M',
    imageUrl:
        'https://res.cloudinary.com/dbyrxmnjo/image/upload/v1796813614/wire_1.5mm_2_core_4_ewnw7v.jpg',
    images: [
      'https://res.cloudinary.com/dbyrxmnjo/image/upload/v1796813614/wire_1.5mm_2_core_4_ewnw7v.jpg',
      'https://res.cloudinary.com/dbyrxmnjo/image/upload/v1796813682/wire_1mm_2_core_1_3_qjrohr.jpg',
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
    stockQty: 30,
    specs: {
      'Conductor': 'Electrolytic Copper',
      'Length': '90 Meters',
      'Voltage Grade': '1100V',
      'Insulation': 'FR-LSH PVC',
      'Certification': 'IS 694 ISI Marked',
    },
  ),
  Product(
    id: 'led_12w',
    title: 'Philips 12W Smart LED Bulb Cool Daylight (Pack of 4)',
    category: 'Lighting',
    subcategory: 'LED Bulbs',
    brand: 'Philips',
    sku: 'PHL-LED-12W',
    imageUrl:
        'https://images.unsplash.com/photo-1513506003901-1e6a229e2d15?w=400',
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
    stockQty: 45,
    specs: {
      'Wattage': '12W',
      'Base': 'B22 Pin',
      'Color Temp': '6500K Cool Daylight',
      'Surge Protection': '4kV',
    },
  ),
  Product(
    id: 'switch_6a',
    title: 'Anchor Modular Switchboard 6A Socket & Switch Set',
    category: 'Switches',
    subcategory: 'Modular Switches',
    brand: 'Anchor',
    sku: 'ANC-SW-6A',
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
    stockQty: 4,
    specs: {
      'Current Rating': '6A',
      'Material': 'FR Polycarbonate',
      'Terminals': 'Brass Contacts',
    },
  ),
  Product(
    id: 'fan_1200mm',
    title: 'Crompton High Speed Ceiling Fan 1200mm Energy Saver',
    category: 'Appliances',
    subcategory: 'Ceiling Fans',
    brand: 'Crompton',
    sku: 'CRM-FAN-1200',
    imageUrl:
        'https://images.unsplash.com/photo-1585338107529-13afc5f02586?w=400',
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
    stockQty: 14,
    specs: {
      'Sweep': '1200 mm',
      'Speed': '380 RPM',
      'Motor': '100% Copper',
      'Warranty': '2 Years',
    },
  ),
  Product(
    id: 'mcb_32a',
    title: 'Schneider Electric MCB 32A Single Pole Circuit Breaker',
    category: 'Protection',
    subcategory: 'MCB & RCCB',
    brand: 'Schneider',
    sku: 'SCH-MCB-32A',
    imageUrl:
        'https://images.unsplash.com/photo-1581092160607-ee22621dd758?w=400',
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
    stockQty: 20,
    specs: {
      'Rated Current': '32A',
      'Poles': 'Single Pole (SP)',
      'Breaking Capacity': '10 kA',
      'Curve': 'C-Curve',
    },
  ),
];

class CartItem {
  final Product product;
  final int quantity;
  final String variantLabel;
  final int unitPrice;

  const CartItem({
    required this.product,
    this.quantity = 1,
    this.variantLabel = '',
    int? unitPrice,
  }) : unitPrice = unitPrice ?? 0;

  int get effectiveUnitPrice =>
      unitPrice > 0 ? unitPrice : product.numericPrice;

  CartItem copyWith({int? quantity, String? variantLabel, int? unitPrice}) =>
      CartItem(
        product: product,
        quantity: quantity ?? this.quantity,
        variantLabel: variantLabel ?? this.variantLabel,
        unitPrice: unitPrice ?? this.unitPrice,
      );
}

class CouponModel {
  final String code;
  final String type; // 'percent' or 'flat'
  final int value;
  final int minOrder;
  final int maxDiscount;
  final bool active;

  const CouponModel({
    required this.code,
    required this.type,
    required this.value,
    this.minOrder = 0,
    this.maxDiscount = 1000,
    this.active = true,
  });
}

class CouponValidation {
  final bool valid;
  final int discount;
  final String message;

  const CouponValidation({
    required this.valid,
    required this.discount,
    required this.message,
  });
}

class CheckoutTotals {
  final int subtotal;
  final int discount;
  final int tax;
  final int deliveryFee;
  final int total;

  const CheckoutTotals({
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.deliveryFee,
    required this.total,
  });
}

class DeliveryAddress {
  final String id;
  final String name;
  final String phone;
  final String street;
  final String city;
  final String state;
  final String pinCode;
  final bool isDefault;

  const DeliveryAddress({
    required this.id,
    required this.name,
    required this.phone,
    required this.street,
    required this.city,
    required this.state,
    required this.pinCode,
    this.isDefault = false,
  });

  DeliveryAddress copyWith({
    String? name,
    String? phone,
    String? street,
    String? city,
    String? state,
    String? pinCode,
    bool? isDefault,
  }) {
    return DeliveryAddress(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      street: street ?? this.street,
      city: city ?? this.city,
      state: state ?? this.state,
      pinCode: pinCode ?? this.pinCode,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'phone': phone,
    'street': street,
    'city': city,
    'state': state,
    'pinCode': pinCode,
    'isDefault': isDefault,
  };

  factory DeliveryAddress.fromMap(Map<String, dynamic> map) => DeliveryAddress(
    id: (map['id'] as String?) ?? '',
    name: (map['name'] as String?) ?? '',
    phone: (map['phone'] as String?) ?? '',
    street: (map['street'] as String?) ?? '',
    city: (map['city'] as String?) ?? '',
    state: (map['state'] as String?) ?? '',
    pinCode: (map['pinCode'] as String?) ?? '',
    isDefault: (map['isDefault'] as bool?) ?? false,
  );

  String get formatted => '$street, $city, $state - $pinCode';
}

class OrderModel {
  final String documentId;
  final String orderNumber;
  final List<CartItem> items;
  final int subtotal;
  final int tax;
  final int deliveryFee;
  final int discount;
  final int total;
  final String paymentMethod;
  final String paymentStatus;
  final String transactionRef;
  final String deliveryType;
  final String address;
  final String
  status; // Placed, Confirmed, Packed, Dispatched, Out for Delivery, Delivered, Cancelled, Returned
  final int trackingStep; // 0..5
  final String courierName;
  final String trackingNumber;
  final String createdAt;

  const OrderModel({
    this.documentId = '',
    required this.orderNumber,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.deliveryFee,
    required this.discount,
    required this.total,
    required this.paymentMethod,
    required this.paymentStatus,
    this.transactionRef = '',
    required this.deliveryType,
    required this.address,
    this.status = 'Active',
    this.trackingStep = 1,
    this.courierName = '',
    this.trackingNumber = '',
    required this.createdAt,
  });

  OrderModel copyWith({
    String? status,
    String? paymentStatus,
    int? trackingStep,
    String? transactionRef,
    String? courierName,
    String? trackingNumber,
  }) {
    return OrderModel(
      documentId: documentId,
      orderNumber: orderNumber,
      items: items,
      subtotal: subtotal,
      tax: tax,
      deliveryFee: deliveryFee,
      discount: discount,
      total: total,
      paymentMethod: paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      transactionRef: transactionRef ?? this.transactionRef,
      deliveryType: deliveryType,
      address: address,
      status: status ?? this.status,
      trackingStep: trackingStep ?? this.trackingStep,
      courierName: courierName ?? this.courierName,
      trackingNumber: trackingNumber ?? this.trackingNumber,
      createdAt: createdAt,
    );
  }
}

final ValueNotifier<List<Product>> catalogProducts =
    ValueNotifier<List<Product>>(List<Product>.from(sampleProducts));
final ValueNotifier<List<String>> appCategories = ValueNotifier<List<String>>([
  'Wires & Cables',
  'Lighting',
  'Switches',
  'Appliances',
  'Protection',
]);

Future<String?> addAppCategory(String name) async {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return 'Category name cannot be empty.';
  if (appCategories.value.any(
    (c) => c.toLowerCase() == trimmed.toLowerCase(),
  )) {
    return 'Category "$trimmed" already exists.';
  }
  try {
    await _db
        .collection('categories')
        .doc(trimmed)
        .set({'name': trimmed, 'active': true}, SetOptions(merge: true));
    appCategories.value = [...appCategories.value, trimmed];
    return null;
  } catch (e) {
    return 'Failed to save category: $e';
  }
}

final ValueNotifier<List<CartItem>> cartItems = ValueNotifier<List<CartItem>>(
  [],
);
final ValueNotifier<List<Product>> wishlistItems = ValueNotifier<List<Product>>(
  [],
);
final ValueNotifier<List<Product>> compareItems = ValueNotifier<List<Product>>(
  [],
);
final ValueNotifier<List<Product>> recentlyViewedProducts =
    ValueNotifier<List<Product>>([]);

void recordProductView(Product product) {
  final updated = [
    product,
    ...recentlyViewedProducts.value.where((p) => p.id != product.id),
  ];
  recentlyViewedProducts.value = updated.take(20).toList();
}

void removeCoupon() {
  appliedCoupon.value = '';
}
final ValueNotifier<List<String>> recentSearches = ValueNotifier<List<String>>([
  'Copper Wire',
  'LED Bulb',
  'MCB 32A',
]);
final ValueNotifier<List<Product>> recentlyViewed =
    ValueNotifier<List<Product>>([]);
final ValueNotifier<List<DeliveryAddress>> addresses =
    ValueNotifier<List<DeliveryAddress>>([]);
final ValueNotifier<String?> selectedAddressId = ValueNotifier<String?>(null);
final ValueNotifier<List<OrderModel>> orders = ValueNotifier<List<OrderModel>>(
  [],
);
final ValueNotifier<String> appliedCoupon = ValueNotifier<String>('');
final ValueNotifier<int> freeDeliveryThreshold = ValueNotifier<int>(999);
final ValueNotifier<int> standardDeliveryFee = ValueNotifier<int>(60);
final ValueNotifier<bool> gstInclusivePricing = ValueNotifier<bool>(true);
final ValueNotifier<String> configuredGstin = ValueNotifier<String>(
  '24ABCDE1234F1Z5',
);
final ValueNotifier<List<CouponModel>> availableCoupons =
    ValueNotifier<List<CouponModel>>([
      const CouponModel(
        code: 'JALARAM10',
        type: 'percent',
        value: 10,
        minOrder: 200,
        maxDiscount: 500,
      ),
      const CouponModel(
        code: 'SAVE100',
        type: 'flat',
        value: 100,
        minOrder: 500,
        maxDiscount: 100,
      ),
    ]);

final Set<String> _submittedOrderKeys = <String>{};

FirebaseFirestore get _db => FirebaseFirestore.instance;
FirebaseAuth get _auth => FirebaseAuth.instance;

String? _currentUid() {
  try {
    return _auth.currentUser?.uid;
  } catch (_) {
    return null;
  }
}

bool isValidPinCode(String pin) {
  return RegExp(r'^[1-9][0-9]{5}$').hasMatch(pin.trim());
}

Future<void> loadUserShopData(String uid) async {
  try {
    final userDoc = _db.collection('users').doc(uid);

    // Load cart
    final cartSnap = await userDoc.collection('cart').get();
    final loadedCart = <CartItem>[];
    for (final doc in cartSnap.docs) {
      final data = doc.data();
      final qty = (data['quantity'] as num?)?.toInt() ?? 1;
      final variantLabel = (data['variantLabel'] as String?) ?? '';
      loadedCart.add(
        CartItem(
          product: Product.fromMap(data),
          quantity: qty,
          variantLabel: variantLabel,
        ),
      );
    }
    cartItems.value = loadedCart;

    // Load wishlist
    final wishSnap = await userDoc.collection('wishlist').get();
    wishlistItems.value = wishSnap.docs
        .map((d) => Product.fromMap(d.data()))
        .toList();

    // Load addresses
    final addrSnap = await userDoc.collection('addresses').get();
    final loadedAddresses = addrSnap.docs
        .map((d) => DeliveryAddress.fromMap(d.data()))
        .toList();
    addresses.value = loadedAddresses;
    if (loadedAddresses.isNotEmpty) {
      final def = loadedAddresses.firstWhere(
        (a) => a.isDefault,
        orElse: () => loadedAddresses.first,
      );
      selectedAddressId.value = def.id;
    }
  } catch (error) {
    debugPrint('Unable to load saved cart, wishlist, or addresses: $error');
  }

  await loadUserOrders(uid);
  await loadCatalogProducts();
  await loadCouponsIfSignedIn();
}

Future<void> loadUserOrders(String uid) async {
  try {
    final ordersSnap = await _db
        .collection('orders')
        .where('userId', isEqualTo: uid)
        .get();
    final loadedOrders = ordersSnap.docs.map((doc) {
      final data = doc.data();
      final rawItems = (data['items'] as List<dynamic>?) ?? [];
      final items = rawItems.map((rawItem) {
        final item = Map<String, dynamic>.from(rawItem as Map);
        final productId =
            (item['productId'] as String?) ?? (item['id'] as String?) ?? '';
        Product? product;
        for (final candidate in catalogProducts.value) {
          if (candidate.id == productId) {
            product = candidate;
            break;
          }
        }
        product ??= Product.fromMap({...item, 'id': productId});
        final variantLabel =
            (item['variantLabel'] as String?) ??
            (item['variantKey'] as String?) ??
            '';
        return CartItem(
          product: product,
          quantity: (item['quantity'] as num?)?.toInt() ?? 1,
          variantLabel: variantLabel,
          unitPrice: (item['unitPrice'] as num?)?.toInt(),
        );
      }).toList();
      final addressData = data['addressSnapshot'];
      final address = addressData is Map
          ? (addressData['formatted'] as String?) ?? ''
          : (data['address'] as String?) ?? '';
      final createdAtValue = data['createdAt'];
      final createdAt = createdAtValue is Timestamp
          ? createdAtValue.toDate().toLocal().toString().substring(0, 16)
          : createdAtValue is DateTime
          ? createdAtValue.toLocal().toString().substring(0, 16)
          : createdAtValue?.toString() ?? '';
      return OrderModel(
        documentId: doc.id,
        orderNumber: (data['orderNumber'] as String?) ?? doc.id,
        items: items,
        subtotal: (data['subtotal'] as num?)?.toInt() ?? 0,
        tax: (data['tax'] as num?)?.toInt() ?? 0,
        deliveryFee: (data['deliveryFee'] as num?)?.toInt() ?? 0,
        discount: (data['discount'] as num?)?.toInt() ?? 0,
        total: (data['total'] as num?)?.toInt() ?? 0,
        paymentMethod: (data['paymentMethod'] as String?) ?? 'Cash on Delivery',
        paymentStatus: (data['paymentStatus'] as String?) ?? 'Pending',
        transactionRef: (data['transactionRef'] as String?) ?? '',
        deliveryType: (data['deliveryType'] as String?) ?? 'Home Delivery',
        address: address,
        status: (data['status'] as String?) ?? 'Placed',
        trackingStep: (data['trackingStep'] as num?)?.toInt() ?? 0,
        courierName: (data['courierName'] as String?) ?? '',
        trackingNumber: (data['trackingNumber'] as String?) ?? '',
        createdAt: createdAt,
      );
    }).toList();
    orders.value = loadedOrders;
  } catch (error) {
    debugPrint('Unable to load saved orders: $error');
  }
}

OrderModel orderFromFirestoreDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
  final data = doc.data() ?? const <String, dynamic>{};
  final rawItems = (data['items'] as List<dynamic>? ?? []);
  final items = rawItems.map((raw) {
    final item = Map<String, dynamic>.from(raw as Map);
    final productId = (item['productId'] as String?) ?? '';
    final product =
        catalogProducts.value.cast<Product?>().firstWhere(
          (p) => p?.id == productId,
          orElse: () => null,
        ) ??
        Product.fromMap({...item, 'id': productId});
    return CartItem(
      product: product,
      quantity: (item['quantity'] as num?)?.toInt() ?? 1,
      variantLabel: (item['variantKey'] as String?) ?? '',
      unitPrice: (item['unitPrice'] as num?)?.toInt(),
    );
  }).toList();
  final address = data['addressSnapshot'] is Map
      ? ((data['addressSnapshot'] as Map)['formatted'] as String?) ?? ''
      : '';
  String created = '';
  final rawCreated = data['createdAt'];
  if (rawCreated is Timestamp) {
    created = rawCreated.toDate().toLocal().toString().substring(0, 16);
  } else if (rawCreated is String) {
    created = rawCreated;
  }
  return OrderModel(
    documentId: doc.id,
    orderNumber: (data['orderNumber'] as String?) ?? doc.id,
    items: items,
    subtotal: (data['subtotal'] as num?)?.toInt() ?? 0,
    tax: (data['tax'] as num?)?.toInt() ?? 0,
    deliveryFee: (data['deliveryFee'] as num?)?.toInt() ?? 0,
    discount: (data['discount'] as num?)?.toInt() ?? 0,
    total: (data['total'] as num?)?.toInt() ?? 0,
    paymentMethod: (data['paymentMethod'] as String?) ?? 'Cash on Delivery',
    paymentStatus: (data['paymentStatus'] as String?) ?? 'Pending',
    deliveryType: (data['deliveryType'] as String?) ?? 'Home Delivery',
    address: address,
    status: (data['status'] as String?) ?? 'Placed',
    trackingStep: (data['trackingStep'] as num?)?.toInt() ?? 0,
    courierName: (data['courierName'] as String?) ?? '',
    trackingNumber: (data['trackingNumber'] as String?) ?? '',
    transactionRef: (data['transactionRef'] as String?) ?? '',
    createdAt: created,
  );
}

final ValueNotifier<String?> adminOrdersError = ValueNotifier<String?>(null);
StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _adminOrdersSub;

final ValueNotifier<List<Map<String, dynamic>>> pendingPopupNotifications =
    ValueNotifier<List<Map<String, dynamic>>>([]);
final ValueNotifier<int> unreadNotificationCount = ValueNotifier<int>(0);
StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _userNotifSub;

void startUserNotificationsListener(String uid) {
  if (Firebase.apps.isEmpty || uid.isEmpty) return;
  _userNotifSub?.cancel();
  _userNotifSub = _db
      .collection('users')
      .doc(uid)
      .collection('notifications')
      .where('read', isEqualTo: false)
      .snapshots()
      .listen((snap) {
        unreadNotificationCount.value = snap.docs.length;
        final pending = snap.docs
            .where((d) => (d.data()['popupShown'] as bool?) != true)
            .map((d) => {'id': d.id, ...d.data()})
            .toList();
        pendingPopupNotifications.value = pending;
      }, onError: (_) {});
}

void stopUserNotificationsListener() {
  _userNotifSub?.cancel();
  _userNotifSub = null;
  pendingPopupNotifications.value = [];
  unreadNotificationCount.value = 0;
}

Future<void> markNotificationsPopupShown(
  String uid,
  List<String> notifIds, {
  bool markRead = false,
}) async {
  if (Firebase.apps.isEmpty || uid.isEmpty || notifIds.isEmpty) return;
  try {
    final batch = _db.batch();
    for (final id in notifIds) {
      final ref = _db
          .collection('users')
          .doc(uid)
          .collection('notifications')
          .doc(id);
      batch.update(ref, {
        'popupShown': true,
        if (markRead) 'read': true,
      });
    }
    await batch.commit();
  } catch (_) {}
}

void startAdminOrdersListener() {
  if (Firebase.apps.isEmpty) return;
  _adminOrdersSub?.cancel();
  adminOrdersError.value = null;
  _adminOrdersSub = _db
      .collection('orders')
      .orderBy('createdAt', descending: true)
      .limit(100)
      .snapshots()
      .listen(
        (snap) {
          adminOrdersError.value = null;
          orders.value = snap.docs.map(orderFromFirestoreDoc).toList();
        },
        onError: (Object error) {
          adminOrdersError.value =
              'Unable to sync orders ($error). Ensure this account has an admin/owner doc in Firestore roles/{uid}.';
        },
      );
}

void stopAdminOrdersListener() {
  _adminOrdersSub?.cancel();
  _adminOrdersSub = null;
  adminOrdersError.value = null;
}

Future<void> loadAdminOrders() async {
  try {
    final snap = await _db
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .limit(100)
        .get();
    adminOrdersError.value = null;
    orders.value = snap.docs.map(orderFromFirestoreDoc).toList();
  } catch (error) {
    adminOrdersError.value =
        'Unable to load orders ($error). Ensure this account has an admin/owner doc in Firestore roles/{uid}.';
    debugPrint('Unable to load admin orders: $error');
  }
}

Future<void> loadCatalogProducts() async {
  try {
    final products = await _db.collection('products').get();
    if (products.docs.isNotEmpty) {
      catalogProducts.value = products.docs.map((doc) {
        final data = doc.data();
        return Product.fromMap({...data, 'id': data['id'] ?? doc.id});
      }).toList();
    }
  } catch (error) {
    debugPrint('Unable to load catalog products: $error');
  }
}

Future<void> loadShopCatalogMetadata() async {
  try {
    final settings = await _db.collection('shopSettings').doc('public').get();
    if (settings.exists) {
      final data = settings.data();
      gstInclusivePricing.value =
          (data?['gstInclusivePricing'] as bool?) ?? true;
      freeDeliveryThreshold.value =
          (data?['freeDeliveryThreshold'] as num?)?.toInt() ?? 999;
      standardDeliveryFee.value =
          (data?['standardDeliveryFee'] as num?)?.toInt() ?? 60;
      configuredGstin.value =
          (data?['gstin'] as String?)?.trim().isNotEmpty == true
          ? (data?['gstin'] as String).trim()
          : '24ABCDE1234F1Z5';
    }
  } catch (_) {}
  try {
    final categorySnap = await _db.collection('categories').get();
    if (categorySnap.docs.isNotEmpty) {
      appCategories.value = categorySnap.docs
          .map((doc) => (doc.data()['name'] as String?)?.trim() ?? doc.id)
          .where((name) => name.isNotEmpty)
          .toSet()
          .toList();
    }
  } catch (error) {
    debugPrint('Unable to load categories: $error');
  }

  await loadCouponsIfSignedIn();
  await loadCatalogProducts();
}

Future<void> loadCouponsIfSignedIn() async {
  if (FirebaseAuth.instance.currentUser == null) return;
  try {
    final couponSnap = await _db.collection('coupons').get();
    if (couponSnap.docs.isNotEmpty) {
      availableCoupons.value = couponSnap.docs.map((doc) {
        final data = doc.data();
        return CouponModel(
          code: (data['code'] as String?) ?? doc.id,
          type: (data['type'] as String?) == 'flat' ? 'flat' : 'percent',
          value: (data['value'] as num?)?.toInt() ?? 0,
          minOrder: (data['minOrder'] as num?)?.toInt() ?? 0,
          maxDiscount: (data['maxDiscount'] as num?)?.toInt() ?? 1000,
          active: (data['active'] as bool?) ?? true,
        );
      }).toList();
    }
  } catch (error) {
    debugPrint('Unable to load coupons: $error');
  }
}

void clearUserShopData() {
  cartItems.value = [];
  wishlistItems.value = [];
  addresses.value = [];
  selectedAddressId.value = null;
  orders.value = [];
  appliedCoupon.value = '';
  recentlyViewedProducts.value = [];
}

Future<bool> addToCart(
  Product product, {
  String variantLabel = '',
  int? customUnitPrice,
}) async {
  final uid = _currentUid();
  if (uid == null) return false;
  return addToCartInternal(
    product,
    uid: uid,
    variantLabel: variantLabel,
    customUnitPrice: customUnitPrice,
  );
}

Future<bool> addToCartInternal(
  Product product, {
  String? uid,
  String variantLabel = '',
  int? customUnitPrice,
}) async {
  if (!product.inStock) return false;

  final list = List<CartItem>.from(cartItems.value);
  final index = list.indexWhere(
    (c) => c.product.id == product.id && c.variantLabel == variantLabel,
  );
  int newQty = 1;
  if (index >= 0) {
    newQty = list[index].quantity + 1;
    if (newQty > product.stockQty || newQty > 99) return false;
    list[index] = list[index].copyWith(quantity: newQty);
  } else {
    list.add(
      CartItem(
        product: product,
        quantity: 1,
        variantLabel: variantLabel,
        unitPrice: customUnitPrice ?? product.numericPrice,
      ),
    );
  }
  cartItems.value = list;

  if (uid != null) {
    try {
      await _db
          .collection('users')
          .doc(uid)
          .collection('cart')
          .doc(product.id)
          .set({
            ...product.toMap(),
            'quantity': newQty,
            'variantLabel': variantLabel,
            'unitPrice': customUnitPrice ?? product.numericPrice,
          });
    } catch (_) {
      return false;
    }
  }
  return true;
}

Future<void> updateCartQuantity(String productId, int delta) async {
  final list = List<CartItem>.from(cartItems.value);
  final index = list.indexWhere((item) => item.product.id == productId);
  if (index < 0) return;

  final item = list[index];
  final newQty = item.quantity + delta;
  if (newQty <= 0) {
    await removeFromCart(productId);
    return;
  }
  if (newQty > item.product.stockQty || newQty > 99) {
    return;
  }

  final updated = item.copyWith(quantity: newQty);
  list[index] = updated;
  cartItems.value = list;

  final uid = _currentUid();
  if (uid != null) {
    try {
      await _db
          .collection('users')
          .doc(uid)
          .collection('cart')
          .doc(productId)
          .set({...updated.product.toMap(), 'quantity': newQty});
    } catch (_) {}
  }
}

Future<void> removeFromCart(String productId) async {
  cartItems.value = cartItems.value
      .where((c) => c.product.id != productId)
      .toList();
  final uid = _currentUid();
  if (uid != null) {
    try {
      await _db
          .collection('users')
          .doc(uid)
          .collection('cart')
          .doc(productId)
          .delete();
    } catch (_) {}
  }
}

bool isInWishlist(String productId) {
  return wishlistItems.value.any((p) => p.id == productId);
}

Future<bool> toggleWishlist(Product product) async {
  final uid = _currentUid();
  if (uid == null) return false;

  if (isInWishlist(product.id)) {
    wishlistItems.value = wishlistItems.value
        .where((p) => p.id != product.id)
        .toList();
    try {
      await _db
          .collection('users')
          .doc(uid)
          .collection('wishlist')
          .doc(product.id)
          .delete();
    } catch (_) {}
  } else {
    wishlistItems.value = [...wishlistItems.value, product];
    try {
      await _db
          .collection('users')
          .doc(uid)
          .collection('wishlist')
          .doc(product.id)
          .set(product.toMap());
    } catch (_) {}
  }
  return true;
}

String? toggleCompare(Product product) {
  final list = List<Product>.from(compareItems.value);
  if (list.any((p) => p.id == product.id)) {
    list.removeWhere((p) => p.id == product.id);
    compareItems.value = list;
    return null;
  }
  if (list.isNotEmpty &&
      list.first.category.trim().toLowerCase() !=
          product.category.trim().toLowerCase()) {
    return 'Compare is only allowed between products in the same category (${list.first.category}).';
  }
  if (list.length >= 4) {
    return 'You can compare up to 4 products at a time.';
  }
  list.add(product);
  compareItems.value = list;
  return null;
}

int calculateCartSubtotal() {
  return cartItems.value.fold(
    0,
    (total, item) => total + item.effectiveUnitPrice * item.quantity,
  );
}

CouponValidation validateCoupon(int subtotal, String code) {
  final c = code.trim().toUpperCase();
  if (c.isEmpty) {
    return const CouponValidation(valid: true, discount: 0, message: '');
  }
  final match = availableCoupons.value
      .where((e) => e.code == c && e.active)
      .toList();
  if (match.isEmpty) {
    return const CouponValidation(
      valid: false,
      discount: 0,
      message: 'Invalid or expired coupon code.',
    );
  }
  final coupon = match.first;
  if (subtotal < coupon.minOrder) {
    return CouponValidation(
      valid: false,
      discount: 0,
      message:
          'Minimum order of ₹${coupon.minOrder} required for ${coupon.code}.',
    );
  }
  int disc = coupon.type == 'percent'
      ? (subtotal * (coupon.value / 100)).round()
      : coupon.value;
  if (disc > coupon.maxDiscount) disc = coupon.maxDiscount;
  if (disc > subtotal) disc = subtotal;
  return CouponValidation(
    valid: true,
    discount: disc,
    message: 'Coupon ${coupon.code} applied (-₹$disc)',
  );
}

int calculateCouponDiscount(int subtotal, String code) {
  return validateCoupon(subtotal, code).discount;
}

CheckoutTotals calculateCheckoutTotals({
  required int subtotal,
  required String couponCode,
  required String deliveryType,
}) {
  final discount = calculateCouponDiscount(subtotal, couponCode);
  const tax = 0; // Prices are GST-inclusive as configured by shop
  final deliveryFee =
      subtotal == 0 ||
          deliveryType == 'Store Pickup' ||
          subtotal >= freeDeliveryThreshold.value
      ? 0
      : standardDeliveryFee.value;
  final total = (subtotal - discount + deliveryFee).clamp(0, 1 << 30);
  return CheckoutTotals(
    subtotal: subtotal,
    discount: discount,
    tax: tax,
    deliveryFee: deliveryFee,
    total: total,
  );
}

Future<void> saveAddress(DeliveryAddress addr) async {
  final list = List<DeliveryAddress>.from(addresses.value);
  if (addr.isDefault) {
    for (int i = 0; i < list.length; i++) {
      list[i] = list[i].copyWith(isDefault: false);
    }
  }
  final idx = list.indexWhere((a) => a.id == addr.id);
  if (idx >= 0) {
    list[idx] = addr;
  } else {
    list.add(addr);
  }
  addresses.value = list;
  selectedAddressId.value ??= addr.id;

  final uid = _currentUid();
  if (uid != null) {
    try {
      await _db
          .collection('users')
          .doc(uid)
          .collection('addresses')
          .doc(addr.id)
          .set(addr.toMap());
    } catch (_) {}
  }
}

Future<void> deleteAddress(String id) async {
  addresses.value = addresses.value.where((a) => a.id != id).toList();
  if (selectedAddressId.value == id) {
    selectedAddressId.value = addresses.value.isNotEmpty
        ? addresses.value.first.id
        : null;
  }
  final uid = _currentUid();
  if (uid != null) {
    try {
      await _db
          .collection('users')
          .doc(uid)
          .collection('addresses')
          .doc(id)
          .delete();
    } catch (_) {}
  }
}

bool canTransitionOrderStatus(String currentStatus, String targetStatus) {
  const transitions = <String, List<String>>{
    'Active': ['Confirmed', 'Packed', 'Dispatched', 'Delivered', 'Cancelled'],
    'Placed': ['Confirmed', 'Cancelled'],
    'Confirmed': ['Packed', 'Cancelled'],
    'Packed': ['Dispatched', 'Cancelled'],
    'Dispatched': ['Out for Delivery'],
    'Out for Delivery': ['Delivered'],
    'Completed': ['Returned'],
    'Delivered': ['Returned'],
    'Cancelled': [],
    'Returned': [],
  };
  return transitions[currentStatus]?.contains(targetStatus) ?? false;
}

OrderModel placeOrder({
  required String paymentMethod,
  required String deliveryType,
  required String address,
  String? idempotencyKey,
  String paymentStatus = '',
  String transactionRef = '',
}) {
  final key =
      idempotencyKey ?? DateTime.now().microsecondsSinceEpoch.toString();
  if (_submittedOrderKeys.contains(key) && orders.value.isNotEmpty) {
    return orders.value.first;
  }
  _submittedOrderKeys.add(key);

  final subtotal = calculateCartSubtotal();
  final totals = calculateCheckoutTotals(
    subtotal: subtotal,
    couponCode: appliedCoupon.value,
    deliveryType: deliveryType,
  );

  // Never mark non-COD orders as Paid purely from UI selection without verified ref
  final resolvedPaymentStatus = paymentStatus.isNotEmpty
      ? paymentStatus
      : (paymentMethod == 'Cash on Delivery'
            ? 'Pending (COD)'
            : 'Pending Verification');

  final order = OrderModel(
    orderNumber:
        'JE-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
    items: List<CartItem>.from(cartItems.value),
    subtotal: totals.subtotal,
    tax: totals.tax,
    deliveryFee: totals.deliveryFee,
    discount: totals.discount,
    total: totals.total,
    paymentMethod: paymentMethod,
    paymentStatus: resolvedPaymentStatus,
    transactionRef: transactionRef,
    deliveryType: deliveryType,
    address: address,
    status: 'Active',
    trackingStep: 1,
    createdAt: DateTime.now().toString().substring(0, 16),
  );
  orders.value = [order, ...orders.value];
  cartItems.value = [];
  appliedCoupon.value = '';
  return order;
}

bool updateOrderStatus(
  String orderNumber, {
  required String status,
  String? paymentStatus,
}) {
  bool updated = false;
  orders.value = orders.value.map((o) {
    if (o.orderNumber == orderNumber) {
      if (!canTransitionOrderStatus(o.status, status)) {
        return o;
      }
      updated = true;
      return o.copyWith(status: status, paymentStatus: paymentStatus);
    }
    return o;
  }).toList();
  return updated;
}

String normalizeOrderStatus(String status) {
  switch (status) {
    case 'Placed':
    case 'Confirmed':
    case 'Packed':
    case 'Dispatched':
    case 'Out for Delivery':
    case 'Active':
      return 'Active';
    case 'Delivered':
    case 'Completed':
      return 'Completed';
    case 'Cancelled':
      return 'Cancelled';
    case 'Return Requested':
    case 'Returned':
      return 'Returned';
    default:
      return 'Active';
  }
}

int _trackingStepForStatus(String status) {
  switch (status) {
    case 'Confirmed':
      return 1;
    case 'Packed':
      return 2;
    case 'Dispatched':
    case 'Out for Delivery':
      return 3;
    case 'Delivered':
    case 'Return Requested':
    case 'Returned':
      return 4;
    default:
      return 0;
  }
}

Future<String?> transitionOrderStatus({
  required String documentId,
  required String targetStatus,
  String reason = '',
}) async {
  if (documentId.isEmpty) return 'Order reference is missing.';
  try {
    await FirebaseFunctions.instance
        .httpsCallable('transitionOrderStatus')
        .call({
          'orderId': documentId,
          'targetStatus': targetStatus,
          'reason': reason,
        });
    return null;
  } on FirebaseFunctionsException catch (error) {
    final fallbackCodes = {'internal', 'unavailable', 'not-found', 'unimplemented'};
    if (!fallbackCodes.contains(error.code)) {
      return error.message ?? 'Unable to update order status.';
    }
    try {
      final orderRef = _db.collection('orders').doc(documentId);
      final orderSnap = await orderRef.get();
      final orderData = orderSnap.data() ?? <String, dynamic>{};
      final customerUid = (orderData['userId'] as String?) ?? '';
      final orderNumber = (orderData['orderNumber'] as String?) ?? documentId;

      final update = <String, dynamic>{
        'status': targetStatus,
        'trackingStep': _trackingStepForStatus(targetStatus),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (targetStatus == 'Cancelled' && reason.isNotEmpty) {
        update['cancelReason'] = reason;
      } else if (targetStatus == 'Return Requested' && reason.isNotEmpty) {
        update['returnReason'] = reason;
      }
      await orderRef.update(update);

      if (customerUid.isNotEmpty) {
        await _db
            .collection('users')
            .doc(customerUid)
            .collection('notifications')
            .add({
              'title': 'Order $orderNumber $targetStatus',
              'body':
                  'Your order #$orderNumber status has been updated to $targetStatus.',
              'type': 'order_status',
              'orderId': documentId,
              'orderNumber': orderNumber,
              'read': false,
              'popupShown': false,
              'createdAt': FieldValue.serverTimestamp(),
            });
      }
      return null;
    } catch (e) {
      return 'Unable to update order status: $e';
    }
  } catch (_) {
    return 'Unable to update order status.';
  }
}

class ProductReview {
  final String id;
  final String productId;
  final String userName;
  final int rating;
  final String comment;
  final String date;

  const ProductReview({
    required this.id,
    required this.productId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.date,
  });
}

final ValueNotifier<List<ProductReview>> productReviews =
    ValueNotifier<List<ProductReview>>([
      const ProductReview(
        id: 'rev_1',
        productId: 'wire_90m',
        userName: 'Rajesh Patel',
        rating: 5,
        comment:
            'Genuine Havells copper wire. Fast delivery and great quality.',
        date: '10 Dec, 2026',
      ),
      const ProductReview(
        id: 'rev_2',
        productId: 'wire_90m',
        userName: 'Neha Shah',
        rating: 4,
        comment: 'Good insulation and neat 90m coil packaging.',
        date: '08 Dec, 2026',
      ),
    ]);

Future<void> loadProductReviews() async {
  try {
    final snap = await _db.collection('reviews').get();
    if (snap.docs.isEmpty) return;
    productReviews.value = snap.docs.map((doc) {
      final data = doc.data();
      return ProductReview(
        id: doc.id,
        productId: (data['productId'] as String?) ?? '',
        userName: (data['userName'] as String?) ?? 'Verified Customer',
        rating: (data['rating'] as num?)?.toInt() ?? 5,
        comment: (data['comment'] as String?) ?? '',
        date: (data['date'] as String?) ?? '',
      );
    }).toList();
  } catch (error) {
    debugPrint('Unable to load reviews: $error');
  }
}

bool hasUserPurchasedProduct(String productId) {
  return orders.value.any(
    (o) =>
        o.status != 'Cancelled' &&
        o.items.any((item) => item.product.id == productId),
  );
}

Future<String?> submitProductReview({
  required String productId,
  required String userName,
  required int rating,
  required String comment,
}) async {
  final uid = _currentUid();
  if (uid == null) return 'Please sign in first.';
  if (!hasUserPurchasedProduct(productId)) {
    return 'Only verified purchasers can review this product.';
  }
  if (rating < 1 || rating > 5) return 'Select a rating between 1 and 5.';
  if (comment.trim().isEmpty) return 'Please enter your review.';

  final review = ProductReview(
    id: DateTime.now().microsecondsSinceEpoch.toString(),
    productId: productId,
    userName: userName.isEmpty ? 'Verified Customer' : userName,
    rating: rating,
    comment: comment.trim(),
    date: DateTime.now().toString().substring(0, 10),
  );
  productReviews.value = [review, ...productReviews.value];
  try {
    await _db.collection('reviews').doc(review.id).set({
      'productId': productId,
      'userId': uid,
      'userName': review.userName,
      'rating': rating,
      'comment': review.comment,
      'date': review.date,
      'createdAt': FieldValue.serverTimestamp(),
    });
  } catch (_) {}
  return null;
}
