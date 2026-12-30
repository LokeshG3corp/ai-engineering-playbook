'use strict';
const test = require('node:test');
const assert = require('node:assert');
const { getOrder, createOrder } = require('../src/orders');

test('getOrder returns an existing order', () => {
  assert.strictEqual(getOrder('1').customerId, 'alice');
});

test('createOrder assigns the customer', () => {
  const o = createOrder('carol', 99);
  assert.strictEqual(o.customerId, 'carol');
  assert.strictEqual(o.status, 'placed');
});
