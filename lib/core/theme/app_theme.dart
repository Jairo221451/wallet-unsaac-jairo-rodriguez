import 'package:flutter/material.dart';

/// Tema visual de Wallet UNSAAC.
///
/// Se construye con Material 3 y un color semilla configurable.
/// `ColorScheme.fromSeed` deriva todos los roles de color para los modos
/// claro y oscuro respetando contraste WCAG y armonía cromática.
abstract final class AppTheme {
  /// Granate institucional UNSAAC por defecto.
  static const Color seed = Color(0xFF7A1F2B);

  /// Catálogo de colores semilla predeterminados para personalización.
  static const List<SeedColorOption> availableSeeds = [
    SeedColorOption(name: 'Granate UNSAAC', color: Color(0xFF7A1F2B)),
    SeedColorOption(name: 'Azul Andino', color: Color(0xFF1565C0)),
    SeedColorOption(name: 'Verde Bosque', color: Color(0xFF2E7D32)),
    SeedColorOption(name: 'Ámbar Sol', color: Color(0xFFE65100)),
    SeedColorOption(name: 'Púrpura Imperial', color: Color(0xFF6A1B9A)),
  ];

  static ThemeData light({Color seedColor = seed}) =>
      _build(Brightness.light, seedColor);

  static ThemeData dark({Color seedColor = seed}) =>
      _build(Brightness.dark, seedColor);

  static ThemeData _build(Brightness brightness, Color seedColor) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

/// Opción de color semilla con nombre descriptivo para la interfaz.
class SeedColorOption {
  const SeedColorOption({required this.name, required this.color});

  final String name;
  final Color color;
}
