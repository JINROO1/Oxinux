# Decisiones y bloqueos

## 2026-12-17 — Preparación del contrato, sin simulación de funciones reales

- Se conserva el mockup recibido en `reference/term.html` sin sus delimitadores Markdown externos. Se distinguen el fondo del documento y el fondo exportado para la aplicación.
- El repositorio inicial solo contenía `README.md`. No hay Flutter, Dart, Rust, Java ni SDK/NDK Android disponibles en el entorno. No se ha validado ningún código, APK, golden ni presupuesto de rendimiento. No se declara completado M1.
- El mockup muestra datos de ejemplo (versión, rootfs, descarga, métricas y distros). No se tratarán como datos reales de producción.
- El HTML fija superficies del export incluso al cambiar de semilla; la especificación del usuario pide derivarlas del acento. Antes de cerrar goldens multitema debe documentarse una fórmula de derivación y compararse contra el mockup. No hay captura comparativa todavía.
- El HTML no aporta un manifiesto de distribución verificable, URL de rootfs, hashes reales ni clave pública Ed25519 de confianza. No se inventarán: M3/M4 dependen de recibir o identificar una fuente auténtica.
- Las fuentes del mockup se cargan desde Google Fonts. Los TTF locales, su licencia y las capturas de referencia aún deben incorporarse y verificarse.

## 2026-12-17 — Validación y compilación mediante GitHub Actions

Por indicación del usuario, las pruebas y compilaciones se ejecutarán mediante workflows de GitHub Actions. El workflow inicial `contract.yml` solo comprueba la presencia de tokens y rutas en el contrato: no prueba Flutter ni Rust y no implica que M1 esté terminado. A medida que existan los proyectos se añadirán los jobs reales de formato, análisis, pruebas, goldens y compilación de APK; no se declararán verdes sin ejecuciones de CI. La primera ejecución requiere publicar estos cambios en la rama de la sesión.

## 2026-12-17 — Primera base de M1

Se añade una base de navegación y tema, no una implementación fiel completa. No se simulan el core, el instalador, la terminal, ni distros o métricas. Aún faltan fuentes locales, persistencia, componentes y pantallas fieles, Android versionado y goldens. Las superficies permanecen como en el export Fósforo, no derivadas por tema; por eso la adaptación visual multitema sigue pendiente. El workflow genera Android en el runner temporalmente; el APK release generado usa la configuración de firma predeterminada de Flutter y no es un artefacto listo para publicación. Ningún resultado de CI se ha validado todavía.

## Fuentes y primitivas iniciales

Se incorporan Space Grotesk y JetBrains Mono variables junto con sus licencias OFL desde el repositorio google/fonts. La familia de UI se configura localmente, sin depender de descarga en ejecución. El selector de motor incorpora tarjetas y CTA con gradiente basados en el mockup; todavía no incluye detección `su`, persistencia ni captura comparativa, y por sí solo no completa la pantalla de M1.

## Pantalla de apariencia en M1

Se sustituye la lista de semillas por una cuadrícula seleccionable y se añade escala de fuente y restablecimiento en memoria. Los controles de terminal aún no se ofrecen como funcionales: faltan el terminal real y la persistencia. La escala modifica la tipografía del tema y componentes adaptados; la fidelidad y accesibilidad de todas las pantallas aún requieren pruebas y goldens.

## Persistencia inicial

El motor, la semilla y la escala de fuente usan claves versionadas de SharedPreferences y se restauran al iniciar. Las escrituras se serializan y los errores se muestran en la interfaz. El resto de preferencias y migraciones todavía están pendientes; la escala actual sigue el rango del slider de 12 a 17 px del mockup. La persistencia no habilita motores ni instalaciones aún no implementados.

## Bienvenida de tres páginas

La bienvenida usa PageView, indicadores y mini-terminal claramente identificada como demo. El HTML solo especifica el contenido detallado de la primera hoja; las otras dos se basan en las funciones ya descritas en el mismo mockup. Todavía falta comparar capturas y completar sus detalles visuales.

## Referencias HTML reproducibles

El workflow `Referencias HTML` captura las ocho pantallas para cuatro temas y escalas 1.00 y 1.25 como artefacto temporal. Congela el reloj de la demo, carga fuentes locales y elimina marco, isla, barra de estado simulada, gestos y rejilla. La captura no incluye una barra de sistema Android real: la comparación futura tendrá que normalizar los insets de Flutter. Los estados y métricas mostrados son los del mockup, no datos reales. Estas imágenes todavía requieren revisión; no son goldens Flutter ni se ha definido tolerancia o gate comparativo.

