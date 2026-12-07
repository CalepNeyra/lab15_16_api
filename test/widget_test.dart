import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab15_16_api/models/producto.dart';
import 'package:lab15_16_api/screens/producto_form_screen.dart';
import 'package:lab15_16_api/widgets/resumen_inventario.dart';

const producto = Producto(
  id: 7,
  nombre: 'Cuaderno',
  descripcion: 'Cuadriculado',
  precio: 12.5,
  stock: 4,
);

void main() {
  test('Lee JSON y admite precios enteros', () {
    final mapa = {...producto.toJson(), 'id': 7, 'precio': 12};
    final restaurado = Producto.fromJson(mapa);
    expect(restaurado.precio, isA<double>());
    expect(restaurado.id, 7);
    expect(restaurado.toJson(), {...mapa}..remove('id'));
  });

  testWidgets('Valida campos obligatorios, precio y stock', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ProductoFormScreen()));
    final guardar = find.text('Guardar producto');
    await tester.ensureVisible(guardar);
    await tester.tap(guardar);
    await tester.pumpAndSettle();
    expect(find.text('Este campo es obligatorio.'), findsNWidgets(2));
    expect(find.text('Ingresa un precio mayor que cero.'), findsOneWidget);
    expect(find.text('Ingresa un número entero no negativo.'), findsOneWidget);
  });

  testWidgets('Precarga los datos al editar', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ProductoFormScreen(producto: producto)),
    );
    expect(find.text('Editar producto'), findsOneWidget);
    for (final texto in ['Cuaderno', 'Cuadriculado', '12.5', '4']) {
      expect(find.text(texto), findsOneWidget);
    }
  });

  testWidgets('Calcula el stock y el valor del inventario', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: ResumenInventario(productos: [producto])),
      ),
    );
    expect(find.text('1'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('S/ 50,00'), findsOneWidget);
  });
}
