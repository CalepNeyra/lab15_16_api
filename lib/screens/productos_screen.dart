import 'package:flutter/material.dart';

import '../models/producto.dart';
import '../services/api_service.dart';
import '../widgets/resumen_inventario.dart';
import 'producto_form_screen.dart';

class ProductosScreen extends StatefulWidget {
  const ProductosScreen({super.key, this.api});

  final ApiService? api;

  @override
  State<ProductosScreen> createState() => _ProductosScreenState();
}

class _ProductosScreenState extends State<ProductosScreen> {
  late final _api = widget.api ?? ApiService.instancia;
  final _busqueda = TextEditingController();
  late Future<List<Producto>> _inventario;
  bool _eliminando = false;

  @override
  void initState() {
    super.initState();
    _inventario = _api.obtenerProductos();
  }

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  void _recargar() {
    setState(() {
      _inventario = _api.obtenerProductos();
    });
  }

  void _limpiarBusqueda() {
    _busqueda.clear();
    setState(() {});
  }

  void _avisar(String mensaje, {bool error = false}) {
    final colores = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: error ? colores.error : colores.primary,
          content: Row(
            children: [
              Icon(
                error ? Icons.error_outline : Icons.check_circle_outline,
                color: Colors.white,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(mensaje)),
            ],
          ),
        ),
      );
  }

  Future<void> _abrirFormulario([Producto? producto]) async {
    FocusScope.of(context).unfocus();
    final guardado = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ProductoFormScreen(producto: producto)),
    );
    if (!mounted || guardado != true) return;

    if (producto == null) _busqueda.clear();
    _recargar();
    _avisar(
      producto == null ? 'Producto registrado.' : 'Producto actualizado.',
    );
  }

  Future<void> _confirmarEliminacion(Producto producto) async {
    FocusScope.of(context).unfocus();
    final confirmar = await showDialog<bool>(
      context: context,
      barrierLabel: 'Cerrar confirmación',
      builder: (context) {
        final colores = Theme.of(context).colorScheme;
        return AlertDialog(
          icon: Icon(Icons.delete_outline, color: colores.error),
          title: const Text('Eliminar producto'),
          content: Text('¿Deseas eliminar «${producto.nombre}»?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colores.error,
                foregroundColor: colores.onError,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );
    if (!mounted || confirmar != true) return;

    setState(() => _eliminando = true);
    try {
      await _api.eliminarProducto(producto.id!);
      if (!mounted) return;
      _recargar();
      _avisar('Producto eliminado.');
    } on ApiException catch (error) {
      if (mounted) _avisar(error.mensaje, error: true);
    } finally {
      if (mounted) setState(() => _eliminando = false);
    }
  }

  Widget _estado({
    required IconData icono,
    required String titulo,
    required String mensaje,
    required String accion,
    required VoidCallback onPressed,
  }) {
    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
              child: Icon(icono),
            ),
            const SizedBox(height: 12),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(mensaje, textAlign: TextAlign.center),
            TextButton(onPressed: onPressed, child: Text(accion)),
          ],
        ),
      ),
    );
  }

  Widget _tarjeta(Producto producto) {
    final tema = Theme.of(context);
    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 11, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 41,
                  height: 41,
                  decoration: BoxDecoration(
                    color: tema.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    Icons.inventory_2_outlined,
                    color: tema.colorScheme.onPrimaryContainer,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        producto.nombre,
                        style: tema.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        producto.descripcion,
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Editar ${producto.nombre}',
                  color: tema.colorScheme.primary,
                  onPressed: _eliminando
                      ? null
                      : () => _abrirFormulario(producto),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Eliminar ${producto.nombre}',
                  color: tema.colorScheme.error,
                  onPressed: _eliminando
                      ? null
                      : () => _confirmarEliminacion(producto),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Divider(height: 16, color: tema.colorScheme.outlineVariant),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  precioEnSoles(producto.precio),
                  style: tema.textTheme.titleMedium?.copyWith(
                    color: tema.colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: producto.stock == 0
                        ? const Color(0xFFFFF2D9)
                        : tema.colorScheme.primaryContainer,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: Text(
                      producto.stock == 0
                          ? 'Sin stock'
                          : 'Stock: ${producto.stock}',
                      style: tema.textTheme.labelMedium?.copyWith(
                        color: producto.stock == 0
                            ? const Color(0xFF785014)
                            : tema.colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final termino = _busqueda.text.trim().toLowerCase();
    final buscando = termino.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 106,
        titleSpacing: 20,
        flexibleSpace: const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF102F34), Color(0xFF09665A)],
            ),
          ),
          child: SizedBox.expand(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mi inventario',
              style: tema.textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Gestión de productos',
              style: TextStyle(fontSize: 14, color: Color(0xFFCEEAE3)),
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 20),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Color(0x26FFFFFF),
                borderRadius: BorderRadius.all(Radius.circular(17)),
              ),
              child: Padding(
                padding: EdgeInsets.all(13),
                child: Icon(Icons.inventory_2_outlined, size: 27),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _eliminando ? null : () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo producto'),
      ),
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Resumen',
                          style: tema.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 10),
                        FutureBuilder<List<Producto>>(
                          future: _inventario,
                          builder: (_, snapshot) =>
                              ResumenInventario(productos: snapshot.data),
                        ),
                        const SizedBox(height: 18),
                        TextField(
                          controller: _busqueda,
                          onChanged: (_) => setState(() {}),
                          onSubmitted: (_) => FocusScope.of(context).unfocus(),
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            labelText: 'Buscar por nombre',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _busqueda.text.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Limpiar búsqueda',
                                    onPressed: _limpiarBusqueda,
                                    icon: const Icon(Icons.clear),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Productos',
                          style: tema.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    0,
                    20,
                    100 + MediaQuery.viewPaddingOf(context).bottom,
                  ),
                  sliver: FutureBuilder<List<Producto>>(
                    future: _inventario,
                    builder: (_, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const SliverToBoxAdapter(
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      if (snapshot.hasError) {
                        return SliverToBoxAdapter(
                          child: _estado(
                            icono: Icons.error_outline,
                            titulo: 'No se pudieron cargar los productos.',
                            mensaje: switch (snapshot.error) {
                              ApiException(:final mensaje) => mensaje,
                              _ => 'Vuelve a intentar cargar el inventario.',
                            },
                            accion: 'Reintentar',
                            onPressed: _recargar,
                          ),
                        );
                      }
                      final todos = snapshot.requireData;
                      final productos = buscando
                          ? todos
                                .where(
                                  (p) =>
                                      p.nombre.toLowerCase().contains(termino),
                                )
                                .toList()
                          : todos;
                      if (productos.isEmpty) {
                        return SliverToBoxAdapter(
                          child: _estado(
                            icono: buscando
                                ? Icons.search_off
                                : Icons.inventory_2_outlined,
                            titulo: buscando
                                ? 'No se encontraron productos.'
                                : 'Aún no hay productos registrados.',
                            mensaje: buscando ? 'Prueba con otro nombre.' : 'Registra un producto para empezar tu inventario.',
                            accion: buscando
                                ? 'Limpiar búsqueda'
                                : 'Registrar producto',
                            onPressed: buscando
                                ? _limpiarBusqueda
                                : () => _abrirFormulario(),
                          ),
                        );
                      }
                      return SliverList.separated(
                        itemCount: productos.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, indice) => _tarjeta(productos[indice]),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
