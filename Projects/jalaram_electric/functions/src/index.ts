import * as crypto from 'crypto';
import { initializeApp } from 'firebase-admin/app';
import {
  getFirestore,
  FieldValue,
  DocumentData,
  DocumentReference,
} from 'firebase-admin/firestore';
import { onCall, HttpsError } from 'firebase-functions/v2/https';

initializeApp();
const db = getFirestore();

export const LEGAL_TRANSITIONS: Record<string, string[]> = {
  Placed: ['Confirmed', 'Cancelled'],
  Confirmed: ['Packed', 'Cancelled'],
  Packed: ['Dispatched', 'Cancelled'],
  Dispatched: ['Out for Delivery'],
  'Out for Delivery': ['Delivered'],
  Delivered: ['Return Requested'],
  'Return Requested': ['Returned', 'Delivered'],
  Cancelled: [],
  Returned: [],
};

async function requireRole(uid: string, allowed: string[]): Promise<string> {
  const roleDoc = await db.collection('roles').doc(uid).get();
  const role = (roleDoc.data()?.role as string | undefined) ?? 'customer';
  if (!allowed.includes(role)) {
    throw new HttpsError('permission-denied', 'Insufficient privileges.');
  }
  return role;
}

export function resolveServerUnitPrice(
  pData: DocumentData,
  variantKey?: string,
): number {
  const basePrice = (pData.numericPrice as number | undefined) ?? 0;
  const key = (variantKey ?? '').trim();
  if (key.length > 0 && pData.variantPrices && typeof pData.variantPrices === 'object') {
    const variantPrice = (pData.variantPrices as Record<string, unknown>)[key];
    if (typeof variantPrice === 'number' && variantPrice > 0) {
      return Math.round(variantPrice);
    }
  }
  return Math.round(basePrice);
}

export function computeInclusiveGst(taxableAfterDiscount: number, gstEnabled: boolean): number {
  if (!gstEnabled || taxableAfterDiscount <= 0) return 0;
  return Math.round((taxableAfterDiscount * 18) / 118);
}

