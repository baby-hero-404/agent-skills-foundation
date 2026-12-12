const { createServer } = require('node:http')

const port = Number(process.env.PORT || 3000)
createServer((_request, response) => response.end('OK')).listen(port, '127.0.0.1')
