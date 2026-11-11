import 'package:flutter/material.dart';

/// Contrato abstracto para la persistencia del modo de tema.
abstract class ThemePreferences {
  Future<void> saveThemeMode(ThemeMode mode);
  Future<ThemeMode> loadThemeMode();
}
