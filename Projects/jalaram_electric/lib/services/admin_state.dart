import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'auth_state.dart';
import 'shop_state.dart';

class StockMovement {
  final String id;
  final String productId;
  final String productTitle;
  final int delta;
  final String reason;
  final String actorEmail;
  final String timestamp;

  const StockMovement({
    required this.id,
    required this.productId,
    required this.productTitle,
    required this.delta,
    required this.reason,
    required this.actorEmail,
    required this.timestamp,
  });
}

class SupplierModel {
  final String id;
  final String name;
  final String phone;
  final String gstin;
  final String category;

  const SupplierModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.gstin,
    required this.category,
  });
}

class PurchaseOrderModel {
  final String poNumber;
  final String supplierName;
  final String itemsSummary;
  final int totalCost;
  final String status; // Ordered, Received
  final String createdAt;

  const PurchaseOrderModel({
    required this.poNumber,
    required this.supplierName,
    required this.itemsSummary,
    required this.totalCost,
    required this.status,
    required this.createdAt,
  });

  PurchaseOrderModel copyWith({String? status}) => PurchaseOrderModel(
    poNumber: poNumber,
    supplierName: supplierName,
    itemsSummary: itemsSummary,
    totalCost: totalCost,
    status: status ?? this.status,
    createdAt: createdAt,
  );
}

class AuditLogEntry {
  final String action;
  final String actorEmail;
  final String details;
  final String timestamp;

  const AuditLogEntry({
    required this.action,
    required this.actorEmail,
    required this.details,
    required this.timestamp,
  });
}

final ValueNotifier<List<StockMovement>> stockMovements =
    ValueNotifier<List<StockMovement>>([]);
final ValueNotifier<List<SupplierModel>> suppliers =
    ValueNotifier<List<SupplierModel>>([
      const SupplierModel(
        id: 'sup_1',
        name: 'Shree Cable Distributors',
        phone: '+91 98250 11223',
        gstin: '24AABCS1429B1ZS',
        category: 'Wires & Cables',
      ),
    ]);
final ValueNotifier<List<PurchaseOrderModel>> purchaseOrders =
    ValueNotifier<List<PurchaseOrderModel>>([]);
final ValueNotifier<List<AuditLogEntry>> auditLogs =
    ValueNotifier<List<AuditLogEntry>>([]);

void _recordAudit(String action, String details) {
  final actor = currentUser.value?.email ?? 'system';
  auditLogs.value = [
    AuditLogEntry(
      action: action,
      actorEmail: actor,
      details: details,
      timestamp: DateTime.now().toString().substring(0, 16),
    ),
    ...auditLogs.value,
  ];
  try {
    FirebaseFunctions.instance.httpsCallable('adminLogEvent').call({
      'action': action,
      'details': details,
    });
  } catch (_) {}
}

String? adminAdjustStock({
  required String productId,
  required int delta,
  required String reason,
}) {
  if (!isStaffOrAbove) return 'Unauthorized: Staff or Admin role required.';
  final list = List<Product>.from(catalogProducts.value);
  final idx = list.indexWhere((p) => p.id == productId);
  if (idx < 0) return 'Product not found.';

  final current = list[idx].stockQty;
  final next = current + delta;
  if (next < 0) return 'Stock cannot be negative.';

  list[idx] = list[idx].copyWith(stockQty: next);
  catalogProducts.value = list;
  try {
    FirebaseFirestore.instance.collection('products').doc(productId).set({
      ...list[idx].toMap(),
      'stockQty': next,
      'inStock': next > 0,
    }, SetOptions(merge: true));
    FirebaseFirestore.instance.collection('stockMovements').add({
      'productId': productId,
      'productTitle': list[idx].title,
      'delta': delta,
      'reason': reason,
      'actorEmail': currentUser.value?.email ?? 'admin',
      'timestamp': DateTime.now().toString().substring(0, 16),
    });
  } catch (_) {}

  stockMovements.value = [
    StockMovement(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      productId: productId,
      productTitle: list[idx].title,
      delta: delta,
      reason: reason,
      actorEmail: currentUser.value?.email ?? 'admin',
      timestamp: DateTime.now().toString().substring(0, 16),
    ),
    ...stockMovements.value,
  ];
  _recordAudit('STOCK_ADJUST', '${list[idx].sku}: $current -> $next ($reason)');
  return null;
}

