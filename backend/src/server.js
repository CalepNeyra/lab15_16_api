require('dotenv').config({ quiet: true });
const { createApp } = require('./app');
const { createDatabase } = require('./database');
const { defineProducto } = require('./producto');

async function start() {
  const db = createDatabase();
  try {
    const Producto = defineProducto(db);
    await db.authenticate();
    await Producto.sync();
    const host = process.env.HOST || '127.0.0.1';
    const port = Number(process.env.PORT || 3000);
    const app = createApp({ db, Producto, origin: process.env.CORS_ORIGIN || '*' });
    const server = await new Promise((resolve, reject) => {
      const listener = app.listen(port, host, () => resolve(listener));
      listener.once('error', reject);
    });
    console.log(`API en http://${host}:${port}/api`);
    for (const signal of ['SIGINT', 'SIGTERM']) {
      process.once(signal, () => server.close(() => db.close()));
    }
  } catch (error) {
    await db.close();
    throw error;
  }
}

start().catch((error) => {
  console.error('No se pudo iniciar la API. Revisa MySQL y las variables de backend/.env.');
  console.error(error.original?.code || error.code || error.message);
  process.exitCode = 1;
});
