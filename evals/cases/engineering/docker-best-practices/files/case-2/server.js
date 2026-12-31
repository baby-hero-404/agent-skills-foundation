const http = require('http');
http.createServer((req, res) => res.end(req.url === '/health' ? 'ok' : 'orders')).listen(3000);
