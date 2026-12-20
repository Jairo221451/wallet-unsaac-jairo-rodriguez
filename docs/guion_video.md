# Guion de Video de Demostración (E4) — Wallet UNSAAC

**Duración objetivo:** 4 minutos (rango permitido: 3 a 5 minutos)  
**Expositor:** Rodriguez Ccoyto, Jairo Jaser (`221451`)

| Segmento | Tiempo | Contenido visual en pantalla | Puntos clave a explicar |
|---|---:|---|---|
| **1. Presentación y problema** | 0:00 – 0:30 | Portada / app abierta en `/login` | Necesidad de control financiero personal para estudiantes UNSAAC con privacidad, nube y analítica clara. |
| **2. Autenticación y rutas protegidas** | 0:30 – 1:15 | Login en vivo -> redirección automática a `/home` | `AuthBloc` + Firebase Auth + guardián `redirect` de `GoRouter` (`StatefulShellRoute` de 3 pestañas). |
| **3. Billetera CRUD y API REST** | 1:15 – 2:15 | Registro de egreso, búsqueda, modo privacidad y `WeatherCard` | Sincronización en tiempo real con Cloud Firestore (`users/{uid}/transactions`), deshacer borrado y tarjeta de clima desacoplada con caché *Desactualizado*. |
| **4. Panel Financiero (`fl_chart`)** | 2:15 – 3:05 | Pestaña `/dashboard`: filtros, `PieChart`, `BarChart`, `LineChart` y CSV | Agregación pura en `DashboardCalculator`, variación mensual sin div/0, `RepaintBoundary` y CSV sin PII. |
| **5. Calidad, seguridad y AAB firmado** | 3:05 – 4:00 | Terminal con `flutter analyze`, `137` tests, cobertura `79.3%`, `firestore.rules` y `app-prod-release.aab` verificado | `mocktail`, benchmark `7.64 ms` (1k), escaneo de 0 secretos y firma criptográfica lista para Google Play. |
