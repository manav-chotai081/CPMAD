const assert = require('node:assert/strict');
const crypto = require('node:crypto');
const { test } = require('node:test');

function verifyRazorpaySignature(orderId, paymentId, signature, secret) {
  if (!orderId || !paymentId || !signature || !secret) return false;
  const expected = crypto
    .createHmac('sha256', secret)
    .update(`${orderId}|${paymentId}`)
    .digest('hex');
  const a = Buffer.from(expected, 'utf8');
  const b = Buffer.from(signature, 'utf8');
  return a.length === b.length && crypto.timingSafeEqual(a, b);
}

test('HMAC-SHA256 payment signature verification accepts valid & rejects forged signatures', () => {
  const secret = 'test_sandbox_secret_123';
  const orderId = 'order_test_001';
  const paymentId = 'pay_test_001';
  const validSig = crypto.createHmac('sha256', secret).update(`${orderId}|${paymentId}`).digest('hex');

  assert.equal(verifyRazorpaySignature(orderId, paymentId, validSig, secret), true);
  assert.equal(verifyRazorpaySignature(orderId, paymentId, 'forged_sig', secret), false);
  assert.equal(verifyRazorpaySignature(orderId, 'other_pay', validSig, secret), false);
});

