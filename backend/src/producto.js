const { DataTypes } = require('sequelize');

const maxNombre = 255;
const maxDescripcion = 5000;
const maxStock = 2147483647;

function defineProducto(db) {
  return db.define('Producto', {
    id: { type: DataTypes.INTEGER, primaryKey: true, autoIncrement: true },
    nombre: { type: DataTypes.STRING(maxNombre), allowNull: false },
    descripcion: { type: DataTypes.TEXT, allowNull: false },
    precio: { type: DataTypes.DOUBLE, allowNull: false },
    stock: { type: DataTypes.INTEGER, allowNull: false },
  }, { tableName: 'productos', timestamps: false });
}

function validarProducto(body) {
  const nombre = typeof body?.nombre === 'string' ? body.nombre.trim() : '';
  const descripcion = typeof body?.descripcion === 'string' ? body.descripcion.trim() : '';
  const { precio, stock } = body || {};

  if (!nombre || nombre.length > maxNombre) {
    return { error: 'Ingresa un nombre de 1 a 255 caracteres.' };
  }
  if (!descripcion || descripcion.length > maxDescripcion) {
    return { error: 'Ingresa una descripción de 1 a 5000 caracteres.' };
  }
  if (!Number.isFinite(precio) || precio <= 0) {
    return { error: 'Ingresa un precio numérico mayor que cero.' };
  }
  if (!Number.isInteger(stock) || stock < 0 || stock > maxStock) {
    return { error: 'Ingresa un stock entero entre 0 y 2147483647.' };
  }

  return { datos: { nombre, descripcion, precio, stock } };
}

module.exports = { defineProducto, validarProducto, maxStock };
