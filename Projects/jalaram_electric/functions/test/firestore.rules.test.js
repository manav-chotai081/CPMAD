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
  assert.match(content, /request\.resource\.data\.paymentMethod == 'Cash on Delivery'/);
  assert.match(content, /match \/payments\/\{paymentId\}/);
  assert.match(content, /match \/refunds\/\{refundId\}/);
  assert.match(content, /match \/auditLogs\/\{logId\}/);
  assert.match(content, /request\.resource\.data\.userId == resource\.data\.userId/);
  assert.match(content, /affectedKeys\(\)\.hasOnly\(\['comment', 'date', 'updatedAt'\]\)/);
});

if (rulesUnitTesting && process.env.FIRESTORE_EMULATOR_HOST) {
  const { initializeTestEnvironment, assertFails, assertSucceeds } = rulesUnitTesting;
  const { doc, getDoc, setDoc, updateDoc } = require('firebase/firestore');

  test('Emulator rules: enforces least-privilege customer, staff, admin, and COD security', async () => {
    const rules = fs.readFileSync(path.join(__dirname, '..', '..', 'firestore.rules'), 'utf8');
    const testEnv = await initializeTestEnvironment({
      projectId: 'jalaram-electric-test',
      firestore: { rules },
    });

    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      const adminDb = ctx.firestore();
      await setDoc(doc(adminDb, 'roles', 'ownerUid'), { role: 'owner' });
      await setDoc(doc(adminDb, 'roles', 'staffUid'), { role: 'staff' });
      await setDoc(doc(adminDb, 'orders', 'ord1'), {
        userId: 'userA',
        total: 1000,
        paymentMethod: 'Cash on Delivery',
        paymentStatus: 'Pending',
        status: 'Placed',
      });
      await setDoc(doc(adminDb, 'payments', 'ord1'), {
        userId: 'userA',
        amount: 1000,
        status: 'Pending',
      });
    });

    const guestDb = testEnv.unauthenticatedContext().firestore();
    await assertFails(getDoc(doc(guestDb, 'users', 'userA')));
    await assertFails(getDoc(doc(guestDb, 'orders', 'ord1')));
    await assertSucceeds(getDoc(doc(guestDb, 'products', 'wire_90m')));

    const userADb = testEnv.authenticatedContext('userA').firestore();
    await assertSucceeds(setDoc(doc(userADb, 'users', 'userA', 'cart', 'wire_90m'), { qty: 1 }));
    await assertFails(getDoc(doc(userADb, 'users', 'userB', 'cart', 'wire_90m')));
    await assertFails(setDoc(doc(userADb, 'roles', 'userA'), { role: 'owner' }));
    await assertFails(setDoc(doc(userADb, 'orders', 'ord2'), { userId: 'userA', total: 0, paymentStatus: 'Paid' }));
    await assertFails(updateDoc(doc(userADb, 'orders', 'ord1'), { paymentStatus: 'Paid' }));
    await assertFails(setDoc(doc(userADb, 'payments', 'ord1'), { status: 'Paid' }));
    await assertFails(setDoc(doc(userADb, 'auditLogs', 'log1'), { action: 'FAKE' }));
    await assertSucceeds(getDoc(doc(userADb, 'orders', 'ord1')));

    const staffDb = testEnv.authenticatedContext('staffUid').firestore();
    await assertSucceeds(getDoc(doc(staffDb, 'orders', 'ord1')));
    await assertFails(setDoc(doc(staffDb, 'products', 'p1'), { title: 'Test' }));

    const ownerDb = testEnv.authenticatedContext('ownerUid').firestore();
    await assertSucceeds(setDoc(doc(ownerDb, 'products', 'p1'), { title: 'Test' }));
    await assertFails(setDoc(doc(ownerDb, 'roles', 'userA'), { role: 'admin' }));

    await testEnv.cleanup();
  });
}
