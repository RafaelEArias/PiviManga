# Sistema de diseño de PiviManga

Guía viva para cualquier cambio de interfaz. Se carga en cada sesión (ver `CLAUDE.md`).
Los valores de "Estado actual" se extrajeron del código el 14 dic 2026; las decisiones nuevas van al
**Registro de decisiones** del final.

## 1. Principios

1. **El manga es el protagonista.** Portadas y páginas mandan; la interfaz se aparta. Nada de
   decoración que compita con la imagen.
2. **Se siente de iOS.** Componentes, gestos y colores del sistema antes que inventos propios.
   Si UIKit/SwiftUI ya tiene el control, se usa ese.
3. **Lectura sin fricción.** En el lector, cero distracciones: controles ocultos por defecto,
   un toque para mostrarlos.
4. **Coherencia antes que novedad.** Un patrón nuevo solo entra si se registra aquí y se usa en
   todos los sitios equivalentes.

## 2. Plataforma y tecnología

| Ámbito | Tecnología | Regla |
|---|---|---|
| Pantallas nuevas (ajustes, listas, detalles, hojas) | **SwiftUI** | Por defecto |
| Biblioteca, explorar, listas largas de portadas | UIKit (`UICollectionView`) | Mantener; no reescribir sin motivo de rendimiento |
| Lector (paginado, webtoon) | UIKit + Texture (`AsyncDisplayKit`) | No tocar el motor sin pruebas en dispositivo |

- Compatibilidad: **iOS 15+**. Todo lo de iOS 26 (Liquid Glass, `glassEffect`) va dentro de
  `if #available(iOS 26, *)` con alternativa (`.ultraThinMaterial` o fondo del sistema).
- Compilamos con el **SDK de iOS 26 (Xcode 26.6)**: nada de APIs de iOS 27. Si hace falta, va
  bajo `#if PIVI_SDK27`.

## 3. Color

- **Colores semánticos del sistema siempre**: `.label`, `.secondaryLabel`, `.tertiaryLabel`,
  `.systemBackground`, `.secondarySystemBackground`, `.separator`… Así el modo claro/oscuro y el
  contraste aumentado funcionan solos. **Prohibido** escribir colores RGB/hex en vistas.
- **Acento**: lo elige el usuario en *Ajustes → Apariencia → Color de acento*
  (`AppAccentColor`: índigo, azul, verde azulado, menta, verde, naranja, rosa, morado).
  Por defecto **índigo** (`systemIndigo`). Se aplica como `tintColor` de la ventana y lo heredan
  las vistas SwiftUI. En código: `.tint` / `Color.accentColor` / `AppAccentColor.current.uiColor`;
  **nunca** un color de acento fijo. El asset `AccentColor` queda en índigo como respaldo.
  Rojo excluido: es el color de las acciones destructivas.
