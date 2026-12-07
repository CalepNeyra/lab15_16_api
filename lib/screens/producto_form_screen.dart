import 'package:flutter/material.dart';

import '../models/producto.dart';
import '../services/api_service.dart';

class ProductoFormScreen extends StatefulWidget {
  const ProductoFormScreen({super.key, this.producto});

  final Producto? producto;

  @override
  State<ProductoFormScreen> createState() => _ProductoFormScreenState();
}

class _ProductoFormScreenState extends State<ProductoFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _descripcion;
  late final TextEditingController _precio;
  late final TextEditingController _stock;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    final producto = widget.producto;
    _nombre = TextEditingController(text: producto?.nombre);
    _descripcion = TextEditingController(text: producto?.descripcion);
    _precio = TextEditingController(text: producto?.precio.toString());
    _stock = TextEditingController(text: producto?.stock.toString());
  }

  @override
  void dispose() {
    _nombre.dispose();
    _descripcion.dispose();
    _precio.dispose();
    _stock.dispose();
    super.dispose();
  }

  String? _validarTexto(String? valor, int maximo) {
    final largo = (valor ?? '').trim().length;
    if (largo == 0) return 'Este campo es obligatorio.';
    if (largo > maximo) return 'Ingresa hasta $maximo caracteres.';
    return null;
  }

  double? _leerPrecio(String valor) =>
      double.tryParse(valor.trim().replaceAll(',', '.'));

  int? _leerStock(String valor) {
    final texto = valor.trim();
    return RegExp(r'^\d+$').hasMatch(texto) ? int.tryParse(texto) : null;
  }

  void _error(String mensaje) {
    final colores = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: colores.error, content: Text(mensaje)),
    );
  }

  Future<void> _guardar() async {
    if (_guardando || !_form.currentState!.validate()) return;
    final producto = Producto(
      id: widget.producto?.id,
      nombre: _nombre.text.trim(),
      descripcion: _descripcion.text.trim(),
      precio: _leerPrecio(_precio.text)!,
      stock: _leerStock(_stock.text)!,
    );
    FocusScope.of(context).unfocus();
    setState(() => _guardando = true);
    try {
      final api = ApiService.instancia;
      if (producto.id == null) {
        await api.insertarProducto(producto);
      } else {
        await api.actualizarProducto(producto);
      }
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (mounted) _error(error.mensaje);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final colores = tema.colorScheme;
    final editando = widget.producto != null;

    return PopScope(
      canPop: !_guardando,
      child: Scaffold(
        appBar: AppBar(
          title: Text(editando ? 'Editar producto' : 'Nuevo producto'),
          leading: Navigator.canPop(context)
              ? IconButton(
                  tooltip: 'Volver',
                  onPressed: _guardando
                      ? null
                      : () => Navigator.maybePop(context),
                  icon: const Icon(Icons.arrow_back),
                )
              : null,
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: Card.outlined(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Form(
                      key: _form,
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color: colores.primaryContainer,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  editando
                                      ? Icons.edit_note
                                      : Icons.inventory_2_outlined,
                                  color: colores.onPrimaryContainer,
                                  size: 22,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Datos del producto',
                                    style: tema.textTheme.titleSmall?.copyWith(
                                      color: colores.onPrimaryContainer,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          TextFormField(
                            controller: _nombre,
                            enabled: !_guardando,
                            textCapitalization: TextCapitalization.sentences,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Nombre',
                              prefixIcon: Icon(Icons.inventory_2_outlined),
                            ),
                            validator: (valor) => _validarTexto(valor, 255),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _descripcion,
                            enabled: !_guardando,
                            minLines: 2,
                            maxLines: 4,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              labelText: 'Descripción',
                              alignLabelWithHint: true,
                              prefixIcon: Icon(Icons.notes),
                            ),
                            validator: (valor) => _validarTexto(valor, 5000),
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _precio,
                            enabled: !_guardando,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Precio en soles',
                              prefixText: 'S/ ',
                              prefixIcon: Icon(Icons.payments_outlined),
                            ),
                            validator: (valor) {
                              final precio = _leerPrecio(valor ?? '');
                              if (precio == null ||
                                  !precio.isFinite ||
                                  precio <= 0) {
                                return 'Ingresa un precio mayor que cero.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _stock,
                            enabled: !_guardando,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            decoration: const InputDecoration(
                              labelText: 'Cantidad en stock',
                              prefixIcon: Icon(Icons.layers_outlined),
                            ),
                            validator: (valor) {
                              final stock = _leerStock(valor ?? '');
                              if (stock == null) {
                                return 'Ingresa un número entero no negativo.';
                              }
                              if (stock > 2147483647) {
                                return 'El stock supera el máximo permitido.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),
                          Divider(color: colores.outlineVariant, height: 1),
                          const SizedBox(height: 12),
                          OverflowBar(
                            alignment: MainAxisAlignment.end,
                            spacing: 12,
                            overflowSpacing: 8,
                            children: [
                              TextButton(
                                onPressed: _guardando
                                    ? null
                                    : () => Navigator.maybePop(context, false),
                                child: const Text('Cancelar'),
                              ),
                              FilledButton.icon(
                                onPressed: _guardando ? null : _guardar,
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(0, 46),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                icon: const Icon(Icons.save_outlined),
                                label: Text(
                                  _guardando
                                      ? 'Guardando…'
                                      : 'Guardar producto',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
