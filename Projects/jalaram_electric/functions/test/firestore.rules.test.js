const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { test } = require('node:test');

let rulesUnitTesting;
try {
  rulesUnitTesting = require('@firebase/rules-unit-testing');
} catch {
  rulesUnitTesting = null;
}

test('firestore.rules file exists and enforces auth & role boundaries', () => {
  const rulesPath = path.join(__dirname, '..', '..', 'firestore.rules');
  const content = fs.readFileSync(rulesPath, 'utf8');
  assert.match(content, /match \/roles\/\{uid\}/);
  assert.match(content, /allow write: if false;/);
  assert.match(content, /match \/orders\/\{orderId\}/);
  assert.match(content, /allow create: if false;/);
  assert.match(content, /match \/auditLogs\/\{logId\}/);
});

if (rulesUnitTesting && process.env.FIRESTORE_EMULATOR_HOST) {
  const { initializeTestEnvironment, assertFails, assertSucceeds } = rulesUnitTesting;
  const { doc, getDoc, setDoc } = require('firebase/firestore');

  test('Emulator rules: blocks unauthenticated & cross-user private reads/writes', async () => {
    const rules = fs.readFileSync(path.join(__dirname, '..', '..', 'firestore.rules'), 'utf8');
    const testEnv = await initializeTestEnvironment({
      projectId: 'jalaram-electric-test',
      firestore: { rules },
    });

    const guestDb = testEnv.unauthenticatedContext().firestore();
    await assertFails(getDoc(doc(guestDb, 'users', 'userA')));
    await assertSucceeds(getDoc(doc(guestDb, 'products', 'wire_90m')));

    const userADb = testEnv.authenticatedContext('userA').firestore();
    await assertSucceeds(setDoc(doc(userADb, 'users', 'userA', 'cart', 'wire_90m'), { qty: 1 }));
    await assertFails(getDoc(doc(userADb, 'users', 'userB', 'cart', 'wire_90m')));
    await assertFails(setDoc(doc(userADb, 'roles', 'userA'), { role: 'owner' }));
    await assertFails(setDoc(doc(userADb, 'orders', 'ord1'), { total: 0, paymentStatus: 'Paid' }));

    await testEnv.cleanup();
  });
}

