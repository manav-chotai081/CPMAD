import 'package:cloud_firestore/cloud_firestore.dart';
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
  static const String merchantUpiId = 'chotaimanav17@okicici';
  static const String merchantName = 'Jalaram Electric';

  /// Generates a standard NPCI UPI intent URI with locked amount.
  static String buildUpiUri({
    required int amountInr,
    required String orderRef,
  }) {
    final encodedName = Uri.encodeComponent(merchantName);
    final encodedNote = Uri.encodeComponent('Order $orderRef');
    return 'upi://pay?pa=$merchantUpiId&pn=$encodedName&am=$amountInr&cu=INR&tn=$encodedNote';
  }

  /// Creates an order via idempotent flow.
  /// - Cash on Delivery creates an Active order with `Pending (COD)` status.
  /// - Online methods create a `Pending Verification` order until verified by
  ///   Cloud Functions `verifyPayment` / `razorpayWebhook`.
  static Future<OrderModel> submitOrder({
    required String paymentMethod,
    required String deliveryType,
    required String address,
    required String idempotencyKey,
  }) async {
    final order = placeOrder(
      paymentMethod: paymentMethod,
      deliveryType: deliveryType,
      address: address,
      idempotencyKey: idempotencyKey,
      paymentStatus: paymentMethod == 'Cash on Delivery'
          ? 'Pending (COD)'
          : 'Pending Verification',
    );

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('notifications')
            .add({
              'title': 'Order ${order.orderNumber} Placed',
              'body':
                  'Payment status: ${order.paymentStatus}. Total: ₹${order.total}.',
              'read': false,
              'createdAt': FieldValue.serverTimestamp(),
            });
      }
    } catch (_) {
      // Safe fallback if running in offline / widget-test environment
    }

    if (kDebugMode) {
      debugPrint(
        'Order ${order.orderNumber} created with status ${order.paymentStatus}',
      );
    }
    return order;
  }
}
