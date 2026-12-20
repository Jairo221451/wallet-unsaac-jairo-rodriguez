# Wallet UNSAAC — Proyecto Integral Unidad II (Sesiones 1 a 6)

Aplicativo de finanzas personales del curso **Desarrollo de Software II
(IF616BIN)** de la Escuela Profesional de Ingeniería Informática y de Sistemas
de la UNSAAC — Semestre Académico 2026-II.

Estudiante: **Rodriguez Ccoyto, Jairo Jaser (Código: 221451)** · Docente: **Mtro. Ing. Yover Collantes Valer**.

Implementa arquitectura limpia por capas, patrón BLoC completo (`MovementsBloc`, `AuthBloc`, `ThemeCubit`, `PrivacyCubit`), autenticación con Firebase Auth, navegación declarativa protegida con GoRouter, persistencia reactiva en Cloud Firestore y CRUD en tiempo real.

## Estado verificado

| Verificación | Resultado |
|---|---|
| `flutter --version` | Flutter 3.44.9 · Dart 3.12.2 (canal estable) |
| `flutter analyze` | Sin observaciones (0 errores / 0 advertencias) |
| `flutter test` | 88 pruebas aprobadas (100 % en verde) |
| Plataforma | Android (`applicationId` `pe.edu.unsaac.wallet_unsaac`) y Web |

> El proyecto no incluye credenciales reales de Firebase. Mientras
> `lib/firebase_options.dart` conserve los marcadores `REEMPLAZAR_...`, la app
> arranca en **modo local** y muestra el estado «Firebase: no configurado».
> Esto es intencional: permite trabajar la sesión sin depender de una cuenta de
> Firebase y evita subir credenciales al repositorio.

## Requisitos

- Flutter 3.44.9 o superior (canal estable) y Dart 3.12.2 o superior.
- Android Studio con SDK de Android y un emulador con Google Play, o un
  dispositivo físico con depuración USB.
- Git.
- Para conectar Firebase: una cuenta de Google y FlutterFire CLI.

## Puesta en marcha

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

La app abre con datos de demostración: saldo `S/ 1,274.60`, siete movimientos y
un botón en la barra superior para alternar tema claro/oscuro.

### Conectar Firebase (paso de la sesión)

1. Crear el proyecto en <https://console.firebase.google.com/>.
2. Registrar una aplicación **Android** con el `applicationId`
   `pe.edu.unsaac.wallet_unsaac`.
3. Instalar y ejecutar FlutterFire CLI:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

4. Seleccionar el proyecto, la plataforma `android` y confirmar. El comando
   sobrescribe `lib/firebase_options.dart` con las credenciales reales.
5. Volver a ejecutar `flutter run`. La tarjeta inferior debe mostrar
   «Firebase: conectado».

El `applicationId` se cambia en `android/app/build.gradle.kts`. Si se modifica,
hay que registrar de nuevo la app en Firebase Console y repetir
`flutterfire configure`.

## Estructura del proyecto

```text
lib/
├── main.dart                      # ensureInitialized → Firebase → runApp
├── app.dart                       # providers, MaterialApp y tema
├── firebase_options.dart          # plantilla que genera flutterfire configure
├── core/
│   ├── config/
│   │   ├── firebase_bootstrap.dart
│   │   └── firebase_status.dart
│   ├── theme/
│   │   ├── app_theme.dart         # ColorScheme.fromSeed (claro/oscuro)
│   │   ├── theme_cubit.dart       # lógica del tema
│   │   └── theme_state.dart       # estado inmutable con Equatable
│   └── utils/
│       └── money.dart             # formato de soles y fechas
└── features/
    └── wallet/
        ├── domain/
        │   ├── entities/
        │   │   ├── movement.dart
        │   │   └── wallet_summary.dart
        │   └── repositories/
        │       └── wallet_repository.dart
        ├── data/
        │   └── repositories/
        │       └── in_memory_wallet_repository.dart
        └── presentation/
            ├── pages/
            │   └── wallet_home_page.dart
            └── widgets/
                ├── balance_card.dart
                ├── firebase_status_card.dart
                └── movement_tile.dart
```

