# Guía de Publicación en Google Play — Wallet UNSAAC (Sesión 10)

**Estudiante:** Rodriguez Ccoyto, Jairo Jaser (`221451`)  
**Asignatura:** Desarrollo de Software II (`IF616BIN`) — UNSAAC 2026-II  
**Versión de lanzamiento:** `10.0.0+10` (`versionName: 10.0.0`, `versionCode: 10`)  
**Application ID (prod):** `pe.edu.unsaac.wallet_unsaac`  
**Application ID (dev — Reto 3):** `pe.edu.unsaac.wallet_unsaac.dev`

## 1. Generación del Almacén de Claves (`keystore`)

El almacén de claves se genera localmente con `keytool` (JDK 17) y **nunca se sube a Git** (protegido por `.gitignore`):

```bash
keytool -genkeypair -v \
  -keystore android/keystore/wallet-unsaac.jks \
  -storetype JKS \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias wallet-unsaac \
  -dname "CN=Jairo Jaser Rodriguez Ccoyto, OU=EPIIS, O=UNSAAC, L=Cusco, ST=Cusco, C=PE"
```

> **Respaldo obligatorio:** Guarde una copia cifrada de `wallet-unsaac.jks` y de las contraseñas fuera del repositorio. Si el keystore se pierde, Google Play impedirá publicar actualizaciones futuras bajo el mismo `applicationId` (salvo reset con Play App Signing).

## 2. Configuración Local de Credenciales (`android/key.properties`)

Copie la plantilla `android/key.properties.example` hacia `android/key.properties` y complete las contraseñas reales:

```properties
storePassword=<CLAVE_KEYSTORE>
keyPassword=<CLAVE_ALIAS>
keyAlias=wallet-unsaac
storeFile=../keystore/wallet-unsaac.jks
```

La ruta `storeFile=../keystore/wallet-unsaac.jks` se resuelve respecto a `android/app/`. En `android/app/build.gradle.kts`, la firma `release` se activa automáticamente si existe `android/key.properties`.

## 3. Compilación de Release Firmada y Ofuscada (AAB / APK)

### Producción (`flavor prod`) — Android App Bundle para Google Play
```bash
flutter build appbundle --release --flavor prod \
  --obfuscate --split-debug-info=build/symbols \
  --dart-define=WEATHER_BASE_URL=https://api.open-meteo.com
```
- **Artefacto generado:** `build/app/outputs/bundle/prodRelease/app-prod-release.aab`
- **Símbolos de desofuscación:** `build/symbols/app.android-*.symbols` (resguardar fuera de Git para desofuscar reportes de crash).

### Desarrollo (`flavor dev` — Reto 3)
```bash
flutter run --flavor dev \
  --dart-define=WEATHER_BASE_URL=https://api.open-meteo.com
```
El sufijo `.dev` (`pe.edu.unsaac.wallet_unsaac.dev`) permite instalar las variantes `dev` y `prod` simultáneamente en el mismo teléfono sin mezclar datos.

## 4. Verificación de Firma del AAB

```bash
jarsigner -verify -verbose -certs build/app/outputs/bundle/prodRelease/app-prod-release.aab
```
Salida esperada: `jar verified.` firmado con el certificado `CN=Jairo Jaser Rodriguez Ccoyto, OU=EPIIS, O=UNSAAC, L=Cusco, ST=Cusco, C=PE`.

Si se desea generar un conjunto de APKs locales a partir del AAB con `bundletool`:
```bash
java -jar bundletool.jar build-apks \
  --bundle=build/app/outputs/bundle/prodRelease/app-prod-release.aab \
  --output=build/app/outputs/wallet-unsaac.apks \
  --ks=android/keystore/wallet-unsaac.jks \
  --ks-key-alias=wallet-unsaac
```

## 5. Declaración de Seguridad de Datos (Google Play Console)

| Dato tratado | Finalidad | Cifrado en tránsito | Compartido con terceros | Eliminación por el usuario |
|---|---|---|---|---|
| Correo electrónico y nombre | Autenticación (Firebase Auth) | Sí (TLS/HTTPS) | No | Sí |
| Movimientos financieros (título, categoría, monto, fecha) | Funcionalidad principal de billetera (Cloud Firestore aislado por `uid`) | Sí (TLS/HTTPS) | No | Sí (borrado individual o vaciado) |
| Coordenadas aproximadas de Cusco | Consulta bajo demanda del clima (Open-Meteo) | Sí (HTTPS) | No (no vinculada a identidad) | No se almacena en servidor |

## 6. Errores Comunes y Solución

| Error | Causa | Solución |
|---|---|---|
| `Keystore file not found` | Ruta relativa mal ubicada en `key.properties` | Usar `../keystore/wallet-unsaac.jks` (relativa a `android/app/`). |
| `Version code already used` | Se reenvió el mismo `versionCode` a Play Console | Incrementar `+10` -> `+11` en `pubspec.yaml`. |
| `Missing flavor` al compilar | Proyecto con `productFlavors` (`dev`/`prod`) | Indicar `--flavor prod` (o `--flavor dev`). |
| `Missing google-services.json` | Archivo excluido del repo clonado | Descargarlo desde Firebase Console a `android/app/google-services.json`. |
| `IllegalArgumentException: different roots` en Kotlin | En Windows, Pub Cache está en `C:\` y el proyecto en `D:\` | Agregar `kotlin.incremental=false` en `android/gradle.properties`. |