## Arranque sin núcleo

La composición inicial incorpora logo, tarjeta de estado y CTA inspirados en el mockup. Hasta conectar el bridge real se muestran «No disponible» y «Sin comprobar», sin porcentaje ni checks falsos, y se permite continuar manualmente a la bienvenida. La navegación automática y las comprobaciones auténticas siguen pendientes; todavía no hay comparación golden.

## Estado inicial de instalación

La pantalla de instalación muestra la distro, el motor seleccionado y las cuatro etapas en espera sin inventar URL, progreso ni métricas. El mirror no es seleccionable hasta disponer del manifiesto auténtico. La etiqueta compartida refleja el motor elegido en instalación, terminal, distros y ajustes; indica requisito de root, no una verificación de root. El instalador real y sus controles siguen pendientes de M3/M4.

## Configuración Android versionada y APK de prueba

Se generó la plataforma Android inicial mediante Flutter 3.27.4 en CI y se incorporó al repositorio con `minSdk = 26`, aplicación `dev.browknow.oxinux` y permiso INTERNET. CI ya no ejecuta `flutter create` para cada build y publica APK arm64 debug y release como artefactos de prueba. El release sigue firmado con la clave de depuración generada por el runner: **no es publicable ni una firma de producción**. El target/compile SDK siguen los valores de Flutter 3.27.4; será necesario actualizarlos y verificar compatibilidad antes del release. NDK, splits ABI, 16 KB y servicio foreground siguen pendientes.

## Comparación visual diagnóstica

CI genera capturas Flutter y las compara con las 64 referencias HTML, produciendo un informe con diferencias amplificadas y error medio por canal. No se define un umbral ni se considera un golden aprobado: el HTML contiene datos simulados, Flutter presenta estados incompletos y la comparación de insets y tipografía aún requiere revisión. El workflow falla si faltan imágenes o no tienen dimensiones esperadas, no por discrepancias visuales; el gate de fidelidad real sigue pendiente.

## Ajustes de apariencia ampliados

Interlineado, opacidad, forma de cursor, scanlines, ligaduras y háptica se guardan con claves versionadas junto al tema. La vista previa identificada como demo refleja las opciones gráficas; la vibración queda guardada para la futura terminal y todavía no se ejecuta al teclear. La paleta copia colores al portapapeles. No hay un PTY ni terminal real en esta etapa y no se declara completado M1.

## Scrollbars y controles de apariencia

Se aplica un comportamiento de scroll compartido con scrollbar de 4 dp y color derivado del acento, también en las capturas Flutter del informe diagnóstico. Las pruebas comprueban el scroll y la interacción de cursor, scanlines y restablecimiento. La verificación visual y de accesibilidad en dispositivos reales sigue pendiente.

## Estados de Distros y Ajustes

Las pantallas incluyen tarjetas de almacenamiento y núcleo explícitamente no disponibles, sin cifras ni versiones de ejemplo. La selección de motor sigue activa y compartida; el borrado se muestra deshabilitado hasta contar con una implementación segura y confirmación real. Wake-lock, ahorro y autoinicio no se simulan. Las vistas no sustituyen la gestión real ni completan M5.

## Terminal sin PTY

Se añade la composición de terminal vacía con motor, viewport, scanlines y fila de teclas ocultable. Las teclas y la creación de sesión están deshabilitadas hasta contar con PTY; no se muestran procesos, arquitectura ni latencia inventados. Esta vista no implementa el IME ni sustituye el hito M2.

## Validación del flujo M1

Se añade una prueba del flujo de navegación con persistencia de motor y tema. El gesto Atrás vuelve de instalación a motor y de motor a bienvenida, evitando abandonar el flujo sin añadir chrome al mockup. El informe visual publica promedios diagnósticos por pantalla; no se eleva a gate ni se declara M1 completo sin validar referencias y tolerancia.

## Comparación de Motor con referencia