La regla de dependencia es unidireccional:

```text
presentation → domain ← data
```

- `presentation` conoce `domain`, nunca `data`.
- `data` implementa las interfaces de `domain`.
- `domain` no importa Flutter, Firebase ni HTTP.

El diagrama editable está en [`docs/arquitectura.md`](docs/arquitectura.md).

## Flujo BLoC de la sesión

```text
Usuario pulsa el icono de tema
        │
        ▼
context.read<ThemeCubit>().toggle()      (evento / intención)
        │
        ▼
ThemeCubit.emit(ThemeState(mode: ...))   (nuevo estado inmutable)
        │
        ▼
BlocBuilder<ThemeCubit, ThemeState>       (escucha el stream)
        │
        ▼
MaterialApp(themeMode: state.mode)        (nueva interfaz)
```

`ThemeCubit` es un **Cubit** (no un Bloc con eventos): la intención se expresa
con un método y el estado se emite directamente. En la Sesión 2 se construirá
un Bloc completo con eventos, para contrastar ambos enfoques.

## Decisiones de diseño

1. **Estado inmutable con `Equatable`.** `ThemeState` implementa `props`, de
   modo que BLoC puede comparar estados por valor y evitar reconstrucciones
   innecesarias.
2. **`ThemeMode` en el estado.** Permite claro, oscuro y «seguir al sistema»
   sin añadir banderas redundantes.
3. **Repositorio abstracto.** `WalletRepository` aísla la fuente de datos. En
   la Sesión 5 se reemplaza `InMemoryWalletRepository` por Firestore sin tocar
   la pantalla.
4. **Firebase defensivo.** `FirebaseBootstrap` distingue credenciales ausentes,
   inicialización correcta y error. La app nunca se queda en pantalla blanca.
5. **Permiso de Internet en el manifiesto principal.** La plantilla de Flutter
   solo lo declara en `debug` y `profile`; sin el permiso en `main`, un APK de
   release no puede hablar con Firebase ni con una API REST.
6. **Sin secretos.** El repositorio incluye una plantilla, no credenciales.
   `google-services.json`, `key.properties` y los almacenes de claves están en
   `.gitignore`.

## Pruebas incluidas

