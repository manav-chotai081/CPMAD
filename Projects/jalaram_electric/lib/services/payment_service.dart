import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'shop_state.dart';

enum PaymentLifecycleState {
  pending,
  paid,
  failed,
  cancelled,
  refunded,
  partiallyRefunded,
}

class PaymentRecord {
  final String paymentId;
  final String orderNumber;
  final int amountInr;
  final String method;
  final PaymentLifecycleState state;
  final String transactionRef;
  final String idempotencyKey;

  const PaymentRecord({
    required this.paymentId,
    required this.orderNumber,
    required this.amountInr,
    required this.method,
    required this.state,
    this.transactionRef = '',
    required this.idempotencyKey,
  });
}

class PaymentService {
  static const String merchantName = 'Jalaram Electric';
  static const String codMethod = 'Cash on Delivery';

  /// Records COD payment collection by an authorized admin or staff member.
  static Future<String> recordCodCollection({
    required String orderId,
    String? receiptRef,
  }) async {
    try {
      final result = await FirebaseFunctions.instance
          .httpsCallable('recordCodCollection')
          .call<Map<String, dynamic>>({
            'orderId': orderId,
            if (receiptRef != null && receiptRef.trim().isNotEmpty)
              'receiptRef': receiptRef.trim(),
          });
      return (result.data['transactionRef'] as String?) ?? '';
    } on FirebaseFunctionsException catch (e) {
      if (!_shouldFallbackToFirestore(e.code)) rethrow;
      final txRef = (receiptRef != null && receiptRef.trim().isNotEmpty)
          ? receiptRef.trim()
          : 'COD-${DateTime.now().millisecondsSinceEpoch}';
      final db = FirebaseFirestore.instance;
      final now = FieldValue.serverTimestamp();
      await db.collection('orders').doc(orderId).update({
        'paymentStatus': 'Paid',
        'status': 'Delivered',
        'trackingStep': 4,
        'codTransactionRef': txRef,
        'updatedAt': now,
      });
      await db.collection('payments').doc(orderId).set({
        'status': 'Paid',
        'transactionRef': txRef,
        'updatedAt': now,
      }, SetOptions(merge: true));
      return txRef;
    }
  }

  static bool _shouldFallbackToFirestore(String code) {
    return code == 'internal' ||
        code == 'unavailable' ||
        code == 'not-found' ||
        code == 'unimplemented';
  }

  /// Creates an order via idempotent Cash on Delivery flow.
  static Future<OrderModel> submitOrder({
    String paymentMethod = codMethod,
    required String deliveryType,
    required String address,
    required String idempotencyKey,
  }) async {
    final items = List<CartItem>.from(cartItems.value);
    if (items.isEmpty) {
      throw StateError('Cannot place an order with an empty cart.');
    }
    try {
      final result = await FirebaseFunctions.instance
          .httpsCallable('createCheckoutOrder')
          .call<Map<String, dynamic>>({
            'idempotencyKey': idempotencyKey,
            'deliveryType': deliveryType,
            'address': {'formatted': address},
            'couponCode': appliedCoupon.value,
            'paymentMethod': codMethod,
            'items': items
                .map(
                  (item) => {
                    'productId': item.product.id,
                    'quantity': item.quantity,
                    'variantKey': item.variantLabel,
                  },
                )
                .toList(),
          });
      final data = result.data;
      return _finalizeOrderLocally(
        items: items,
        documentId: (data['orderId'] as String?) ?? '',
        orderNumber: (data['orderNumber'] as String?) ?? '',
        subtotal: (data['subtotal'] as num?)?.toInt() ?? calculateCartSubtotal(),
        tax: (data['tax'] as num?)?.toInt() ?? 0,
        deliveryFee: (data['deliveryFee'] as num?)?.toInt() ?? 0,
        discount: (data['discount'] as num?)?.toInt() ?? 0,
        total: (data['total'] as num?)?.toInt() ?? 0,
        paymentStatus: (data['paymentStatus'] as String?) ?? 'Pending',
        deliveryType: deliveryType,
        address: address,
        status: (data['status'] as String?) ?? 'Placed',
        trackingStep: (data['trackingStep'] as num?)?.toInt() ?? 0,
      );
    } on FirebaseFunctionsException catch (e) {
      if (!_shouldFallbackToFirestore(e.code)) rethrow;
      return _submitOrderViaFirestore(
        items: items,
        deliveryType: deliveryType,
        address: address,
        idempotencyKey: idempotencyKey,
      );
    }
  }

