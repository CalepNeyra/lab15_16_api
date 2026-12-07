const { Router } = require('express');
const { validarProducto, maxStock } = require('./producto');

function productosRouter(Producto) {
  const router = Router();

  router.param('id', async (req, res, next, valor) => {
    const id = Number(valor);
    if (!/^[1-9]\d*$/.test(valor) || !Number.isInteger(id) || id > maxStock) {
      return res.status(400).json({ error: 'El identificador de producto no es válido.' });
    }
    req.producto = await Producto.findByPk(id);
    if (!req.producto) {
      return res.status(404).json({ error: 'El producto ya no está disponible.' });
    }
    return next();
  });

  router.get('/', async (_req, res) => {
    const productos = await Producto.findAll({ order: [['nombre', 'ASC'], ['id', 'ASC']] });
    res.json({ data: productos });
  });

  router.get('/:id', (req, res) => res.json({ data: req.producto }));

  router.post('/', async (req, res) => {
    const { datos, error } = validarProducto(req.body);
    if (error) return res.status(400).json({ error });
    const producto = await Producto.create(datos);
    return res.location(`/api/productos/${producto.id}`).status(201).json({ data: producto });
  });

  router.put('/:id', async (req, res) => {
    const { datos, error } = validarProducto(req.body);
    if (error) return res.status(400).json({ error });
    const [actualizados] = await Producto.update(datos, { where: { id: req.producto.id } });
    if (actualizados === 0) {
      // MySQL devuelve cero tanto si no cambió ningún valor como si se eliminó la fila.
      const existente = await Producto.findByPk(req.producto.id);
      if (!existente) {
        return res.status(404).json({ error: 'El producto ya no está disponible.' });
      }
      return res.json({ data: existente });
    }
    return res.json({ data: { id: req.producto.id, ...datos } });
  });

  router.delete('/:id', async (req, res) => {
    const eliminados = await Producto.destroy({ where: { id: req.producto.id } });
    if (!eliminados) return res.status(404).json({ error: 'El producto ya no está disponible.' });
    return res.json({ data: { id: req.producto.id } });
  });

  return router;
}

module.exports = { productosRouter };
