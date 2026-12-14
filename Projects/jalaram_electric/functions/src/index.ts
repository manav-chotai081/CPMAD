import * as crypto from 'crypto';
import * as admin from 'firebase-admin';
import { onCall, onRequest, HttpsError } from 'firebase-functions/v2/https';

admin.initializeApp();
const db = admin.firestore();

const LEGAL_TRANSITIONS: Record<string, string[]> = {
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

export function verifyRazorpaySignature(
  orderId: string,
  paymentId: string,
  signature: string,
  secret: string,
): boolean {
  if (!orderId || !paymentId || !signature || !secret) return false;
  const expected = crypto
    .createHmac('sha256', secret)
    .update(`${orderId}|${paymentId}`)
    .digest('hex');
  const expectedBuf = Buffer.from(expected, 'utf8');
  const actualBuf = Buffer.from(signature, 'utf8');
  if (expectedBuf.length !== actualBuf.length) return false;
  return crypto.timingSafeEqual(expectedBuf, actualBuf);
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

  const existingOrderSnap = await db
    .collection('orders')
    .where('userId', '==', uid)
    .where('idempotencyKey', '==', idempotencyKey)
    .limit(1)
    .get();
  if (!existingOrderSnap.empty) {
    const existing = existingOrderSnap.docs[0];
    return { orderId: existing.id, ...existing.data(), idempotentReplay: true };
  }

  const items = data.items ?? [];
  if (items.length === 0) {
    throw new HttpsError('invalid-argument', 'Cart cannot be empty.');
  }

  const deliveryType = data.deliveryType === 'Store Pickup' ? 'Store Pickup' : 'Home Delivery';
  const paymentMethod = data.paymentMethod ?? 'Cash on Delivery';

  const result = await db.runTransaction(async (tx) => {
    let subtotal = 0;
    const orderItems: Array<Record<string, unknown>> = [];

    for (const reqItem of items) {
      if (!Number.isInteger(reqItem.quantity) || reqItem.quantity <= 0 || reqItem.quantity > 99) {
        throw new HttpsError('invalid-argument', 'Invalid item quantity.');
      }

      const productRef = db.collection('products').doc(reqItem.productId);
      const productSnap = await tx.get(productRef);
      if (!productSnap.exists) {
        throw new HttpsError('not-found', `Product ${reqItem.productId} not found.`);
      }
      const pData = productSnap.data()!;
      const stock = (pData.stockQty as number | undefined) ?? 0;
      if (stock < reqItem.quantity) {
        throw new HttpsError('failed-precondition', `Insufficient stock for ${pData.title}.`);
      }

      const unitPrice = (pData.numericPrice as number | undefined) ?? 0;
      subtotal += unitPrice * reqItem.quantity;

      tx.update(productRef, {
        stockQty: stock - reqItem.quantity,
        inStock: stock - reqItem.quantity > 0,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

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
    const code = (data.couponCode ?? '').trim().toUpperCase();
    if (code) {
      const couponSnap = await tx.get(db.collection('coupons').doc(code));
      if (!couponSnap.exists || couponSnap.data()?.active !== true) {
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

    const deliveryFee = deliveryType === 'Store Pickup' || subtotal >= 999 ? 0 : 60;
    const total = subtotal - discount + deliveryFee;

    const orderRef = db.collection('orders').doc();
    const orderNumber = `JE-${Date.now().toString().slice(-6)}`;
    const now = admin.firestore.FieldValue.serverTimestamp();

    const orderDoc = {
      orderNumber,
      userId: uid,
      idempotencyKey,
      items: orderItems,
      subtotal,
      discount,
      tax: 0,
      deliveryFee,
      total,
      couponCode: code,
      deliveryType,
      addressSnapshot: data.address ?? {},
      paymentMethod,
      paymentStatus: paymentMethod === 'Cash on Delivery' ? 'Pending (COD)' : 'Pending',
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
      method: paymentMethod,
      status: 'Pending',
      createdAt: now,
    });
    tx.set(db.collection('auditLogs').doc(), {
      actorUid: uid,
      action: 'ORDER_CREATED',
      targetId: orderRef.id,
      total,
      createdAt: now,
    });

    return { orderId: orderRef.id, orderNumber, total, paymentStatus: orderDoc.paymentStatus };
  });

  // Clear user cart only after successful order transaction
  const cartSnap = await db.collection('users').doc(uid).collection('cart').get();
  const batch = db.batch();
  cartSnap.docs.forEach((doc) => batch.delete(doc.ref));
  await batch.commit();

  return result;
});

export const verifyPayment = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Authentication required.');

  const { orderId, providerOrderId, providerPaymentId, signature } = request.data as {
    orderId: string;
    providerOrderId: string;
    providerPaymentId: string;
    signature: string;
  };

  const secret = process.env.RAZORPAY_KEY_SECRET ?? '';
  if (!secret) {
    throw new HttpsError('failed-precondition', 'Payment gateway secret not configured.');
  }
  if (!verifyRazorpaySignature(providerOrderId, providerPaymentId, signature, secret)) {
    throw new HttpsError('permission-denied', 'Invalid payment signature.');
  }

  await db.runTransaction(async (tx) => {
    const orderRef = db.collection('orders').doc(orderId);
    const payRef = db.collection('payments').doc(orderId);
    const orderSnap = await tx.get(orderRef);
    if (!orderSnap.exists || orderSnap.data()?.userId !== uid) {
      throw new HttpsError('not-found', 'Order not found.');
    }
    if (orderSnap.data()?.paymentStatus === 'Paid') {
      return; // Idempotent guard against duplicate callbacks
    }
    const now = admin.firestore.FieldValue.serverTimestamp();
    tx.update(orderRef, { paymentStatus: 'Paid', status: 'Confirmed', trackingStep: 1, updatedAt: now });
    tx.update(payRef, { status: 'Paid', providerOrderId, providerPaymentId, updatedAt: now });
  });

  return { verified: true };
});

export const razorpayWebhook = onRequest(async (req, res) => {
  const webhookSecret = process.env.RAZORPAY_WEBHOOK_SECRET ?? '';
  const signature = req.headers['x-razorpay-signature'] as string | undefined;
  if (!webhookSecret || !signature) {
    res.status(401).send('Unauthorized');
    return;
  }
  const digest = crypto
    .createHmac('sha256', webhookSecret)
    .update(JSON.stringify(req.body))
    .digest('hex');
  if (digest !== signature) {
    res.status(403).send('Invalid signature');
    return;
  }
  const eventId = req.headers['x-razorpay-event-id'] as string | undefined;
  if (eventId) {
    const replayRef = db.collection('webhookEvents').doc(eventId);
    const replaySnap = await replayRef.get();
    if (replaySnap.exists) {
      res.status(200).send('Already processed');
      return;
    }
    await replayRef.set({ processedAt: admin.firestore.FieldValue.serverTimestamp() });
  }
  res.status(200).send('OK');
});

export const transitionOrderStatus = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Authentication required.');

  const { orderId, targetStatus, reason } = request.data as {
    orderId: string;
    targetStatus: string;
    reason?: string;
  };

  await db.runTransaction(async (tx) => {
    const orderRef = db.collection('orders').doc(orderId);
    const orderSnap = await tx.get(orderRef);
    if (!orderSnap.exists) throw new HttpsError('not-found', 'Order not found.');
    const order = orderSnap.data()!;

    const isOwner = order.userId === uid;
    if (!isOwner) {
      await requireRole(uid, ['owner', 'admin', 'staff']);
    } else if (!['Cancelled', 'Return Requested'].includes(targetStatus)) {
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

    // Restore stock on eligible cancellation or approved return
    if (targetStatus === 'Cancelled' || targetStatus === 'Returned') {
      const items = (order.items as Array<{ productId: string; quantity: number }>) ?? [];
      for (const item of items) {
        const pRef = db.collection('products').doc(item.productId);
        const pSnap = await tx.get(pRef);
        if (pSnap.exists) {
          const newStock = ((pSnap.data()?.stockQty as number) ?? 0) + item.quantity;
          tx.update(pRef, { stockQty: newStock, inStock: newStock > 0 });
        }
      }
    }

    tx.update(orderRef, {
      status: targetStatus,
      reason: reason ?? '',
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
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

  await db.runTransaction(async (tx) => {
    const pRef = db.collection('products').doc(productId);
    const pSnap = await tx.get(pRef);
    if (!pSnap.exists) throw new HttpsError('not-found', 'Product not found.');
    const current = (pSnap.data()?.stockQty as number) ?? 0;
    const next = current + delta;
    if (next < 0) throw new HttpsError('failed-precondition', 'Stock cannot become negative.');
    tx.update(pRef, { stockQty: next, inStock: next > 0 });
    tx.set(db.collection('stockMovements').doc(), {
      productId,
      delta,
      previousStock: current,
      newStock: next,
      reason,
      actorUid: uid,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  });

  return { ok: true };
});

