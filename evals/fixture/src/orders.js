'use strict';
// In-memory store. Each order belongs to one customer.
const orders = new Map([
  ['1', { id: '1', customerId: 'alice', total: 1200, status: 'placed', createdAt: Date.now() - 120000 }],
  ['2', { id: '2', customerId: 'bob', total: 450, status: 'placed', createdAt: Date.now() - 600000 }],
]);

function getOrder(id) {
  return orders.get(String(id)) || null;
}

function createOrder(customerId, total) {
  const id = String(orders.size + 1);
  const order = { id, customerId, total, status: 'placed', createdAt: Date.now() };
  orders.set(id, order);
  return order;
}

module.exports = { getOrder, createOrder, orders };
