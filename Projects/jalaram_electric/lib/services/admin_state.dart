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

final ValueNotifier<int> freeDeliveryThreshold = ValueNotifier<int>(999);
final ValueNotifier<int> standardDeliveryFee = ValueNotifier<int>(60);
final ValueNotifier<bool> gstInclusivePricing = ValueNotifier<bool>(true);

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
  final list = List<Product>.from(catalogProducts.value);
  final idx = list.indexWhere((p) => p.id == product.id);
  if (idx >= 0) {
    list[idx] = product;
    _recordAudit('PRODUCT_UPDATED', '${product.sku} (${product.title})');
  } else {
    list.add(product);
    _recordAudit('PRODUCT_CREATED', '${product.sku} (${product.title})');
  }
  catalogProducts.value = list;
  return null;
}

String? adminAddCoupon(CouponModel coupon) {
  if (!isAdminOrOwner) return 'Unauthorized: Admin/Owner role required.';
  final list = List<CouponModel>.from(availableCoupons.value)
    ..removeWhere((c) => c.code == coupon.code)
    ..add(coupon);
  availableCoupons.value = list;
  _recordAudit('COUPON_SAVED', coupon.code);
  return null;
}

String? adminCreatePurchaseOrder({
  required String supplierName,
  required String itemsSummary,
  required int totalCost,
}) {
  if (!isAdminOrOwner) return 'Unauthorized: Admin/Owner role required.';
  final po = PurchaseOrderModel(
    poNumber:
        'PO-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
    supplierName: supplierName,
    itemsSummary: itemsSummary,
    totalCost: totalCost,
    status: 'Ordered',
    createdAt: DateTime.now().toString().substring(0, 16),
  );
  purchaseOrders.value = [po, ...purchaseOrders.value];
  _recordAudit('PO_CREATED', '${po.poNumber} ($supplierName, ₹$totalCost)');
  return null;
}

String? adminMarkPoReceived(String poNumber) {
  if (!isAdminOrOwner) return 'Unauthorized: Admin/Owner role required.';
  purchaseOrders.value = purchaseOrders.value
      .map((p) => p.poNumber == poNumber ? p.copyWith(status: 'Received') : p)
      .toList();
  _recordAudit('PO_RECEIVED', poNumber);
  return null;
}

String exportOrdersCsv() {
  if (!isAdminOrOwner) return 'UNAUTHORIZED';
  final buffer = StringBuffer(
    'OrderNumber,Date,Status,PaymentMethod,PaymentStatus,Total\n',
  );
  for (final o in orders.value) {
    buffer.writeln(
      '${o.orderNumber},${o.createdAt},${o.status},${o.paymentMethod},${o.paymentStatus},${o.total}',
    );
  }
  return buffer.toString();
}
