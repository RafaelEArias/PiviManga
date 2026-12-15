# PiviManga

Lector de manga personal para iPhone y iPad.

## Funciones

- Biblioteca con categorías, historial y seguimiento de lectura
- Lector paginado y webtoon, con descargas para leer sin conexión
- Archivos locales (CBZ) y servidores Komga, Kavita y Suwayomi
- Fuentes mediante listas de extensiones
- Seguimiento con AniList, MyAnimeList y otros

## Compilación

GitHub Actions (`.github/workflows/nightly.yml`) genera un IPA sin firmar en cada push a `main`,
usando Xcode 26.6 en los runners macOS de GitHub. El IPA queda como artefacto de cada ejecución
en la pestaña **Actions**.

## Instalación

Con AltStore o SideStore: *Sideload .ipa* y elegir el archivo descargado.

## Licencia

GPL-3.0. Ver [LICENSE](LICENSE) y [NOTICE](NOTICE).
