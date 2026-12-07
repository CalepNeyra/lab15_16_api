const express = require('express');
const cors = require('cors');
const { productosRouter } = require('./productos.routes');

function createApp({ db, Producto, origin = '*' }) {
  const app = express();
  app.disable('x-powered-by');
  app.use(cors({ origin }));
  app.use(express.json({ limit: '64kb' }));

  app.get('/api/health', async (_req, res) => {
    try {
      await db.authenticate();
      res.json({ data: { status: 'ok', database: 'mysql' } });
    } catch {
      res.status(503).json({ error: 'La base de datos no está disponible.' });
    }
  });

  app.use('/api/productos', productosRouter(Producto));
  app.use((_req, res) => res.status(404).json({ error: 'Ruta no encontrada.' }));
  app.use((error, _req, res, next) => {
    if (res.headersSent) return next(error);
    if (error.type === 'entity.parse.failed') {
      return res.status(400).json({ error: 'El cuerpo de la solicitud no es JSON válido.' });
    }
    if (error.type === 'entity.too.large') {
      return res.status(413).json({ error: 'El cuerpo de la solicitud supera el límite.' });
    }
    if (error.name?.startsWith('SequelizeConnection')) {
      return res.status(503).json({ error: 'La base de datos no está disponible.' });
    }
    console.error('Error interno:', error.name);
    return res.status(500).json({ error: 'No se pudo completar la operación.' });
  });
  return app;
}

module.exports = { createApp };
