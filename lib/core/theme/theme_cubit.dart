import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/core/theme/theme_preferences.dart';
import 'package:wallet_unsaac/core/theme/theme_state.dart';

/// Gestor del modo de tema (claro/oscuro/sistema) con persistencia.
class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit({ThemePreferences? preferences, ThemeMode? initialMode})
      : _preferences = preferences,
        super(ThemeState(mode: initialMode ?? ThemeMode.system));

  final ThemePreferences? _preferences;

  void toggleTheme() {
    final nextMode = state.isDark ? ThemeMode.light : ThemeMode.dark;
    emit(state.copyWith(mode: nextMode));
    _preferences?.saveThemeMode(nextMode);
  }

  void setMode(ThemeMode mode) {
    emit(state.copyWith(mode: mode));
    _preferences?.saveThemeMode(mode);
  }

  Future<void> cycleMode() async {
    final nextMode = switch (state.mode) {
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
      ThemeMode.system => ThemeMode.light,
    };
    emit(state.copyWith(mode: nextMode));
    await _preferences?.saveThemeMode(nextMode);
  }
}