String? adminSaveProduct(Product product) {
  if (!isAdminOrOwner) return 'Unauthorized: Admin/Owner role required.';
  if (product.title.trim().isEmpty) return 'Product title is required.';
  if (product.sku.trim().isEmpty) return 'SKU is required.';
  if (product.numericPrice <= 0) return 'Price must be greater than zero.';
  if (product.stockQty < 0) return 'Stock cannot be negative.';
  final list = List<Product>.from(catalogProducts.value);
  final idx = list.indexWhere((p) => p.id == product.id);
  final duplicateSku = list.any(
    (p) =>
        p.id != product.id &&
        p.sku.trim().toLowerCase() == product.sku.trim().toLowerCase(),
  );
  if (duplicateSku) return 'A product with SKU "${product.sku}" already exists.';
  final isNewProduct = idx < 0;
  if (idx >= 0) {
    list[idx] = product;
    _recordAudit('PRODUCT_UPDATED', '${product.sku} (${product.title})');
  } else {
    list.add(product);
    _recordAudit('PRODUCT_CREATED', '${product.sku} (${product.title})');
  }
  catalogProducts.value = list;
  try {
    FirebaseFirestore.instance
        .collection('products')
        .doc(product.id)
        .set(product.toMap(), SetOptions(merge: true));
    if (isNewProduct && !product.archived && Firebase.apps.isNotEmpty) {
      _notifyExistingUsersNewProduct(product);
    }
  } catch (_) {}
  return null;
}

