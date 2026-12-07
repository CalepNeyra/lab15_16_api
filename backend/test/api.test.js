require('dotenv').config({ quiet: true });
const assert = require('node:assert/strict');
const { randomUUID } = require('node:crypto');
const { test } = require('node:test');
const { createApp } = require('../src/app');
const { createDatabase } = require('../src/database');
const { defineProducto } = require('../src/producto');

test('CRUD sobre MySQL y contrato HTTP', async (t) => {
  const db = createDatabase();
  const Producto = defineProducto(db);
  let server;
  const nombre = `Prueba ${randomUUID()}`;
  const datos = { nombre, descripcion: 'Producto temporal', precio: 12.5, stock: 4 };

  try {
    await Producto.sync();
    const app = createApp({ db, Producto });
    server = await new Promise((resolve) => {
      const listener = app.listen(0, '127.0.0.1', () => resolve(listener));
    });
    const base = `http://127.0.0.1:${server.address().port}/api`;
    const request = async (ruta, estado, metodo = 'GET', body) => {
      const response = await fetch(base + ruta, {
        method: metodo,
        headers: { 'Content-Type': 'application/json' },
        body: body === undefined ? undefined : JSON.stringify(body),
      });
      const json = await response.json();
      assert.equal(response.status, estado, JSON.stringify(json));
      assert.deepEqual(Object.keys(json), estado >= 400 ? ['error'] : ['data']);
      return json.data;
    };

    await t.test('la API responde y comprueba MySQL', async () => {
      assert.deepEqual(await request('/health', 200), { status: 'ok', database: 'mysql' });
    });

    let id;
    await t.test('registra, lista y obtiene un producto', async () => {
      const creado = await request('/productos', 201, 'POST', datos);
      id = creado.id;
      assert.deepEqual(creado, { id, ...datos });
      assert.ok((await request('/productos', 200)).some((p) => p.id === id));
      assert.deepEqual(await request(`/productos/${id}`, 200), creado);
    });

    await t.test('actualiza, incluidas solicitudes PUT repetidas', async () => {
      const actualizados = { ...datos, precio: 19.75, stock: 0 };
      assert.deepEqual(await request(`/productos/${id}`, 200, 'PUT', actualizados), { id, ...actualizados });
      await request(`/productos/${id}`, 200, 'PUT', actualizados);
      assert.deepEqual(await request(`/productos/${id}`, 200), { id, ...actualizados });
    });

    await t.test('rechaza datos inválidos y JSON mal formado', async () => {
      for (const invalido of [
        { precio: -1 }, { precio: '12' }, { stock: -1 }, { stock: 1.5 },
        { stock: 2147483648 }, { nombre: '  ' }, { descripcion: null },
      ]) {
        await request('/productos', 400, 'POST', { ...datos, ...invalido });
      }
      await request(`/productos/${id}`, 400, 'PUT', { ...datos, stock: -1 });
      await request('/productos/abc', 400);
      const response = await fetch(base + '/productos', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: '{',
      });
      assert.equal(response.status, 400);
      assert.equal(typeof (await response.json()).error, 'string');
    });

    await t.test('elimina y devuelve 404 para recursos ausentes', async () => {
      assert.deepEqual(await request(`/productos/${id}`, 200, 'DELETE'), { id });
      await request(`/productos/${id}`, 404);
      await request(`/productos/${id}`, 404, 'DELETE');
      await request('/no-existe', 404);
      assert.ok(!(await request('/productos', 200)).some((p) => p.id === id));
    });
  } finally {
    if (server) {
      await new Promise((resolve, reject) => server.close((error) => error ? reject(error) : resolve()));
      await Producto.destroy({ where: { nombre } });
    }
    await db.close();
  }
});
