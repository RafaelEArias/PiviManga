# PiviManga

Lector de manga personal para iOS (Swift: SwiftUI + UIKit + Texture). Uso personal; se instala con AltStore.

@DESIGN.md

## Reglas

- Cualquier cambio de interfaz sigue `DESIGN.md`: declarar las decisiones antes de escribir código
  y anotar las nuevas en su registro.
- Compilación solo en GitHub Actions (`.github/workflows/nightly.yml`) con **Xcode 26.6 / SDK iOS 26**.
  No usar APIs del SDK de iOS 27; si hace falta, envolverlas en `#if PIVI_SDK27`.
- El usuario trabaja en Windows: no hay Xcode local. Verificar cada cambio con una ejecución de CI.
- No renombrar los identificadores funcionales heredados: paquete `AidokuRunner`, esquema de URL
  `aidoku://` (callbacks OAuth), tipos `app.aidoku.Aidoku.aix/.aib`, `aidoku-image://`, namespace
  WASM `aidoku`, user agent de Shikimori.
- Mantener `LICENSE` y `NOTICE` (GPL-3.0).