Future<void> _notifyExistingUsersNewProduct(Product product) async {
  try {
    final db = FirebaseFirestore.instance;
    final usersSnap = await db.collection('users').get();
    if (usersSnap.docs.isEmpty) return;

    const chunkSize = 400;
    for (var i = 0; i < usersSnap.docs.length; i += chunkSize) {
      final chunk = usersSnap.docs.skip(i).take(chunkSize);
      final batch = db.batch();
      for (final userDoc in chunk) {
        final notifRef = db
            .collection('users')
            .doc(userDoc.id)
            .collection('notifications')
            .doc();
        batch.set(notifRef, {
          'title': 'New Arrival: ${product.title}',
          'body':
              '${product.brand} • ₹${product.numericPrice} is now available at Jalaram Electric!',
          'type': 'new_product',
          'productId': product.id,
          'read': false,
          'popupShown': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
    }
  } catch (_) {}
}

String? adminArchiveProduct(String productId, {bool archived = true}) {
  if (!isAdminOrOwner) return 'Unauthorized: Admin/Owner role required.';
  final list = List<Product>.from(catalogProducts.value);
  final idx = list.indexWhere((p) => p.id == productId);
  if (idx < 0) return 'Product not found.';
  list[idx] = list[idx].copyWith(archived: archived);
  catalogProducts.value = list;
  try {
    FirebaseFirestore.instance.collection('products').doc(productId).set({
      'archived': archived,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  } catch (_) {}
  _recordAudit(
    archived ? 'PRODUCT_ARCHIVED' : 'PRODUCT_RESTORED',
    list[idx].sku,
  );
  return null;
}

Future<String?> adminDeleteProduct(String productId) async {
  if (!isAdminOrOwner) return 'Unauthorized: Admin/Owner role required.';
  try {
    await FirebaseFirestore.instance
        .collection('products')
        .doc(productId)
        .delete();
    catalogProducts.value = catalogProducts.value
        .where((p) => p.id != productId)
        .toList();
    _recordAudit('PRODUCT_DELETED', productId);
    return null;
  } catch (_) {
    return 'Unable to delete product. It may be referenced by existing orders.';
  }
}

String? adminAddCoupon(CouponModel coupon) {
  if (!isAdminOrOwner) return 'Unauthorized: Admin/Owner role required.';
  final normalizedCode = coupon.code.trim().toUpperCase();
  if (normalizedCode.isEmpty) return 'Coupon code is required.';
  if (coupon.type == 'percent' && (coupon.value < 1 || coupon.value > 100)) {
    return 'Discount percentage must be between 1 and 100.';
  }
  if (coupon.minOrder < 0 || coupon.maxDiscount < 0) {
    return 'Minimum order and max discount cannot be negative.';
  }
  final normalizedCoupon = CouponModel(
    code: normalizedCode,
    type: coupon.type,
    value: coupon.value,
    minOrder: coupon.minOrder,
    maxDiscount: coupon.maxDiscount,
    active: coupon.active,
  );
  final list = List<CouponModel>.from(availableCoupons.value)
    ..removeWhere((c) => c.code == normalizedCode)
    ..add(normalizedCoupon);
  availableCoupons.value = list;
  try {
    FirebaseFirestore.instance.collection('coupons').doc(normalizedCode).set({
      'code': normalizedCode,
      'type': normalizedCoupon.type,
      'value': normalizedCoupon.value,
      'minOrder': normalizedCoupon.minOrder,
      'maxDiscount': normalizedCoupon.maxDiscount,
      'active': normalizedCoupon.active,
    }, SetOptions(merge: true));
  } catch (_) {}
  _recordAudit('COUPON_SAVED', normalizedCode);
  return null;
}

String? adminAddSupplier({
  required String name,
  required String phone,
  required String gstin,
  required String category,
}) {
  if (!isAdminOrOwner) return 'Unauthorized: Admin/Owner role required.';
  if (name.trim().isEmpty) return 'Supplier name is required.';
  if (!isValidMobile(phone)) return 'Valid 10-digit phone number is required.';
  final supplier = SupplierModel(
    id: 'sup_${DateTime.now().millisecondsSinceEpoch}',
    name: name.trim(),
    phone: phone.trim(),
    gstin: gstin.trim().toUpperCase(),
    category: category.trim().isEmpty ? 'General' : category.trim(),
  );
  suppliers.value = [supplier, ...suppliers.value];
  try {
    FirebaseFirestore.instance.collection('suppliers').doc(supplier.id).set({
      'name': supplier.name,
      'phone': supplier.phone,
      'gstin': supplier.gstin,
      'category': supplier.category,
      'active': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
  } catch (_) {}
  _recordAudit('SUPPLIER_ADDED', supplier.name);
  return null;
}

String? adminDeleteSupplier(String supplierId) {
  if (!isAdminOrOwner) return 'Unauthorized: Admin/Owner role required.';
  final idx = suppliers.value.indexWhere((s) => s.id == supplierId);
  if (idx < 0) return 'Supplier not found.';
  final sup = suppliers.value[idx];
  final hasLinkedPo = purchaseOrders.value.any(
    (po) => po.supplierName.toLowerCase() == sup.name.toLowerCase(),
  );
  if (hasLinkedPo) {
    return 'Cannot delete supplier linked to existing purchase orders.';
  }
  suppliers.value = suppliers.value.where((s) => s.id != supplierId).toList();
  try {
    FirebaseFirestore.instance.collection('suppliers').doc(supplierId).delete();
  } catch (_) {}
  _recordAudit('SUPPLIER_DELETED', sup.name);
  return null;
}

String? adminCreatePurchaseOrder({
  required String supplierName,
  required String itemsSummary,
  required int totalCost,
}) {
  if (!isAdminOrOwner) return 'Unauthorized: Admin/Owner role required.';
  if (supplierName.trim().isEmpty || itemsSummary.trim().isEmpty) {
    return 'Supplier and items summary are required.';
  }
  if (totalCost <= 0) return 'Total cost must be greater than zero.';
  final po = PurchaseOrderModel(
    poNumber:
        'PO-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
    supplierName: supplierName.trim(),
    itemsSummary: itemsSummary.trim(),
    totalCost: totalCost,
    status: 'Submitted',
    createdAt: DateTime.now().toString().substring(0, 16),
  );
  purchaseOrders.value = [po, ...purchaseOrders.value];
  try {
    FirebaseFirestore.instance.collection('purchaseOrders').doc(po.poNumber).set({
      'poNumber': po.poNumber,
      'supplierName': po.supplierName,
      'itemsSummary': po.itemsSummary,
      'totalCost': po.totalCost,
      'status': po.status,
      'createdAt': FieldValue.serverTimestamp(),
    });
  } catch (_) {}
  _recordAudit('PO_CREATED', '${po.poNumber} ($supplierName, ₹$totalCost)');
  return null;
}

String? adminMarkPoReceived(String poNumber) {
  if (!isAdminOrOwner) return 'Unauthorized: Admin/Owner role required.';
  final idx = purchaseOrders.value.indexWhere((p) => p.poNumber == poNumber);
  if (idx < 0) return 'Purchase order not found.';
  if (purchaseOrders.value[idx].status == 'Received') {
    return 'Purchase order $poNumber has already been received.';
  }
  purchaseOrders.value = purchaseOrders.value
      .map((p) => p.poNumber == poNumber ? p.copyWith(status: 'Received') : p)
      .toList();
  try {
    FirebaseFirestore.instance.collection('purchaseOrders').doc(poNumber).set({
      'status': 'Received',
      'receivedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  } catch (_) {}
  _recordAudit('PO_RECEIVED', poNumber);
  return null;
}

String exportOrdersCsv() {
  if (!isAdminOrOwner) return 'UNAUTHORIZED';
  String csvCell(Object? value) {
    final text = value?.toString() ?? '';
    final safe = RegExp(r'^[=+\-@\t\r]').hasMatch(text) ? "'$text" : text;
    final escaped = safe.replaceAll('"', '""');
    return '"$escaped"';
  }

  final buffer = StringBuffer(
    'OrderNumber,Date,Status,PaymentMethod,PaymentStatus,Subtotal,Discount,DeliveryFee,Tax,Total\n',
  );
  for (final o in orders.value) {
    buffer.writeln(
      [
        csvCell(o.orderNumber),
        csvCell(o.createdAt),
        csvCell(o.status),
        csvCell(o.paymentMethod),
        csvCell(o.paymentStatus),
        csvCell(o.subtotal),
        csvCell(o.discount),
        csvCell(o.deliveryFee),
        csvCell(o.tax),
        csvCell(o.total),
      ].join(','),
    );
  }
  return buffer.toString();
}
