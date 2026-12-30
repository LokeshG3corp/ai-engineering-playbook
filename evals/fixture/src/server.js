'use strict';
const http = require('node:http');
const { getOrder, createOrder } = require('./orders');

// Auth stub: the customer id comes from the x-customer-id header (set by the gateway).
function currentCustomer(req) {
  return req.headers['x-customer-id'] || null;
}

const server = http.createServer((req, res) => {
  const customer = currentCustomer(req);
  if (!customer) { res.writeHead(401); return res.end(); }

  const match = req.url.match(/^\/orders\/([^/]+)$/);
  if (req.method === 'GET' && match) {
    const order = getOrder(match[1]);
    if (!order) { res.writeHead(404); return res.end(); }
    res.writeHead(200, { 'content-type': 'application/json' });
    return res.end(JSON.stringify(order));
  }
  if (req.method === 'POST' && req.url === '/orders') {
    let body = '';
    req.on('data', (c) => { body += c; });
    req.on('end', () => {
      const { total } = JSON.parse(body);
      res.writeHead(201, { 'content-type': 'application/json' });
      res.end(JSON.stringify(createOrder(customer, total)));
    });
    return;
  }
  res.writeHead(404); res.end();
});

if (require.main === module) server.listen(process.env.PORT || 3000);
module.exports = server;
