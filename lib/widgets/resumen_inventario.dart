import 'package:flutter/material.dart';

import '../models/producto.dart';

String precioEnSoles(double precio) =>
    'S/ ${precio.toStringAsFixed(2).replaceAll('.', ',')}';

class ResumenInventario extends StatelessWidget {
  const ResumenInventario({super.key, required this.productos});

  final List<Producto>? productos;

  @override
  Widget build(BuildContext context) {
    var stock = 0;
    var valor = 0.0;
    for (final producto in productos ?? const <Producto>[]) {
      stock += producto.stock;
      valor += producto.precio * producto.stock;
    }
    final datos = [
      (
        'Productos',
        productos?.length.toString(),
        Icons.inventory_2_outlined,
        const Color(0xFFE9F7F2),
        const Color(0xFF095D50),
      ),
      (
        'Stock total',
        productos == null ? null : '$stock',
        Icons.layers_outlined,
        const Color(0xFFECEFFF),
        const Color(0xFF4C4595),
      ),
      (
        'Valor total',
        productos == null ? null : precioEnSoles(valor),
        Icons.account_balance_wallet_outlined,
        const Color(0xFFFFF2D9),
        const Color(0xFF785014),
      ),
    ];
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final escala = MediaQuery.textScalerOf(context).scale(13) / 13;
        final ancho = constraints.maxWidth;
        final columnas = ancho / escala >= 320 ? 3 : 1;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (nombre, total, icono, fondo, tinta) in datos)
              SizedBox(
                width: (ancho - (columnas - 1) * 10) / columnas,
                child: Card.outlined(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: fondo,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(icono, color: tinta, size: 19),
                        ),
                        const SizedBox(height: 10),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            total ?? '—',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.onSurface,
                              letterSpacing: -0.6,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          nombre,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
