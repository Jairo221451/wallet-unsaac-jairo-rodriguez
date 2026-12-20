# Reporte de Cobertura de Pruebas — Wallet UNSAAC (Sesión 09 / Entregable D5)

**Estudiante:** Rodriguez Ccoyto, Jairo Jaser (`221451`)  
**Asignatura:** Desarrollo de Software II (`IF616BIN`) — UNSAAC 2026-II  
**Comando ejecutado:** `flutter test --coverage`

## 1. Resumen Global

- **Total de pruebas unitarias, BLoC, widgets y benchmark:** **137 aprobadas, 0 fallidas**
- **Prueba de integración E2E adicional:** `integration_test/app_test.dart` (flujo `Login -> Billetera -> Panel`)
- **Análisis estático (`flutter analyze --no-fatal-infos`):** **0 observaciones**
- **Archivos fuente Dart medidos (`coverage/lcov.info`):** **57 archivos**
- **Cobertura global de líneas:** **1 929 / 2 433 líneas (79.3%)**

## 2. Desglose de Cobertura por Módulo

| Módulo (`lib/`) | Líneas cubiertas | Total de líneas | Cobertura (%) |
|---|---:|---:|---:|
| `features/navigation` | 10 | 10 | **100.0%** |
| `features/splash` | 17 | 17 | **100.0%** |
| `features/dashboard` | 405 | 436 | **92.9%** |
| `core` | 143 | 157 | **91.1%** |
| `app/root` | 59 | 65 | **90.8%** |
| `features/exchange` | 24 | 27 | **88.9%** |
| `features/weather` | 247 | 276 | **89.5%** |
| `features/profile` | 54 | 74 | **73.0%** |
| `features/auth` | 324 | 450 | **72.0%** |
| `features/wallet` | 646 | 921 | **70.1%** |
| **Total del proyecto** | **1 929** | **2 433** | **79.3%** |

## 3. Nuevas Pruebas Incorporadas en la Sesión 09

| Archivo | Tipo | Casos | Propósito |
|---|---|---:|---|
| `test/mocktail_auth_bloc_test.dart` | BLoC + `mocktail` | 4 | Verificación de invocaciones (`verify`) de login, error tipado, registro y logout sobre `MockAuthRepository`. |
| `test/mocktail_weather_bloc_test.dart` | BLoC + `mocktail` | 3 | Verificación de `fetchCurrentWeather`, respaldo `loadCachedWeather` y reintento sobre `MockWeatherRepository`. |
| `test/dashboard_edge_test.dart` | Unitaria (bordes) | 5 | Lista vacía, saldo negativo, categoría en blanco, cruce de año Dic->Ene, importes altos y sanitización CSV. |
| `test/weather_failure_messages_test.dart` | Unitaria (dominio) | 3 | Clasificación `isTransient` para toda la taxonomía de errores, mensajes en español y códigos WMO. |
| `test/dashboard_benchmark_test.dart` | Rendimiento (Reto 2) | 2 | Medición real de `DashboardCalculator.build` con 1 000 (`7.64 ms`) y 10 000 (`54.10 ms`) movimientos. |
| `integration_test/app_test.dart` | Integración E2E | 1 | Flujo crítico `Login -> Billetera -> Panel Financiero` con `IntegrationTestWidgetsFlutterBinding`. |

> **Nota técnica sobre módulos con ~70%:** Las líneas no cubiertas en `features/auth` y `features/wallet` corresponden principalmente a adaptadores nativos directos de `FirebaseAuthRepository` y `FirestoreWalletRepository` que dependen del canal de plataforma de Firebase en tiempo de ejecución; su lógica de mapeo (`FirebaseAuthErrorMapper`, `MovementFirestoreMapper`) y contratos reactivos superan el 90% de cobertura.
