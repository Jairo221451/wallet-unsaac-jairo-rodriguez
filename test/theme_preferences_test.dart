import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wallet_unsaac/core/theme/theme_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SharedThemePreferences', () {
    test('inicia en ThemeMode.system cuando no hay valor previo guardado', () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = SharedThemePreferences();

      final mode = await preferences.getThemeMode();

      expect(mode, ThemeMode.system);
    });

    test('guarda y recupera ThemeMode.light correctamente', () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = SharedThemePreferences();

      await preferences.saveThemeMode(ThemeMode.light);
      final mode = await preferences.getThemeMode();

      expect(mode, ThemeMode.light);
    });

    test('guarda y recupera ThemeMode.dark correctamente', () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = SharedThemePreferences();

      await preferences.saveThemeMode(ThemeMode.dark);
      final mode = await preferences.getThemeMode();

      expect(mode, ThemeMode.dark);
    });

    test('guarda y recupera ThemeMode.system correctamente', () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = SharedThemePreferences();

      await preferences.saveThemeMode(ThemeMode.system);
      final mode = await preferences.getThemeMode();

      expect(mode, ThemeMode.system);
    });

    test('retorna ThemeMode.system ante un valor corrupto sin lanzar excepción', () async {
      SharedPreferences.setMockInitialValues({'theme_mode': 'valor_corrupto_invalido'});
      final preferences = SharedThemePreferences();

      final mode = await preferences.getThemeMode();

      expect(mode, ThemeMode.system);
    });
  });
}