export const createCheckoutOrder = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) {
    throw new HttpsError('unauthenticated', 'Authentication required.');
  }

  const data = request.data as {
    idempotencyKey?: string;
    deliveryType?: string;
    address?: Record<string, string>;
    couponCode?: string;
    paymentMethod?: string;
    items?: Array<{ productId: string; quantity: number; variantKey?: string }>;
  };

  const idempotencyKey = (data.idempotencyKey ?? '').trim();
  if (!idempotencyKey) {
    throw new HttpsError('invalid-argument', 'Missing idempotency key.');
  }

  const items = data.items ?? [];
  if (items.length === 0) {
    throw new HttpsError('invalid-argument', 'Cart cannot be empty.');
  }

  const deliveryType = data.deliveryType === 'Store Pickup' ? 'Store Pickup' : 'Home Delivery';
  const formattedAddress = (data.address?.formatted ?? '').trim();
  if (deliveryType === 'Home Delivery' && formattedAddress.length < 5) {
    throw new HttpsError('invalid-argument', 'Valid delivery address is required.');
  }

  // Cash on Delivery is the ONLY supported payment method.
  const paymentMethod = data.paymentMethod ?? 'Cash on Delivery';
  if (paymentMethod !== 'Cash on Delivery') {
    throw new HttpsError(
      'invalid-argument',
      'Only Cash on Delivery is supported.',
    );
  }

  const result = await db.runTransaction(async (tx) => {
    const idemKey = crypto.createHash('sha256').update(`${uid}:${idempotencyKey}`).digest('hex');
    const idemRef = db.collection('idempotency_keys').doc(idemKey);
    const idemSnap = await tx.get(idemRef);
    if (idemSnap.exists) {
      const existingOrderId = idemSnap.data()?.orderId as string | undefined;
      if (existingOrderId) {
        const existingOrder = await tx.get(db.collection('orders').doc(existingOrderId));
        if (existingOrder.exists) {
          const eo = existingOrder.data()!;
          return {
            orderId: existingOrder.id,
            orderNumber: eo.orderNumber,
            subtotal: eo.subtotal,
            discount: eo.discount,
            tax: eo.tax,
            deliveryFee: eo.deliveryFee,
            total: eo.total,
            paymentMethod: eo.paymentMethod,
            paymentStatus: eo.paymentStatus,
            status: eo.status,
            trackingStep: eo.trackingStep,
            idempotentReplay: true,
          };
        }
      }
    }

    // Read all products and optional coupon BEFORE any writes (Firestore transaction requirement).
    const quantityByProduct = new Map<string, number>();
    for (const reqItem of items) {
      if (!Number.isInteger(reqItem.quantity) || reqItem.quantity <= 0 || reqItem.quantity > 99) {
        throw new HttpsError('invalid-argument', 'Invalid item quantity.');
      }
      if (!reqItem.productId) {
        throw new HttpsError('invalid-argument', 'Missing product ID.');
      }
      quantityByProduct.set(
        reqItem.productId,
        (quantityByProduct.get(reqItem.productId) ?? 0) + reqItem.quantity,
      );
    }
    const productIds = [...quantityByProduct.keys()];
    const productRefs = productIds.map((id) => db.collection('products').doc(id));
    const productSnaps = await Promise.all(productRefs.map((ref) => tx.get(ref)));
    const productDataById = new Map<string, DocumentData>();
    productSnaps.forEach((snap, index) => {
      if (!snap.exists) {
        throw new HttpsError('not-found', `Product ${productIds[index]} not found.`);
      }
      productDataById.set(productIds[index], snap.data()!);
    });

    const code = (data.couponCode ?? '').trim().toUpperCase();
    const couponSnap = code ? await tx.get(db.collection('coupons').doc(code)) : null;
    const settingsSnap = await tx.get(db.collection('shopSettings').doc('public'));
    const settings = settingsSnap.data() ?? {};
    const freeDeliveryThreshold = (settings.freeDeliveryThreshold as number | undefined) ?? 999;
    const standardDeliveryFee = (settings.standardDeliveryFee as number | undefined) ?? 60;
    const gstInclusivePricing = (settings.gstInclusivePricing as boolean | undefined) ?? true;

    let subtotal = 0;
    const orderItems: Array<Record<string, unknown>> = [];
    const stockUpdates: Array<{ ref: DocumentReference; newStock: number }> = [];

    for (const [productId, quantity] of quantityByProduct) {
      const pData = productDataById.get(productId)!;
      const stock = (pData.stockQty as number | undefined) ?? 0;
      if (stock < quantity) {
        throw new HttpsError('failed-precondition', `Insufficient stock for ${pData.title}.`);
      }
      stockUpdates.push({
        ref: db.collection('products').doc(productId),
        newStock: stock - quantity,
      });
    }

    for (const reqItem of items) {
      const pData = productDataById.get(reqItem.productId)!;
      const unitPrice = resolveServerUnitPrice(pData, reqItem.variantKey);
      subtotal += unitPrice * reqItem.quantity;

      orderItems.push({
        productId: reqItem.productId,
        title: pData.title,
        sku: pData.sku ?? '',
        variantKey: reqItem.variantKey ?? '',
        unitPrice,
        quantity: reqItem.quantity,
        lineTotal: unitPrice * reqItem.quantity,
      });
    }

    let discount = 0;
    if (code) {
      if (!couponSnap || !couponSnap.exists || couponSnap.data()?.active !== true) {
        throw new HttpsError('invalid-argument', 'Invalid or inactive coupon.');
      }
      const cData = couponSnap.data()!;
      const minOrder = (cData.minOrder as number | undefined) ?? 0;
      if (subtotal < minOrder) {
        throw new HttpsError('failed-precondition', `Minimum order ₹${minOrder} required.`);
      }
      if (cData.type === 'percent') {
        discount = Math.round(subtotal * ((cData.value as number) / 100));
        const maxDiscount = (cData.maxDiscount as number | undefined) ?? discount;
        discount = Math.min(discount, maxDiscount);
      } else {
        discount = (cData.value as number | undefined) ?? 0;
      }
      discount = Math.min(discount, subtotal);
    }

    // Perform all writes after all reads
    for (const upd of stockUpdates) {
      tx.update(upd.ref, {
        stockQty: upd.newStock,
        inStock: upd.newStock > 0,
        updatedAt: FieldValue.serverTimestamp(),
      });
    }

    const deliveryFee =
      deliveryType === 'Store Pickup' || subtotal >= freeDeliveryThreshold
        ? 0
        : standardDeliveryFee;
    const tax = computeInclusiveGst(subtotal - discount, gstInclusivePricing);
    const total = subtotal - discount + deliveryFee;

    const orderRef = db.collection('orders').doc();
    tx.set(idemRef, {
      orderId: orderRef.id,
      userId: uid,
      createdAt: FieldValue.serverTimestamp(),
    });
    const orderNumber = `JE-${Date.now().toString().slice(-6)}`;
    const now = FieldValue.serverTimestamp();

    const orderDoc = {
      orderNumber,
      userId: uid,
      idempotencyKey,
      items: orderItems,
      subtotal,
      discount,
      tax,
      deliveryFee,
      total,
      couponCode: code,
      deliveryType,
      addressSnapshot: data.address ?? {},
      paymentMethod: 'Cash on Delivery',
      paymentStatus: 'Pending',
      status: 'Placed',
      trackingStep: 0,
      createdAt: now,
      updatedAt: now,
    };

    tx.set(orderRef, orderDoc);
    tx.set(db.collection('payments').doc(orderRef.id), {
      orderId: orderRef.id,
      orderNumber,
      userId: uid,
      amount: total,
      currency: 'INR',
      method: 'Cash on Delivery',
      status: 'Pending',
      createdAt: now,
      updatedAt: now,
    });
    tx.set(db.collection('auditLogs').doc(), {
      actorUid: uid,
      action: 'COD_ORDER_CREATED',
      targetId: orderRef.id,
      total,
      createdAt: now,
    });

    tx.set(db.collection('users').doc(uid).collection('notifications').doc(), {
      title: `Order ${orderNumber} Placed`,
      body: `Cash on Delivery • Pay ₹${total} upon delivery.`,
      read: false,
      createdAt: now,
    });

    return {
      orderId: orderRef.id,
      orderNumber,
      subtotal,
      discount,
      tax,
      deliveryFee,
      total,
      paymentMethod: 'Cash on Delivery',
      paymentStatus: 'Pending',
      status: 'Placed',
      trackingStep: 0,
    };
  });

  // Clear user cart only after successful order transaction
  const cartSnap = await db.collection('users').doc(uid).collection('cart').get();
  const batch = db.batch();
  cartSnap.docs.forEach((doc) => batch.delete(doc.ref));
  await batch.commit();

  return result;
});

