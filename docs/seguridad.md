# Auditoría y Lista de Verificación de Seguridad — Wallet UNSAAC (Sesión 09 / Entregable D5)

**Estudiante:** Rodriguez Ccoyto, Jairo Jaser (`221451`)  
**Asignatura:** Desarrollo de Software II (`IF616BIN`) — UNSAAC 2026-II  
**Rama:** `sesion-09`

## 1. Lista de Verificación OWASP MASVS y Firebase

| Control de seguridad | Estado | Evidencia en el repositorio |
|---|---|---|
| Aislamiento de datos por usuario en Cloud Firestore | **Cumplido** | `firestore.rules` exige `request.auth != null && request.auth.uid == userId` en `/users/{userId}/transactions/{transactionId}` (verificado en Simulador de Reglas). |
| Validación de esquema y tipos en servidor | **Cumplido** | `firestore.rules` valida `hasOnly([...])`, `title` (1..120), `category` (<=60), `amount > 0`, `type in ['income', 'expense']` y `date is timestamp`. |
| Credenciales y claves privadas fuera de Git | **Cumplido** | `.gitignore` excluye `google-services.json`, `GoogleService-Info.plist`, `key.properties`, `*.jks` y `*.keystore`. |
| Configuración de API externa sin secretos incrustados | **Cumplido** | `ApiConfig` inyecta `WEATHER_BASE_URL` y `WEATHER_API_KEY` mediante `String.fromEnvironment` (`--dart-define`). |
| Comunicación cifrada sobre HTTPS | **Cumplido** | Open-Meteo (`https://api.open-meteo.com`), Frankfurter (`https://api.frankfurter.dev`) y SDK de Firebase emplean TLS/HTTPS; sin tráfico cleartext. |
| Privacidad en exportación CSV (sin PII) | **Cumplido** | `DashboardCalculator.toCsv` exporta únicamente `categoria,monto_soles,porcentaje`, excluyendo `uid`, correo y títulos personales. |
| Sin registros (`print`/`debugPrint`) de tokens o contraseñas | **Cumplido** | Revisión estática de `lib/`: ninguna contraseña, token Bearer ni UID sensible se escribe en consola en producción. |
| Manejo seguro de errores HTTP y Auth | **Cumplido** | `FirebaseAuthErrorMapper` y `OpenMeteoWeatherRepository` traducen fallos técnicos a mensajes en español sin filtrar trazas internas ni cabeceras. |

## 2. Resultado del Escaneo Automatizado de Secretos (Reto 3)

Escaneo ejecutado sobre todos los archivos rastreados (`git ls-files`) y todo el historial de commits (`git log --all`):

- **Archivos rastreados analizados:** `231`
- **Archivos sensibles rastreados (`google-services.json`, `.jks`, `.keystore`, `key.properties`):** `0`
- **Archivos sensibles en el historial completo de Git (`--all`):** `0`
- **Claves privadas PEM / tokens Bearer / PAT hardcodeados:** `0`
- **Observación documentada (`lib/firebase_options.dart:24,34`):** Se detectaron únicamente los identificadores públicos `apiKey` de cliente Android/Web generados por Firebase (`AIza...`). Según la documentación oficial de Google Firebase, estas claves identifican al proyecto cliente y **no otorgan acceso administrativo**; la seguridad real recae en Firebase Authentication, las reglas `firestore.rules` y las restricciones de aplicación/SHA-1 en Google Cloud Console.

## 3. Ofuscación y Compilación de Release

Para proteger la simbología Dart en compilaciones de distribución Android se documenta el comando oficial de release con símbolos separados:

```bash
flutter build apk --release --obfuscate --split-debug-info=build/symbols
```

Los archivos de símbolos generados en `build/symbols` (`app.*.symbols`, `app.*.map.json`) permanecen excluidos del repositorio mediante `.gitignore` y deben resguardarse de forma segura para desofuscar reportes de fallos (*crash reports*).
