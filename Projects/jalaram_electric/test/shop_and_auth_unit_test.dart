import 'package:flutter_test/flutter_test.dart';
import 'package:jalaram_electric/services/admin_state.dart';
import 'package:jalaram_electric/services/auth_state.dart';
import 'package:jalaram_electric/services/payment_service.dart';
import 'package:jalaram_electric/services/shop_state.dart';

void main() {
  setUp(() {
    cartItems.value = [];
    wishlistItems.value = [];
    orders.value = [];
    addresses.value = [];
    appliedCoupon.value = '';
    catalogProducts.value = List<Product>.from(sampleProducts);
    isLoggedIn.value = false;
    currentUser.value = null;
    currentUserRole.value = 'customer';
  });

  group('Auth & Input Validation', () {
    test(
      'Email, mobile, and PIN validation accept valid and reject invalid inputs',
      () {
        expect(isValidEmail('manav@example.com'), isTrue);
        expect(isValidEmail('bad-email'), isFalse);
        expect(isValidMobile('9876543210'), isTrue);
        expect(isValidMobile('12345'), isFalse);
        expect(isValidPinCode('360001'), isTrue);
        expect(isValidPinCode('060001'), isFalse);
        expect(isValidPinCode('3600'), isFalse);
      },
    );

    test(
      'Password strength rejects weak passwords and accepts strong ones',
      () {
        expect(evaluatePasswordStrength('abc').isValid, isFalse);
        expect(evaluatePasswordStrength('lowercase1!').isValid, isFalse);
        expect(evaluatePasswordStrength('NoSpecial12').isValid, isFalse);
        expect(evaluatePasswordStrength('Strong@123').isValid, isTrue);
      },
    );
  });

  group('Coupons, Totals & Stock Boundaries', () {
    test('Coupon validation enforces active codes, minimums, and max caps', () {
      expect(validateCoupon(1000, 'INVALID').valid, isFalse);
      expect(validateCoupon(300, 'SAVE100').valid, isFalse);
      final save100 = validateCoupon(600, 'SAVE100');
      expect(save100.valid, isTrue);
      expect(save100.discount, 100);

      final pct = validateCoupon(10000, 'JALARAM10');
      expect(pct.valid, isTrue);
      expect(pct.discount, 500); // maxDiscount cap
    });

    test(
      'Checkout totals calculate delivery fee and GST-inclusive total accurately',
      () {
        final homeLow = calculateCheckoutTotals(
          subtotal: 500,
          couponCode: '',
          deliveryType: 'Home Delivery',
        );
        expect(homeLow.tax, 0);
        expect(homeLow.deliveryFee, 60);
        expect(homeLow.total, 560);

        final pickup = calculateCheckoutTotals(
          subtotal: 500,
          couponCode: 'SAVE100',
          deliveryType: 'Store Pickup',
        );
        expect(pickup.deliveryFee, 0);
        expect(pickup.discount, 100);
        expect(pickup.total, 400);
      },
    );

    test('Cart rejects zero stock and exceeding stock quantities', () async {
      final outOfStock = sampleProducts.first.copyWith(stockQty: 0);
      expect(await addToCartInternal(outOfStock), isFalse);
      expect(cartItems.value, isEmpty);

      final limited = sampleProducts.first.copyWith(stockQty: 2);
      expect(await addToCartInternal(limited), isTrue);
      expect(await addToCartInternal(limited), isTrue);
      expect(await addToCartInternal(limited), isFalse); // Exceeds stockQty 2
      expect(cartItems.value.first.quantity, 2);
    });
  });

  group('Idempotent Orders, Payments & Legal Transitions', () {
    test(
      'Duplicate order submission with same idempotency key returns single order',
      () async {
        await addToCartInternal(sampleProducts.first);
        final o1 = placeOrder(
          paymentMethod: 'UPI (GPay / PhonePe / Paytm)',
          deliveryType: 'Home Delivery',
          address: 'Rajkot - 360001',
          idempotencyKey: 'idem-key-1',
        );
        final o2 = placeOrder(
          paymentMethod: 'UPI (GPay / PhonePe / Paytm)',
          deliveryType: 'Home Delivery',
          address: 'Rajkot - 360001',
          idempotencyKey: 'idem-key-1',
        );
        expect(orders.value.length, 1);
        expect(o1.orderNumber, o2.orderNumber);
        // Non-COD never marked Paid client-side
        expect(o1.paymentStatus, 'Pending Verification');
      },
    );

    test('Order status machine blocks illegal transitions', () async {
      await addToCartInternal(sampleProducts.first);
      final o = placeOrder(
        paymentMethod: 'Cash on Delivery',
        deliveryType: 'Store Pickup',
        address: 'Shop',
      );
      expect(updateOrderStatus(o.orderNumber, status: 'Cancelled'), isTrue);
      expect(updateOrderStatus(o.orderNumber, status: 'Delivered'), isFalse);
    });

    test('UPI URI locks merchant UPI ID and payable amount', () {
      final uri = PaymentService.buildUpiUri(
        amountInr: 1450,
        orderRef: 'JE-101',
      );
      expect(uri, contains('pa=chotaimanav17@okicici'));
      expect(uri, contains('am=1450'));
      expect(uri, contains('cu=INR'));
    });
  });

  group('Admin RBAC & Inventory Guard', () {
    test('Customer role cannot adjust stock, save products, or export CSV', () {
      currentUserRole.value = 'customer';
      expect(
        adminAdjustStock(productId: 'wire_90m', delta: -1, reason: 'hack'),
        isNotNull,
      );
      expect(adminSaveProduct(sampleProducts.first), isNotNull);
      expect(exportOrdersCsv(), 'UNAUTHORIZED');
    });

    test('Owner role can adjust stock and prevents negative stock', () {
      isLoggedIn.value = true;
      currentUserRole.value = 'owner';
      expect(
        adminAdjustStock(
          productId: 'wire_90m',
          delta: -1000,
          reason: 'invalid',
        ),
        isNotNull,
      );
      expect(
        adminAdjustStock(productId: 'wire_90m', delta: -2, reason: 'POS Sale'),
        isNull,
      );
      final updated = catalogProducts.value.firstWhere(
        (p) => p.id == 'wire_90m',
      );
      expect(updated.stockQty, 28);
    });
  });
}
