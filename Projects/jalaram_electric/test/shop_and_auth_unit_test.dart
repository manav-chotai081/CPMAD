import 'package:flutter_test/flutter_test.dart';
import 'package:jalaram_electric/config/store_config.dart';
import 'package:jalaram_electric/services/admin_state.dart';
import 'package:jalaram_electric/services/app_settings.dart';
import 'package:jalaram_electric/services/auth_state.dart';
import 'package:jalaram_electric/services/invoice_download_service.dart';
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

    test('PaymentService enforces Cash on Delivery as the sole payment method', () {
      expect(PaymentService.codMethod, 'Cash on Delivery');
      expect(PaymentService.merchantName, 'Jalaram Electric');
    });
  });

  group('Admin RBAC & Inventory Guard', () {
    test('CSV export neutralizes spreadsheet formulas', () {
      isLoggedIn.value = true;
      currentUserRole.value = 'owner';
      orders.value = [
        OrderModel(
          orderNumber: 'JE-TEST',
          items: const [],
          subtotal: 100,
          tax: 0,
          deliveryFee: 0,
          discount: 0,
          total: 100,
          paymentMethod: '=HYPERLINK("bad")',
          paymentStatus: 'Pending',
          deliveryType: 'Home Delivery',
          address: 'Test',
          createdAt: '2026-12-17',
        ),
      ];
      expect(exportOrdersCsv(), contains("'=HYPERLINK"));
    });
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

    test('removeCoupon clears applied coupon and recordProductView deduplicates', () {
      appliedCoupon.value = 'JALARAM10';
      removeCoupon();
      expect(appliedCoupon.value, isEmpty);

      recentlyViewedProducts.value = [];
      recordProductView(sampleProducts.first);
      recordProductView(sampleProducts.last);
      recordProductView(sampleProducts.first);
      expect(recentlyViewedProducts.value.length, 2);
      expect(recentlyViewedProducts.value.first.id, sampleProducts.first.id);
    });

    test('amountInWords and buildInvoicePdfBytes format Tax Invoice', () {
      expect(amountInWords(5096), 'Five Thousand Ninety Six Rupees Only');
      final order = OrderModel(
        orderNumber: 'JE-5096',
        items: [CartItem(product: sampleProducts.first, quantity: 2)],
        subtotal: 2400,
        tax: 0,
        deliveryFee: 0,
        discount: 0,
        total: 2400,
        paymentMethod: 'UPI',
        paymentStatus: 'Paid',
        deliveryType: 'Home Delivery',
        address: 'Rajkot - 360001',
        createdAt: '2026-12-18',
      );
      final pdfBytes = buildInvoicePdfBytes(order);
      final pdfText = String.fromCharCodes(pdfBytes);
      expect(pdfText, startsWith('%PDF-1.4'));
      expect(pdfText, contains('TAX INVOICE / RETAIL BILL'));
      expect(pdfText, contains('JALARAM ELECTRIC'));
      expect(pdfText, contains('Two Thousand Four Hundred Rupees Only'));
    });

    test('adminSaveProduct validates title, SKU, price, and duplicates', () {
      isLoggedIn.value = true;
      currentUserRole.value = 'owner';
      final invalidTitle = Product.fromMap({
        ...sampleProducts.first.toMap(),
        'id': 'new_1',
        'title': '',
        'sku': 'NEW-SKU-1',
      });
      expect(adminSaveProduct(invalidTitle), isNotNull);

      final invalidPrice = Product.fromMap({
        ...sampleProducts.first.toMap(),
        'id': 'new_2',
        'sku': 'NEW-SKU-2',
        'price': '₹0',
        'numericPrice': 0,
      });
      expect(adminSaveProduct(invalidPrice), isNotNull);

      final duplicateSku = Product.fromMap({
        ...sampleProducts.first.toMap(),
        'id': 'new_3',
      });
      expect(adminSaveProduct(duplicateSku), contains('already exists'));
    });

    test('adminAddCoupon validates percentage bounds and minOrder', () {
      isLoggedIn.value = true;
      currentUserRole.value = 'owner';
      expect(
        adminAddCoupon(
          const CouponModel(code: 'BAD0', type: 'percent', value: 0, minOrder: 0),
        ),
        isNotNull,
      );
      expect(
        adminAddCoupon(
          const CouponModel(
            code: 'BAD150',
            type: 'percent',
            value: 150,
            minOrder: 0,
          ),
        ),
        isNotNull,
      );
      expect(
        adminAddCoupon(
          const CouponModel(
            code: 'VALID15',
            type: 'percent',
            value: 15,
            minOrder: 500,
          ),
        ),
        isNull,
      );
    });

    test('tr() translates core keys across English, Gujarati, and Hindi', () {
      appLanguage.value = 'English';
      expect(tr('app_title'), 'Jalaram Electric');
      expect(tr('cod_only'), 'Cash on Delivery');

      appLanguage.value = 'Gujarati';
      expect(tr('app_title'), 'જલારામ ઇલેક્ટ્રિક');
      expect(tr('my_orders'), 'મારા ઓર્ડર');

      appLanguage.value = 'Hindi';
      expect(tr('app_title'), 'जलाराम इलेक्ट्रिक');
      expect(tr('my_orders'), 'मेरे ऑर्डर');

      appLanguage.value = 'English';
    });

    test(
      'clearUserShopData resets cart, wishlist, addresses, orders, coupon, and recently viewed',
      () {
        cartItems.value = [CartItem(product: sampleProducts.first, quantity: 2)];
        wishlistItems.value = [sampleProducts.first];
        appliedCoupon.value = 'JALARAM10';
        recordProductView(sampleProducts.first);

        clearUserShopData();

        expect(cartItems.value, isEmpty);
        expect(wishlistItems.value, isEmpty);
        expect(addresses.value, isEmpty);
        expect(selectedAddressId.value, isNull);
        expect(orders.value, isEmpty);
        expect(appliedCoupon.value, isEmpty);
        expect(recentlyViewedProducts.value, isEmpty);
      },
    );

    test(
      'Supplier & Purchase Order lifecycle enforces validation, linked delete guard, and no duplicate receive',
      () {
        isLoggedIn.value = true;
        currentUserRole.value = 'owner';

        expect(
          adminAddSupplier(
            name: '',
            phone: '9876543210',
            gstin: '',
            category: 'Wires',
          ),
          isNotNull,
        );
        expect(
          adminAddSupplier(
            name: 'Rajkot Cables Co',
            phone: '9876543210',
            gstin: '24AAAAA0000A1Z5',
            category: 'Wires & Cables',
          ),
          isNull,
        );
        final addedSup = suppliers.value.first;

        expect(
          adminCreatePurchaseOrder(
            supplierName: addedSup.name,
            itemsSummary: '10x Havells Wire 90m',
            totalCost: 14500,
          ),
          isNull,
        );
        final po = purchaseOrders.value.first;
        expect(po.status, 'Submitted');

        // Cannot delete supplier linked to an existing PO
        expect(adminDeleteSupplier(addedSup.id), contains('linked'));

        // Receive PO once succeeds; duplicate receive is blocked
        expect(adminMarkPoReceived(po.poNumber), isNull);
        expect(purchaseOrders.value.first.status, 'Received');
        expect(adminMarkPoReceived(po.poNumber), contains('already been received'));
      },
    );

    test('StoreConfig exposes updated contact and Maps URL', () {
      expect(StoreConfig.contactPerson, 'Manav Chotai');
      expect(StoreConfig.phone, '+91 96016 13909');
      expect(StoreConfig.googleMapsUrl, contains('22.295166498730662'));
    });

    test('toggleCompare enforces same-category comparison only', () {
      compareItems.value = [];
      final first = sampleProducts.first;
      final sameCat = sampleProducts.firstWhere(
        (p) => p.category == first.category,
        orElse: () => first,
      );
      final diffCat = sampleProducts.firstWhere(
        (p) => p.category != first.category,
      );
      expect(toggleCompare(first), isNull);
      if (sameCat.id != first.id) {
        expect(toggleCompare(sameCat), isNull);
      }
      expect(toggleCompare(diffCat), isNotNull);
      compareItems.value = [];
    });
  });
}