| Archivo | Qué verifica |
|---|---|
| `test/theme_cubit_test.dart` | Estado inicial, `toggle`, `setMode`, `useSystemMode` y `cycleMode`. |
| `test/theme_preferences_test.dart` | Persistencia del modo de tema en `SharedPreferences` y recuperación ante valores corruptos. |
| `test/color_seed_test.dart` | Cambio dinámico de color semilla Material 3 y verificación de paleta. |
| `test/widget_test.dart` | Saldo visible de demostración y ciclo de tema en `WalletApp`. |
| `test/movements_bloc_test.dart` | Flujo reactivo BLoC, emisiones selladas, actualización optimista y retos con `bloc_test`. |
| `test/movements_widget_test.dart` | Renderizado de movimientos, filtrado por tipo y SnackBar de error/reintento. |
| `test/balance_cubit_test.dart` | Carga asíncrona, fallos y recuperación del balance. |
| `test/balance_widget_test.dart` | Vista de error controlada y botón interactivo de reintento. |
| `test/privacy_cubit_test.dart` | Alternancia y persistencia del modo de privacidad. |
| `test/privacy_widget_test.dart` | Enmascaramiento y revelado de importes en la tarjeta de saldo. |
| `test/auth_bloc_test.dart` | Ciclo de autenticación, login, registro, logout, reset de clave y cambio de nombre. |
| `test/auth_validators_test.dart` | Validaciones de correo, contraseña, confirmación y nombre. |
| `test/auth_widget_test.dart` | Formularios de acceso y registro con mensajes de error controlados. |
| `test/firebase_auth_error_mapper_test.dart` | Traducción de códigos nativos de Firebase Auth a mensajes en español. |
| `test/navigation_test.dart` | Guardián `redirect`, `StatefulShellRoute`, deep linking `/movement/:id`, error 404 y sesión expirada. |
| `test/movement_firestore_mapper_test.dart` | Serialización/deserialización `Timestamp`, tipos seguros y campo `deletedAt`. |
| `test/wallet_repository_stream_test.dart` | Emisiones reactivas de `watchSummary()`, rango mensual `watchMonth()` y `softDelete()`. |
| `test/movements_crud_widget_test.dart` | `emit.forEach`, actualización optimista con rollback, búsqueda interactiva, estado vacío, `ListView.builder` con `ValueKey` y restauración (Deshacer). |
| `test/weather_repository_test.dart` | Cliente HTTP Open-Meteo con `MockClient`, mapeo JSON, timeout, reintento acotado, códigos 401/403/404/5xx, cabecera `Bearer` y caché local. |
| `test/weather_bloc_test.dart` | Ciclo `WeatherBloc` (`WeatherInitial`, `WeatherLoading`, `WeatherLoaded`, `WeatherFailure` con caché desactualizada y reintento). |
| `test/weather_card_test.dart` | Widget `WeatherCard` en estados inicial, carga exitosa, error con reintento y badge «Desactualizado». |
| `test/exchange_repository_test.dart` | Reto 1: segunda fuente REST pública (Frankfurter API) para tipo de cambio USD/EUR. |
| `test/dashboard_calculator_test.dart` | Motor puro `DashboardCalculator`: KPIs, categorías, cubetas mensuales, filtros, saldo acumulado (Reto 1), variación mensual con división por cero (Reto 2) y exportación CSV sin PII (Reto 3). |
| `test/dashboard_page_test.dart` | Widget `DashboardPage`: tarjetas KPI, `PieChart`, `BarChart`, `LineChart`, filtro de egresos, estado vacío, recuperación ante error y copiado CSV. |
| `test/mocktail_auth_bloc_test.dart` | Pruebas de `AuthBloc` con `MockAuthRepository` (`mocktail`) y verificación de interacciones (`verify`). |
| `test/mocktail_weather_bloc_test.dart` | Pruebas de `WeatherBloc` con `MockWeatherRepository` (`mocktail`), respaldo en caché y reintento. |
| `test/dashboard_edge_test.dart` | Casos borde de `DashboardCalculator` (vacío, saldo negativo, frontera de año, importes altos). |
| `test/weather_failure_messages_test.dart` | Validación exhaustiva de `WeatherFailureReason.isTransient`, `WeatherMessages` y códigos WMO. |
| `test/dashboard_benchmark_test.dart` | Reto 2 (S9): benchmark de `DashboardCalculator.build` con 1 000 y 10 000 movimientos. |
| `integration_test/app_test.dart` | Prueba de integración E2E del flujo crítico `Login -> Billetera -> Panel`. |

## Sesión 2 — Entregable D1: Primer flujo BLoC y pruebas unitarias

En esta sesión se migró y consolidó la gestión de movimientos bajo el patrón **BLoC completo** (`MovementsBloc`), cumpliendo con:
- **Jerarquía sellada de eventos:** `MovementsEvent` (`MovementsStarted`, `MovementAdded`, `MovementRemoved`, `MovementsCleared`, `MovementUpdated`, `MovementsFilterChanged`).
- **Jerarquía sellada de estados:** `MovementsState` (`MovementsInitial`, `MovementsLoading`, `MovementsReady`, `MovementsFailure`).
- **Entidades inmutables con Equatable:** `Movement` (con `copyWith` que preserva el identificador) y `WalletSummary`.
- **Inyección de dependencias limpia:** `RepositoryProvider<WalletRepository>` y `BlocProvider<MovementsBloc>` con `lazy: false`.
- **Presentación reactiva:** `BlocBuilder` con `switch` exhaustivo y `BlocSelector` para desacoplar reconstrucciones innecesarias.

