# Checklist de Publicación — Wallet UNSAAC (Sesión 10)

| N.º | Verificación | Estado | Evidencia / Ubicación |
|---:|---|---|---|
| 1 | `versionName` y `versionCode` actualizados (`10.0.0+10`) | [x] Cumplido | `pubspec.yaml` |
| 2 | Almacén de claves `wallet-unsaac.jks` generado localmente | [x] Cumplido | `android/keystore/wallet-unsaac.jks` (no versionado) |
| 3 | Plantilla `android/key.properties.example` en Git | [x] Cumplido | `android/key.properties.example` |
| 4 | `.gitignore` protege `key.properties`, `keystore/`, `*.jks`, `google-services.json`, `build/symbols/` | [x] Cumplido | Verificado con `git check-ignore -v` |
| 5 | Firma `release` condicional en Gradle (`build.gradle.kts`) | [x] Cumplido | `android/app/build.gradle.kts` |
| 6 | Flavors `dev` y `prod` configurados (Reto 3) | [x] Cumplido | `productFlavors` en `android/app/build.gradle.kts` |
| 7 | AAB release compilado y ofuscado con símbolos separados | [x] Cumplido | `build/app/outputs/bundle/prodRelease/app-prod-release.aab` + `build/symbols/` |
| 8 | Firma criptográfica del AAB verificada con `jarsigner` | [x] Cumplido | `jarsigner -verify -certs` (`jar verified.`) |
| 9 | Análisis estático limpio y 137 pruebas unitarias/widget + E2E en verde | [x] Cumplido | `flutter analyze` (0 issues) y `flutter test` (137/137) |
| 10 | Reglas `firestore.rules` publicadas y verificadas en Simulador | [x] Cumplido | Aislamiento por `request.auth.uid == userId` |
| 11 | Escaneo de secretos en árbol e historial Git (`0` secretos privados) | [x] Cumplido | `docs/seguridad.md` |
| 12 | Pipeline de Integración Continua (Reto 2) configurado | [x] Cumplido | `.github/workflows/ci.yml` |
| 13 | Manual de usuario, manual técnico, guion y póster documentados | [x] Cumplido | `docs/manual_*.md`, `docs/guion_video.md`, `docs/poster.md` |
| 14 | Pista interna en Google Play Console | [ ] Opcional (requiere cuenta de desarrollador US$25 o cuenta docente) | Guía paso a paso y tabla de Seguridad de Datos listas en `docs/publicacion.md` |