- **Tema oscuro** (*Ajustes → Apariencia → Tema oscuro*, `AppDarkTheme`): Sistema, Negro puro,
  Pizarra (#1E1F25 / tarjetas #2C2E36) y Medianoche (#0D101A / tarjetas #181D2C). Sustituye en
  modo oscuro `systemBackground`/`systemGroupedBackground` (fondo) y
  `secondarySystem(Grouped)Background` (tarjetas). Por eso las vistas deben usar esos colores
  semánticos y no grises fijos. Hojas y popovers (nivel elevado) conservan los del sistema.
- Destructivo: `.systemRed`. Aviso: `.systemYellow`. Iconos neutros: `.secondaryLabel`.
- Texto sobre portadas: blanco sobre degradado oscuro inferior, nunca sobre la imagen sin más.

## 4. Tipografía

- **Solo estilos de texto dinámicos** (Dynamic Type): `.largeTitle`, `.title2`, `.title3`,
  `.headline`, `.body`, `.callout`, `.subheadline`, `.footnote`, `.caption`.
  Prohibido `.system(size:)` fijo en texto de interfaz (excepción: el lector de texto, que tiene
  su propio ajuste de tamaño).
- Jerarquía típica de una celda de manga: título `.subheadline.weight(.semibold)`, metadatos
  `.footnote` en `.secondaryLabel`.
- Énfasis con peso (`.semibold`, `.medium`), no con color ni mayúsculas.

## 5. Espaciado y forma

- **Escala de espaciado (pt)**: 4 · 8 · 12 · 16 · 24 (y 2/6 solo para ajustes finos).
  Margen lateral de pantalla: 16. Separación entre secciones: 24.
- **Radios**:
  - Portadas: **5 pt** (`RoundedRectangle(cornerRadius: 5)`, como `MangaCoverView`).
  - Tarjetas y botones grandes: 10–12 pt.
  - Píldoras/chips: `Capsule()`.
- **Portadas**: proporción **2:3** siempre (`aspectRatio(2/3, contentMode: .fill)`), con borde
  fino de `.separator`/opacidad baja para que no se pierdan en fondos claros.
- Profundidad: preferir materiales del sistema y separadores; sombras solo sobre contenido
  flotante (menús, hojas), nunca en celdas de lista.

## 6. Movimiento y respuesta

- Animaciones cortas: `.easeInOut` ~0,25 s para cambios de estado; transiciones del sistema para
  navegación. Nada de rebotes decorativos.
- Respetar **Reducir movimiento** (`accessibilityReduceMotion`).
- Hápticos solo para acciones con consecuencia (añadir a biblioteca, borrar, completar descarga).

## 7. Componentes existentes (reutilizar antes de crear)

| Necesidad | Componente |
|---|---|
| Portada | `App/Common/Manga/SwiftUI/MangaCoverView`, `MangaGridItem` (SwiftUI); `MangaGridCell`, `MangaListCell` (UIKit) |
| Botón principal ancho | `App/Common/SwiftUI/LargeButton` |
| Estado vacío / error | `App/Common/SwiftUI/UnavailableView`, `Features/Source/Error/ErrorView` |
| Filas de ajustes | `App/Common/Settings/SettingView` y familia |
| Estilos de botón de lista | `App/Common/SwiftUI/ButtonStyles` |
| Barra de navegación | `App/Common/SwiftUI/Navbar`, `App/Navigation/PlatformNavigationStack` |

## 7b. Navegación principal

Barra inferior (iOS 26, vidrio): **Biblioteca** (`books.vertical.fill`) · **Actualizaciones**
(`bolt.fill`) · **Explorar** (`safari`) · **Historial** (`clock.fill`) · **Más** (`gearshape.fill`),
más la pestaña de búsqueda del sistema. Actualizaciones e Historial se pueden ocultar en
*Ajustes → Apariencia → Pestañas*. En iPhone la barra admite 5 elementos: con las 5 pestañas
visibles la pestaña de búsqueda se oculta y la búsqueda global pasa a un botón 🔍 en Explorar
(si no, el sistema mete "Más" en una lista de desbordamiento con botón atrás). Antes de iOS 26 Actualizaciones sigue dentro de Biblioteca
(máximo 5 pestañas, sin desbordar al menú "Más" del sistema).

## 8. Accesibilidad (obligatorio)

- Todo icono sin texto lleva `accessibilityLabel`.
- Áreas táctiles de al menos 44×44 pt.
- Probar con el tamaño de texto más grande: nada se corta sin `lineLimit` intencionado.
- Contraste mínimo 4,5:1 para texto (los colores del sistema ya lo cumplen).

## 9. Proceso para cada cambio de UI

1. **Antes de escribir código**, declarar en 3–5 líneas: pantalla, tecnología (SwiftUI/UIKit),
   componentes que se reutilizan, y cualquier valor que se salga de esta guía.
2. Implementar con los tokens de arriba; si falta uno, proponerlo y anotarlo en el registro.
3. Revisar modo claro, oscuro y texto grande.
4. Si nace un patrón nuevo, añadirlo a la sección 7 y al registro.

## 10. Decisiones pendientes

- [x] Color de acento: índigo por defecto, seleccionable por el usuario
- [x] Fase 2 de interfaz: tema oscuro (negro puro, pizarra, medianoche) y mostrar/ocultar pestañas
- [x] Selector de icono (*Ajustes → Apariencia → Icono de la app*, 10 variantes de color)
- [ ] Reordenar pestañas
- [x] Icono de la app y logo: moneda 2.5D con el libro A5 (variante T2-1), fondo índigo

## 11. Registro de decisiones

| Fecha | Decisión | Motivo |
|---|---|---|
| 2026-12-14 | Guía creada a partir del código existente | Base común para todos los cambios de UI |
| 2026-12-14 | Acento índigo por defecto + selector de 8 colores del sistema | Identidad propia sin perder la opción de personalizar |
| 2026-12-14 | Pestañas Biblioteca · Actualizaciones · Explorar · Historial · Más | Adaptar la navegación a las capturas de referencia del usuario |
| 2026-12-14 | Tema oscuro con 4 fondos y pestañas opcionales | Fase 2 de la adaptación a las capturas de referencia |
| 2026-12-15 | Búsqueda global en Explorar cuando la barra está llena; título grande en Actualizaciones; filas de listas SwiftUI con `.themedListRowBackground()` | Fallos vistos en las capturas del simulador |
| 2026-12-15 | Icono A5: libro abierto con la P y página al aire sobre índigo #5856D6; `AppIcon.icon` (iOS 26, vidrio) + PNG para iOS < 26 + `PiviMangaLogo` | Elegido por el usuario entre 6 variantes del concepto "Libro P" |
| 2026-12-16 | Icono principal T2-1: moneda blanca con canto y el libro A5 sobre índigo (estilo sello 2.5D); 9 variantes de color como iconos alternativos (`AppIcon-<Nombre>`, `AppIconChoice`) | Elegido por el usuario; el resto queda como opción en Ajustes |
