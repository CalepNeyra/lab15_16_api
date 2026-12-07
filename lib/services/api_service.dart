import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/producto.dart';

class ApiException implements Exception {
  const ApiException(this.mensaje);
  final String mensaje;
}

class ApiService {
  ApiService({this._client, String? baseUrl})
    : _baseUrl = baseUrl ?? _urlConfigurada;

  static const _urlConfigurada = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: kDebugMode ? 'http://10.0.2.2:3000/api' : '',
  );
  static final instancia = ApiService();
  static const _timeout = Duration(seconds: 8);
  final http.Client? _client;
  final String _baseUrl;

  Uri _uri(String recurso) {
    final base = Uri.tryParse(_baseUrl);
    if (base == null ||
        base.host.isEmpty ||
        base.userInfo.isNotEmpty ||
        base.hasQuery ||
        base.hasFragment ||
        (base.scheme != 'https' && !(kDebugMode && base.scheme == 'http'))) {
      throw const ApiException(
        'Configura API_BASE_URL. La versión publicada requiere HTTPS.',
      );
    }
    final segmentos = base.pathSegments.where(
      (segmento) => segmento.isNotEmpty,
    );
    return base.replace(pathSegments: [...segmentos, ...recurso.split('/')]);
  }

  Future<T> _solicitar<T>(
    String metodo,
    String recurso,
    int estado,
    T Function(Object?) convertir, {
    Producto? producto,
  }) async {
    final req = http.Request(metodo, _uri(recurso));
    req.headers['Accept'] = 'application/json';
    if (producto != null) {
      req.headers['Content-Type'] = 'application/json; charset=utf-8';
      req.body = jsonEncode(producto.toJson());
    }

    final client = _client ?? http.Client();
    try {
      final respuesta = await client
          .send(req)
          .then(http.Response.fromStream)
          .timeout(_timeout);
      if (respuesta.statusCode != estado) {
        try {
          final cuerpo = jsonDecode(utf8.decode(respuesta.bodyBytes));
          if (cuerpo is Map<String, dynamic> && cuerpo['error'] is String) {
            throw ApiException(cuerpo['error'] as String);
          }
        } on FormatException {
          // Un proxy puede devolver HTML en lugar del JSON de la API.
        }
        throw ApiException(
          'La API respondió con el código HTTP ${respuesta.statusCode}.',
        );
      }
      final cuerpo = jsonDecode(utf8.decode(respuesta.bodyBytes));
      if (cuerpo is! Map<String, dynamic> || !cuerpo.containsKey('data')) {
        throw const FormatException();
      }
      return convertir(cuerpo['data']);
    } on TimeoutException {
      throw const ApiException(
        'La API tardó demasiado en responder. Verifica la operación antes de reintentar.',
      );
    } on http.ClientException {
      throw const ApiException(
        'No se pudo conectar con la API. Verifica que el servidor esté activo.',
      );
    } on FormatException {
      throw const ApiException('La API devolvió una respuesta incorrecta.');
    } finally {
      // Cada intento abre su propia conexión y cierra sus recursos.
      if (_client == null) client.close();
    }
  }

  Producto _leerProducto(Object? datos) {
    if (datos is! Map<String, dynamic>) throw const FormatException();
    return Producto.fromJson(datos);
  }

  Future<List<Producto>> obtenerProductos() =>
      _solicitar('GET', 'productos', 200, (datos) {
        if (datos is! List) throw const FormatException();
        return datos.map(_leerProducto).toList();
      });

  Future<Producto> obtenerProductoPorId(int id) =>
      _solicitar('GET', 'productos/$id', 200, _leerProducto);

  Future<Producto> insertarProducto(Producto producto) =>
      _solicitar('POST', 'productos', 201, _leerProducto, producto: producto);

  Future<Producto> actualizarProducto(Producto producto) => _solicitar(
    'PUT',
    'productos/${producto.id!}',
    200,
    _leerProducto,
    producto: producto,
  );

  Future<void> eliminarProducto(int id) =>
      _solicitar('DELETE', 'productos/$id', 200, (datos) {
        if (datos is! Map<String, dynamic> || datos['id'] != id) {
          throw const FormatException();
        }
      });

  void close() => _client?.close();
}