### Retos Implementados
1. **Reto 1 (Edición de movimientos):** Método `copyWith` en `Movement`, evento `MovementUpdated`, actualización en memoria conservando orden y recálculo automático de saldo.
2. **Reto 2 (Guardado visible con `isSaving`):** Campo reactivo `isSaving` en `MovementsReady` que despliega un `LinearProgressIndicator` sin desmontar la lista de transacciones.
3. **Reto 3 (Error visible y reintento):** `BlocListener` con `listenWhen` que despliega un `SnackBar` con acción «Reintentar», preservando la lista ante fallos secundarios.
4. **Reto 4 (Filtro por tipo con `BlocSelector`):** `MovementFilter` (`all`, `income`, `expense`) gobernado con `SegmentedButton` y `BlocSelector`, manteniendo el saldo total invariable.

## Sesión 3 — Avance D2: Autenticación con Firebase y Sesión BLoC

- **Arquitectura de Capas de Autenticación:** Dominio (`AuthUser`, `AuthFailureReason`, `AuthException`, `AuthMessages`, `AuthRepository`), Datos (`FirebaseAuthRepository`, `InMemoryAuthRepository` con cuenta demo `estudiante@unsaac.edu.pe` / `wallet123`, `FirebaseAuthErrorMapper`) y Presentación (`AuthBloc`, `LoginPage`, `RegisterPage`, `AuthGate`).
- **Mapeo de Errores Firebase:** Conversión de códigos nativos (`user-not-found`, `wrong-password`, `email-already-in-use`, etc.) a mensajes en español y fallos tipados.
- **Flujo de Sesión:** `AuthBloc` reactivo conectado a `authStateChanges` con soporte para login, registro, logout, restablecimiento de contraseña y actualización de nombre.

## Sesión 4 — Cierre D2: Navegación Protegida con GoRouter

En esta sesión se cerró formalmente el **Entregable D2** integrando enrutamiento declarativo mediante `go_router: 18.1.4`, gobernado por el estado reactivo de `AuthBloc`.

### Rutas Declarativas (`AppRoutes`)
| Ruta | Nombre | Tipo | Pantalla / Componente |
|---|---|---|---|
| `/splash` | `splash` | Pública | `SplashPage` (espera de verificación de sesión) |
| `/login` | `login` | Pública | `LoginPage` (formulario de acceso con validaciones) |
| `/register` | `register` | Pública | `RegisterPage` (creación de cuenta institucional) |
| `/home` | `home` | Protegida (Shell) | `WalletHomePage` (billetera, saldo y movimientos) |
| `/profile` | `profile` | Protegida (Shell) | `ProfilePage` (perfil de usuario y logout) |
| `/movement/:id` | `movement-detail` | Protegida | `MovementDetailPage` (detalle de transacción por ID) |
| `errorBuilder` | -- | Pública | `RouteErrorPage` (página 404 con retorno seguro) |

### Matriz de Control de Acceso (`redirect`)
```text
Estado AuthBloc      Ubicación Solicitada                Destino Redirección
---------------------------------------------------------------------------------
AuthInitial          Cualquiera excepto /splash          /splash
AuthInitial          /splash                             null (Permitir)
AuthLoading          Cualquiera                          null (No interrumpir)
AuthAuthenticated    /splash, /login, /register          /home
AuthAuthenticated    /home, /profile, /movement/:id      null (Permitir)
AuthUnauthenticated  /login, /register                   null (Permitir)
AuthUnauthenticated  /home, /profile, /movement/:id      /login
```

### Diferencia entre `go`, `push` y `pop` (GoRouter)
- **`context.go` / `goNamed`:** Reemplaza la ubicación actual en el stack de navegación (usado en redirecciones de sesión, cambio de pestañas principales y retorno desde error 404).
- **`context.push` / `pushNamed`:** Apila una nueva pantalla encima de la actual preservando el historial anterior (usado al abrir `/register` desde `/login` o `/movement/:id` desde `/home`).
- **`context.pop`:** Cierra la pantalla superior de la pila y regresa exactamente a la vista previa.