Se revisaron las capturas `s03-fosforo-1.00` del [informe diagnóstico de CI](https://github.com/JINROO1/Oxinux/actions/runs/50079331589): el CTA aparecía demasiado alto, la cabecera tenía escala/peso distintos y faltaban contenedores de iconos y badges. Se ajustan la composición, los tokens y el pie fijo con scroll para tamaños grandes. El harness de capturas carga Material Icons localmente; antes mostraba glifos cuadrados que no reflejaban el APK. La tarjeta mantiene «Root» en vez de «Root + Magisk», pues Magisk no es requisito universal para chroot. No se considera M1 aprobado sin revisar los nuevos diffs y el resto de pantallas.

## Aislamiento y cobertura de capturas diagnósticas

Cada captura Flutter parte de un árbol y contenedor de estado nuevos para impedir que el scroll o las preferencias temporales de otra combinación contaminen el informe. El comparador comprueba las 64 combinaciones únicas, metadatos y SHA-256 de las referencias HTML antes de comparar; estas comprobaciones validan integridad y cobertura, no equivalencia visual ni estados. La matriz sigue siendo diagnóstica: los estados simulados del HTML no se corresponden aún con estados funcionales de Flutter.

## Inicio de M2 con M1 aún abierto

Se adelanta el núcleo de M2 en paralelo, sin declarar cumplida la salida de M1: `bk-core` incorpora una sesión PTY local real y decodificación incremental de eventos ANSI, ambas verificadas en CI de Linux. El parser aún no es un emulador de pantalla y no procesa todas las secuencias; no hay bridge generado, IME, integración Android ni sesión visible en Flutter. `portable-pty` 0.8.1 y `vte` 0.13.1 son dependencias iniciales fijadas; quedan pendientes auditoría de dependencias, builds Android y prueba en dispositivo. El comando se pasa como ejecutable y argumentos, no como cadena interpretada implícitamente por un shell.

## Modelo de pantalla y ciclo de vida PTY iniciales

El núcleo incluye una cuadrícula acotada con historial, cursor, saltos, borrado y una selección limitada de colores ANSI; captura secuencias parciales sin perder estado. Es un subconjunto, no un emulador VT completo: faltan ancho Unicode y combinantes, pantalla alternativa, colores extendidos, redimensionamiento del buffer y otras secuencias. No se presenta aún como terminal funcional en Flutter. El cierre de sesión intenta terminar y recoger el proceso hijo inmediato; no gestiona todavía grupos de procesos ni procesos descendientes y debe ejecutarse fuera del hilo de interfaz. CI usa `Cargo.lock`.

## Bridge inicial de terminal

Se prepara una API fRB 2.7.0 con un handle opaco de PTY, lectura y escritura de bytes acotadas, redimensión y cierre explícito. La lectura bloqueante debe ejecutarse en un worker y usa un lock separado para permitir escritura o cierre concurrentes. La API ejecuta un programa local, no afirma iniciar BrowKnow ni proot; faltan empaquetado Android con cargokit, integración Flutter y validación en dispositivo. No acepta cadenas de comandos interpretadas implícitamente. El cierre solo controla el proceso hijo inmediato. Dart y Rust se fijan a la misma versión de fRB para evitar incompatibilidad de código generado.

La prueba de integración del bridge carga la biblioteca Rust de Linux en Dart, abre `/bin/sh` por PTY, escribe y lee un marcador real y cierra la sesión. Esta prueba no demuestra funcionamiento en Android ni carga desde el APK; el empaquetado nativo y la interfaz continúan pendientes.

## Integración de compilación Android con cargokit

La app incorpora una copia con licencia de cargokit correspondiente a fRB 2.7.0 y configura Gradle para compilar `bk_bridge`. CI verifica que los APK de prueba incluyen la biblioteca arm64. Esto no demuestra ejecución en un dispositivo ni soporte de páginas de 16 KB; tampoco convierte el shell local en BrowKnow/proot.

## Shell local separado de BrowKnow

Se incorpora xterm.dart 4.0.0 para renderizado ANSI e IME en una pantalla de shell local de Android, accesible con una acción explícita y rotulada como distinta de BrowKnow, proot y chroot. Esta sesión usa el PTY del bridge y `/system/bin/sh`; no instala una distro ni requiere root. El estado, integración visual, teclado, cierre y comportamiento del proceso en Android aún necesitan validación en dispositivo; xterm y sus dependencias requieren auditoría antes del release.

La primera compilación Android de `portable-pty` 0.8.1 falló porque su dependencia `serial` arrastra `termios` 0.2.2, sin configuración Android. Se intenta actualizar a 0.9.0, que sustituye `serial` por `serial2`; esta actualización está sujeta a compilación y pruebas de CI, no se considera validada por el cambio de versión.

## Android 15 y páginas de 16 KB

Se adopta NDK 28.2 y AGP 8.6.1/Gradle 8.7 según la [guía oficial de 16 KB](https://developer.android.com/guide/practices/page-sizes); se agrega auditoría estática por ELF64 y `zipalign` para los APKs. El plan y la evidencia están en `ANDROID_15.md`. Se mantienen limitaciones de dispositivo, firma, AAB y servicios foreground: una comprobación de alineación no demuestra funcionamiento en Android 15.
