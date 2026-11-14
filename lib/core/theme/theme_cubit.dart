import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/core/theme/app_theme.dart';
import 'package:wallet_unsaac/core/theme/theme_preferences.dart';
import 'package:wallet_unsaac/core/theme/theme_state.dart';

/// `Cubit` que gobierna el tema claro/oscuro, su color semilla y su persistencia.
class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit({
    ThemeMode initialMode = ThemeMode.system,
    Color initialSeedColor = AppTheme.seed,
    this.preferences,
  }) : super(ThemeState(mode: initialMode, seedColor: initialSeedColor));

  final ThemePreferences? preferences;

  /// Alterna entre claro y oscuro (compatibilidad inicial).
  void toggle() {
    final next = state.isDark ? ThemeMode.light : ThemeMode.dark;
    setMode(next);
  }

  /// Recorre en orden cíclico estricto: claro → oscuro → sistema → claro.
  void cycleMode() {
    final next = switch (state.mode) {
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
      ThemeMode.system => ThemeMode.light,
    };
    setMode(next);
  }

  /// Establece un modo y lo persiste de inmediato.
  void setMode(ThemeMode mode) {
    emit(state.copyWith(mode: mode));
    preferences?.saveThemeMode(mode);
  }

  /// Cambia dinámicamente el color semilla de Material 3.
  void setSeedColor(Color color) {
    emit(state.copyWith(seedColor: color));
  }

  void useSystemMode() => setMode(ThemeMode.system);
}
