import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab15_16_api/models/producto.dart';
import 'package:lab15_16_api/screens/productos_screen.dart';
import 'package:lab15_16_api/services/api_service.dart';

const producto = Producto(
  id: 7,
  nombre: 'Lápiz',
  descripcion: 'Descripción',
  precio: 8.5,
  stock: 4,
);

void main() {
  testWidgets('Reintentar repinta el listado cuando la API se recupera', (
    tester,
  ) async {
    var peticiones = 0;
    final api = ApiService(
      baseUrl: 'https://inventario.example/api',
      client: MockClient((_) async {
        if (++peticiones == 1) throw http.ClientException('Offline');
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'data': [
                {'id': 7, ...producto.toJson()},
              ],
            }),
          ),
          200,
        );
      }),
    );
    addTearDown(api.close);
    await tester.pumpWidget(MaterialApp(home: ProductosScreen(api: api)));
    await tester.pumpAndSettle();

    final reintentar = find.text('Reintentar');
    expect(reintentar, findsOneWidget);
    await tester.ensureVisible(reintentar);
    await tester.tap(reintentar);
    await tester.pumpAndSettle();

    expect(peticiones, 2);
    expect(tester.takeException(), isNull);
    expect(find.text('Lápiz'), findsOneWidget);
    expect(reintentar, findsNothing);
  });

  test('Envía cada operación REST y decodifica productos en UTF-8', () async {
    final respuesta = {'id': 7, ...producto.toJson()};
    final solicitudes = <String>[];
    final api = ApiService(
      baseUrl: 'https://inventario.example/api/',
      client: MockClient((peticion) async {
        solicitudes.add('${peticion.method} ${peticion.url.path}');
        if (peticion.method == 'POST' || peticion.method == 'PUT') {
          expect(jsonDecode(peticion.body), producto.toJson());
        }
        final Object datos = switch (peticion.method) {
          'DELETE' => {'id': 7},
          'GET' when peticion.url.path.endsWith('/productos') => [respuesta],
          _ => respuesta,
        };
        return http.Response.bytes(
          utf8.encode(jsonEncode({'data': datos})),
          peticion.method == 'POST' ? 201 : 200,
        );
      }),
    );
    addTearDown(api.close);

    expect((await api.obtenerProductos()).single.nombre, 'Lápiz');
    expect((await api.obtenerProductoPorId(7)).id, 7);
    expect((await api.insertarProducto(producto)).id, 7);
    expect((await api.actualizarProducto(producto)).stock, 4);
    await api.eliminarProducto(7);
    expect(solicitudes, [
      'GET /api/productos',
      'GET /api/productos/7',
      'POST /api/productos',
      'PUT /api/productos/7',
      'DELETE /api/productos/7',
    ]);
  });

  test('Distingue una respuesta inválida de un fallo de conexión', () async {
    final invalida = ApiService(
      baseUrl: 'https://inventario.example/api',
      client: MockClient((_) async => http.Response('{"data":[{}]}', 200)),
    );
    final desconectada = ApiService(
      baseUrl: 'https://inventario.example/api',
      client: MockClient((_) async => throw http.ClientException('Offline')),
    );
    addTearDown(invalida.close);
    addTearDown(desconectada.close);
    await expectLater(
      invalida.obtenerProductos(),
      throwsA(
        isA<ApiException>().having(
          (e) => e.mensaje,
          'mensaje',
          contains('incorrecta'),
        ),
      ),
    );
    await expectLater(
      desconectada.obtenerProductos(),
      throwsA(
        isA<ApiException>().having(
          (e) => e.mensaje,
          'mensaje',
          contains('conectar'),
        ),
      ),
    );
  });

  test('Muestra el mensaje de validación del servidor', () async {
    final api = ApiService(
      baseUrl: 'https://inventario.example/api',
      client: MockClient(
        (_) async => http.Response('{"error":"Precio incorrecto."}', 400),
      ),
    );
    addTearDown(api.close);
    await expectLater(
      api.insertarProducto(producto),
      throwsA(
        isA<ApiException>().having(
          (e) => e.mensaje,
          'mensaje',
          'Precio incorrecto.',
        ),
      ),
    );
  });
}
