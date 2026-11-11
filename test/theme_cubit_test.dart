import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/core/theme/theme_preferences.dart';
import 'package:wallet_unsaac/core/theme/theme_state.dart';

class MockThemePreferences implements ThemePreferences {
  ThemeMode? savedMode;

  @override
  Future<ThemeMode> getThemeMode() async => savedMode ?? ThemeMode.system;

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    savedMode = mode;
  }
}

void main() {
  group('ThemeCubit', () {
    test('inicia en modo sistema por defecto', () {
      expect(ThemeCubit().state.mode, ThemeMode.system);
    });

    test('acepta un modo inicial explícito', () {
      expect(
        ThemeCubit(initialMode: ThemeMode.dark).state.mode,
        ThemeMode.dark,
      );
    });

    blocTest<ThemeCubit, ThemeState>(
      'cycleMode recorre exactamente: claro -> oscuro -> sistema -> claro',
      build: () => ThemeCubit(initialMode: ThemeMode.light),
      act: (cubit) {
        cubit.cycleMode(); // light -> dark
        cubit.cycleMode(); // dark -> system
        cubit.cycleMode(); // system -> light
      },
      expect: () => const [
        ThemeState(mode: ThemeMode.dark),
        ThemeState(mode: ThemeMode.system),
        ThemeState(mode: ThemeMode.light),
      ],
    );

    test('guarda de inmediato en ThemePreferences al cambiar de modo', () async {
      final mockPrefs = MockThemePreferences();
      final cubit = ThemeCubit(
        initialMode: ThemeMode.system,
        preferences: mockPrefs,
      );

      cubit.setMode(ThemeMode.dark);

      expect(mockPrefs.savedMode, ThemeMode.dark);
    });

    blocTest<ThemeCubit, ThemeState>(
      'setMode emite el modo solicitado',
      build: ThemeCubit.new,
      act: (cubit) => cubit.setMode(ThemeMode.light),
      expect: () => const [ThemeState(mode: ThemeMode.light)],
    );

    blocTest<ThemeCubit, ThemeState>(
      'useSystemMode vuelve a seguir la preferencia del dispositivo',
      build: () => ThemeCubit(initialMode: ThemeMode.dark),
      act: (cubit) => cubit.useSystemMode(),
      expect: () => const [ThemeState(mode: ThemeMode.system)],
    );
  });
}