export const recordCodCollection = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Authentication required.');
  await requireRole(uid, ['owner', 'admin', 'staff']);

  const { orderId, receiptRef } = request.data as {
    orderId: string;
    receiptRef?: string;
  };
  if (!orderId) throw new HttpsError('invalid-argument', 'Order ID is required.');

  const cleanRef = (receiptRef ?? '').trim() || `COD-${Date.now().toString().slice(-6)}`;

  await db.runTransaction(async (tx) => {
    const orderRef = db.collection('orders').doc(orderId);
    const payRef = db.collection('payments').doc(orderId);
    const [orderSnap, paySnap] = await Promise.all([tx.get(orderRef), tx.get(payRef)]);

    if (!orderSnap.exists) {
      throw new HttpsError('not-found', 'Order not found.');
    }
    const order = orderSnap.data()!;
    if (order.status === 'Cancelled') {
      throw new HttpsError('failed-precondition', 'Cannot collect payment for a cancelled order.');
    }
    if (order.paymentStatus === 'Paid' || paySnap.data()?.status === 'Paid') {
      throw new HttpsError('failed-precondition', 'COD payment has already been recorded as Paid.');
    }

    const now = FieldValue.serverTimestamp();
    tx.update(orderRef, {
      paymentStatus: 'Paid',
      transactionRef: cleanRef,
      updatedAt: now,
    });
    tx.set(
      payRef,
      {
        orderId,
        orderNumber: order.orderNumber ?? '',
        userId: order.userId ?? '',
        amount: order.total ?? 0,
        currency: 'INR',
        method: 'Cash on Delivery',
        status: 'Paid',
        transactionRef: cleanRef,
        collectedBy: uid,
        collectedAt: now,
        updatedAt: now,
      },
      { merge: true },
    );
    tx.set(db.collection('auditLogs').doc(), {
      actorUid: uid,
      action: 'COD_PAYMENT_COLLECTED',
      targetId: orderId,
      receiptRef: cleanRef,
      amount: order.total ?? 0,
      createdAt: now,
    });
  });

  return { collected: true, transactionRef: cleanRef };
});