### Retos de Ampliación de la Sesión 4
1. **Reto 1 (Enlace profundo a un movimiento):** Ruta `/movement/:id` con validación de existencia de transacción, deep linking nativo y vista amigable ante identificadores no encontrados.
2. **Reto 2 (Sesión expirada reactiva):** Detección de expiración forzada (`AuthSessionExpiredDetected`), redirección inmediata del guardián y despliegue del banner de advertencia diferenciado en `LoginPage`.
3. **Reto 3 (Parámetros tipados y validación modular):** Extracción segura y tipado de parámetros con `state.pathParameters` y desacoplamiento en `createAppRouter`.

### Estado de Calidad y Pruebas
- **`flutter analyze`:** 0 observaciones (sin advertencias ni errores de linteo).
- **`flutter test`:** 88 pruebas aprobadas (100% de la suite en verde: 47 de S1-S2, 20 de S3, 8 de S4, 6 de S5 y 7 de S6).

## Sesión 05 y 06 — Cloud Firestore y CRUD Reactivo (Entregable D3)

En las sesiones 05 y 06 se implementó la persistencia en la nube mediante **Cloud Firestore**, la sincronización en tiempo real y la gestión reactiva de estados con el patrón BLoC, cerrando el **Entregable D3** del curso.

### Arquitectura de Persistencia y Seguridad (Sesión 05)
- **Ruta de Colección Firestore:** `users/{uid}/transactions/{txId}`, asegurando aislamiento estricto por usuario autenticado. El identificador `id` corresponde al ID del documento (`DocumentSnapshot.id`) y no se duplica como campo interno.
- **Esquema de campos:**

| Campo | Tipo Firestore | Obligatorio | Validación en `firestore.rules` |
|---|---|---|---|
| `title` | `string` | Sí | Longitud entre 1 y 120 caracteres |
| `category` | `string` | Sí | Longitud máxima de 60 caracteres |
| `amount` | `number` | Sí | Estrictamente positivo (`> 0`) |
| `type` | `string` | Sí | Valores permitidos: `'income'` o `'expense'` |
| `date` | `timestamp` | Sí | Marca temporal UTC (`Timestamp`) |
| `deletedAt` | `timestamp` | No | Opcional para borrado lógico (Reto 2 S5 / Reto 3 S6) |

- **Mapeo Bidireccional:** `MovementFirestoreMapper` (`fromSnapshot`, `fromMap`, `toMap`) realiza la conversión segura entre entidades de dominio `Movement` y documentos Firestore con `Timestamp`.
- **Contrato Reactivo y Espera de Sesión:** `WalletRepository` expone `watchSummary()` y `watchMonth(DateTime month)`. En `FirestoreWalletRepository`, ambos streams observan `_auth.authStateChanges().asyncExpand(...)` para esperar la restauración de sesión, evitar lecturas con `uid` nulo y cambiar de colección automáticamente al alternar cuentas.
- **Caché sin conexión (Offline Persistence):** Cloud Firestore mantiene caché local en disco habilitada por defecto en Android/iOS; las lecturas funcionan sin red desde la caché y las escrituras locales se sincronizan automáticamente al recuperar conectividad, siendo validadas por `firestore.rules` al llegar al servidor.
- **Matriz de Aislamiento Verificada en el Simulador de Reglas de Firebase Console:**

| Escenario simulado | Usuario A (`uid: userA`) | Usuario B (`uid: userB`) |
|---|---|---|
| Leer `/users/userA/transactions/tx-1` | **Permitido** (Autorizado) | **Denegado** (`permission-denied`) |
| Crear movimiento con `amount <= 0` o `type` inválido | **Denegado** | **Denegado** |
| Eliminar su propio documento | **Permitido** | **Denegado** (si es ajeno) |

