# Estructura del Póster Académico — Wallet UNSAAC

**Formato sugerido:** A1 vertical (594 × 841 mm) · Paleta institucional UNSAAC (`#002855`, `#7A1C1C`, `#F8FAFC`)

## Bloque 1 — Encabezado Institucional
- **Título:** *Wallet UNSAAC: Billetera Estudiantil Reactiva con Firebase, APIs REST y Analítica Financiera*
- **Autor:** Rodriguez Ccoyto, Jairo Jaser (`221451`) — EPIIS, UNSAAC (`IF616BIN`, 2026-II)
- **Docente:** Mtro. Ing. Yover Collantes Valer

## Bloque 2 — Problema y Solución
- **Problema:** Los estudiantes universitarios carecen de una herramienta ligera, privada y multiplataforma para registrar ingresos/egresos diarios y visualizar su comportamiento mensual.
- **Solución:** Aplicación Flutter Material 3 con arquitectura limpia por capas, persistencia segura por usuario en Cloud Firestore, consumo resiliente de APIs REST y panel analítico interactivo.

## Bloque 3 — Arquitectura Técnica
- **Estado y Navegación:** `flutter_bloc` (`AuthBloc`, `MovementsBloc`, `WeatherBloc`, `ThemeCubit`, `PrivacyCubit`) + `GoRouter` (`StatefulShellRoute`: Billetera, Panel, Perfil).
- **Datos y Seguridad:** Cloud Firestore (`users/{uid}/transactions` validado por `firestore.rules`), Open-Meteo + Frankfurter API con reintento acotado, `--dart-define` y exportación CSV sin PII.

## Bloque 4 — Evidencias Visuales y Métricas Verificadas
- Capturas reales de: **Billetera + Clima**, **Panel Financiero (`PieChart`, `BarChart`, `LineChart`)** y **Simulador de Reglas Firestore**.
- **Calidad:** `0` observaciones (`flutter analyze`), `137 / 137` pruebas + E2E, **79.3%** de cobertura real, benchmark `7.64 ms` (1 000 mov.) y **0 secretos privados** en Git.
- **Publicación:** `app-prod-release.aab` v`10.0.0+10` firmado con keystore RSA-2048 y ofuscado + CI en GitHub Actions.

## Bloque 5 — Código QR y Repositorio
- **Repositorio GitHub:** `https://github.com/Jairo221451/wallet-unsaac-jairo-rodriguez` (ramas `main`, `sesion-02` .. `sesion-10`).