export const requestRefund = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Authentication required.');
  await requireRole(uid, ['owner', 'admin']);

  const { orderId, amount, reason } = request.data as {
    orderId: string;
    amount?: number;
    reason?: string;
  };
  if (!orderId) throw new HttpsError('invalid-argument', 'Order ID is required.');

  await db.runTransaction(async (tx) => {
    const orderRef = db.collection('orders').doc(orderId);
    const payRef = db.collection('payments').doc(orderId);
    const refundRef = db.collection('refunds').doc(orderId);

    const [orderSnap, paySnap, refundSnap] = await Promise.all([
      tx.get(orderRef),
      tx.get(payRef),
      tx.get(refundRef),
    ]);

    if (!paySnap.exists) {
      throw new HttpsError('not-found', 'Payment record not found.');
    }
    const payment = paySnap.data()!;
    if (payment.status !== 'Paid') {
      throw new HttpsError(
        'failed-precondition',
        'Only collected COD payments (Paid) can be refunded.',
      );
    }
    if (refundSnap.exists && refundSnap.data()?.status === 'Refunded') {
      throw new HttpsError('failed-precondition', 'Refund has already been processed.');
    }

    const customerUid = (payment.userId as string | undefined) ||
      (orderSnap.data()?.userId as string | undefined) ||
      '';
    if (!customerUid) {
      throw new HttpsError('failed-precondition', 'Missing customer ownership on payment.');
    }

    const refundAmount =
      Number.isInteger(amount) && (amount as number) > 0 && (amount as number) <= ((payment.amount as number) ?? 0)
        ? (amount as number)
        : ((payment.amount as number) ?? 0);

    const now = FieldValue.serverTimestamp();
    tx.set(
      refundRef,
      {
        orderId,
        orderNumber: payment.orderNumber ?? orderSnap.data()?.orderNumber ?? '',
        userId: customerUid,
        status: 'Refunded',
        method: 'Cash on Delivery Refund',
        amount: refundAmount,
        reason: (reason ?? 'COD refund issued').trim(),
        requestedBy: uid,
        createdAt: now,
        updatedAt: now,
      },
      { merge: true },
    );
    tx.update(payRef, {
      status: 'Refunded',
      updatedAt: now,
    });
    if (orderSnap.exists) {
      tx.update(orderRef, {
        paymentStatus: 'Refunded',
        updatedAt: now,
      });
    }
    tx.set(db.collection('auditLogs').doc(), {
      actorUid: uid,
      action: 'COD_REFUND_ISSUED',
      targetId: orderId,
      customerUid,
      amount: refundAmount,
      createdAt: now,
    });
  });

  return { status: 'Refunded' };
});