- **Índices Compuestos (`firestore.indexes.json`):** Índices en `transactions` sobre `(type ASC, date DESC)` y `(category ASC, date DESC)`.

### CRUD Reactivo y Estados de Interfaz (Sesión 06)
- **Suscripción Reactiva:** `MovementsBloc` se conecta al flujo del repositorio mediante `emit.forEach<WalletSummary>(repository.watchSummary(), ...)`.
- **Reto 1 (Actualización Optimista y Rollback):** Emisión inmediata de cambios en UI con indicador de guardado (`isSaving: true`) y reversión automática (`lastReadyState`) si ocurre una falla en el repositorio.
- **Reto 2 (Búsqueda y Filtrado en Tiempo Real):** `MovementsSearchChanged` con filtrado dinámico en `MovementsReady.visibleMovements` y componente de búsqueda interactiva con estado vacío contextual.
- **Reto 3 (Eliminación con Deshacer):** Confirmación previa con `AlertDialog`, eliminación reactiva y notificación `SnackBar` con opción «Deshacer» que ejecuta `MovementRestored`.
- **Renderizado Eficiente:** `ListView.builder` con llaves estables `ValueKey(movement.id)` para reciclaje óptimo de widgets.

### Métricas de Calidad
| Verificación | Resultado | Detalle |
|---|---|---|
| `flutter analyze --no-fatal-infos` | **0 observaciones** | Linteo estricto cumplido |
| `flutter test --coverage` | **137 / 137 aprobadas** | Cobertura real medida: **79.3%** (1 929 / 2 433 líneas) |
| Integración y Benchmark | **E2E + 1k/10k ms** | `7.64 ms` (1 000 mov.) / `54.10 ms` (10 000 mov.) |
| Entregables | **D1, D2, D3, D4, D5 (S9)** | Calidad, rendimiento y seguridad verificados |

## Sesión 07 — Integración de APIs REST y Manejo de Errores (Base D4)

En esta sesión se integró un servicio externo HTTP con `http: ^1.6.0` totalmente desacoplado de Firebase/Firestore, siguiendo la arquitectura de capas del proyecto.

### Servicios REST integrados
- **Clima actual en Cusco (Open-Meteo, sin clave):** `https://api.open-meteo.com/v1/forecast?latitude=-13.5319&longitude=-71.9675&current=temperature_2m,wind_speed_10m,weather_code&timezone=auto`
- **Reto 1 — Tipo de cambio público (Frankfurter API, sin clave):** `https://api.frankfurter.dev/v1/latest?base=USD&symbols=EUR`

### Taxonomía de errores y política de reintento (`OpenMeteoWeatherRepository`)
| Motivo (`WeatherFailureReason`) | Código / Origen | Reintento automático (1 vez) | Acción en UI |
|---|---|---|---|
| `noConnection` | `SocketException` / `ClientException` | Sí (transitorio) | Mensaje sin red + botón «Reintentar» |
| `timeout` | `TimeoutException` (8 s) | Sí (transitorio) | Mensaje de tiempo agotado + «Reintentar» |
| `serverError` | HTTP `5xx` | Sí (transitorio) | Mensaje fallo temporal + «Reintentar» |
| `unauthorized` | HTTP `401` | **No** (1 solo intento) | Verifica API key por `--dart-define` |
| `forbidden` | HTTP `403` | **No** (1 solo intento) | Acceso denegado |
| `notFound` | HTTP `404` | **No** (1 solo intento) | Recurso no encontrado |
| `invalidFormat` | `FormatException` / JSON inválido | **No** (1 solo intento) | Respuesta malformada |

