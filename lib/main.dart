import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/productos_screen.dart';

void main() => runApp(const ProductManagementApp());

class ProductManagementApp extends StatelessWidget {
  const ProductManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    const teal = Color(0xFF08776E);
    const tint = Color(0xFFE8F8F3);
    final borde = BorderRadius.circular(16);
    return MaterialApp(
      title: 'Gestión de Productos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: teal).copyWith(
          primary: teal,
          primaryContainer: tint,
          onPrimaryContainer: const Color(0xFF064943),
          surface: Colors.white,
          onSurface: const Color(0xFF112B2E),
          onSurfaceVariant: const Color(0xFF4E6264),
          outlineVariant: const Color(0xFFDCE8E5),
        ),
        scaffoldBackgroundColor: const Color(0xFFF1F7F5),
        cardTheme: const CardThemeData(
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(18)),
            side: BorderSide(color: Color(0xFFDCE8E5)),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF102F34),
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          systemOverlayStyle: SystemUiOverlayStyle.light,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: borde),
          enabledBorder: OutlineInputBorder(
            borderRadius: borde,
            borderSide: const BorderSide(color: Color(0xFFDCE8E5)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: borde,
            borderSide: const BorderSide(color: teal, width: 2),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: teal,
          foregroundColor: Colors.white,
          shape: StadiumBorder(),
          elevation: 3,
        ),
        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          contentTextStyle: TextStyle(color: Colors.white),
        ),
      ),
      home: const ProductosScreen(),
    );
  }
}