  static Future<OrderModel> _submitOrderViaFirestore({
    required List<CartItem> items,
    required String deliveryType,
    required String address,
    required String idempotencyKey,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      throw StateError('Please sign in to place an order.');
    }
    final normalizedDeliveryType =
        deliveryType == 'Store Pickup' ? 'Store Pickup' : 'Home Delivery';
    if (normalizedDeliveryType == 'Home Delivery' && address.trim().length < 5) {
      throw StateError('Valid delivery address is required.');
    }

    final subtotal = calculateCartSubtotal();
    final totals = calculateCheckoutTotals(
      subtotal: subtotal,
      couponCode: appliedCoupon.value,
      deliveryType: normalizedDeliveryType,
    );
    final db = FirebaseFirestore.instance;
    final orderRef = db.collection('orders').doc();
    final orderNumber =
        'JE-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    await db.runTransaction((tx) async {
      final productUpdates = <DocumentReference<Map<String, dynamic>>, int>{};
      for (final item in items) {
        final pRef = db.collection('products').doc(item.product.id);
        final pSnap = await tx.get(pRef);
        if (pSnap.exists) {
          final currentStock =
              (pSnap.data()?['stockQty'] as num?)?.toInt() ?? 0;
          if (currentStock < item.quantity) {
            throw StateError('Insufficient stock for ${item.product.title}.');
          }
          productUpdates[pRef] = currentStock - item.quantity;
        }
      }

      final now = FieldValue.serverTimestamp();
      productUpdates.forEach((pRef, newStock) {
        tx.update(pRef, {
          'stockQty': newStock,
          'inStock': newStock > 0,
          'updatedAt': now,
        });
      });

      final orderItems = items
          .map(
            (item) => {
              'productId': item.product.id,
              'title': item.product.title,
              'sku': item.product.sku,
              'variantKey': item.variantLabel,
              'unitPrice': item.unitPrice,
              'quantity': item.quantity,
              'lineTotal': item.unitPrice * item.quantity,
            },
          )
          .toList();

      tx.set(orderRef, {
        'orderNumber': orderNumber,
        'userId': uid,
        'idempotencyKey': idempotencyKey,
        'items': orderItems,
        'subtotal': totals.subtotal,
        'discount': totals.discount,
        'tax': totals.tax,
        'deliveryFee': totals.deliveryFee,
        'total': totals.total,
        'couponCode': appliedCoupon.value.trim().toUpperCase(),
        'deliveryType': normalizedDeliveryType,
        'addressSnapshot': {'formatted': address},
        'paymentMethod': codMethod,
        'paymentStatus': 'Pending',
        'status': 'Placed',
        'trackingStep': 0,
        'createdAt': now,
        'updatedAt': now,
      });

      tx.set(db.collection('payments').doc(orderRef.id), {
        'orderId': orderRef.id,
        'orderNumber': orderNumber,
        'userId': uid,
        'amount': totals.total,
        'currency': 'INR',
        'method': codMethod,
        'status': 'Pending',
        'createdAt': now,
        'updatedAt': now,
      });

      tx.set(
        db
            .collection('users')
            .doc(uid)
            .collection('notifications')
            .doc(),
        {
          'title': 'Order $orderNumber Placed',
          'body':
              'Cash on Delivery • Pay ₹${totals.total} upon delivery.',
          'read': false,
          'createdAt': now,
        },
      );
    });

    try {
      final cartSnap =
          await db.collection('users').doc(uid).collection('cart').get();
      if (cartSnap.docs.isNotEmpty) {
        final batch = db.batch();
        for (final doc in cartSnap.docs) {
          batch.delete(doc.reference);
        }
        await batch.commit();
      }
    } catch (_) {
      // Best-effort cart doc cleanup after order transaction succeeds.
    }

    return _finalizeOrderLocally(
      items: items,
      documentId: orderRef.id,
      orderNumber: orderNumber,
      subtotal: totals.subtotal,
      tax: totals.tax,
      deliveryFee: totals.deliveryFee,
      discount: totals.discount,
      total: totals.total,
      paymentStatus: 'Pending',
      deliveryType: normalizedDeliveryType,
      address: address,
      status: 'Placed',
      trackingStep: 0,
    );
  }

  static OrderModel _finalizeOrderLocally({
    required List<CartItem> items,
    required String documentId,
    required String orderNumber,
    required int subtotal,
    required int tax,
    required int deliveryFee,
    required int discount,
    required int total,
    required String paymentStatus,
    required String deliveryType,
    required String address,
    required String status,
    required int trackingStep,
  }) {
    final order = OrderModel(
      documentId: documentId,
      orderNumber: orderNumber,
      items: items,
      subtotal: subtotal,
      tax: tax,
      deliveryFee: deliveryFee,
      discount: discount,
      total: total,
      paymentMethod: codMethod,
      paymentStatus: paymentStatus,
      deliveryType: deliveryType,
      address: address,
      status: status,
      trackingStep: trackingStep,
      createdAt: DateTime.now().toLocal().toString().substring(0, 16),
    );
    orders.value = [order, ...orders.value];
    cartItems.value = [];
    appliedCoupon.value = '';

    if (kDebugMode) {
      debugPrint(
        'COD Order ${order.orderNumber} created with status ${order.paymentStatus}',
      );
    }
    return order;
  }
}
