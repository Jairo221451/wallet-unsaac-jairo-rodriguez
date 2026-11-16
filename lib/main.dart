import 'package:flutter/material.dart';
import 'package:wallet_unsaac/app.dart';
import 'package:wallet_unsaac/core/config/firebase_bootstrap.dart';
import 'package:wallet_unsaac/core/theme/theme_preferences.dart';
  
/// Punto de entrada de Wallet UNSAAC.
///
/// Orden obligatorio:
/// 1. `WidgetsFlutterBinding.ensureInitialized()` habilita los canales de
///    plataforma antes de tocar servicios nativos.
/// 2. La lectura del modo de tema persistido se realiza ANTES de `runApp`
///    para evitar parpadeos visuales al construir la interfaz.
/// 3. La inicialización de Firebase se intenta antes de `runApp`, pero nunca
///    bloquea el arranque: si el proyecto aún no tiene credenciales, la app
///    abre en modo local con datos de demostración.
/// 4. `runApp` construye el árbol de widgets.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final themePreferences = SharedThemePreferences();
  final initialThemeMode = await themePreferences.getThemeMode();
  
  final firebaseStatus = await FirebaseBootstrap.initialize();
  
  runApp(WalletApp(
    firebaseStatus: firebaseStatus,
    themePreferences: themePreferences,
    initialThemeMode: initialThemeMode,
  ));
}
