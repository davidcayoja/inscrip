import 'package:flutter/material.dart';

/// Colores institucionales, los mismos que usa `control`.
class ColoresApp {
  ColoresApp._();

  static const Color primario = Color(0xFF002045);
  static const Color secundario = Color(0xFF0061A5);
  static const Color terciario = Color(0xFF122234);
  static const Color error = Color(0xFFBA1A1A);
  static const Color fondo = Color(0xFFF7FAFC);
  static const Color texto = Color(0xFF181C1E);
  static const Color subtitulo = Color(0xFF43474E);
  static const Color borde = Color(0xFFC4C6CF);

  // Tonos de las pantallas de menú, formularios y listados de `control`.
  static const Color contenedor = Color(0xFF1A365D);
  static const Color resaltado = Color(0xFF66AFFE);
  static const Color fondoAzul = Color(0xFF9FCAFF);
  static const Color gris = Color(0xFFE5E9EB);
  static const Color grisClaro = Color(0xFFF1F4F6);
  static const Color contorno = Color(0xFF74777F);
  static const Color linea = Color(0xFFE2E8F0);
  static const Color filaPar = Color(0xFFF8FAFC);
  static const Color textoFila = Color(0xFF1E293B);
  static const Color totales = Color(0xFFECEFF1);
}

ThemeData temaApp() => ThemeData(
  brightness: Brightness.light,
  scaffoldBackgroundColor: ColoresApp.fondo,
  primaryColor: ColoresApp.primario,
  colorScheme: const ColorScheme.light(
    primary: ColoresApp.primario,
    secondary: ColoresApp.secundario,
    tertiary: ColoresApp.terciario,
    error: ColoresApp.error,
    surface: ColoresApp.fondo,
    onPrimary: Colors.white,
    onSecondary: Colors.white,
    onSurface: ColoresApp.texto,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: ColoresApp.primario,
    foregroundColor: Colors.white,
  ),
  inputDecorationTheme: InputDecorationTheme(
    isDense: true,
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: const BorderSide(color: ColoresApp.borde),
    ),
  ),
  useMaterial3: true,
);
