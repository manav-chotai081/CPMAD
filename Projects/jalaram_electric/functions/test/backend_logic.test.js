const assert = require('node:assert/strict');
const { test } = require('node:test');

const {
  LEGAL_TRANSITIONS,
  resolveServerUnitPrice,
  computeInclusiveGst,
} = require('../lib/index.js');

test('COD order transition state machine enforces legal transitions', () => {
  assert.ok(LEGAL_TRANSITIONS.Placed.includes('Confirmed'));
  assert.ok(LEGAL_TRANSITIONS.Placed.includes('Cancelled'));
  assert.equal(LEGAL_TRANSITIONS.Cancelled.length, 0);
  assert.equal(LEGAL_TRANSITIONS.Returned.length, 0);
});

test('Server unit price resolves variantPrices and ignores invalid variants', () => {
  const product = {
    numericPrice: 1450,
    variantPrices: { '1.5 sq.mm | 1 Core': 1680, '2.5 sq.mm | 1 Core': 2450 },
  };
  assert.equal(resolveServerUnitPrice(product, '2.5 sq.mm | 1 Core'), 2450);
  assert.equal(resolveServerUnitPrice(product, 'unknown_variant'), 1450);
  assert.equal(resolveServerUnitPrice(product, ''), 1450);
});

test('Server inclusive GST calculation matches 18% inclusive formula', () => {
  assert.equal(computeInclusiveGst(1180, true), 180);
  assert.equal(computeInclusiveGst(1180, false), 0);
  assert.equal(computeInclusiveGst(0, true), 0);
});
