class Producto {
  const Producto({
    this.id,
    required this.nombre,
    required this.descripcion,
    required this.precio,
    required this.stock,
  });

  final int? id;
  final String nombre;
  final String descripcion;
  final double precio;
  final int stock;

  Map<String, Object?> toJson() => {
    'nombre': nombre,
    'descripcion': descripcion,
    'precio': precio,
    'stock': stock,
  };

  factory Producto.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final nombre = json['nombre'];
    final descripcion = json['descripcion'];
    final precio = json['precio'];
    final stock = json['stock'];
    if (id is! int ||
        id <= 0 ||
        nombre is! String ||
        nombre.trim().isEmpty ||
        descripcion is! String ||
        descripcion.trim().isEmpty ||
        precio is! num ||
        !precio.isFinite ||
        precio <= 0 ||
        stock is! int ||
        stock < 0) {
      throw const FormatException('Producto inválido.');
    }
    return Producto(
      id: id,
      nombre: nombre,
      descripcion: descripcion,
      precio: precio.toDouble(),
      stock: stock,
    );
  }
}