export const transitionOrderStatus = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Authentication required.');

  const { orderId, targetStatus, reason } = request.data as {
    orderId: string;
    targetStatus: string;
    reason?: string;
  };
  if (!orderId || !targetStatus) {
    throw new HttpsError('invalid-argument', 'orderId and targetStatus are required.');
  }

  await db.runTransaction(async (tx) => {
    const orderRef = db.collection('orders').doc(orderId);
    const roleRef = db.collection('roles').doc(uid);
    const [orderSnap, roleSnap] = await Promise.all([
      tx.get(orderRef),
      tx.get(roleRef),
    ]);

    if (!orderSnap.exists) throw new HttpsError('not-found', 'Order not found.');
    const order = orderSnap.data()!;

    const isOwner = order.userId === uid;
    const role = (roleSnap.data()?.role as string | undefined) ?? 'customer';
    const isPrivileged = ['owner', 'admin', 'staff'].includes(role);

    if (!isOwner && !isPrivileged) {
      throw new HttpsError('permission-denied', 'Insufficient privileges.');
    }
    if (isOwner && !isPrivileged && !['Cancelled', 'Return Requested'].includes(targetStatus)) {
      throw new HttpsError('permission-denied', 'Customers may only cancel or request returns.');
    }

    const currentStatus = order.status as string;
    const allowedNext = LEGAL_TRANSITIONS[currentStatus] ?? [];
    if (!allowedNext.includes(targetStatus)) {
      throw new HttpsError(
        'failed-precondition',
        `Illegal transition from ${currentStatus} to ${targetStatus}.`,
      );
    }

    // Read ALL product documents BEFORE any writes.
    const items = (order.items as Array<{ productId: string; quantity: number }>) ?? [];
    const shouldRestoreStock =
      (targetStatus === 'Cancelled' || targetStatus === 'Returned') &&
      currentStatus !== 'Cancelled' &&
      currentStatus !== 'Returned';

    const stockAdjustments: Array<{ ref: DocumentReference; newStock: number }> = [];
    if (shouldRestoreStock && items.length > 0) {
      const qtyByProduct = new Map<string, number>();
      for (const item of items) {
        qtyByProduct.set(
          item.productId,
          (qtyByProduct.get(item.productId) ?? 0) + item.quantity,
        );
      }
      const productIds = [...qtyByProduct.keys()];
      const productRefs = productIds.map((id) => db.collection('products').doc(id));
      const productSnaps = await Promise.all(productRefs.map((ref) => tx.get(ref)));
      productSnaps.forEach((pSnap, i) => {
        if (pSnap.exists) {
          const currentStock = (pSnap.data()?.stockQty as number) ?? 0;
          const added = qtyByProduct.get(productIds[i]) ?? 0;
          stockAdjustments.push({
            ref: productRefs[i],
            newStock: currentStock + added,
          });
        }
      });
    }

    // Perform all writes AFTER all reads.
    const now = FieldValue.serverTimestamp();
    for (const adj of stockAdjustments) {
      tx.update(adj.ref, {
        stockQty: adj.newStock,
        inStock: adj.newStock > 0,
        updatedAt: now,
      });
    }

    tx.update(orderRef, {
      status: targetStatus,
      reason: reason ?? '',
      updatedAt: now,
    });

    tx.set(db.collection('auditLogs').doc(), {
      actorUid: uid,
      action: 'ORDER_STATUS_TRANSITION',
      targetId: orderId,
      fromStatus: currentStatus,
      toStatus: targetStatus,
      reason: reason ?? '',
      createdAt: now,
    });
  });

  return { updated: true };
});

export const adminAdjustStock = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Authentication required.');
  await requireRole(uid, ['owner', 'admin', 'staff']);

  const { productId, delta, reason } = request.data as {
    productId: string;
    delta: number;
    reason: string;
  };
  if (!productId || !Number.isInteger(delta) || !reason?.trim()) {
    throw new HttpsError('invalid-argument', 'productId, integer delta, and reason are required.');
  }

  await db.runTransaction(async (tx) => {
    const pRef = db.collection('products').doc(productId);
    const pSnap = await tx.get(pRef);
    if (!pSnap.exists) throw new HttpsError('not-found', 'Product not found.');
    const current = (pSnap.data()?.stockQty as number) ?? 0;
    const next = current + delta;
    if (next < 0) throw new HttpsError('failed-precondition', 'Stock cannot become negative.');
    const now = FieldValue.serverTimestamp();
    tx.update(pRef, { stockQty: next, inStock: next > 0, updatedAt: now });
    tx.set(db.collection('stockMovements').doc(), {
      productId,
      delta,
      previousStock: current,
      newStock: next,
      reason: reason.trim(),
      actorUid: uid,
      createdAt: now,
    });
    tx.set(db.collection('auditLogs').doc(), {
      actorUid: uid,
      action: 'STOCK_ADJUST',
      targetId: productId,
      delta,
      reason: reason.trim(),
      createdAt: now,
    });
  });

  return { ok: true };
});

export const adminLogEvent = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Authentication required.');
  await requireRole(uid, ['owner', 'admin', 'staff']);

  const { action, details, targetId } = request.data as {
    action?: string;
    details?: string;
    targetId?: string;
  };
  if (!action?.trim()) {
    throw new HttpsError('invalid-argument', 'Action is required.');
  }

  await db.collection('auditLogs').add({
    actorUid: uid,
    action: action.trim().slice(0, 64),
    details: (details ?? '').trim().slice(0, 500),
    targetId: (targetId ?? '').trim().slice(0, 128),
    createdAt: FieldValue.serverTimestamp(),
  });

  return { logged: true };
});