### Configuración por entorno (`--dart-define`) y Retos
- **Reto 1:** Segunda fuente REST (`FrankfurterExchangeRepository` + `FrankfurterMapper`) verificada con `MockClient`.
- **Reto 2 (Caché local con etiqueta «Desactualizado»):** El último clima válido se guarda en memoria y `SharedPreferences`. Si falla un refresco posterior, `WeatherCard` muestra el dato en caché con el distintivo «Desactualizado» junto al mensaje de error y el botón «Reintentar».
- **Reto 3 (Cabecera `Authorization: Bearer` sin secretos en el repositorio):** La URL base y una clave opcional se inyectan en tiempo de compilación:
  ```bash
  flutter run --dart-define=WEATHER_BASE_URL=https://api.open-meteo.com --dart-define=WEATHER_API_KEY=TU_CLAVE
  ```
- **Desacoplamiento verificado (servicio caído):** Al iniciar la app, `WeatherBloc` permanece en `WeatherInitial` (sin petición automática). Si la API REST falla, el panel principal y los movimientos de Firestore operan sin interrupciones.

## Sesión 08 — Panel de Indicadores y Gráficas con `fl_chart` (Cierre D4)

En esta sesión se cerró el **Entregable D4** incorporando una pestaña analítica dedicada (**Panel**, `/dashboard`) dentro del `StatefulShellRoute` junto a **Billetera** (`/home`) y **Perfil** (`/profile`).

### Cálculo Puro en Dominio y Filtros (`DashboardCalculator`)
- **Desacoplamiento del cálculo:** Toda agregación ocurre en `DashboardCalculator.build(...)` dentro de `lib/features/dashboard/domain/`, produciendo un objeto inmutable `DashboardData` (`Equatable`) sin dependencia de widgets ni Firebase.
- **Filtros interactivos:**
  - Por tipo (`DashboardTypeFilter`): *Todos*, *Ingresos*, *Egresos*.
  - Por período (`DashboardPeriodFilter`): *Todo*, *7 días*, *30 días*, *Este mes*.
- **Decisiones de visualización y rendimiento:**
  - Cada gráfica (`PieChart`, `BarChart` y `LineChart`) se envuelve en `RepaintBoundary` para aislar su capa de repintado cuando el usuario desplaza el `ListView` o cambia controles externos.
  - Se emplea una paleta contrastada de 8 tonos diferenciados junto a leyendas textuales explícitas (categoría, monto en soles y porcentaje) para accesibilidad.

### Retos de Ampliación (Sesión 08)
1. **Reto 1 (Curva de saldo acumulado):** `BalancePoint` y `LineChart` cronológico con área sombreada que refleja la evolución del patrimonio neto.
2. **Reto 2 (Comparación mensual de gastos):** Tarjeta `_MonthVariationCard` que calcula la variación porcentual del gasto del mes actual frente al mes anterior, devolviendo `null` («Sin referencia previa») cuando el mes anterior suma `0` para evitar `NaN`/`Infinity`.
3. **Reto 3 (Exportación CSV agregada sin PII):** `DashboardCalculator.toCsv(data)` copia al portapapeles únicamente `categoria,monto_soles,porcentaje`, excluyendo explícitamente `uid`, correos, títulos individuales e identificadores de documentos.

## Sesión 09 — Pruebas, Rendimiento y Seguridad (Entregable D5)

En esta sesión se consolidó la calidad de producción de *Wallet UNSAAC* cumpliendo el **Entregable D5**:

- **Pruebas con `mocktail: ^1.0.5` e integración:** Se incorporaron pruebas con mocks y `verify(...)` sobre `AuthBloc` y `WeatherBloc`, casos borde de `DashboardCalculator`, validación completa de `WeatherFailureReason` y el flujo E2E `integration_test/app_test.dart`.
- **Cobertura real medida (`docs/cobertura.md`):** `79.3%` global (`1 929 / 2 433` líneas en 57 archivos), con `92.9%` en `features/dashboard` y `89.5%` en `features/weather`.
- **Rendimiento y Benchmark (`docs/informe_rendimiento.md`):** `RepaintBoundary` en las 3 gráficas `fl_chart`, `ListView.builder` con `ValueKey` y benchmark real de `DashboardCalculator.build`: **7.64 ms** para 1 000 movimientos y **54.10 ms** para 10 000 movimientos.
- **Seguridad y escaneo de secretos (`docs/seguridad.md`):** Checklist OWASP MASVS + Firebase, escaneo automatizado de 231 archivos e historial completo Git (`0` secretos privados expuestos) y comando de ofuscación `flutter build apk --release --obfuscate --split-debug-info=build/symbols`.

