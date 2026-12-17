# Contrato de diseño BrowKnow

Fuente: `reference/term.html`, copia del adjunto recibido. Es un mockup interactivo, no una implementación ni una prueba de rendimiento. El texto y las medidas del mockup se deben contrastar con las instrucciones del proyecto antes de implementar.

## Tokens CSS `:root`

Los valores son literales; dp es el equivalente previsto para longitudes de pantalla. Las variables del chrome web no se trasladan al dispositivo.

| Token | Valor exacto | Uso / equivalente Flutter |
|---|---|---|
| `--bg` | `#070B0A` | fondo del documento; no confundir con scaffold |
| `--bg2` | `#0A100E` | fondo secundario |
| `--sur` | `#101714` | superficie baja |
| `--sur2` | `#151E1A` | tarjetas |
| `--elev` | `#1B2620` | superficie elevada |
| `--line` | `#24312A` | borde tenue |
| `--line2` | `#31423A` | borde de tarjeta |
| `--txt` | `#E9F5EE` | texto principal |
| `--mut` | `#93A89C` | texto secundario |
| `--dim` | `#5F7268` | texto atenuado |
| `--ok` | `#34D97B` | estado correcto |
| `--warn` | `#FFB020` | aviso / root |
| `--err` | `#FF5C5C` | error / peligro |
| `--info` | `#38E1FF` | información |
| `--mag` | `#FF4FA3` | magenta |
| `--rust` | `#FF6A3D` | identificación Rust |
| `--acc` | `#3BFF8B` | acento primario |
| `--acc2` | `#38E1FF` | acento secundario |
| `--acc-ink` | `#03130A` | texto sobre acento |
| `--term-bg` | `#0A120D` | fondo terminal |
| `--acc-08` | `rgba(59,255,139,.08)` | color de acento con alfa para fondos, bordes y sombras |
| `--acc-14` | `rgba(59,255,139,.14)` | color de acento con alfa para fondos, bordes y sombras |
| `--acc-35` | `rgba(59,255,139,.35)` | color de acento con alfa para fondos, bordes y sombras |
| `--acc-55` | `rgba(59,255,139,.55)` | color de acento con alfa para fondos, bordes y sombras |
| `--r` | `20px` | radio de tarjeta |
| `--fs` | `1` | escala tipográfica |
| `--sp` | `1` | densidad de espaciado |
| `--glow` | `.6` | intensidad CRT |
| `--lh` | `1.4` | interlineado terminal |
| `--term-op` | `.94` | opacidad terminal |
| `--head-h` | `64px` | chrome web decorativo, no replicar |
| `--stick-h` | `150px` | chrome web decorativo, no replicar |
| `--sg` | `'Space Grotesk',system-ui,sans-serif` | familia UI |
| `--jm` | `'JetBrains Mono',ui-monospace,Menlo,monospace` | familia monoespaciada |

`tokensJSON()` y `buildDart()` usan como fondo de aplicación `#0A0F0D`, distinto de `--bg` del documento (`#070B0A`). Las superficies del export son `#151E1A`, `#1B2620` y borde `#31423A`. El texto sobre CTA proviene de `ink` de la semilla, no de `tinta` de fondo.

## Semillas `THEMES`

| Tema | Acento | Acento 2 | Tinta sobre acento | Fondo terminal |
|---|---|---|---|---|
| Fósforo | `#3BFF8B` | `#38E1FF` | `#03130A` | `#0A120D` |
| Ámbar CRT | `#FFB020` | `#FF6A3D` | `#1A0E00` | `#120E07` |
| Plasma | `#FF4FA3` | `#9D6BFF` | `#1A0410` | `#120A10` |
| Hielo | `#38E1FF` | `#7CFFB2` | `#031014` | `#081014` |

## Export y tipografía

`tokensJSON()`: radio de tarjeta 20, botón `radio × 0.7`, chip 99; rejilla 8 y densidad 1. Familias Space Grotesk y JetBrains Mono; display 28, título 20, cuerpo 13.5, mono 12.5, caption 10.5, todos escalados por `fs`. Cursor inicial `block`, scanlines activas y motor inicial `proot`. `buildDart()` proporciona la base de colores, Material 3, slider, navegación, chips, progreso y estilo mono; no es código Dart compilable directamente (por ejemplo usa expresiones no constantes en campos `const`). Adaptar, no copiar literalmente.

## Mapa CSS → Flutter del mockup

| CSS / mockup | Flutter |
|---|---|
| linear-gradient | BoxDecoration · LinearGradient |
| border 1px + radius | Border.all + BorderRadius.circular |
| box-shadow / glow | BoxShadow · TextStyle.shadows |
| letter-spacing | TextStyle.letterSpacing |
| scanlines CRT | CustomPainter (líneas cada 3 px) |
| opacidad del fondo | Color.withOpacity(op) |
| scrollbar fina | Scrollbar(thickness: 4, thumbColor) |
| switch / slider / seg | Switch.adaptive · Slider · SegmentedButton |
| tab bar inferior | NavigationBar + NavigationDestination |
| cursor parpadeante | AnimationController + AnimatedOpacity |

## Pantallas, rutas y árboles

Los snippets originales `DART.d01` … `DART.d08` y los chips de widgets están íntegros en la fuente. Son árboles orientativos: contienen datos simulados, y no sustituyen a los contratos de datos reales.

| Ruta | Pantalla | Árbol / chips |
|---|---|---|
| `/splash` | Arranque del núcleo | Center + Column; AnimatedOpacity; LinearProgressIndicator; Future.wait |
| `/onboarding` | Bienvenida | PageView; Text.rich + glow; FilledButton + gradiente; AnimatedContainer dots |
| `/motor` | Elección de motor | tarjetas de selección, Riverpod, AnimatedContainer, aviso root |
| `/instalar` | Instalación | StreamBuilder; pasos; selector de mirror; barra y log |
| `/terminal` | Terminal | RepaintBoundary; ListView.builder; SelectionArea; teclas extra |
| `/apariencia` | Apariencia | GridView; sliders; SegmentedButton; switches; paleta |
| `/distros` | Distros y sesiones | ListView; SnackBar + undo; Stack storage bar; badges |
| `/ajustes` | Ajustes del núcleo | ListView; CustomPainter sparkline; AlertDialog; SegmentedButton |

Navegación inferior, en orden: Terminal · Distros · Temas · Ajustes. No replicar marco, isla, hora, barra de gestos ni rejilla decorativa; usar edge-to-edge y SafeArea. La referencia HTML no es por sí sola una captura golden: hay que aislar cada pantalla, cargar fuentes y fijar estado, viewport y animaciones antes de comparar.

## Capturas de referencia en CI

El workflow `Referencias HTML` produce 64 imágenes 360×760 (ocho pantallas, cuatro temas y dos escalas) y un manifiesto con hashes. El reloj de demo se congela; se usan las fuentes locales y se elimina el chrome de dispositivo y la rejilla. El resultado no sustituye a capturas Flutter ni certifica coincidencia; debe revisarse la normalización de insets y los estados simulados antes de adoptar tolerancias o un gate de goldens.
