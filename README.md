# Oxinux

Proyecto planificado de terminal Android Flutter/Dart con núcleo Rust para BrowKnow Linux. **Estado: preparación del contrato; todavía no existe una aplicación compilable.**

- [Contrato de diseño](docs/DESIGN_CONTRACT.md)
- [Decisiones y bloqueos](docs/DECISIONS.md)
- [Mockup original](docs/reference/term.html)

El desarrollo requiere Flutter, Dart, Rust, Java y Android SDK/NDK. La descarga segura de BrowKnow Linux requiere además un manifiesto auténtico firmado, su clave pública y artefactos accesibles. Las funcionalidades, pruebas, APK y cifras de rendimiento solicitadas siguen pendientes.

La validación y compilación se ejecutarán en GitHub Actions. El workflow actual solo valida documentación; los jobs de Flutter, Rust y Android están pendientes de implementar junto con sus proyectos.

## Plan y estado actual

Véase [el plan de hitos](docs/PLAN.md). La base Flutter incluye navegación y selección de motor y tema en memoria; todavía no incluye núcleo, instalador, terminal real ni persistencia. La configuración Android está versionada con minSdk 26. CI publica APK de prueba arm64; el build release usa firma de depuración y no es apto para distribución.
