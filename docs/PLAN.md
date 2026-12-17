# Plan de desarrollo

El contrato visual es `DESIGN_CONTRACT.md` y la referencia es `reference/term.html`. No se avanza de hito si la entrega anterior falla sus criterios de salida en CI. Las cifras y operaciones reales no se reemplazan por simulaciones en producción.

## M1 — Contrato y base Flutter

- Consolidar tokens, semántica, rutas y discrepancias del mockup.
- Inicializar proyecto Android, empaquetar fuentes y construir tema, navegación y primitivas.
- Completar las ocho pantallas con estados de desarrollo claramente identificados; capturar el HTML sin chrome de dispositivo y comparar los goldens con Flutter.
- Salida: formato, análisis, pruebas y goldens aprobados en CI; navegación y diseño revisados. La base inicial de este cambio **no cumple todavía** el criterio de salida.

## M2 — Núcleo, bridge y terminal

- Workspace Rust, errores y bridge fRB; PTY y parser ANSI con pruebas de fixtures.
- Terminal con IME, scrollback, sesiones, teclas y mediciones reales.
- Salida: sesión `sh` real y pruebas ANSI en CI, más evaluación en Android.

## M3 — Instalación verificable

- Manifest firmado, verificación Ed25519 y SHA-256, HTTPS, espacio, extracción segura, descarga resumible y estados persistentes.
- UI conectada a eventos y errores reales.
- Salida: instalación y reanudación reales; requiere fuentes y clave pública auténticas de BrowKnow.

## M4 — Motores y ciclo de vida

- proot por ABI; chroot tras consentimiento y verificación de root; montajes y limpieza.
- Servicio foreground, sesiones y wake-lock; validar 16 KB y dispositivos de las tres ABI.
- Salida: distro real funcionando en proot y chroot, este último en un dispositivo rooteado.

## M5 — Personalización y gestión

- Persistencia, temas, preferencias, snapshots, restauración y borrado con deshacer.
- Salida: pruebas de estado y goldens de los cuatro temas.

## M6 — Endurecimiento y publicación

- Diagnósticos, seguridad, accesibilidad, mediciones de rendimiento, documentación de build y release.
- Salida: checklist completo y APK validado en dispositivos; CI por sí solo no demuestra rendimiento ni funcionamiento en hardware.

## Infraestructura CI

GitHub Actions ejecutará formato y análisis Dart, pruebas Flutter, formato/clippy/tests Rust y compilación Android conforme existan los componentes. Los goldens no se habilitarán como gate hasta disponer de referencias reproducibles y revisadas. Los workflows no simularán éxito de componentes ausentes. El proyecto Android de esta etapa se genera en el runner con `flutter create` antes del build; se sustituirá por configuración Android versionada al integrar NDK, ABIs, permisos y servicio.
