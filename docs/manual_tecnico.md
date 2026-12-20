# Manual Técnico — Wallet UNSAAC

**Autor:** Rodriguez Ccoyto, Jairo Jaser (`221451`)  
**Stack:** Flutter `3.44.9` · Dart `3.10+` · `flutter_bloc 9.1.1` · `go_router 18.1.4` · `firebase_auth 7.1.0` · `cloud_firestore 7.2.0` · `http 1.6.0` · `fl_chart 1.3.2` · `mocktail 1.0.5`

## 1. Arquitectura de Capas

El proyecto sigue una arquitectura modular por características (*feature-first*) separada en tres capas (`domain`, `data`, `presentation`):

```text
lib/
├── app.dart                         # Raíz: MultiRepositoryProvider + MultiBlocProvider + GoRouter
├── core/
│   ├── config/                      # ApiConfig (--dart-define), FirebaseStatus
│   ├── navigation/                  # AppRoutes, createAppRouter, GoRouterRefreshStream, RouteErrorPage
│   ├── theme/                       # AppTheme (M3 seed), ThemeCubit, SharedThemePreferences
│   └── utils/                       # Utilidades de formato monetario
└── features/
    ├── auth/                        # AuthBloc, FirebaseAuthRepository, InMemoryAuthRepository, Login/Register
    ├── wallet/                      # MovementsBloc, FirestoreWalletRepository, MovementFirestoreMapper, WalletHomePage
    ├── weather/                     # WeatherBloc, OpenMeteoWeatherRepository (retry + caché + Bearer), WeatherCard
    ├── exchange/                    # FrankfurterExchangeRepository (segunda fuente REST pública)
    ├── dashboard/                   # DashboardCalculator (puro), DashboardData, DashboardPage (fl_chart)
    ├── navigation/                  # ShellScaffold (NavigationBar: Billetera | Panel | Perfil)
    ├── profile/                     # ProfilePage
    └── splash/                      # SplashPage
```

## 2. Requisitos de Entorno y Configuración Local

1. Flutter SDK `>= 3.44.0` y JDK `17` (`keytool`, `jarsigner`).
2. Colocar `android/app/google-services.json` desde Firebase Console (proyecto `wallet-unsaac-67592`).
3. Copiar `android/key.properties.example` -> `android/key.properties` y generar `android/keystore/wallet-unsaac.jks`.
4. Instalar dependencias:
   ```bash
   flutter pub get
   ```

## 3. Ejecución por Flavors y Variables `--dart-define`

```bash
# Desarrollo
flutter run --flavor dev --dart-define=WEATHER_BASE_URL=https://api.open-meteo.com

# Producción con clave opcional para servicio autenticado
flutter run --flavor prod \
  --dart-define=WEATHER_BASE_URL=https://api.open-meteo.com \
  --dart-define=WEATHER_API_KEY=TU_CLAVE
```

## 4. Pruebas, Cobertura y CI

```bash
flutter analyze --no-fatal-infos
flutter test --coverage
flutter test test/dashboard_benchmark_test.dart -r expanded
```
- **Suite actual:** `137` pruebas unitarias/BLoC/widget/benchmark + `1` prueba E2E (`integration_test/app_test.dart`).
- **Cobertura real medida:** `79.3%` (`1 929 / 2 433` líneas en 57 archivos; detalle en `docs/cobertura.md`).
- **Integración continua:** `.github/workflows/ci.yml` ejecuta análisis estático y pruebas automáticamente en cada `push` y permite compilar el AAB release firmado mediante GitHub Secrets.

## 5. Compilación Release y Seguridad

- **Build AAB firmado y ofuscado:**
  ```bash
  flutter build appbundle --release --flavor prod --obfuscate --split-debug-info=build/symbols
  ```
- **Reglas Firestore (`firestore.rules`):** Aislamiento estricto por `request.auth.uid == userId` y validación de esquema en `users/{userId}/transactions/{transactionId}`.
- **Auditoría completa:** Ver `docs/seguridad.md` y `docs/informe_rendimiento.md`.
