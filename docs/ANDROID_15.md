# Compatibilidad Android 15 (API 35)

## Fuentes y decisiones

- [Android: páginas de 16 KB](https://developer.android.com/guide/practices/page-sizes): validar **todas** las bibliotecas nativas y alineación ZIP por separado; NDK r28 o posterior enlaza para 16 KB por defecto, y AGP 8.5.1+ admite el empaquetado alineado. No garantiza que bibliotecas precompiladas estén alineadas o que funcionen en ejecución. Google indica que, desde el 1 de febrero de 2027, las actualizaciones que no cumplan este requisito no se podrán publicar en Play.
- [Cambios para apps que apuntan a Android 15](https://developer.android.com/about/versions/15/behavior-changes-15): edge-to-edge se impone con target 35. Flutter 3.27 apunta a API 35 por defecto y la app ya solicita edge-to-edge; se deben probar insets reales, teclado, navegación por gestos y tres botones. [Flutter: migración edge-to-edge](https://docs.flutter.dev/release/breaking-changes/default-systemuimode-edge-to-edge).
- [Android: límites de foreground service](https://developer.android.com/develop/background-work/services/fgs/timeout): `dataSync` y `mediaProcessing` tienen límites en segundo plano para target 35; deben respetarse `onTimeout` y restricciones de inicio. Actualmente **no existe foreground service** en Oxinux, por lo que no se promete persistencia en segundo plano. Escoger el tipo correcto para cada operación futura, no suponer que un servicio elimina los límites del sistema.

## Verificación implementada

CI compila APK arm64 de prueba con NDK 28.2 y AGP 8.6.1, comprueba `PT_LOAD` de cada `.so` de 64 bits con `tools/check_elf_16k.py`, y comprueba el alineado de archivos no comprimidos con `zipalign -c -P 16`. Se trata de comprobaciones estáticas, no de aprobación funcional ni de bundles AAB. Release sigue firmado con clave debug. Los informes de CI son la autoridad sobre los resultados de una revisión concreta.

## Pendiente en emulador y dispositivos

1. Probar imágenes oficiales Android 15 de 4 KB y de 16 KB (ARM64 y/o x86_64 según ABI del APK); confirmar `adb shell getconf PAGE_SIZE` y que devuelve 4096 o 16384 respectivamente. No presumir que un emulador etiquetado Android 15 usa 16 KB.
2. Instalar, abrir el shell local, ejecutar comandos y Unicode/ANSI, entrada mediante IME, redimensionar/rotar, verificar edge-to-edge, gestos y navegación de tres botones, y salir durante una lectura PTY.
3. Probar suspensión, reanudación, cierre forzado, redes y espacio lleno al implementar el instalador y servicio. El sistema u OEM puede matar procesos; no prometer sesiones persistentes sin pruebas y recuperación.
4. Revisar compatibilidad de proot, chroot/root, empaquetado por ABI, integridad y AAB cuando esas funciones existan. No modificar configuraciones globales de seguridad o procesos del dispositivo automáticamente.