## Sesión 10 — Publicación en Google Play y Cierre (Entregable E4)

En la sesión final de la Unidad II se preparó la aplicación para distribución en Android (versión `10.0.0+10`), asegurando firma digital, aislamiento de entornos, integración continua y documentación completa:

- **Firma condicional y seguridad de credenciales:** `android/app/build.gradle.kts` lee `android/key.properties` si existe (usando `android/keystore/wallet-unsaac.jks`, ambos excluidos por `.gitignore`) y recurre a firma `debug` únicamente si faltan en entornos de desarrollo. Se versionó únicamente `android/key.properties.example`.
- **Reto 2 — Integración Continua (CI):** Pipeline en `.github/workflows/ci.yml` que ejecuta `flutter analyze`, `flutter test --coverage` y compilación condicional del AAB firmado desde GitHub Secrets.
- **Reto 3 — Flavors de entorno (`dev` y `prod`):** Configurados en `android/app/build.gradle.kts` (`pe.edu.unsaac.wallet_unsaac.dev` vs. `pe.edu.unsaac.wallet_unsaac`) combinados con `--dart-define`.
- **Compilación y verificación del App Bundle firmado y ofuscado:**
  ```bash
  flutter build appbundle --release --flavor prod \
    --obfuscate --split-debug-info=build/symbols \
    --dart-define=WEATHER_BASE_URL=https://api.open-meteo.com

  jarsigner -verify -certs build/app/outputs/bundle/prodRelease/app-prod-release.aab
  ```
- **Documentación de cierre (`docs/`):**
  - [Guía de publicación y Seguridad de Datos](docs/publicacion.md)
  - [Checklist de publicación](docs/checklist_publicacion.md)
  - [Manual de usuario](docs/manual_usuario.md) · [Manual técnico](docs/manual_tecnico.md)
  - [Guion de video](docs/guion_video.md) · [Estructura del póster](docs/poster.md)

## Errores frecuentes

| Síntoma | Causa probable | Solución |
|---|---|---|
| «Firebase: no configurado» | Marcadores `REEMPLAZAR_...` | Ejecutar `flutterfire configure`. |
| `FirebaseException: API key not valid` | `applicationId` distinto al registrado | Registrar la app con el mismo `applicationId` y regenerar opciones. |
| La app funciona en debug pero no en release | Falta `INTERNET` en el manifiesto principal | Verificar `android/app/src/main/AndroidManifest.xml`. |
| `UnsupportedError` de plataforma | Se ejecutó en iOS/escritorio | La plantilla es solo Android (decisión de la unidad). |
| Gradle falla por ruta con acentos | Ruta del proyecto con caracteres no ASCII | Mover el proyecto a una ruta ASCII, por ejemplo `~/dev/wallet_unsaac`. |

> Nota de entorno: en algunos equipos con Flutter 3.44.9, `flutter analyze`
> falla si la ruta del proyecto contiene acentos. Es un problema del servidor de
> análisis, no del código. Para verificarlo, copie el proyecto a una ruta ASCII.

## Referencias

- Bloc Library. (2026). *Bloc library documentation*. https://bloclibrary.dev/
- Google. (2026). *Flutter documentation*. https://docs.flutter.dev/
- Google. (2026). *Firebase documentation*. https://firebase.google.com/docs
- Google. (2026). *Build and release an Android app*. https://docs.flutter.dev/deployment/android
- Jiménez, A. (s. f.). *Curso de Flutter con Firebase*. Platzi. https://platzi.com/cursos/flutter-firebase/

## Licencia y uso académico

Material elaborado para el curso IF616BIN de la UNSAAC. El código puede usarse
libremente con fines académicos; se agradece citar la fuente.
