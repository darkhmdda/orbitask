# Orbitask: guía para Claude

App de tareas en Flutter con Supabase. Funciona en Android, web (GitHub Pages), Linux y Windows. Repo: `darkhmdda/orbitask`.

## Reglas de trabajo

- Todo en **español**: código nuevo, comentarios, commits, PRs y documentación.
- Opinión sincera y sin adulación. Si algo es mala idea, se dice.
- Los nombres que da el usuario se respetan **exactamente** (temas Emilia, Subaru, Asta, Luffy, Goku, Veldora…).
- **Cada cambio va en su propia rama y su PR.** Nunca se hace commit directo en `main`. Claude fusiona sus PR cuando el CI está en verde (ver «Cómo se trabaja»).
- Antes de cada push: `flutter analyze && flutter test` sin errores.
- No se escriben claves ni secretos en el código ni en la documentación. Las claves de Supabase llegan por `--dart-define` (`SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`).
- El keystore de Android **nunca** entra al repo. Vive en los secretos de GitHub (`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`).
- Cada cambio visible se anota en `CHANGELOG.md`, sección `[Sin publicar]`.
- El `README.md` **no** se actualiza en cada cambio. Se espera a que el usuario dé por terminada una tanda de cambios y entonces se actualiza de una vez (funciones, capturas, etc.). Las imágenes se regeneran con los scripts de `docs/readme/tools/`.

## Cómo se trabaja (desde el 10 de diciembre de 2026)

El usuario prueba y confirma; Claude hace el resto:

1. Claude abre el PR con el cambio, su entrada en `CHANGELOG.md` y las notas de la versión de prueba en `release-notes/vX.Y-dev.md`.
2. Con el CI en verde, **Claude fusiona el PR** (autorizado por el usuario). La web se despliega sola (`deploy_web.yml`).
3. Claude lanza los workflows de release (`release_android.yml`, `release_linux.yml`, `release_windows.yml`) con la etiqueta `vX.Y-dev` y *prerelease*. Dejan un **borrador** con los archivos y **las notas ya puestas** desde `release-notes/`.
4. El usuario abre el borrador, pulsa **Publish release**, instala y prueba (Honor con Android, Chromebook con Linux, laptop con Windows) y confirma.
5. Para una **estable**, Claude la prepara igual (versión en `pubspec.yaml`, `[Sin publicar]` → `[X.Y.Z]`, `release-notes/vX.Y.Z.md`, builds sin *prerelease*), pero el usuario solo la publica después de haber confirmado la prueba.

Esta sesión no puede crear, editar ni publicar releases (GitHub responde 403 a la sesión). Por eso las notas van en `release-notes/` y publicar es siempre el clic del usuario.

Al terminar un cambio, además del archivo de notas, entrega el resumen en el chat. Las notas de prueba empiezan por `> ⚠️ **Versión de prueba (pre-release).**`.

## Arquitectura (lo que no hay que romper)

Detalle en `docs/ARQUITECTURA.md`, `docs/SINCRONIZACION.md` y `docs/DATOS_Y_SUPABASE.md`.

- **Base local:** SQLite con el paquete Dart `sqlite3` (FFI). **El código Kotlin nunca abre `orbitask.sqlite`.** Dos copias de SQLite en el mismo proceso corrompen la base ("database disk image is malformed"); ya pasó en la v0.10-dev.
- **Widgets de Android** (`android/app/src/main/kotlin/com/darkhmdda/orbitask/`): la app les pasa las tareas en JSON por el MethodChannel `com.darkhmdda.orbitask/widgets` (`updateWidgets`, `takePendingAction`, `takeWidgetToggles`; de Kotlin a Dart `widgetTasksChanged`). Lo que se marca en el widget se guarda como *toggle* pendiente y lo aplica Dart. Las clases `OrbitaskTodayWidget` y `OrbitaskSummaryWidget` conservan esos nombres para no romper los widgets ya colocados.
- **Sincronización** (`lib/services/cloud_sync_service_native.dart` y `_web.dart`, que reflejan la misma lógica):
  - Gana el último en escribir, según `updated_at`. El trigger `skip_stale_sync_updates` del servidor descarta las filas que no son más nuevas.
  - Realtime aplica cada cambio fila a fila (`applyRemoteChange`). Si no puede, pide una sincronización completa.
  - La subida rápida (`pushLocalChanges`) sube solo lo cambiado desde `cloud_push_watermark`.
  - El **tema** tiene su propia sincronización (`pushTheme` / `applyRemoteTheme`, tabla `user_preferences`) y se aplica con el botón «Aplicar tema».
- **Recordatorios:** `flutter_local_notifications`. Tras sincronizar se recalculan con `ReminderPlan.diff`. El id de notificación es FNV-1a de 31 bits y Kotlin calcula el mismo.
- **Marca:** `branding/build_branding.py` genera todos los iconos y logos (ver `branding/README.md`).

## Entorno

- Flutter estable (el CI usa `channel: stable`); el SDK de Dart pide `^3.13.0`.
- Android: AGP 9.3.1, Kotlin 2.4.20, Gradle 9.5.1, Java 21 en el workflow (el lint de AGP 9.3 falla con Java 17). Son las versiones de la plantilla de Flutter estable; al subir Flutter, mirar `packages/flutter_tools/lib/src/android/gradle_utils.dart`.
- Los APK firmados se compilan **solo en GitHub Actions**, no en local.
- Dependabot agrupa las subidas menores y de parche (`pub-menores`, `actions-menores`). Las mayores llegan por separado y se revisan una a una: leer el changelog y migrar el código si hace falta, como se hizo con `file_picker` 13.

## Pendiente (noviembre de 2026)

1. Acelerar la sincronización de adjuntos: hoy un adjunto nuevo fuerza una sincronización completa al subir y otra al recibir. Subirlo en `pushLocalChanges` y aplicarlo fila a fila al llegar por Realtime.
2. Opcional: mostrar «Sincronizando…» solo cuando hay cambios propios por subir, no en cada sincronización periódica.
3. Opcional: descarga incremental en la sincronización (requiere una migración en Supabase).

## Historia que conviene saber

- **Clave de firma de Android:** la 1.0.0 se firmó con otra clave. Desde las versiones de prueba (y la 1.1.0) se usa la de los secretos de GitHub. **No volver a cambiarla nunca:** Android no instala una actualización firmada con otra clave.
- No existe la release `v1.0.1`: la sección `[1.0.1]` del CHANGELOG se publicó dentro de la 1.1.0.
