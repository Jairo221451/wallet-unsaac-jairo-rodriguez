import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/core/theme/app_theme.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/core/theme/theme_state.dart';

void main() {
  group('Reto 4: Color Semilla Configurable', () {
    test('ThemeState incluye seedColor en la comparación de igualdad (Equatable)', () {
      const state1 = ThemeState(
        mode: ThemeMode.system,
        seedColor: Color(0xFF7A1F2B),
      );
      const state2 = ThemeState(
        mode: ThemeMode.system,
        seedColor: Color(0xFF7A1F2B),
      );
      const state3 = ThemeState(
        mode: ThemeMode.system,
        seedColor: Color(0xFF1565C0),
      );

      expect(state1, equals(state2));
      expect(state1, isNot(equals(state3)));
    });

    test('ThemeCubit.setSeedColor emite un nuevo estado con el color semilla solicitado', () {
      final cubit = ThemeCubit();

      expect(cubit.state.seedColor, AppTheme.seed);

      const nuevoColor = Color(0xFF2E7D32);
      cubit.setSeedColor(nuevoColor);

      expect(cubit.state.seedColor, nuevoColor);
    });

    test('ColorScheme.fromSeed deriva el color primary exactamente en modo claro', () {
      const colorSemilla = Color(0xFF1565C0);
      final theme = AppTheme.light(seedColor: colorSemilla);
      final expectedScheme = ColorScheme.fromSeed(
        seedColor: colorSemilla,
        brightness: Brightness.light,
      );

      expect(theme.colorScheme.primary, expectedScheme.primary);
      expect(theme.useMaterial3, isTrue);
    });

    test('ColorScheme.fromSeed deriva el color primary exactamente en modo oscuro', () {
      const colorSemilla = Color(0xFF2E7D32);
      final theme = AppTheme.dark(seedColor: colorSemilla);
      final expectedScheme = ColorScheme.fromSeed(
        seedColor: colorSemilla,
        brightness: Brightness.dark,
      );

      expect(theme.colorScheme.primary, expectedScheme.primary);
      expect(theme.useMaterial3, isTrue);
    });

    test('existen al menos cuatro opciones de colores semilla en AppTheme', () {
      expect(AppTheme.availableSeeds.length, greaterThanOrEqualTo(4));
    });
  });
}
