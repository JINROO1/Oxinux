# Oxinux

Base Flutter para una futura terminal Android BrowKnow Linux con núcleo Rust. **Estado: M1 en desarrollo; la aplicación compila, pero todavía no ejecuta Linux.**

- [Plan de hitos](docs/PLAN.md)
- [Contrato de diseño](docs/DESIGN_CONTRACT.md)
- [Decisiones y bloqueos](docs/DECISIONS.md)
- [Mockup original](docs/reference/term.html)

La base incluye ocho rutas iniciales, bienvenida, selección de motor y tema y persistencia parcial de preferencias. Aún no hay núcleo Rust, instalador funcional, terminal real, goldens aprobados ni mediciones de rendimiento. La descarga segura de BrowKnow requiere un manifiesto auténtico firmado, su clave pública y artefactos accesibles.

GitHub Actions ejecuta formato, análisis, pruebas Flutter y builds Android arm64; otro workflow captura referencias HTML. La configuración Android está versionada con minSdk 26. CI publica APK de prueba: **el build release usa firma de depuración y no es apto para distribución**. Los workflows Rust, NDK y pruebas en dispositivos se incorporarán en sus hitos correspondientes.
