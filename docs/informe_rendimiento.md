# Informe de Rendimiento — Wallet UNSAAC (Sesión 09 / Entregable D5)

**Estudiante:** Rodriguez Ccoyto, Jairo Jaser (`221451`)  
**Asignatura:** Desarrollo de Software II (`IF616BIN`) — UNSAAC 2026-II  
**Rama:** `sesion-09`

## 1. Optimizaciones de Interfaz Aplicadas

| Técnica | Ubicación en el proyecto | Impacto esperado |
|---|---|---|
| `RepaintBoundary` en gráficas | `DashboardPage` (`PieChart`, `BarChart`, `LineChart`) | Aísla la capa de rasterización de cada gráfica de `fl_chart`, evitando repintados innecesarios al hacer scroll en el `ListView` o al desplegar un `SnackBar`. |
| `ListView.builder` + `ValueKey(movement.id)` | `WalletHomePage` (historial de movimientos) | Renderizado perezoso de elementos visibles y preservación de identidad en inserciones/eliminaciones optimistas sin reconstruir toda la lista. |
| `BlocSelector` selectivo | `WalletHomePage` (filtro de tipo `MovementFilter`) | Reconstruye únicamente el `SegmentedButton` cuando cambia el filtro, sin repintar `BalanceCard` ni `WeatherCard`. |
| Constructores `const` y desacoplamiento de red | `WeatherCard`, `_KpiCard`, `_LegendDot`, arranque en `WeatherInitial` | Reduce asignaciones por fotograma y evita llamadas HTTP bloqueantes durante el primer renderizado de la pantalla principal. |

## 2. Benchmark Real de `DashboardCalculator.build` (Reto 2)

Se ejecutó la prueba de rendimiento determinista `test/dashboard_benchmark_test.dart` midiendo el cálculo completo de KPIs, distribución por categoría, cubetas mensuales, variación mensual (Reto 2) y serie cronológica de saldo acumulado (Reto 1) con `Stopwatch`:

| Volumen de movimientos | Tiempo medido (Dart VM) | Presupuesto 60 FPS (16.6 ms) | Conclusión técnica |
|---|---|---|---|
| **1 000 movimientos** | **7.64 ms** (categorías=7, meses=7) | Dentro de 1 fotograma | **No requiere `compute()`**: el costo de serializar 1 000 objetos entre *Isolates* supera el beneficio. |
| **10 000 movimientos** | **54.10 ms** (categorías=7, meses=12) | Excede 1 fotograma (~3.2 frames) | **Se recomienda `compute()`** (o paginación mensual en Firestore) si la cuenta supera ~3 000 registros activos. |

## 3. Hallazgos Priorizados y Plan de Mejora

1. **Prioridad Baja — Carga masiva (> 3 000 registros):** Aunque un estudiante típico registra entre 30 y 300 movimientos por semestre (< 3 ms), para volúmenes históricos mayores conviene limitar la consulta inicial con `watchMonth()` (ya disponible en `WalletRepository`) o mover `DashboardCalculator.build` a `compute()`.
2. **Prioridad Baja — Modo Profile en dispositivo físico:** Las métricas de *jank* y GPU rasterization deben validarse en compilación `--profile` (nunca en `--debug`) sobre Android real mediante Flutter DevTools Performance.
3. **Prioridad Media — Optimización de `BalanceCard`:** Evaluar extracción de estilos estáticos para reducir reconstrucciones cuando cambia solo el estado de guardado (`isSaving`).
