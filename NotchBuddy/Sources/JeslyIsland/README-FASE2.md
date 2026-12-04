# README-FASE2 — JESLY Island, Fase 2 sesiones 1–4

Fecha: 2026-11-27. Estado: **sesión 1 pusheada y VERIFICADA EN VIVO en la Mac de JC
(commit `55708958`, BUILD SUCCEEDED 12:28 AST, app abre desde Aplicaciones y queda
abierta sin Xcode). Sesión 2 hecha en local, SIN pushear, SIN compilar.**
Base: fork `jeslyagent/jesly-island`, HEAD remoto `55708958` (sesión 1).
Plan: `~/workspace/jarvis/COUCOU-FORK-PLAN.md` §5 mapa G y §6.

## 1. Personaje portado (la nube de puntos, ya en el árbol)

Origen: `jeslyagent/Jesly-agent-ai`, `apps/island/Sources/JeslyIsland/Character/`,
HEAD `3e2a59d` (isla JESLY actual, BUILD SUCCEEDED en la Mac 2026-11-26).
Copias **byte a byte, sin adaptar el código** (`diff` limpio contra el origen):

| Archivo en este fork | Origen | Líneas | Imports |
| --- | --- | --- | --- |
| `NotchBuddy/Sources/JeslyIsland/Character/SmokeCharacter.swift` | mismo nombre | 74 | `CoreGraphics`, `Foundation` |
| `NotchBuddy/Sources/JeslyIsland/Character/SmokeCloudView.swift` | mismo nombre | 140 | `SwiftUI` |

No hizo falta adaptar imports ni nombres de módulo: ninguno de los dos archivos
importa nada de JESLY (la matemática es lógica pura; la vista solo usa
`SmokeCharacter`). No hay referencias a `JeslyIsland`, a la API ni al keychain.

**Se compila solo:** el target principal declara `sources: - path: Sources,
type: group` (con excludes solo para `Phone/**`, `Widgets/**`,
`NotificationContent/**`), así que `Sources/JeslyIsland/Character/` entra
en el build al correr `xcodegen` — no hizo falta tocar `project.yml` para esto.

**Conectado en sesión 2 (un solo sitio, el Flow Hub):** `HubLiveMochi`
(`FlowHubMochis.swift:215`) ya no dibuja un mini Mochi: su cuerpo es
`SmokeCloudView(size: size)`. Mantiene su API (`color`, `size`, `state`,
`outfit`) para no tocar a sus 3 llamadores, que heredan la nube gratis:
`FlowHub.swift:277` (cabecera, 28 pt), `HubEmptyState` (54 pt) y
`FlowHubNotes.swift:207` (54 pt). `color` y `outfit` se ignoran (la nube es
blanca y no tiene ropa); `BotState` no tiene caso `.listening`, así que la
sonrisa de escucha no se usa aquí todavía. El resto de Mochi sigue
dibujándose (ver §2 y sesión 2 abajo): la isla animada (`BotCanvasView`),
el flotante (`DesktopMochi`), las escenas del Flow Hub (`HubMochiScene` /
`HubHero`) y los `MochiStill` de Phone/Widgets.

Qué hace el personaje (de su propio código): respiración 3 s ±3%,
parpadeo cada 4 s (0,12 s), pupilas que siguen el cursor (máx. 4 pt),
saltito de alegría 0,6 s con pico de 10 pt, sonrisa al escuchar.
Paleta: blanco sobre oscuro, halo hueso #E8E0D0. 600 puntos = conocimiento
(es el conteo vivo de la nube, no de este archivo).

## 2. Mapa de reemplazo Mochi → nube (sesión 2)

Archivos Mochi del target Mac (`NotchBuddy/Sources`, sin Phone/Widgets):

| Archivo Mochi (a reemplazar) | Qué es | Reemplazo en sesión 2 | Quién lo llama hoy |
| --- | --- | --- | --- |
| `CoucouKit/MochiStill.swift` (89 l., `MochiStill: View`, `MochiPose`) | Dibujo estático de Mochi | `SmokeCloudView` (tamaño fijo, sin animación de estado) | `BotCanvasView`, `IslandWindowController` |
| `CoucouKit/MochiMood.swift` (304 l., `MochiMood`, `MoodDrop`, `MoodHop`) | Estados de ánimo + saltos | Estados de `SmokeCharacter` (respiración, parpadeo, `joyHopHeight`, `isHopping`) | `BotEngine`, `MochiStill`, `MachineVitals`, `WorkStreak` |
| `CoucouKit/MochiOutfitDrawing.swift` (1.464 l., ojos 3D, ropa) | Motor de dibujo de Mochi con outfits | **Borrar entero.** La nube no tiene ropa ni ojos 3D. Es el archivo más grande del reemplazo | `MochiStill`, `BotCanvasView` |
| `CoucouKit/MochiWardrobe.swift` (89 l., `Outfit`) | Guardarropa (ropa de temporada) | **Borrar entero.** JESLY no tiene ropa | `MochiStill`, Settings |
| `CoucouKit/MochiActivityState.swift` (69 l.) | Estado de actividad serializable | Adaptar o borrar según lo que pida `LiveActivityRelay` | `PhoneLink/LiveActivityRelay` |
| `App/DesktopMochi.swift` (779 l., `DesktopBotView`) | Mochi flotante en el escritorio | `SmokeCloudView(size: 120)` en el flotante | `AppDelegate`, `DesktopMochiLogic` |
| `App/DesktopMochiLogic.swift` (82 l., `DesktopSpace`, `DesktopPhase`) | Lógica del flotante | Reutilizar: la lógica no dibuja, solo posiciona | `DesktopMochi` |
| `App/MochiRoom.swift` (132 l., `enum MochiRoom`) | La habitación de Mochi | Rediseñar o borrar: la "habitación" era un cuadro con Mochi; la nube no vive en una habitación | `FlowHubRoom` (51 menciones a Mochi) |
| `App/FlowHubMochis.swift` (526 l., `HubLiveMochi`, `HubMochiScene`, `HubHero*`) | Mochis del Flow Hub | `SmokeCloudView` en `HubLiveMochi`; el resto (`HubHero`, tarjetas) no dibuja Mochi | `FlowHub` (cabecera: ya dice JESLY, sigue dibujando `HubLiveMochi`) |

Fuera del target Mac (NO en sesión 2, por separado):
`Sources/Phone/Mochi*.swift`, `Sources/Widgets/MochiLiveActivity.swift`,
`windows/mochi.html` + `windows/src/mochi/`, `android/.../mochi/` (10 archivos
Kotlin). Los tests `tests/DesktopMochiTests.swift`, `MochiRoomTests.swift`,
`MochiWardrobeTests.swift` y `scripts/test-desktop-mochi.sh`,
`scripts/test-mochi-room.sh` se borran o reescriben cuando caiga su archivo.

**Estado a medio camino (a propósito, sesión 1):** la cabecera del Flow Hub
ya dice `JESLY` (`FlowHub.swift:279`) pero sigue dibujando `HubLiveMochi`
justo encima. Se resuelve en la sesión 2 al conectar `SmokeCloudView` ahí.

## 3. Qué se cambió en esta sesión (además del personaje)

Solo renombres seguros, todos texto en pantalla o metadatos (diff verificado,
sin cambios de estructura):

| Archivo | Cambio |
| --- | --- |
| `NotchBuddy/project.yml` | `CFBundleName` del target principal: `Coucou` → `JESLY` (l. 140). `CFBundleDisplayName` de los 5 targets → `JESLY` (ll. 141, 234, 320, 402, 447). Bundle id, `PRODUCT_NAME` y entitlements SIN tocar |
| `NotchBuddy/Sources/App/AppDelegate.swift` | 5× `accessibilityDescription: "Coucou"` → `"JESLY"` (icono de la barra de menú) |
| `NotchBuddy/Sources/App/FlowHub.swift` | `win.title` → `"JESLY"`; `Text(verbatim: "Coucou")` → `"JESLY"` |
| `NotchBuddy/Sources/App/SettingsView.swift` | `Text("Coucou")` de la cabecera → `"JESLY"` |
| `NotchBuddy/Sources/App/WeeklyRecapView.swift` | `Text("Coucou")` de la imagen para compartir → `"JESLY"` |

Ningún test referencia esas cadenas (`grep '"Coucou"'` en `Tests/` y
`NotchBuddy/Tests`: 0 resultados), así que los renombres no rompen tests.

## 4. Qué NO se cambió (clasificación de la auditoría)

Medido 2026-11-27 (sin `.git`): `mochi` 3.939 ocurrencias en 400 archivos;
`coucou` 11.007 ocurrencias. Por carpeta: `android` 178 archivos,
`windows` 89, `NotchBuddy` 86, `docs` 12, `tests` 6, `scripts` 6,
`design` 5, `.github` 4, `linux` 3, `relay` 2. En `NotchBuddy/Sources`:
698 ocurrencias en 80 archivos Swift. Archivos con `mochi` en el nombre: 43.

### (b) Medio — sesión 2, con build en la Mac para verificar

- Renombres de tipos y archivos `Mochi*` (mapa §2) + `PillCatalog.swift`
  (sin menciones a Mochi hoy; las pills `jesly_*` llegan en Fase 3).
- `Localizable.xcstrings`: 314 `mochi` + 1.484 `coucou`. Solo los **valores**,
  nunca las claves (3 claves contienen "Mochi" y son la clave de búsqueda;
  cambiarlas rompe la lookup). Inglés primero; el resto de idiomas después,
  y las frases de activación (`"OK Coucou"`) junto con `WakePhrase.swift`.
- `whats-new.json`: 152 `mochi`. Es historial de versiones: decidir si se
  reescribe o se deja (las notas viejas hablan de Mochi porque entonces era Mochi).
- `PRODUCT_NAME` del target principal (`project.yml:178`, `Coucou` →
  `JeslyIsland`): NO se hizo porque `scripts/cloud-test-build.sh`,
  `scripts/dev-install.sh` y `scripts/release.sh` hardcodean `Coucou.app`.
  Cambiar el producto exige cambiar los 3 scripts en el mismo commit.
- Sonidos: 29 WAV (`Resources/sounds/`, 3,8 MB). Se borran cuando se confirme
  silencio por defecto; hoy el código los referencia por nombre.

### (c) Peligroso sin compilar — no tocar hasta tener un build verde en la Mac

- Bundle id `fr.louisraille.*` + 6 `.entitlements` + `bundleIdPrefix`:
  los contenedores CloudKit son de Louis Raillé.
- `HookServer.swift`: socket `nb.sock`, hook `nb-hook`, `supportDir`
  `NotchBuddy`, claves `coucou_kind` / `coucou_agent` del protocolo.
  Cambiarlas = reinstalar los hooks en `~/.claude/settings.json`.
- `project.pbxproj`: generado por XcodeGen, nunca se edita a mano.
- Targets App Store / Phone / Widgets / NotificationContent: sus bundle id,
  `PRODUCT_NAME`, esquema de URL `coucou://`, `COUCOU_APNS_ENV`.
- Frase de activación `"OK Coucou"` (`Voice/WakePhrase.swift`,
  `WakeSpotter.swift`, `VoiceEngine.swift`): cambiarla junto con los
  textos, nunca sola.
- `CloudKit` zoneName `"Coucou"` (`PhoneLink/CloudProbe.swift`,
  `SessionPublisher.swift`, `PhoneLink.swift`): es un identificador de datos,
  no un texto; cambiarlo huérfana los datos sincronizados.
- `CHANGELOG.md`: historia, no se reescribe.
- `NSError(domain: "Coucou", …)` en `HookServer.swift` (12×): dominio de
  error, no texto visible; dejar para la sesión del hook.

## 5. Sesión 2 — hecho 2026-11-27 (local, sin pushear, sin compilar)

1. ✅ **Nube conectada en un solo sitio: `HubLiveMochi`** (Flow Hub: cabecera,
   estados vacíos y notas). Ver §1. El resto queda para la sesión 3.
2. ❌ **NO se borraron `MochiOutfitDrawing.swift` ni `MochiWardrobe.swift`**,
   a propósito, pese a que el plan lo pedía: el grep exhaustivo demostró que
   NO se cumple la condición de borrado. `Outfit` tiene **95 referencias en
   7 archivos** (`AppState.resolvedOutfit` + `mochiOutfitSelection`,
   `BotEngine.setOutfit`/`outfit`/`drawOutfitBehind`/`drawOutfitFront`,
   `BotCanvasView`, `DesktopMochi`, `FlowHubMochis`, `IslandViewContent`
   con el selector de guardarropa ~l. 4715–4830, y los tests
   `tests/MochiWardrobeTests.swift` + `scripts/test-wardrobe.sh`).
   `drawOutfitBehindStatic`/`drawOutfitFrontStatic` (definidos en
   `MochiOutfitDrawing.swift`) tienen 6 llamadores en `BotEngine` e
   `IslandViewContent`. Borrar los archivos sin reescribir todo eso rompe
   el build con certeza. Sesión 3, con build en la Mac: convertir
   `setOutfit` en no-op, quitar el selector de guardarropa y `resolvedOutfit`,
   y solo entonces borrar los 2 archivos + sus tests.
3. ✅ **`Localizable.xcstrings`: 100 valores en inglés** `Coucou`/`Mochi` →
   `JESLY` (script línea a línea, `/tmp/fase2s2-xcstrings.py`; diff exacto:
   100 líneas cambiadas). Claves intactas (1.149), otros 15 idiomas intactos,
   JSON válido. Quedan 14 hits en inglés, todos intencionados: 3
   `Coucoudoro` (nombre de función), `whatsnew.botan` (historia),
   `whatsapp.autostart.hint` y `alert.hooks.body` (rutas reales
   `Application Support/Coucou`, `~/.claude/coucou/nb-hook`), 4 rutas de
   plugins (`~/.hermes/plugins/coucou/`, `~/.config/amp/plugins/coucou.ts`,
   `~/.copilot/hooks/coucou.json`, `~/.config/opencode/plugins/coucou.js`),
   y la frase de activación `« OK Coucou »` (2 claves + `voice.setting-web-desc`).
   Feo conocido: `voice.setting-web` dice ahora "Claude as JESLY's brain" —
   el texto es de la función de voz de Coucou; se corrige en Fase 4 cuando
   la voz pase a la API de JESLY. La clave `"Coucou"` no tiene localización
   `en` (solo ja/ko/th/zh-Hant): su valor es la propia clave y no se tocó.
4. ❌ **`PRODUCT_NAME` + 3 scripts: APLAZADO a la sesión 3.** Cambiar
   `Coucou` → `JeslyIsland` en `project.yml:178` exige cambiar
   `scripts/cloud-test-build.sh` (`APP=.../Coucou.app`,
   `PROFILE_NAME="Coucou Developer ID"`, `CONTAINER=iCloud.fr.louisraille.Coucou`),
   `scripts/dev-install.sh` (`BUILT=.../Coucou.app`, `TARGET=/Applications/Coucou.app`,
   `pgrep -x Coucou`) y `scripts/release.sh` (`APP`, `ZIP`, grep de
   entitlements `iCloud.fr.louisraille.Coucou`, título de release) — pero los
   dos primeros scripts dependen de la identidad de firmado y del contenedor
   iCloud de Louis Raillé, que NO cambian en esta fase (bundle id y
   entitlements intactos). Renombrar el producto sin su identidad de firmado
   es el cambio con más riesgo de romper el build en la nube; va junto con
   la decisión de bundle id, con build en la Mac para verificar.
5. ⏳ Sesión 3: build de la sesión 2 en la Mac; isla animada (`BotCanvasView`
   → nube) y flotante (`DesktopMochi` → `SmokeCloudView(size: 120)`);
   escenas `HubMochiScene`/`HubHero`; quitar `Outfit` y borrar los 2 archivos;
   `PRODUCT_NAME` + scripts; `AndroidLinkProtocol.swift:140` (nombre de
   instancia por defecto `"Coucou"` si el Mac no tiene nombre).

## 6. (antes §5) Sesión 2 — lista de trabajo original

## 7. Sesión 3 — hecho 2026-11-27 (local, SIN pushear, SIN compilar)

Sesión 2 verificada corriendo en la Mac de JC antes de empezar (13:20 AST,
pull Fast-forward a `5cc5fd0`, menú y ventana dicen JESLY, nube en Flow Hub).

### 7.1 Isla del notch → nube

- `NotchBuddy/Sources/App/BotCanvasView.swift`: `BotCanvasView` y
  `MiniBotCanvasView` ya no dibujan con `BotEngine`. Cuerpo nuevo:
  `GeometryReader` + `SmokeCloudView(size: min(ancho, alto))`; en la isla
  principal `listening: state.voiceActive` (sonríe al escuchar). API
  intacta (`state`, `particleOverhang`, `lookOriginOverride`, `paused`) para
  no tocar llamadores (`IslandRootView`, `IslandWindowController:1648`,
  `CornerIsland`, `CoucoudoroViews`, `FlowPill`, `SpotifyViews`,
  `IslandViewContent`). `paused` ahora devuelve `Color.clear` (antes no se
  dibujaba nada mientras Mochi estaba en el escritorio).
- Lo que se pierde con el cambio (sin equivalente en la nube): estados de
  ánimo (`MochiMood`), baile con música, morph de subida, emotes
  (slap/greet/blink/gulp/morph). La nube respira, parpadea y sigue el cursor.
  Los minis ahora animan a 60 fps (`SmokeCloudView` lo lleva hardcodeado)
  en vez de 30: vigilar CPU en la verificación en vivo.
- `BotEngine` sigue en el árbol pero ya no dibuja la isla. Lo siguen usando:
  escenas `HubMochiScene`/`HubHero`, `MochiStill`, `FlowHubRoom`, `FlowPill`.

### 7.2 Flotante → nube

- `NotchBuddy/Sources/App/DesktopMochi.swift`: `DesktopBotView` ahora es
  `SmokeCloudView(size: 120, listening: appState.voiceActive)` con el mismo
  hover scale 1.07. `engine: BotEngine` se mantiene como parámetro para no
  tocar al controlador, que sigue creándolo y usándolo para emotes y sonidos
  (`pop`/`peek`/`approve`): la nube no suena ni hace emotes, y el clic
  simple ya no tiene "slap" visible (el `engine.slap()` sigue existiendo
  pero no dibuja nada). Doble clic sigue volviendo a casa.
  `viewState.paused` ya no pausa el dibujo (la nube anima sola).
- Queda el nombre viejo en datos persistidos, a propósito: claves
  `UserDefaults` `desktopMochiX` / `desktopMochiY` / `mochiOnDesktop`
  (renombrarlas huérfana la posición guardada) y comentarios del controlador.

### 7.3 Guardarropa: selector quitado, archivos NO borrados

- `BotEngine.setOutfit` → **no-op**: fija `outfit = .none`,
  `outfitPresence = 0` e ignora los argumentos. Firma intacta para que los
  llamadores que quedan (`HubMochiScene`, controlador del flotante) sigan
  compilando. `outfitTarget` queda como variable muerta (solo se declaraba).
- `AppState`: quitados `mochiOutfitSelection`, `wardrobePreviewOutfit`,
  `resolvedOutfit`, `_seasonalCache` y la línea de init
  (`mochiOutfitSelection = Outfit.stored`). Grep después: **0 referencias**
  en todo el árbol.
- `IslandViewContent.swift`: `WardrobeView` es ahora un aviso ("JESLY no
  tiene ropa: la nube es la nube." + botón Volver). Borrados
  `OutfitPillView` y `drawOutfitIcon` (solo los usaba el grid). La ruta
  `.wardrobe`, el atajo ⌃⌥G y los handlers de `IslandWindowController`
  siguen y muestran el aviso.
- ❌ **NO se borraron `MochiOutfitDrawing.swift`, `MochiWardrobe.swift`,
  `tests/MochiWardrobeTests.swift` ni `scripts/test-wardrobe.sh`.**
  La condición del encargo (grep 0 tras el no-op + quitar el selector) **NO
  se cumple**: `Outfit` sigue referenciado en `FlowHubMochis.swift`
  (`HubMochiSpec.outfit` + `setOutfit` en las escenas `HubHero`, con outfits
  `.bow`, `.roundGlasses`, `.crown`, `.beanie`, `.sunglasses`, `.partyHat`,
  `.scarf`) y en `BotEngine.swift` (8 refs internas: `outfit`,
  `outfitPresence`, `drawOutfitBehind/Front`, tween `"outfitPresence"`),
  más los tests. Borrarlos ahora rompería el build con certeza.
  Para borrarlos (sesión 4, con build en la Mac): reemplazar o quitar las
  escenas `HubHero`/`HubMochiScene`, y destripar `BotEngine` (quitar
  `outfit`/`outfitPresence`/`drawOutfit*`/`outfitTarget`).

### 7.4 AndroidLinkProtocol

- `AndroidLinkProtocol.swift:140` (`instanceName`): nombre por defecto
  `"Coucou"` → `"JESLY"` si el Mac no tiene nombre (y su comentario).

### 7.5 Qué queda de Mochi y por qué

- Escenas Flow Hub `HubMochiScene` / `HubHero` (tropa que camina, con
  outfits): quedan para la sesión 4.
- `MochiRoom` / `FlowHubRoom`, `MochiStill` (Phone/Widgets), `MochiMood`,
  `BotEngine` en el árbol, 29 WAV, `whats-new.json`: intactos.
- `PRODUCT_NAME` + 3 scripts + bundle id: NO tocados (ver §8).

### 7.6 Archivos cambiados en esta sesión (6, solo estos)

| Archivo | Cambio |
|---|---|
| `NotchBuddy/Sources/App/BotCanvasView.swift` | Isla + minis → `SmokeCloudView` (−296/+~30 l.) |
| `NotchBuddy/Sources/App/DesktopMochi.swift` | Flotante → `SmokeCloudView(size: 120)`; 2× `setOutfit` quitadas del controlador |
| `NotchBuddy/Sources/CoucouKit/BotEngine.swift` | `setOutfit` → no-op |
| `NotchBuddy/Sources/App/IslandViewContent.swift` | `WardrobeView` → aviso; borrados `OutfitPillView` + `drawOutfitIcon` |
| `NotchBuddy/Sources/App/AppState.swift` | Quitadas `mochiOutfitSelection` / `wardrobePreviewOutfit` / `resolvedOutfit` / `_seasonalCache` |
| `NotchBuddy/Sources/App/AndroidLink/AndroidLinkProtocol.swift` | Nombre por defecto → `"JESLY"` |

Verificación sin compilar: balance llaves/paréntesis/corchetes 0 en los 6
archivos; grep `resolvedOutfit|mochiOutfitSelection|wardrobePreviewOutfit|
OutfitPillView|drawOutfitIcon` = 0 en todo el árbol (salvo un comentario);
`project.yml` sin tocar. **No afirmo que compile** — solo la Mac lo confirma.

## 8. Nombre de la app: PRODUCT_NAME → `Jesly Agent` (HECHO 2026-11-29); bundle id SIN tocar

JC decidió el 2026-11-29: firmado ad-hoc (sin cuenta de desarrollador, no se
publica JESLY por ahora), sin contenedores CloudKit (iCloud sin usar) y la
app se llama "Jesly Agent" en vez de "Coucou". El BUNDLE ID SE QUEDA como
está (`fr.louisraille.*`): cambiarlo borraría las preferencias y las reglas
"Siempre" guardadas (UserDefaults por bundle id). Solo cambia el NOMBRE
visible: PRODUCT_NAME del target principal + los 3 scripts que hardcodean
`Coucou.app`. El esquema sigue siendo `NotchBuddy` (el nombre del `.app`
viene de PRODUCT_NAME, no del esquema).

### 8.1 PRODUCT_NAME: `Coucou` → `Jesly Agent` (project.yml:178, solo el target principal `NotchBuddy`)

Archivos que cambiarían en el mismo lote:

| Archivo | Qué cambió (2026-11-29) |
|---|---|
| `scripts/cloud-test-build.sh` | `APP` → `.../Jesly Agent.app`; nota DORMIDO (exige Developer ID + CloudKit, ambos declinados); `PROFILE_NAME`/`CONTAINER` de Louis, documentados como no usados |
| `scripts/dev-install.sh` | `BUILT` → `.../Jesly Agent.app`, `TARGET` → `/Applications/Jesly Agent.app`, `pgrep`/`pkill -x "Jesly Agent"`, glob de viejos builds entrecomillado; la guarda de bundle id se queda (la App Store sigue siendo `Coucou.app`, ya no choca por nombre) |
| `scripts/release.sh` | `APP`/`ZIP` → `Jesly Agent.app`/`.zip`, título y notas → "Jesly Agent $VERSION"; nota DORMIDO (exige Developer ID + notarización + iCloud; `--repo Louis-CFM/coucou` sigue apuntando al upstream) |

El `.app` compilado ahora se llama `Jesly Agent.app` (display name `JESLY`, ya era así desde la Fase 1).

**Targets NO tocados (a propósito):** `CoucouAppStore` (project.yml:268, variante App Store, no se usa en local), `CoucouPhone` (:355, app de iPhone, no se usa — la PWA cubre iPhone), `CoucouWidgets` (:413) y `CoucouNotificationContent` (:462, nombres internos de `.appex`, no del `.app`). El esquema sigue `NotchBuddy`. Sin tocar tampoco: bundle id, entitlements CloudKit, `CFBundleDisplayName` (ya `JESLY`), esquema de URL `coucou://`, Keychain, código Swift. Quedan con el nombre viejo a propósito y sin efecto funcional: `Casks/coucou.rb` (`app "Coucou.app"`, cask del upstream, no se publica), las descripciones "generated by Coucou.app" en `HookServer.swift` (textos de los plugins de hooks, inertes; los hooks están apagados por defecto), los fixtures `/Applications/Coucou.app` en `tests/MacUpdateTests.swift` (el actualizador está neutralizado desde la sesión 9) y `DERIVED=.../CoucouDev` en `dev-install.sh` (carpeta interna de DerivedData).

### 8.2 Bundle id: `fr.louisraille.*` → `com.jesly.island`

Archivos que cambiarían en el mismo lote:

- `project.yml`: `bundleIdPrefix` (l. 3), `CFBundleIdentifier` +
  `PRODUCT_BUNDLE_IDENTIFIER` de los 5 targets.
- 6–8 `.entitlements` (`Resources/Coucou*.entitlements`): contenedores
  CloudKit `iCloud.fr.louisraille.*` → contenedores nuevos `com.jesly.*`,
  que hay que crear en la cuenta de desarrollador de JC.
- Keychain (grupo de acceso), esquema de URL `coucou://`, `COUCOU_APNS_ENV`.

### 8.3 Preguntas que solo JC puede responder

1. ¿Tiene cuenta de desarrollador Apple / Developer ID a nombre de JESLY
   para firmar el build, o se sigue en ad-hoc sin notarizar (aviso de macOS
   la primera vez)?
2. ¿Creamos contenedores CloudKit nuevos, o se deja iCloud apagado? (La
   sincronización con iPhone se re-piensa: la PWA de JESLY ya cubre iPhone
   sin CloudKit.)
3. ¿El `.app` final se llama `JeslyIsland.app` y vive en
   `/Applications/JESLY.app`?

Sin esas tres respuestas no se toca nada de §8.1–8.2: renombrar el producto
sin su identidad de firmado rompe el build en la nube y la notarización.

**Respuestas de JC (2026-11-29): 1) ad-hoc (sin cuenta de desarrollador; no se va a publicar JESLY por ahora), 2) sin contenedores CloudKit (iCloud sin usar; la PWA ya cubre iPhone), 3) renombrar la app a "Jesly Agent" (PRODUCT_NAME; el bundle id se queda como está para no borrar las reglas y preferencias guardadas).** Consecuencia: no hay trabajo de cuenta/contenedores; el renombre es solo PRODUCT_NAME + los 3 scripts que hardcodean `Coucou.app`.

**Ejecución del renombre (2026-11-29, sin pushear, sin compilar):** `project.yml:178` `PRODUCT_NAME: Jesly Agent` (solo el target principal `NotchBuddy`); los 3 scripts actualizados a `Jesly Agent.app` con el espacio entrecomillado donde hace falta (`bash -n` OK en los 3; glob probado contra directorios reales en /tmp). Verificación local: grep `Coucou.app` = 0 en los 4 archivos tocados (salvo el comentario de dev-install.sh que explica que la App Store sigue siendo `Coucou.app`); bundle id sin cambios en ningún archivo; YAML parse OK con PyYAML (`PRODUCT_NAME` del target principal = `Jesly Agent`). **Sin compilar: solo la Mac lo confirma.**

**Plan de verificación en vivo:** pull + build en la Mac de JC; comprobar que el `.app` compilado es `Jesly Agent.app` (en DerivedData y, si usa dev-install.sh, en `/Applications/Jesly Agent.app`), que los diálogos de permisos ya dicen "Jesly Agent" (y no "Coucou"), y que las reglas "Siempre" y la clave guardada siguen ahí tras el cambio (el bundle id no cambió, así que UserDefaults y Keychain deben estar intactos). Si el build viejo sigue corriendo, `kill` + Cmd+R antes de diagnosticar (misma trampa que las sesiones 9 y 38).

## 9. Sesión 4 — hecho 2026-11-27 (local, SIN pushear, SIN compilar)

Bug de JC en vivo (sesión 3 verificada, PID 10835): la nube **se ve cortada
en el notch plegado hasta abrir la isla**, y la app queda en **~45 % de CPU
en reposo**.

### 9.1 Geometría del notch plegado, medida en código (no adivinada)

- `IslandConst.notchHeight = 32` (fallback; en la Mac de JC es el
  `safeAreaTop` real, 32–36 pt), `notchWidth` fallback 184
  (`IslandTypes.swift:241-242`, `IslandScreenGeometry.swift`).
- `islandSize(.compact)` = `(nw + 160, nh)` = **(344, 32)**; `islandSize(.hidden)`
  = `(nw, nh)` = (184, 32) (`IslandWindowController.swift:2243`).
- `botPosition(.compact)` = (40, 16, diámetro 20, opacidad 1):
  `IslandRestingLayout.botDiameter = min(20, height − 6)`,
  `botCenterY = height / 2` (`IslandScreenGeometry.swift:34-40`).
- `BotPlacement`: `canvasSize = diámetro / 0.6 = 33,3`; frame de
  33,3 × (33,3 + 40 overhang) = 73,3, posicionado en
  `(40, 16 − 20 = −4)` en coords de la isla; `IslandContainer` enmascara
  `BotPlacement` a la altura de la isla (32 pt en plegada).
- **Cómo evitaba Mochi cortarse:** `BotEngine.draw` centra el cuerpo en
  `cy = H/2 + particleOverhang/2 + oy*R + R*0.06` (`BotEngine.swift:1117`)
  = 36,65 + 20 = 56,65 en coords del canvas → y ≈ 16 en la isla, centro
  exacto de la tira, cuerpo de 20 pt entre y 6–26, entero visible.
- **Por qué se cortaba la nube (sesión 3):** `BotCanvasView` centraba el
  cuadrado de 33,3 de `SmokeCloudView` en el frame de 73,3 → centro de la
  nube en y ≈ −4 en la isla; la nube mide ~24,4 pt de alto, así que
  ocupaba y ≈ −18…+7 y la máscara de 32 pt solo dejaba ver de 0 a ~7:
  el tercio de abajo. Al abrir, la isla mide 160 pt y no hay corte —
  exacto lo que JC describió ("cortado hasta que lo abro").

### 9.2 Arreglo (2 archivos, sin tocar `SmokeCharacter`)

- `BotCanvasView.swift`: la nube va **alineada ABAJO** del frame
  (`alignment: .bottom`), no al centro. Es la misma compensación de
  BotEngine con otra forma: centro = H − size/2 = size/2 + overhang, que
  es idéntico a H/2 + overhang/2. Con overhang 40: centro en y = 16, la
  nube (2,4–26,8) cabe entera en la tira de 32 pt. En expandida da el
  mismo centro que Mochi (`cy`), así que la vista abierta no cambia.
  La demostración vale para cualquier `nh` (16 → height/2), no solo 32.
  Ramas sin overhang (subida, `GhostBotView` cuadrado) no cambian:
  abajo = centro ahí.
- `SmokeCloudView.swift`: parámetro nuevo `compact: Bool = false`.
  Plegada corre a **30 fps** (`minimumInterval 0.9/30`, como
  `MochiFrameClock.interval`); abierta a 60 fps. `BotCanvasView` pasa
  `compact: state.mode != .expanded`; `MiniBotCanvasView` pasa
  `compact: true` siempre (las minis de Mochi eran 30 fps,
  `MochiFrameClock.miniFPS`). `DesktopMochi` (120 pt) y `FlowHubMochis`
  quedan a 60 fps: son vistas visibles, no el problema.
- `BotCanvasView` además **no anima cuando está oculta en el notch**:
  si `mode == .hidden` y no es esquina ni arrastre (`isDraggingBot`),
  devuelve `Color.clear` (BotPlacement ya la pone a opacidad 0).
  Excepciones a propósito: la baldosa en esquina (ahí `hidden` sí se
  ve) y el fantasma de arrastre `GhostBotView`.
- `paused` se sigue respetando (ya devolvía `Color.clear`).
- No se tocó `SmokeCharacter` (matemática), ni bundle id, entitlements,
  `HookServer`, `project.yml`, ni la isla actual de `Jesly-agent-ai`.

### 9.3 FPS por estado (después del arreglo)

| Estado | FPS de la nube |
|---|---|
| Isla abierta (expanded) | 60 |
| Isla plegada (compact / petit) | 30 |
| Isla oculta en el notch (hidden) | 0 (sin animar) |
| Baldosa en esquina (hidden, corner) | 30 |
| Minis (pills, esquina) | 30 |
| Flotante de escritorio, Flow Hub | 60 |

### 9.4 Archivos cambiados en esta sesión (2 + docs)

`SmokeCloudView.swift` (parámetro `compact`, intervalo 30/60),
`BotCanvasView.swift` (alineación abajo, `compact` por modo, sin
animar oculta, minis a 30). Balance 0 en los 2; `SmokeCloudView` tiene
valor por defecto en el parámetro nuevo, así que `DesktopMochi` y
`FlowHubMochis` compilan sin tocarse (verificado por grep).
**Sin compilar: solo la Mac lo confirma.**

## 10. Sesión 5 — hecho 2026-11-27 (local, SIN pushear, SIN compilar)

Sesión 4 verificada en vivo antes de empezar (13:38 AST: tras un BUILD
FAILED inicial por proyecto Xcode viejo y limpiar con Shift+Cmd+K, la
nube se ve bien completa en el notch cerrado).

### 10.1 Flow Hub sin Mochis: `HubHero` / `HubMochiScene` fuera

- `FlowHubMochis.swift` (531 → 338 l.): borrados `HubMochiSpec`,
  `HubMochiTroupe` (con su `Walker`) y `HubMochiScene` (la tropa que
  caminaba con `BotEngine.draw`, emotes y `poke`). `HubHero` queda como
  banda de color + título + subtítulo + acción, con su fondo de
  partículas (`HubHeroBackdrop` / `HubHeroLight`, que ya parecían nube de
  puntos) y sin escena: el `Spacer(minLength: 290/350)` que reservaba
  sitio para la tropa pasa a `Spacer()`. Su API no cambia
  (`page`/`title`/`subtitle`/`trailing`/`compact`): los 3 llamadores
  (`FlowHub.swift:254, 420`, `FlowHubNotes.swift:19`) no se tocaron.
- `HubHeroTheme` pasa a solo color (`of(page)` devuelve el mismo color
  por página que antes, sin `cast`); `theme.cast` ya no existe.
- `HubLiveMochi` pierde el parámetro `outfit` (el tipo `Outfit` muere
  en esta sesión); `FlowHubNotes.swift:207` deja de pasar
  `outfit: .roundGlasses`. `color` y `state` se quedan (la nube los
  ignora, pero son tipos que siguen existiendo).

### 10.2 `BotEngine` destripado del outfit

- Borrados: `outfit`, `outfitPresence`, `outfitTarget`, `setOutfit`
  (no-op desde la sesión 3), `drawOutfitBehind`, `drawOutfitFront`,
  `outfitFollowsRoll`, los casos `"outfitPresence"` de
  `setProperty`/`getProperty`, y el impulso centrífugo
  (`centrifugal` + `rollVel` + `prevRoll`, que solo existían por la
  ropa). `pumpkinColors` pasa a `false` (nunca se aplica ropa) y el
  `rigidRoll` de los ojos pasa a `+ roll` directo.
- `drawOutfitBehind`/`drawOutfitFront` ya eran código muerto: `draw()`
  nunca los llamaba (verificado por grep).

### 10.3 El hallazgo: `MochiOutfitDrawing.swift` NO era solo ropa

El archivo (1.464 l.) guardaba también la geometría compartida de
cabeza/ojos que `BotEngine.drawEyes` necesita: `MochiH`,
`EyeFrame`, `mEyeFrames` (y el shim `mochiEyePositions`). Borrarlo a
ciegas habría roto los ojos de Mochi en la habitación, las pills y el
resumen semanal. Solución: esa geometría se extrajo **verbatim** a un
archivo nuevo, `NotchBuddy/Sources/CoucouKit/MochiHeadGeometry.swift`
(verificado por `diff` contra las líneas 1–77 del original; solo se
dejaron fuera las constantes `kEXP` y `kACC_PITCH`, que solo usaban
los helpers 3D del outfit). El resto del archivo — `mochiOutfitPath`,
`outfitBodyTransform`, `drawOutfitFrontStatic`,
`drawOutfitBehindStatic` y todos los sombreros/gafas/bufandas — se fue
con él.

### 10.4 Archivos borrados (6 + 2 de tooling)

| Archivo | Por qué |
|---|---|
| `NotchBuddy/Sources/CoucouKit/MochiOutfitDrawing.swift` | Ropa; geometría extraída a `MochiHeadGeometry.swift` |
| `NotchBuddy/Sources/CoucouKit/MochiWardrobe.swift` | El tipo `Outfit` (enum, `seasonal`, `resolved`, `stored`) |
| `tests/MochiWardrobeTests.swift` | Tests del `Outfit` |
| `scripts/test-wardrobe.sh` | Corre esos tests (compila `MochiWardrobe.swift` + tests) |
| `scripts/RenderOutfits.swift` | Render de planchas de outfits; solo existía para la ropa |
| `scripts/render-outfits.sh` | Compila el render anterior (no estaba en CI) |

Además: `.github/workflows/build.yml` pierde el paso `Wardrobe tests`
(era el único sitio de CI que corría `test-wardrobe.sh`; sin ese paso
el CI fallaría buscando el script borrado). YAML validado.

### 10.5 Condición de borrado: CUMPLIDA en el ámbito Mac

Grep después del borrado (`Outfit`/`setOutfit`/`drawOutfit`,
`NotchBuddy/Sources` + `tests/` + `scripts/` + `.github/`): **0
referencias en código** — solo 2 comentarios de documento (el de
`HubLiveMochi`, que explica que el parámetro murió, y la cabecera de
`MochiHeadGeometry.swift`, que explica la extracción). Balance
llaves/paréntesis/corchetes 0 en los 5 Swift tocados; `HubHeroTheme`
sin `cast`; llamadores de `HubHero` intactos.
**Sin compilar: solo la Mac lo confirma.**

Lo que el grep NO cubre (ámbito fuera de esta sesión, a propósito):
Android (`android/.../mochi/outfit/`, su propio `Outfit` Kotlin) y
Windows (`windows/src/mochi/outfits.ts`, `wardrobe.ts`) tienen su
propia ropa y NO se tocaron. `CHANGELOG.md:441` es historia.
`Localizable.xcstrings` guarda valores muertos de nombres de ropa
("Party hat", etc.) — no se tocó el JSON. `project.pbxproj` (trackeado,
generado por XcodeGen) todavía referencia los 6 archivos borrados
hasta que JC corra `xcodegen` en su Mac (su flujo habitual) — ver §10.6.

### 10.6 Qué queda de Mochi y por qué

- `MochiRoom` / `FlowHubRoom`, `MochiStill` (Phone/Widgets),
  `MochiMood` (+ `MoodDrop`/`MoodHop`), `BotEngine` en el árbol
  (sigue dibujando a Mochi en la habitación, las pills y el resumen
  semanal), 29 WAV, `whats-new.json`: intactos, por decisión del
  encargo (no se tocan en esta sesión).
- `WardrobeView` sigue existiendo como aviso ("JESLY no tiene ropa")
  y la ruta `.wardrobe` + atajo ⌃⌥G + notificación
  `openWardrobeFromDesktop` siguen: son ruta, no ropa.
- `PRODUCT_NAME` + bundle id + firmado: NO tocados (ver §8).

### 10.7 Archivos cambiados en esta sesión

| Archivo | Cambio |
|---|---|
| `NotchBuddy/Sources/App/FlowHubMochis.swift` | Tropa fuera; `HubHero` solo banda; tema solo color; `HubLiveMochi` sin `outfit` (−221/+33 l.) |
| `NotchBuddy/Sources/CoucouKit/BotEngine.swift` | Destripe del outfit (−~90 l.) |
| `NotchBuddy/Sources/CoucouKit/MochiHeadGeometry.swift` | **Nuevo**: geometría de cabeza/ojos extraída verbatim |
| `NotchBuddy/Sources/App/FlowHubNotes.swift` | `HubLiveMochi` sin `outfit: .roundGlasses` |
| `NotchBuddy/Sources/App/IslandViewContent.swift` | Comentario del guardarropa sin mencionar `Outfit` |
| `.github/workflows/build.yml` | Paso `Wardrobe tests` eliminado |
| + 6 borrados (§10.4) | Ver tabla |

## 11. Fase 3, sesión 1 — cliente API + pill `jesly_propuestas` (2026-11-27, local, SIN pushear, SIN compilar)

Fase 2 verificada completa en la Mac de JC antes de empezar (sesiones 1–5
corriendo; última 14:09 AST, Running Coucou, 0 errores, Flow Hub sin Mochis).

### 11.1 Cliente portado (solo propuestas; chat/workflows/skills/voz en Fases 4–5)

Origen: `jeslyagent/Jesly-agent-ai`, `apps/island/Sources/JeslyIsland/Api/`,
HEAD `3e2a59db` (el `3e2a59d` corto no resuelve como ref en el conector;
el SHA completo es `3e2a59db612ac5c623d79ea601bcfe8768ce18fd`).

| Archivo nuevo en este fork | Origen | Qué cubre |
|---|---|---|
| `NotchBuddy/Sources/JeslyIsland/Api/JeslyAPIClient.swift` (169 l.) | mismo nombre | Transporte + errores + solo propuestas. Endpoints exactos como en la isla (verificado por grep contra el origen): `GET /v1/tasks?status=esperando_aprobacion&kind=propuesta`, `GET /v1/tasks?status=planificada&kind=propuesta`, `GET /v1/tasks?status=aplicada&kind=propuesta`, `POST /v1/tasks/:id/<acción>` con `ProposalAction.endpoint` (`approve`/`reject`/`discard`/`apply`/`revert`/`execute`). La decisión vale para el `task id` exacto: sin hook, sin fd de `nb-hook` abierto (diferencia con Coucou, documentada en el archivo). |
| `NotchBuddy/Sources/JeslyIsland/Api/JeslyModels.swift` (197 l.) | mismo nombre | `JeslyTask` (+ `availableActions` por estado), `ProposalAction`, `ChatResponse`, `ChatAttachment`, `JeslyWorkflow`, `JeslySkill`, `WakeStatus`. Los 4 últimos sin uso en esta sesión (llegan en Fases 4–5); son datos puros, no rompen nada. |
| `NotchBuddy/Sources/JeslyIsland/Api/ApiKeyStore.swift` (77 l.) | mismo nombre | Copia verbatim. Llavero servicio `com.jesly.island`, cuenta `jesly-api-key`; fallback a `JESLY_API_KEY` de entorno; sin clave la API local acepta igual. La clave nunca se hardcodea ni se registra en logs. |
| `NotchBuddy/Sources/JeslyIsland/Api/JeslyProposalsPoller.swift` (82 l.) | **Nuevo, sin origen** | Sondeo cada 5 s (como la isla) de `pendingProposals()`; publica `proposals`, `apiReachable`, `lastError`. Solo sondea con la pill activa y respetando `DemoEngine.isPollerPaused`. Cliente nuevo por sondeo (relee la clave del llavero cada vez). |

### 11.2 UNA diferencia deliberada con el origen: `ChatProvider` NO se porta

Coucou ya tiene un `enum ChatProvider` (`IslandTypes.swift:115`); dos tipos
con el mismo nombre en el mismo módulo no compilan. El `ChatProvider`
struct de la isla (lista de proveedores del router) se porta en la Fase 4
como **`JeslyChatProvider`**. Ningún método de esta sesión lo usa (verificado
por grep: solo Coucou tiene el tipo; en `JeslyModels.swift` solo aparece en
un comentario).

### 11.3 Poller básico: qué hace con la API apagada

No es un error que rompa nada: `apiReachable = false`, `lastError` guarda
el motivo (`serverUnreachable` → "La API de JESLY no responde en
127.0.0.1:3000…") y la lista anterior se conserva (una lista vieja es
mejor que un parpadeo a vacío cada 5 s). La pill muestra 0 propuestas
pendientes. El cliente nuevo por sondeo relee la clave del llavero cada
vez, así que pegar la clave en Ajustes (sesión 2) no exige reiniciar.

### 11.4 Pill registrada (solo registro + poller; la tarjeta va en la sesión 2)

- `PillCatalog.swift`: `.init(id: "jesly_propuestas", name: "JESLY",
  color: "#E8E0D0", category: .agent, subtitle: "Agent", source: .agent)`,
  tras `agent_claude-desktop`. Color hueso #E8E0D0 (halo de la nube).
  `source: .agent` es solo metadato del catálogo: los datos vienen del
  sondeo a la API, NO de un hook. Subtítulo `"Agent"` (clave existente;
  no hay clave `"Proposals"` en `xcstrings`, no se inventa una).
- `AppDelegate.swift` (`setupIsland`, tras `GithubPoller`):
  `JeslyProposalsPoller.shared.start()`. Ningún otro archivo de Coucou
  tocado: ni `ApprovalQueue`, ni `AskQuestion`, ni `ChatProvider`, ni
  `HookServer`, ni `project.yml`, ni `project.pbxproj`.
- La pill aparece en **Ajustes → Active pills** (categoría Agents),
  porque `SettingsView` lista `PillCatalog.available` por categoría.
  OJO: solo caben 4 pills activas y por defecto ya hay 4 (Resend, n8n,
  Vercel, GitHub): para activar `jesly_propuestas` hay que desactivar
  una. La tarjeta de Propuesta/Permiso NO existe todavía: la pill sin
  tarjeta no pone ninguna `AgentTask` en la isla. Eso es la sesión 2.

### 11.5 Verificación sin compilar (hecha)

Balance llaves/paréntesis/corchetes 0 en los 6 archivos (4 nuevos +
`PillCatalog.swift` + `AppDelegate.swift`); endpoints del cliente
idénticos a los de la isla (grep de las 3 queries + la acción);
sin colisión de nombres (`JeslyTask`, `JeslyWorkflow`, `JeslySkill`,
`WakeStatus`, `ChatResponse`, `ChatAttachment`, `ProposalAction`,
`JeslyAPIClient`, `ApiKeyStore` no existen en Coucou);
`project.yml` sin tocar (el grupo `Sources` ya incluye
`Sources/JeslyIsland/Api/`, como pasó con `Character/` en la Fase 2).
**No afirmo que compile** — solo la Mac lo confirma.

### 11.6 Para la sesión 2

Tarjeta Propuesta/Permiso reutilizando la UI de `ApprovalQueue` +
`AskQuestion.swift` con backend `proposalAction(taskId:)`; entrada de
la clave en Ajustes (`ApiKeyStore.save`); acciones por estado según
`JeslyTask.availableActions` (+ "Siempre" como regla revocable, mapa A
del plan). Riesgos que siguen: la API local apagada deja la pill vacía
(por diseño, §11.3); si JC cambia el grupo de acceso del llavero en
la Fase 6, revisar `ApiKeyStore` (el servicio `com.jesly.island` hoy
no depende del bundle id del build).

## 12. Fase 3, sesión 2 — tarjeta Propuesta/Permiso + clave en Ajustes + "Siempre" (2026-11-27, local, SIN pushear, SIN compilar)

### 12.1 Archivos nuevos (2)

- `NotchBuddy/Sources/JeslyIsland/JeslyProposalStore.swift`: `AlwaysRule`
  (porte verbatim de la isla actual, misma clave de UserDefaults
  `com.jesly.island.alwaysRules`, así que las reglas de la isla actual
  se leen igual) + `JeslyProposalStore` (`@MainActor`, singleton):
  observa las tres listas del poller, pone la primera propuesta en
  `current` (esperando → planificada → aplicada), `act(_:on:)` y
  `answerPermission(_:for:)` por `proposalAction(taskId:)` con el
  `task id` exacto, `applyAlwaysRules` (cada auto-aprobación pasa por
  `POST /v1/tasks/:id/approve` y queda en `autoApprovedLog`), y
  `syncIsland()` que abre/cierra la tarjeta. Nunca toca el hook.
- `NotchBuddy/Sources/JeslyIsland/Views/JeslyProposalCardView.swift`:
  `JeslyProposalView`, mismo cromo que `ApprovalView` (fondo ámbar,
  cabecera `AgentWho` con pill JESLY hueso, contador "1/N", botones
  píldora `PrimaryButton`/`SecondaryButton` en verbatim). El `task id`
  se captura al dibujar y el clic se ignora si la tarjeta ya pasó a
  la siguiente (igual que `shownId` en `ApprovalView`).

### 12.2 Botones por estado (`JeslyTask.availableActions`)

- esperando_aprobacion → **Permitir** (approve) / **Denegar** (reject) / **Siempre** (crea la regla agente+tipo Y aprueba esta propuesta).
- planificada con parche → **Aplicar** (apply) / **Descartar**.
- planificada sin parche → **Ejecutar** (execute) / **Descartar**.
- aplicada → **Revertir** (revert).
- La primera acción no destructiva es la primaria (hueso).

### 12.3 Cómo se abre la tarjeta (nuevo `IslandView.jeslyProposal`)

- `IslandTypes.swift`: caso nuevo `jeslyProposal` en el enum. No hay
  ningún `switch` exhaustivo sobre `IslandView` fuera de
  `IslandViewContent` (CoucoudoroController tiene `default`), y
  `IslandRootView` itera `allCases`, así que el caso nuevo se monta
  solo; `IslandViewContent` lo despacha a `JeslyProposalView()`.
- `JeslyProposalStore.syncIsland()`: con propuesta y sin permiso ni
  pregunta de Coucou en pantalla, abre la isla con `.hookExpand`
  (igual que las alertas de Coucou); si la isla ya está abierta en
  home/vacía/terminada/error, cambia la vista; si JC está en otra
  vista (chat, ajustes…), no se la roba — la tarjeta espera al
  siguiente sondeo. Sin propuestas y con la tarjeta abierta, vuelve
  a home/vacía. Si JC desactiva la pill con la tarjeta abierta, la
  tarjeta se cierra (el store también observa `activeIntegrations`).
- `AppDelegate.setupIsland`: `JeslyProposalStore.shared.start()`,
  junto al poller.

### 12.4 Poller ampliado (sesión 1, mismo archivo)

- `JeslyProposalsPoller` ahora trae las tres listas a la vez
  (`pending` + `planned` + `applied`, con `async let` como la isla
  actual): si una falla, fallan las tres y se conservan las listas
  anteriores. Con la API apagada no aparece ninguna tarjeta nueva y
  no hay errores; la pill muestra 0 propuestas.

### 12.5 Ajustes → JESLY (fila nueva en el menú, tras Agents)

- Clave de la API: `SecureField` + Guardar (`ApiKeyStore.save` al
  llavero `com.jesly.island`, cuenta `jesly-api-key`; vacío = borrar)
  + Borrar. Al guardar, `refreshNow()`: el siguiente sondeo ya usa
  la clave nueva sin reiniciar. Nunca en texto plano ni en logs.
  Muestra si la API local responde o no.
- Reglas "Siempre": lista agente · tipo con botón **Revocar** cada
  una; sin reglas, "cada propuesta pide permiso". Debajo, las últimas
  5 aprobadas solas por regla (auditoría).

### 12.6 Verificación sin compilar (hecha)

- Balance llaves/paréntesis/corchetes 0 (scanner Swift-aware con
  interpolación) en los 7 archivos nuevos/tocados; mis inserciones
  en `SettingsView`/`IslandViewContent` balanceadas en aislado.
- Cada acción pasa por `proposalAction(taskId: task.id)` (grep):
  `act` y auto-aprobación en el store; la vista solo llama al store.
- Sin referencias al hook en el camino de JESLY (solo menciones en
  comentarios de los archivos portados, explicando la diferencia).
- Sin colisión de nombres (`JeslyProposalStore`, `JeslyProposalView`,
  `AlwaysRule`, `PermissionAnswer` anidado). `project.yml` sin tocar
  (el glob `Sources` ya incluye `Sources/JeslyIsland/`).
- **No afirmo que compile** — solo la Mac lo confirma. Sospechosos
  si falla: el `switch` nuevo en `IslandViewContent`, el
  `CombineLatest3` del store, o el `AgentTask` sintético de la
  cabecera.

### 12.7 Riesgos y límites conocidos

- Si JC está en otra vista de la isla (chat, ajustes) cuando llega
  una propuesta, la tarjeta no se la roba: aparece en el siguiente
  sondeo (5 s) o al volver al home.
- Con la API apagada tras haber actuado, el poller conserva la lista
  vieja: el store guarda los ids decididos (`decidedIds`) para que
  la tarjeta no vuelva a mostrar una propuesta ya decidida; se
  limpian en el primer sondeo que llega bien.
- Una propuesta que casa con una regla se auto-aprueba en el sondeo;
  puede verse un instante en la tarjeta antes de que el sondeo
  siguiente la quite (igual que la isla actual).
- La tarjeta no pone badge en la pill (no hay `AgentTask` de JESLY
  en `state.tasks`): si la isla está en otra vista, la propuesta
  solo se ve al volver al home. Follow-up, no de esta sesión.

### 12.8 Para la sesión 3

- Tarjeta de sesión en vivo para JESLY (pasos + diff real del
  parche, mapa A del plan; no inventar pasos de terminal).
- Verificación/publicación en la tarjeta (Fase 4, mapa A):
  `POST /v1/tasks/:id/verify` y `/publish`.
- Pill `jesly_chat` + proveedor `JeslyChatProvider` (Fase 4, mapa D);
  `ChatProvider` de Coucou sigue sin tocarse.

## 13. Fase 3, sesión 3 — tarjeta de sesión en vivo JESLY (2026-11-27, local, SIN pushear, SIN compilar)

### 13.1 Hallazgo: NO hay endpoint nuevo — la isla tampoco usa `GET /v1/tasks/:id`

Verificado en la isla actual (`IslandHomeView.swift`, HEAD `3e2a59db`):
la "sesión en vivo" se deriva de las tres listas que ya sondea el
poller (`GET /v1/tasks?status=...&kind=propuesta`). Los pasos son
las tareas mismas (aplicadas = hechas, planificadas + en espera = en
curso) y el diff sale del `patch` de la primera tarea con parche.
Esta sesión porta esa lógica tal cual; ningún dato se inventa y
ningún paso de terminal se fabrica: si la API no da un paso o un
diff, esa parte no se muestra.

### 13.2 Archivo nuevo (1)

- `Views/JeslySessionCardView.swift` — `JeslySessionView` + porte
  verbatim de `PatchStats` (`JeslyPatchStats`/`JeslyPatchTicker`) y
  de los pasos (`JeslySessionStep`, `JeslyStepIcon`, `shortTime`
  HH:mm con los dos formateadores ISO8601 de la isla).
  Cromo de Coucou: `CardBackground(wash: nil)` como la tarjeta de
  sesión de Coucou, `PrimaryButton`/`SecondaryButton` verbatim,
  padding izquierdo 116 como `JeslyProposalView`.

### 13.3 Qué muestra la tarjeta y de dónde sale cada dato

- Cabecera "Sesión en vivo": punto hueso si `apiReachable`, gris si
  no; rama de la primera tarea activa ("rama X"); sin sesión:
  "Sin sesión activa" (API arriba) o "API local sin responder"
  (API apagada). Todo de las listas del poller.
- Contador de diff (archivo +N −M): del `patch` de la primera tarea
  con parche; cuenta líneas `+`/`-` sin las cabeceras `+++`/`---`;
  el archivo sale de la primera cabecera `+++` (o `---` si se borró).
- Pasos (máx. 4): aplicadas arriba con ✓, planificadas + en espera
  abajo con spinner; hora HH:mm de `updatedAt`. Sin tareas:
  "Nada en curso. Cuando un agente proponga algo, aparece aquí."
- Botones de la tarea en curso: sus `availableActions` (Aplicar /
  Ejecutar / Descartar / Revertir), primaria = primera no
  destructiva, por `store.act` con `shownId` capturado (igual que la
  sesión 2). Sin parche no hay contador de diff: no se inventa.

### 13.4 Cableado (3 archivos tocados)

- `CoucouKit/IslandTypes.swift`: caso nuevo `IslandView.jeslySession`
  (sin switch exhaustivo que romper; `IslandRootView` itera
  `allCases`; `HookServer.expandIfNeeded` y `VoiceWakeFilter` tienen
  `default`).
- `App/IslandViewContent.swift`: dispatch a `JeslySessionView()`.
- `JeslyIsland/JeslyProposalStore.swift`: `syncIsland` ahora elige
  por estado de `current` — esperando → `.jeslyProposal` (sesión 2,
  intacta); planificada/aplicada → `.jeslySession`. Puede cambiar
  entre las dos vistas JESLY cuando la isla está expandida; con la
  isla plegada abre con `.hookExpand` (el observador de
  `IslandWindowController` acepta cualquier `IslandView` como
  objeto, verificado). Cuando no queda nada, cierra las dos vistas.
  Cambio de comportamiento documentado: la rama planificada/aplicada
  de `JeslyProposalView` ya no se alcanza por `syncIsland` — sus
  botones viven ahora en la tarjeta de sesión. La tarjeta de
  permiso (Permitir/Denegar/Siempre) no cambia.

### 13.5 Verificación sin compilar (hecha)

- Balance llaves/paréntesis/corchetes **0** (scanner Swift-aware con
  interpolación) en los 4 archivos nuevos/tocados.
- Sin endpoint nuevo: grep — el archivo nuevo solo menciona en
  comentarios el endpoint de listas que ya existe; no hay
  `GET /v1/tasks/:id`, no hay pasos ni diffs hardcodeados.
- Sin hook en el camino de JESLY: solo menciones en comentarios y
  `.hookExpand` (el mecanismo legítimo de Coucou para abrir la isla,
  igual que la sesión 2).
- Sin colisión de nombres (`JeslySessionView`, `JeslyPatchTicker`,
  `JeslyPatchStats` no existen en Coucou). `project.yml` sin tocar
  (el glob `Sources` ya incluye `Sources/JeslyIsland/`).
- **No afirmo que compile** — solo la Mac lo confirma. Sospechosos
  si falla: el `switch` nuevo en `IslandViewContent`, el caso nuevo
  en `IslandTypes`, o el `syncIsland` reescrito del store.

### 13.6 Riesgos y límites conocidos

- Con la API apagada no aparece ninguna tarjeta nueva ni hay errores
  (mismo comportamiento que las sesiones 1–2).
- Si JC está en otra vista de la isla (chat, ajustes) cuando empieza
  una tarea, la tarjeta no se la roba: aparece en el siguiente
  sondeo (5 s) o al volver al home.
- Los pasos se derivan de las listas del poller, no de un log de
  ejecución: una tarea recién decidida puede verse un instante como
  "en curso" hasta el siguiente sondeo bueno (igual que la isla).
- La tarjeta no pone badge en la pill (sigue sin haber `AgentTask`
  de JESLY en `state.tasks`). Follow-up, no de esta sesión.
- Verificación/publicación (`POST /v1/tasks/:id/verify`, `/publish`)
  NO están en esta sesión: eso es Fase 4.

### 13.7 Para la Fase 4

- Verificación/publicación en la tarjeta (mapa A):
  `POST /v1/tasks/:id/verify` y `/publish`.
- Pill `jesly_chat` + proveedor `JeslyChatProvider` (mapa D);
  `ChatProvider` de Coucou sigue sin tocarse.
- Voz "Oye JESLY" (mapa E) y ojos (mapa C).

## §14. FASE 4, SESIÓN 1 — Verificar/Publicar + chat (proveedor y pill)

### 14.1 Qué se hizo

- `JeslyAPIClient`: `chat(message:provider:attachments:)` (porte
  verbatim de la isla, `POST /v1/chat`) + `verify(taskId:)` y
  `publish(taskId:)` nuevos.
- `JeslyModels`: `JeslyChatProvider` (porte verbatim del struct
  `ChatProvider` de la isla, renombrado — el enum de Coucou ya usa
  ese nombre) + `JeslyVerificationReport` /
  `JeslyVerificationCheck` / `JeslyPublishRecord`.
- `JeslyProposalStore`: `verify(task:)` y `publish(task:)`, con
  `lastVerification` / `lastPublish` publicados para la tarjeta.
- `JeslySessionView`: botones **Verificar** y **Publicar** solo
  cuando la tarea está en `aplicada`; el feedback muestra el
  resumen del informe o del registro.
- `PillCatalog`: pill `jesly_chat` (categoría `.ai`, color hueso
  `#E8E0D0`, `source: .agent`). `SettingsView` (hint de la fila):
  JESLY no pide clave — sin esa guarda pediría la de OpenAI.

### 14.2 Verificación/publicación: evidencia, no invento

- Los endpoints NO los usa el cliente de la isla actual, pero
  EXISTEN en el servidor del mismo repo, HEAD `3e2a59db`:
  `apps/api/src/routes/tasks.ts:779` (`POST /v1/tasks/:id/verify`)
  y `:868` (`POST /v1/tasks/:id/publish`); plan v2 §8/§9.
- Solo tareas en `aplicada` y kind `propuesta` (409 si no).
  `verify` exige `checks` no vacío (400 si falta): se mandan las
  comprobaciones locales por defecto del propio servidor
  (`publish.ts: defaultChecks`, caso sin cloud: health a
  `127.0.0.1:3000/health` y a `127.0.0.1:3003`). `publish` sin
  cuerpo usa los defaults del servidor, que detectan si el cambio
  toca `cloud/` y verifican contra lo desplegado.
- Un veredicto con fallos es 200, no excepción: `passed` false y
  la tarjeta muestra qué falló. `publish.status` es `publicada` /
  `parcial` / `fallida`, con `failedAt` (`push`/`deploy`/`verify`)
  y `error`. Nunca se fusiona a main.

### 14.3 El chat en esta sesión

- Transporte listo: `JeslyAPIClient.chat` + `JeslyChatProvider.all`
  (ollama-local, freellmapi, groq, gemini, openrouter) + pill
  `jesly_chat` en Ajustes → Active pills → "AI for the chat".
  Sin modelo fijo: el router elige y la respuesta trae el modelo
  real (`ChatResponse.model`), igual que la isla.
- Sin API no hay chat y no hay errores: el cliente lanza
  `serverUnreachable` y la vista de chat (sesión 2) lo muestra
  como "API local sin responder", igual que las tarjetas.
- La vista de chat con el selector de proveedor y el historial
  llega en la Fase 4, sesión 2. Esta sesión es el cimiento:
  proveedor + transporte + pill.

### 14.4 Verificación sin compilar (hecha)

- Balance llaves/paréntesis/corchetes **0** (scanner Swift-aware
  con interpolación anidada; la primera pasada dio falsos
  positivos por ternarios con strings dentro de `\(...)`, y la
  segunda con pila de estados los dejó en 0) en los 6 archivos
  nuevos/tocados.
- `verify`/`publish` usan el `task id` exacto (grep); un solo
  `enum ChatProvider` (Coucou) + un solo `struct
  JeslyChatProvider` (grep); pill `jesly_chat` en el catálogo
  (grep); sin hook en el camino de JESLY (solo comentarios).
- `project.yml` sin tocar en esta sesión.
- **No afirmo que compile** — solo la Mac lo confirma.
  Sospechosos si falla: los modelos nuevos con valores por defecto
  en `JeslyModels`, o los botones nuevos en `JeslySessionView`.

### 14.5 Riesgos y límites conocidos

- `verify` manda las comprobaciones locales por defecto: si la
  tarea toca `cloud/`, el botón correcto es Publicar (el servidor
  calcula solo las comprobaciones desplegadas). Verificar una
  tarea de cloud con checks locales puede dar verde en local y no
  decir nada de lo desplegado.
- La pill `jesly_chat` aún no abre ninguna vista de chat: eso es
  la sesión 2. Activarla solo la registra.
- Con la API apagada, Verificar/Publicar fallan con el mensaje
  "La API de JESLY no responde…", igual que el resto de acciones.
- Sin badge en la pill (sigue sin haber `AgentTask` de JESLY en
  `state.tasks`).

### 14.6 Para la Fase 4, sesión 2

- Vista de chat JESLY en la isla: selector de proveedor
  (`JeslyChatProvider.all`), historial, modelo real de la
  respuesta, entrada de texto; sin API, "API local sin responder".
- Voz "Oye JESLY" (mapa E) y ojos (mapa C) quedan para después.

## §15. FASE 4, SESIÓN 2 — Vista de chat JESLY (2026-11-27, local, SIN pushear, SIN compilar)

### 15.1 Qué se hizo

- Vista de chat `JeslyChatView` (`Views/JeslyChatView.swift`, nueva):
  selector de proveedor (chip que cicla), historial, entrada de
  texto y envío por `JeslyAPIClient.chat`. Cromo reutilizado de
  `PromptView` (fondo `CardBackground(wash: .indigo)`, lista con
  `ScrollViewReader` que baja sola, fila de entrada con
  `SendButtonStyle`, mismo padding); mensajes con el formato de la
  isla actual (`ChatView`, HEAD `3e2a59db`): "Tú" / "JESLY" y debajo
  de cada respuesta de JESLY el modelo REAL que respondió
  (`ChatResponse.model`, con el proveedor: "groq ·
  openai/gpt-oss-20b"), nunca uno inventado. Si la respuesta no trae
  modelo, la fila no muestra ninguno.
- Store `JeslyChatStore` (`JeslyChatStore.swift`, nuevo, singleton
  `@MainActor` como `JeslyProposalStore`): el historial vive ahí,
  no en la vista, para no perderse al cambiar de vista. `send`
  llama a `chat(message:provider:)` con el proveedor elegido
  (nil = Automático) y guarda proveedor y modelo reales de cada
  respuesta. El proveedor elegido persiste en UserDefaults
  (`com.jesly.island.chatProvider`).
- Apertura desde la pill `jesly_chat` por las dos vías de Coucou:
  botón "Chat with JESLY" en la tarjeta de la pill
  (`IntegrationCardView`, sin puerta de `isConfigured` — JESLY no
  pide clave) y la flecha ↗ (`openAgentTarget`: `case "jesly_chat":
  state.view = .jeslyChat`). Caso nuevo `IslandView.jeslyChat` +
  dispatch en `IslandViewContent`.
- La tarjeta de la pill ya no miente: `statusLabel` devuelve
  "Ready · no setup needed" para `jesly_chat` (antes caía en "Key
  not configured": `isConfigured` es false por defecto y
  `ChatProvider(pillID:)` es nil para esta pill).

### 15.2 Qué pasa con la API apagada

Sin errores en la interfaz. Antes del primer envío la vista dice
claro que la API no responde en 127.0.0.1:3000 y cómo arrancarla
(`scripts/arrancar-todo.sh`); si el envío falla, la respuesta es el
mensaje de la isla actual ("No pude hablar con la API. Revisa que
esté arrancada.") y el motivo queda en `lastError` bajo la entrada.

### 15.3 Qué NO se hizo en esta sesión

- Sin zona para soltar archivos (ojos, mapa C) ni micrófono (voz,
  mapa E): la vista no manda adjuntos. Sin workflows ni
  habilidades (Fase 5). Sin tocar bundle id, entitlements,
  `HookServer`, `PillCatalog` ni `project.pbxproj`.
- Las tarjetas de Propuesta/Permiso y Sesión en vivo quedan
  intactas: `syncIsland` no roba la vista de chat (`.jeslyChat` no
  está en su lista de vistas que puede reemplazar) y solo cierra
  `.jeslyProposal`/`.jeslySession`.

### 15.4 Verificación sin compilar (hecha)

- Balance llaves/paréntesis/corchetes **0** en los 5 archivos
  nuevos/tocados (escáner por líneas; la primera pasada dio un
  falso +1 por la interpolación anidada
  `"\(... "\(provider) · \(model)")"` y el trazado por línea lo
  dejó en 0; el HEAD sin tocar da el mismo artefacto en los
  archivos grandes, así que se comparó contra el HEAD).
- El chat usa `JeslyChatProvider` (grep): ningún uso del
  `ChatProvider` de Coucou en el camino de JESLY; un solo `enum
  ChatProvider` en todo el módulo. Sin respuestas hardcodeadas
  (grep: sin TODO/lorem; el único texto de error es el de la isla
  actual, que se muestra como mensaje, no como respuesta
  inventada).
- `project.yml` sin tocar en esta sesión.
- **No afirmo que compile** — solo la Mac lo confirma.
  Sospechosos si falla: `JeslyChatView` (usa `CardBackground`,
  `TypingDotsView` y `SendButtonStyle` de Coucou, como
  `PromptView`) o el `switch` nuevo en `IslandViewContent`.

### 15.5 Riesgos y límites conocidos

- El historial de chat no persiste entre arranques (solo vive en
  el store en memoria, como el de Coucou).
- Sin badge en la pill (sigue sin haber `AgentTask` de JESLY en
  `state.tasks`): con la isla en otra vista, un mensaje nuevo no
  avisa.
- La vista no roba otras vistas de la isla: si JC está en ajustes
  o en una tarjeta, el chat se abre solo al tocar la pill.

### 15.6 Para la Fase 4, sesión 3

- Voz "Oye JESLY" (mapa E: demonio Vosk + `GET
  /v1/voice/wake/status` + modo voz con interrupción) y ojos
  (mapa C: soltar archivo → `POST /v1/chat` con attachments).

## §16. FASE 4, SESIÓN 3 — Voz "Oye JESLY" + ojos (2026-11-27, local, SIN pushear, SIN compilar)

### 16.1 El endpoint de wake SÍ existe (con evidencia)

- `GET /v1/voice/wake/status` existe en el servidor, HEAD
  `3e2a59db`: `apps/api/src/routes/voice.ts:57` → `getWakeStatus`
  (`apps/api/src/voice/wake.ts`). El demonio vive aparte
  (`services/wake-word/daemon.py`, Vosk local) y expone su estado
  en `127.0.0.1:3004/status`, con timeout de 2 s. Respuesta:
  `{listening, state: "listening"|"heard"|"thinking"|"speaking"|
  "stopped"|null, engine: "vosk"|"openwakeword"|null,
  uptimeSeconds, wakeCount, error}`. Demonio caído = listening
  false con 200, nunca 500.
- El demonio hace el ciclo completo DEL LADO DEL SERVIDOR
  (`services/wake-word/cycle.py`: STT → chat → TTS) cuando oye
  "Oye JESLY". La app NO graba cuando el demonio oye la frase:
  eso lo hace el demonio solo. La app solo sondea el estado cada
  5 s (`JeslyVoiceStore`, igual que `IslandStore.refreshWake` en
  la isla) y lo muestra. Sin demonio ni API, "Escucha en pausa".

### 16.2 Archivos nuevos/cambiados

- NUEVO `JeslyIsland/Voice/VoiceTalker.swift`: porte verbatim de
  la isla actual (grabar 16 kHz mono → `POST /v1/voice/transcribe`
  multipart → `POST /v1/chat` → `POST /v1/voice/synthesize`,
  recortado a 1800 caracteres → reproducir WAV). `interrupt()`
  corta la voz y la grabación a la vez. El audio vive solo en
  memoria y se descarta. Sin sonidos de Mochi: la nube no suena
  (decisión JC); aquí solo suena la voz sintetizada de JESLY.
- NUEVO `JeslyIsland/JeslyVoiceStore.swift`: singleton `@MainActor`
  que sondea `wakeStatus` cada 5 s (`.down` por defecto) y es dueño
  del `VoiceTalker`. Se arranca en `AppDelegate.setupIsland`.
- `Api/JeslyAPIClient.swift`: `wakeStatus()`, `transcribe()` y
  `synthesize()` (porte verbatim del cliente de la isla actual).
- `CoucouKit/PillCatalog.swift`: pill `jesly_voz` (categoría
  `.agent`, color hueso `#E8E0D0`, `source: .agent`). Los ojos NO
  tienen pill: son la zona de soltar archivos del chat, como en
  la isla actual.
- `JeslyIsland/JeslyChatStore.swift`: `send(_:attachments:)` y
  `visionBadge` ("Vio: proveedor / modelo") en el mensaje;
  `appendVoiceExchange` mete el intercambio de voz en el
  historial (sin modelo: el talker solo guarda el texto).
- `JeslyIsland/Views/JeslyChatView.swift`: indicador del demonio
  (punto hueso + "Oye JESLY" + `WakeStatus.displayText`), botón
  del micrófono (micrófono / grabando en hueso / ■ para
  interrumpir / spinner pensando), zona de soltar archivos con
  borde punteado + fila de adjuntos + avisos, `.onDrop(of:
  [.image, .movie])` en toda la vista.
- `App/AppDelegate.swift`: `JeslyVoiceStore.shared.start()` junto
  al poller de propuestas.

### 16.3 Cómo se activa la voz y cómo se interrumpe

- Siempre activa (demonio): decir "Oye JESLY" en voz alta; el
  demonio responde solo por el altavoz. La isla solo muestra el
  estado ("Te escuchó — pensando…", "Hablando…").
- Manual (micrófono en el chat): tocar el micrófono → graba;
  tocarlo de nuevo → transcribe, pregunta y habla. Mientras
  JESLY habla, tocar ■ la interrumpe en mitad de la frase. Si
  falla, el motivo claro queda en la línea de estado, nunca un
  error que rompa la interfaz.
- El permiso de micrófono ya existe en el fork
  (`project.yml`: `NSMicrophoneUsageDescription` en 3 targets);
  lo pide macOS al empezar a grabar, igual que el dictado Flow.
  Sin permisos nuevos.

### 16.4 Cómo se suelta un archivo y qué formato lleva

- Arrastrar una imagen o un video a la vista de chat (o a la
  zona punteada): se ve en la fila de adjuntos y se manda con el
  mensaje por `POST /v1/chat` con `attachments: [{kind,
  mediaType, data(base64)}]`, formato exacto de la isla actual.
  Límites del servidor, validados antes de enviar: imágenes
  10 MB, videos 50 MB, máx. 4 adjuntos y 1 video por mensaje.
  Sin texto, el mensaje es "Mira este adjunto y dime qué ves.".
  La respuesta muestra "Vio: proveedor / modelo" debajo.

### 16.5 Qué pasa con la API apagada

Nada nuevo y sin errores, mismo comportamiento que las sesiones
anteriores: el sondeo deja el estado en `.down` ("Escucha en
pausa"), el micrófono muestra el motivo claro al intentar grabar
y los adjuntos fallan con el mensaje de error de la isla actual.

### 16.6 Verificación sin compilar (hecha)

- Balance llaves/paréntesis/corchetes 0 (escáner Swift-aware con
  interpolación) en los archivos nuevos/tocados; la voz usa el
  endpoint real de la isla (`GET /v1/voice/wake/status`, grep) y
  los adjuntos el formato real de `POST /v1/chat` (grep).
- `project.yml` sin tocar en esta sesión. **No afirmo que
  compile** — solo la Mac lo confirma. Sospechosos si falla:
  `VoiceTalker` (AVFoundation) o `JeslyChatView` (UTType, drop).

### 16.7 Riesgos y límites conocidos

- El demonio Vosk corre fuera de la app: si no está arrancado
  (`services/wake-word/`), la escucha siempre activa no existe y
  la isla solo muestra "Escucha en pausa". La app no arranca el
  demonio.
- El intercambio de voz queda en el historial sin modelo (el
  talker no lo guarda); el chat escrito sí muestra el modelo real.
- El historial no persiste entre arranques. Sin badge en la pill.
- Sin workflows ni habilidades (Fase 5).

### 16.8 Para la Fase 5

Workflows, habilidades y recordatorios (mapas B y F); decidir qué
pills de Coucou quedan (Flow, Mail, música, WhatsApp, demo,
semanal).

## §17. FASE 5, SESIÓN 1 — Workflows, habilidades y recordatorios

### 17.1 Qué se hizo

- Cliente: `workflows()`, `runWorkflow(id:)`, `setWorkflowEnabled(id:enabled:)`,
  `deleteWorkflow(id:)`; `skills()`, `testSkill/approveSkill/rejectSkill/uninstallSkill(id:)`;
  `reminders()`, `createReminder(text:)`, `silenceReminder(id:)`, `deleteReminder(id:)`.
  Se añadió el helper `sendVoid` (rutas sin cuerpo útil), porte verbatim de la isla.
- Modelo nuevo `JeslyReminder` (forma exacta de `ReminderView` en
  `personal/reminders.ts`); los comentarios "sin uso" de `JeslyWorkflow`/`JeslySkill`
  pasan a Fase 5.
- Store nuevo `JeslyWorkflowsStore` (singleton `@MainActor`, sondeo cada 15 s como la
  isla, best-effort) + `JeslySkillAction`.
- Vistas nuevas `JeslyWorkflowsView`, `JeslySkillsView`, `JeslyRemindersView`, porte de
  `WorkflowsSkillsViews.swift` de la isla (la de recordatorios sigue su mismo estilo;
  la isla no tiene vista propia de recordatorios, llegan por chat).
- Ajustes → JESLY: tres GroupBox nuevos (Workflows, Habilidades, Recordatorios) tras
  las reglas "Siempre". Arranque en `AppDelegate.setupIsland`.
- **Corrección tras la verificación de JC (2026-11-27 19:01 AST):** la fila JESLY
  solo existía en la ventana de Ajustes suelta; en el Flow window (`FlowHub`),
  que es el que JC usa, `HubPage` no tenía caso `jesly` y la sección era
  inalcanzable. Se añadió el caso `jesly` (`FlowHub.swift`: enum, `notchPages`
  tras `.agents`, `settingsSection` → "jesly", título "JESLY", `cloud.fill`) y
  su color hueso `#E8E0D0` en `HubHeroTheme.of` (`FlowHubMochis.swift`, switch
  exhaustivo). La fila JESLY aparece ahora en el menú NOTCH del Flow window,
  entre Agentes y Chat.

### 17.2 Endpoints (todos existen, con evidencia)

- Workflows (`routes/workflows.ts`, HEAD `3e2a59db`): `GET /v1/workflows`,
  `POST /v1/workflows/:id/run` (202), `PATCH /v1/workflows/:id { enabled }`,
  `DELETE /v1/workflows/:id`.
- Habilidades (`routes/skills.ts`): `GET /v1/skills`,
  `POST /v1/skills/:id/test|approve|reject|uninstall`. Instalar desde manifiesto es
  follow-up: `POST /v1/skills/install` existe, pero la isla aún no sube manifiestos.
- Recordatorios (`routes/reminders.ts`): `POST /v1/reminders { text }` → 201
  `{ reminder, confirmation, push_configured }`, `GET /v1/reminders`,
  `POST /v1/reminders/:id/silence`, `DELETE /v1/reminders/:id`.

### 17.3 Qué se ve y dónde

- Ajustes → JESLY → "JESLY — Workflows": nombre + horario, Ejecutar / Pausar-Reanudar /
  Borrar. Ejecutar crea una tarea: su progreso se ve en la tarjeta de sesión en vivo.
- "JESLY — Habilidades": nombre + estado + versión + descripción; Probar (en_revision o
  instalada), Aprobar/Rechazar (en_revision), Desinstalar (instalada).
- "JESLY — Recordatorios": campo en lenguaje natural + Crear; cada uno con fecha, estado
  (pendiente/disparado/silenciado), Hecho y Borrar. La confirmación del último creado
  muestra fecha y hora completas.
- Con la API apagada las tres listas quedan vacías y se muestra el motivo, sin errores.

### 17.4 Hallazgo: no hay endpoint "hecho"

Un recordatorio ES un workflow programado de un solo disparo con el marcador
`[recordatorio]`; silenciarlo desactiva el workflow para que no suene más. Por eso el
botón "Hecho" llama a `POST /v1/reminders/:id/silence`. No se inventó otra ruta.

### 17.5 Verificación sin compilar (hecha)

- Balance llaves/paréntesis/corchetes 0 (escáner Swift-aware con interpolación) en los
  6 archivos nuevos/tocados.
- Cada endpoint usado existe en la isla actual y en el servidor (grep contra el cliente
  de la isla y contra `routes/workflows.ts`, `routes/skills.ts`, `routes/reminders.ts`).
- Sin colisión de nombres (`JeslyWorkflowsStore`, `JeslyWorkflowsView`, `JeslySkillsView`,
  `JeslyRemindersView`, `JeslyReminder`, `JeslySkillAction`).
- `project.yml` sin tocar en esta sesión. **No afirmo que compile** — solo la Mac lo
  confirma. Sospechosos si falla: `JeslyWorkflowsSkillsViews.swift` o el store nuevo.

### 17.6 Riesgos y límites conocidos

- Las tres listas se refrescan cada 15 s; un run recién lanzado tarda un sondeo en
  aparecer como tarea en curso (igual que la isla).
- El historial de recordatorios disparados/silenciados se lista igual que los
  pendientes: la API no filtra por estado.
- Sin badge en la pill. Sin instalar habilidades desde manifiesto (follow-up).
- La decisión de qué pills de Coucou quedan (Flow, Mail, música, WhatsApp, demo,
  semanal) NO se tomó en esta sesión: va con JC después.

### 17.7 Para la Fase 5, sesión 2

Decidir con JC qué pills de Coucou quedan y quitar o dejar las demás; investigación
profunda (`POST /v1/investigar`) y cuentas conectadas (mapa F resto); resumen diario.

## §18. FASE 5, SESIÓN 2 — Investigación profunda, cuentas conectadas, resumen diario

### 18.1 Qué se hizo

- **Investigación profunda** (desde el chat de JESLY): botón de lupa junto
  al micrófono que activa el modo investigar; el envío va por
  `POST /v1/investigar` en vez de por el chat (con adjuntos no hay
  investigación: cae al chat normal). La isla actual no tiene este
  botón: su agente investiga con la herramienta interna
  (`investigar_profundo`); aquí la investigación se pide explícita
  y el informe llega con sus fuentes como enlaces que se pueden abrir.
  Mientras investiga se ve "Investigando en la web… puede tardar unos
  segundos." (tarda más que un chat: varias búsquedas + descarga de
  páginas). Modelos nuevos `JeslyResearchResult`, `JeslyResearchSource`,
  `JeslyFailedPage`; el mensaje de chat guarda el informe entero
  (`JeslyChatMessage.research`).
- **Cuentas conectadas** (solo lectura): GroupBox nuevo "JESLY — Cuentas
  conectadas" en Ajustes → JESLY (proveedor, cuenta, scopes, expira).
  Sin cuentas, el texto dice que se conectan desde el servidor.
  Conectar no se hace desde la isla: Google es OAuth con redirect y
  GitHub pide un token fine-grained de solo lectura.
- **Resumen diario**: GroupBox nuevo "JESLY — Resumen diario" en
  Ajustes → JESLY. Vista previa con "Ver el de hoy" (texto compuesto
  + contadores + fuentes sin leer), programar por hora ("8:00") y
  Apagar. El resumen programado ES un workflow ("Resumen diario —
  buenos días", marcador `[resumen-diario]`): su hora se deriva de
  la lista de workflows (cron `M H * * *`), nunca se inventa.
- Store `JeslyWorkflowsStore`: `accounts`, `dailyDigest`, `digestHour`
  + `refreshAccounts()` / `refreshDailyDigest()` en el sondeo de 15 s
  y acciones `scheduleDailyDigest(hour:)` / `deleteDailyDigest()`.

### 18.2 Endpoints (todos existen, con evidencia)

Montados en `apps/api/src/index.ts` (digest :153, investigar :158,
cuentas :160), HEAD del scaffold = isla actual:

- Investigación (`routes/investigar.ts`): `POST /v1/investigar
  { pregunta, provider? }` → 200 `{ respuesta, fuentes: [{ titulo,
  url, fecha, fechaPublicacion, verificada, fragmento }],
  fechaConsulta, consultas, paginasFallidas, fuente, provider?,
  model? }`. 400 sin pregunta o >1000 caracteres; 503 sin acceso a
  la web (nunca una respuesta inventada). `fuente` es "modelo" (el
  router sintetizó) o "extractiva" (sin router o el modelo falló).
  `MAX_PAGES = 8` (`research/deep-research.ts`).
- Cuentas (`routes/cuentas.ts`): `GET /v1/cuentas` → `{ cuentas }`
  (`accounts/store.ts`: `PublicAccount`: proveedor, cuenta, scopes,
  expira, conectado, actualizado; sin tokens). Sin cuentas, lista
  vacía; sin base de datos, 503. Conectar/desconectar quedan fuera
  de esta sesión por decisión (no por falta de endpoint: existen
  `POST /v1/cuentas/:proveedor/conectar|desconectar`).
- Resumen (`routes/digest.ts`): `GET /v1/resumen-diario` →
  `{ digest, propuestas, pendientes, workflows_hoy, recuerdos,
  errores }`; `POST /v1/resumen-diario { hora }` → 201/200
  `{ workflow, hora, push_configured }` (crea o actualiza el
  workflow "Resumen diario — buenos días", `DIGEST_WORKFLOW_NAME`);
  `DELETE /v1/resumen-diario` → `{ deleted: true }` (404 si no hay
  ninguno). 400 sin hora o con formato distinto de HH:MM; 503 sin
  base de datos.

### 18.3 Dónde se ve y qué pasa con la API apagada

- Chat de JESLY (isla): lupa junto al micrófono; con el modo activo
  el campo dice "Investiga en la web…". La respuesta trae el informe
  en formato fijo + la línea "Investigación · modelo/extractiva ·
  N fuentes · M verificadas · YYYY-MM-DD" + cada fuente como enlace
  (✓ verificada / ! no verificada) + cuántas páginas no se pudieron
  leer. Sin modelo (extractiva) no hay línea de modelo, como en el
  chat normal. Sin API: "No pude investigar. La API de JESLY no
  responde…" como mensaje de JESLY, sin romper la interfaz.
- Ajustes → JESLY: "JESLY — Cuentas conectadas" y "JESLY — Resumen
  diario" tras "JESLY — Recordatorios". Con la API apagada las dos
  secciones muestran el motivo, sin errores; el resumen programado
  no muestra hora (no hay workflow en la lista).

### 18.4 Inventario de pills de Coucou en el fork (para decidir con JC)

Fuente única: `PillCatalog.all` (`CoucouKit/PillCatalog.swift`), 33
pills. **Fase 5, sesión 3 (2026-11-27): las 24 marcadas "Quitar"
se quitaron del catálogo y de todo sitio que las referenciaba;
quedan 9 pills: 3 de JESLY + 6 condicionales, pendientes de la
confirmación de JC.** **Fase 7, sesión 11 (2026-11-30): quedan 7 pills + las propias — las 3 de JESLY son una sola (`jesly_propuestas`); `jesly_chat` y `jesly_voz` se retiraron del catálogo.**
"Equivalente JESLY" es lo que la isla actual ya tiene (su propio
`PillCatalog.swift` en `apps/island`). Las pills de servicio de
Coucou se alimentan por n8n: sin feed configurado no muestran nada.

| Pill | Qué hace | Equivalente JESLY | Recomendación |
|---|---|---|---|
| VS Code (`integration_claude`) | Vigila sesiones de Claude Code en VS Code | No (JESLY no vigila terminales) | Quedarse solo si JC usa Claude Code en VS Code |
| Cursor (`agent_cursor`) | Vigila sesiones de Cursor | No | Quedarse solo si JC usa Cursor |
| Antigravity (`agent_antigravity`) | Vigila sesiones de Antigravity | No | Quitada en Fase 5 sesión 3 (2026-11-27) — quitar (JC no lo usa) |
| Codex (`agent_codex`) | Vigila sesiones de Codex | No | Quedarse solo si JC usa Codex |
| Gemini CLI (`agent_gemini`) | Vigila sesiones de Gemini CLI | No | Quedarse solo si JC lo usa |
| Copilot CLI (`agent_copilot`) | Vigila sesiones de Copilot | No | Quitada en Fase 5 sesión 3 (2026-11-27) — quitar |
| Muse Code (`agent_muse`) | Vigila sesiones de Muse | No | Quitada en Fase 5 sesión 3 (2026-11-27) — quitar |
| OpenCode (`agent_opencode`) | Vigila sesiones de OpenCode | No | Quitada en Fase 5 sesión 3 (2026-11-27) — quitar |
| Amp (`agent_amp`) | Vigila sesiones de Amp | No | Quitada en Fase 5 sesión 3 (2026-11-27) — quitar |
| Hermes (`agent_hermes`) | Vigila sesiones de Hermes | No | Quitada en Fase 5 sesión 3 (2026-11-27) — quitar |
| Claude Desktop (`agent_claude-desktop`) | Sesiones de la app Claude Desktop | No (el cerebro de JESLY es FreeLLMAPI/Ollama/Groq/Gemini/OpenRouter por la API) | Quitada en Fase 5 sesión 3 (2026-11-27) — quitar |
| JESLY (`jesly_propuestas`) | Propuestas esperando aprobación | Sí, es JESLY | **Quedarse** |
| JESLY Voz (`jesly_voz`) | Estado "Oye JESLY" + micrófono | Sí, es JESLY | Retirada en Fase 7, sesión 11 (2026-11-30) — la voz vive en el chat nativo (micrófono + chip "Oye JESLY") |
| Anthropic (`ai_anthropic`) | Chat directo con Anthropic | Sí: JESLY Chat (router por la API) | Quitada en Fase 5 sesión 3 (2026-11-27) — quitar (el cerebro ya cubre; evita llaves que JESLY no necesita) |
| Google AI (`ai_google`) | Chat directo con Google AI | Sí: JESLY Chat (Gemini entra por el router) | Quitada en Fase 5 sesión 3 (2026-11-27) — quitar |
| OpenAI (`ai_openai`) | Chat directo con OpenAI | Sí: JESLY Chat | Quitada en Fase 5 sesión 3 (2026-11-27) — quitar |
| Ollama (`ai_ollama`) | Chat directo con Ollama local | Sí: JESLY Chat (ollama-local es proveedor del router) | Quitada en Fase 5 sesión 3 (2026-11-27) — quitar |
| LM Studio (`ai_lmstudio`) | Chat directo con LM Studio | Sí: JESLY Chat | Quitada en Fase 5 sesión 3 (2026-11-27) — quitar |
| JESLY Chat (`jesly_chat`) | Chat con JESLY por la API | Sí, es JESLY | Retirada en Fase 7, sesión 11 (2026-11-30) — el chat es la pill única JESLY (`jesly_propuestas`) |
| Resend (`integration_resend`) | Email transaccional | No | Quitada en Fase 5 sesión 3 (2026-11-27) — quitar (JC no lo usa; la API no lo expone) |
| n8n (`integration_n8n`) | Estado de n8n | No | Quitada en Fase 5 sesión 3 (2026-11-27) — quitar, salvo que quede alguna pill alimentada por n8n |
| Vercel (`integration_vercel`) | Estado de deploys en Vercel | No (la isla lo tiene "próximamente") | Quedarse solo si se cablea el feed de n8n; si no, es adorno |
| GitHub (`integration_github`) | Estado de GitHub | Parcial: cuentas conectadas (PRs y build por la API) | Quedarse solo si se cablea el feed; el resto ya lo da Cuentas conectadas |
| Notion (`integration_notion`) | Estado de Notion | No | Quitada en Fase 5 sesión 3 (2026-11-27) — quitar |
| Cal.com (`integration_calcom`) | Estado de Cal.com | No | Quitada en Fase 5 sesión 3 (2026-11-27) — quitar |
| Stripe (`integration_stripe`) | Estado de Stripe | No | Quitada en Fase 5 sesión 3 (2026-11-27) — quitar |
| Apple Music (`integration_music`) | Música en la isla (Mochi bailaba) | No (la nube no baila ni suena) | Quitada en Fase 5 sesión 3 (2026-11-27) — quitar |
| Spotify (`integration_spotify`) | Música en la isla | No | Quitada en Fase 5 sesión 3 (2026-11-27) — quitar |
| Mail (`integration_mail`) | Agente de correo (buscar, leer, responder, reglas) | Parcial: cuentas conectadas leen Gmail | Quitada en Fase 5 sesión 3 (2026-11-27) — quitar por ahora: responder y reglas duplican lo que JESLY ya lee por la API y piden su propia configuración; se revisita si JC quiere responder correo desde la isla |
| WhatsApp (`integration_whatsapp`) | WhatsApp en la isla (gateway GOWA local) | No (la isla lo tiene "próximamente — bot §16") | Quitada en Fase 5 sesión 3 (2026-11-27) — quitar (pide un gateway local que JC no corre) |
| Crypto (`integration_crypto`) | Portfolio cripto | No | Quitada en Fase 5 sesión 3 (2026-11-27) — quitar |
| Coucoudoro (`integration_coucoudoro`) | Temporizador trabajo/descanso local | No | Quitada en Fase 5 sesión 3 (2026-11-27) — quitar (extra local sin coste, pero fuera del producto) |
| Portfolio (`integration_portfolio`) | Portfolio de inversiones | No | Quitada en Fase 5 sesión 3 (2026-11-27) — quitar |

Resumen del inventario tras la Fase 5, sesión 3: quedan 3
incondicionales (las de JESLY) + 6 condicionales (VS Code, Cursor,
Codex, Gemini CLI si JC los usa; GitHub y Vercel si se cablea su
feed) y se quitaron 24. Las pills de agente solo muestran sesiones
si los hooks están instalados, y eso es Fase 6 (conflicto de hooks:
solo una app dueña de `~/.claude/settings.json`).

**No son pills** (features aparte, no están en `PillCatalog`):

- **Flow** (Dictado, Notetaker, Estadísticas, Diccionario,
  Fragmentos, Estilos): páginas del Flow window. Dictado:
  quedarse (dictar en cualquier app, offline con Parakeet; distinto
  del modo voz de JESLY, que es chat por voz). Notetaker: decidir
  con JC (graba llamadas, pide micro). El resto son utilidades
  locales sin coste: quedarse.
- **Modo demo** (`DemoEngine`): recorrido guionado, nada en disco.
  Quitar del producto final (JC ya conoce la app); útil solo para
  enseñarla.
- **Resumen semanal** (lunes, imagen para compartir): no se porta;
  lo sustituye el resumen diario de JESLY (esta sesión).

### 18.5 Verificación sin compilar (hecha)

- Balance llaves/paréntesis/corchetes 0 (escáner Swift-aware con
  interpolación) en los 7 archivos nuevos/tocados.
- Cada endpoint usado existe en el servidor y está montado
  (`apps/api/src/index.ts`: digest :153, investigar :158, cuentas
  :160); las formas de respuesta se verificaron contra
  `routes/investigar.ts`, `routes/cuentas.ts`, `routes/digest.ts`,
  `research/deep-research.ts` y `accounts/store.ts`.
- Sin colisión de nombres (todos los tipos `Jesly*` nuevos aparecen
  solo en definición + uso; `researchButton`, `sendResearch`,
  `digestHour` sin choques con Coucou).
- `project.yml` sin tocar en esta sesión. **No afirmo que compile**
  — solo la Mac lo confirma. Sospechosos si falla:
  `Views/JeslyChatView.swift` (enlaces de fuentes, botón de
  investigar) o `Views/JeslyWorkflowsSkillsViews.swift` (vistas
  nuevas de cuentas y resumen).

### 18.6 Riesgos y límites conocidos

- La investigación tarda: varias búsquedas + descarga de páginas;
  la vista lo dice mientras espera, pero no hay cancelación (el
  `POST` sigue hasta responder o fallar).
- Preguntas de más de 1000 caracteres fallan con 400 del servidor;
  la vista no recorta ni avisa antes de enviar.
- El resumen diario se refresca cada 15 s con el resto de Ajustes
  → JESLY; es una consulta barata a Postgres, no un agente.
- Conectar una cuenta (OAuth de Google, token de GitHub) sigue sin
  UI: es trabajo de servidor, no de esta sesión.
- La decisión de pills se tomó y se aplicó en la sesión 3: las 24
  se quitaron; las 6 condicionales quedan pendientes de la
  confirmación de JC (¿usa Claude Code en VS Code, Cursor, Codex,
  Gemini CLI? ¿se cablea el feed de GitHub/Vercel por n8n?).

### 18.7 Hecho en la Fase 5, sesión 3 (2026-11-27)

Las 24 pills se quitaron del catálogo (`PillCatalog.all` pasa de 33
a 9) y de todo sitio que las referenciaba: activas por defecto,
ajustes (GroupBoxes de hooks, hints, Coucoudoro, búsqueda),
`IslandViewContent` (tarjetas, botones, `openAgentTarget`,
`statusDot`/`statusLabel`, `isHooks`), `HookServer` (ruta de
permisos y `validateAgent` rechazan los agentes quitados; la rama
`agy_pre_tool` responde "ask" sin tarjeta; borrados
`agyApprovalGate` y `processAgyApproval`), controladores (sin
maquinaria de pill; Mail sigue sondeando mientras Mail corre, para
las páginas del Flow window; Música/Spotify siguen el seguimiento
para la voz; Crypto/Portfolio quedan sin sondeo en vivo) y
`ServiceDetailRunner`/`ServicePublisher` (solo quedan
Vercel/GitHub). Borrados 9 archivos exclusivos de pills quitadas:
`StripePoller`, `CalcomPoller`, `NotionPoller`, `ResendPoller`,
`ClaudeDesktopChatWatcher`, `CoucoudoroEngine`,
`CoucoudoroController`, `CoucoudoroViews`,
`Tests/CoucoudoroEngineTests`. Verificación sin compilar: balance
0 en los 28 archivos tocados; grep final con 0 hits de los 24 ids
en `Sources` y `Tests` (salvo este documento, que es la
especificación); las 3 de JESLY y las 6 condicionales siguen
presentes. **Sin compilar: solo la Mac lo confirma.**

### 18.8 Para la Fase 6

Verificación en vivo de la sesión 3 en la Mac de JC (pull +
`xcodegen` + build); conectar cuentas desde la isla si JC lo pide
(OAuth Google / token GitHub); conflicto de hooks (solo una app
dueña de `~/.claude/settings.json`; no instalar los hooks de
Coucou hasta entonces). Pendientes sueltos: [HECHO 2026-11-29: paso "Wardrobe tests" quitado del remoto por JC a mano en la web — verificado: 0 menciones, 247 líneas]; responder las 3 decisiones de `PRODUCT_NAME`/bundle id (firmado, CloudKit, nombre del `.app`);
los instaladores de hooks de los agentes quitados siguen en el
código como funciones sin uso desde Ajustes (limpieza posterior);
`AgyPermissionRules` queda sin uso tras borrar `agyApprovalGate`.

## §19. FASE 6, SESIÓN 1 — Plan de verificación en vivo + conflicto de hooks

### 19.1 El conflicto de hooks: hallazgos (medidos, no supuestos)

1. **La isla actual de JESLY NO instala hooks.** Búsqueda en todo
   `jeslyagent/Jesly-agent-ai` (HEAD de trabajo, conector GitHub):
   0 referencias a `settings.json`, a `.claude`, a `nb-hook` y a
   `claude` en `apps/island/`. La isla solo habla con su API por
   HTTP. **No hay conflicto fork ↔ isla actual.** Las dos pueden
   correr a la vez: comparten la API (`127.0.0.1:3000`) y la clave
   del llavero (`com.jesly.island`, la misma, solo lectura), y ven
   las mismas propuestas. Dos matices: las reglas "Siempre" son por
   app (UserDefaults distintos por bundle id), así que una regla
   creada en el fork no auto-aprueba en la isla y viceversa; y si
   las dos están abiertas, conviene actuar solo en una para no
   confundirse (aprobar en una se refleja en la otra en el sondeo
   de 5 s).
2. **El conflicto real es fork ↔ Coucou original.** El fork todavía
   usa las rutas EXACTAS de upstream (renombre aplazado, ver
   FORK-NOTAS.md): support dir `Application Support/NotchBuddy`,
   socket `nb.sock`, script `nb-hook`, entradas en
   `~/.claude/settings.json` (+ `~/.gemini/settings.json` y
   `~/.config/muse/settings.json`). Tres mecanismos silenciosos:
   - **Robo de socket al arrancar.** `HookServer.start()` llama a
     `installHookScript()` y `serverThread()` hace `removeItem` del
     socket y vuelve a enlazarlo. La última app que arranca se queda
     con TODOS los eventos de Claude Code y la otra queda ciega, sin
     ningún aviso.
   - **Reescritura del script en cada arranque.** `start()` escribe
     `nb-hook` + `nb-hook.py` en el support dir compartido. Si el
     relay embebido del fork diverge alguna vez del de upstream, las
     dos apps se pisan el script en cada arranque.
   - **`settings.json` no distingue dueña.** El fork y Coucou
     original escriben el mismo comando nb-hook; `claudeHooksInstalled()`
     devuelve true para cualquiera de las dos. Instalar desde el fork
     con los hooks de Coucou puestos es un no-op en el archivo, pero
     el socket pasa al fork al arrancar.
3. **Las funciones de JESLY no necesitan hooks.** Propuestas, chat,
   voz, ojos, workflows, habilidades, recordatorios, investigación,
   cuentas y resumen van por la API, nunca por nb-hook. Los hooks
   solo alimentan las pills de sesiones CLI (VS Code, Cursor,
   Codex, Gemini CLI). Sin hooks instalados, JESLY funciona
   completo y las pills CLI simplemente no ven sesiones.

### 19.2 Solución propuesta (decisión de JC)

- **A. Recomendada: hooks APAGADOS por defecto en el fork.** No
  instalar los hooks de Claude (ni Gemini/Codex) hasta que JC
  confirme que vigila sesiones de terminal en el fork. JESLY
  funciona completo sin ellos. Si un día los quiere, los instala
  desde Ajustes → Agents con la guarda de abajo, cerrando antes
  Coucou original.
- **B. Renombrar las rutas a `jesly-*` (sesión posterior).**
  `jesly-hook`, `jesly.sock`, `~/.claude/jesly/`, support dir
  `JeslyIsland`. Entonces fork y Coucou podrían coexistir como
  dueños distintos — PERO Claude Code dispararía AMBOS hooks por
  evento (dos entradas en `settings.json`) y un permiso podría
  responderse dos veces o en carrera. No se recomienda sin probarlo;
  la regla de una sola dueña seguiría mandando.
- **C. Traspaso explícito.** "Hacerse dueña" desde la alerta de
  instalación: se instalan los hooks del fork y se cierra la otra
  app. Es la opción A con el fork como dueña.

**Lo implementado en esta sesión (sin instalar ningún hook):**
- Guarda del socket en `HookServer.serverThread()`: antes de borrar
  y enlazar `nb.sock`, sondea si un servidor vivo ya responde; si
  responde, NO toma el socket (log + marca en UserDefaults
  `jeslySocketTakenByOtherApp`, que se limpia en cada arranque).
  Un archivo huérfano (dueño caído) rechaza la conexión y se sigue
  el camino de siempre.
- Alerta al instalar en `SettingsView.installHooks()`: si
  `settings.json` ya tiene entradas nb-hook y no las instaló este
  fork (marca propia `jeslyForkHooksInstalled`, que se pone al
  instalar y se quita al desinstalar), muestra la alerta "Los hooks
  ya tienen dueña" con las dos opciones (Mantener la otra app /
  Hacerse dueña). Sin la marca no se puede distinguir por contenido.
- Aviso visible en Ajustes → Agents (sección Claude): si al
  arrancar el socket ya lo tenía otra app, muestra que este fork no
  ve las sesiones de Claude Code y que hay que cerrar la otra app y
  reiniciar el fork. Sin este aviso la pill diría "instalado" y no
  llegaría ningún evento.
- Archivos: `App/HookServer.swift` (guarda + marca),
  `App/SettingsView.swift` (alerta + aviso + marca de dueña).
  Verificación sin compilar: balance 0 en los 2 (escáner
  Swift-aware; el -6 de paréntesis de `HookServer.swift` es ruido
  del escáner, idéntico en el archivo base upstream); sin
  referencias rotas (grep). **Sin compilar: solo la Mac lo
  confirma.** Los instaladores de Gemini/Codex/Muse comparten el
  mismo nb-hook y el mismo socket, así que la guarda del socket los
  cubre en el mecanismo; sus alertas propias quedan como follow-up.

### 19.3 Plan de verificación en vivo (API arrancada)

Hasta ahora TODAS las verificaciones fueron con la API apagada (0
propuestas sin errores). Esta es la primera con la API arrancada.
Orden de los pasos: stack → pill activa → crear propuestas →
permiso → aplicar → verificar/publicar → chat → voz → ojos →
workflows/habilidades/recordatorios → investigar → cuentas/resumen
→ limpieza. Un paso por vez; si uno falla, se anota y se sigue con
el siguiente, no se salta al final.

**Pre-requisitos.** Fork en el HEAD de esta sesión (pull +
`xcodegen` + Shift+Cmd+K + Cmd+B + Cmd+R, bloque de siempre). La
isla actual de JESLY cerrada durante la prueba (no por conflicto,
sino para no actuar dos veces sobre la misma propuesta). Coucou
original cerrado si lo usa (si no, el fork no recibe sesiones CLI;
con la guarda nueva, el fork NO le roba el socket y lo avisa en
Ajustes → Agents). Repo JESLY en la Mac: `~/Downloads/jesly-ia`
(la carpeta de siempre; si ya cambió el remoto al repo nuevo, es
la misma carpeta). Docker Desktop abierto.

**Paso 0 — Clave para los curl.** Desde la raíz del repo:
`KEY=$(grep '^JESLY_API_KEY=' .env | cut -d= -f2)`. Si el `.env`
tiene la clave, TODOS los `/v1/*` exigen
`-H "Authorization: Bearer $KEY"` (401 sin ella); si no tiene
clave, `/v1` queda abierto solo en localhost y se omite la
cabecera. La misma clave es la que el fork lee del llavero
(`com.jesly.island`, ya guardada en Ajustes → JESLY en la Fase 3):
si el fork muestra "API no responde" con la API arriba, lo primero
es comprobar que la clave del llavero coincide con la del `.env`.

**Paso 1 — Arrancar el stack.** Desde la raíz del repo:
`bash scripts/arrancar-todo.sh`. Levanta Postgres (5433, Docker;
el compose dice 5432 pero la copia local de JC lo tiene en 5433),
Ollama nativo (11434), API (3000), STT (3001), TTS (3002) y Web
(3003). Debe terminar con la tabla y TODO ARRIBA (exit 0). Si algo
sale FALLO, mirar `logs/<servicio>.log`. Comprobar:
`curl -s http://127.0.0.1:3000/health` → `{"ok":true}`; y
`curl -s http://127.0.0.1:3000/v1/system/status -H "Authorization: Bearer $KEY"`
para ver qué proveedores están `up` (Ollama debe estar `up` para
el chat automático).

**Paso 2 — Activar la pill JESLY.** En el fork: Ajustes → Active
pills → activar JESLY (`jesly_propuestas`). Las activas por defecto
son solo Vercel + GitHub (2 de 4 huecos), así que no hay que
desactivar nada. El sondeo solo corre con la pill activa: sin ella,
la pill muestra 0 propuestas aunque la API tenga. Debe verse 0
propuestas (todavía no hay ninguna).

**Paso 3 — Crear 4 propuestas reales.** Desde la raíz del repo,
con el `KEY` del paso 0. La primera CON parche (camino principal),
las otras tres SIN parche (para Ejecutar, Denegar y Siempre).
Plantilla (guardar en `/tmp/propuesta-fork.json` y enviar con
`curl -s -X POST http://127.0.0.1:3000/v1/tasks -H "Authorization: Bearer $KEY" -H 'Content-Type: application/json' -d @/tmp/propuesta-fork.json`):
`{"title":"Prueba en vivo del fork (Fase 6): añadir nota de verificación","kind":"propuesta","agent_id":"mac","proposal":"Crear el archivo docs/verificacion-fork-2026-11-27.md con una línea que marca la verificación en vivo del fork JESLY Island (Fase 6). No toca código ni configuración.","patch":"--- /dev/null\n+++ b/docs/verificacion-fork-2026-11-27.md\n@@ -0,0 +1 @@\n+Verificación en vivo del fork JESLY Island — Fase 6, 2026-11-27.\n"}`.
Debe responder 201 con la tarea (anotar su `id`). Un 400 es el
parche inválido o un campo mal formado, no un fallo del fork. Las
otras tres: mismo JSON cambiando `title` y `proposal` y SIN la
clave `patch` ("Propuesta B: escribir la misma nota sin parche",
"Propuesta C: denegar esta propuesta de prueba", "Propuesta D:
probar la regla Siempre"). Comprobar en el fork que la pill JESLY
marca 4 (puede tardar un sondeo de 5 s).

**Paso 4 — Tarjeta de permiso (propuesta A).** En ≤5 s la isla
muestra la tarjeta de permiso de la propuesta A: título, agente
`mac`, botones Permitir / Denegar / Siempre. Si no aparece: volver
al home y esperar un sondeo; comprobar con
`curl -s "http://127.0.0.1:3000/v1/tasks?status=esperando_aprobacion&kind=propuesta" -H "Authorization: Bearer $KEY"`
que la API la tiene. Tocar **Permitir**. Debe verse: la tarjeta
pasa a sesión en vivo (paso 5). Si toca Denegar por error, la
propuesta pasa a cancelada y hay que crear otra (paso 3).

**Paso 5 — Aplicar + sesión en vivo (propuesta A).** La tarjeta de
sesión en vivo muestra "Sesión en vivo", la rama
`jesly-test/<id-corto>` y el diff real (archivo +1 −0) con los
pasos. Tocar **Aplicar**. Debe verse: la tarea pasa a aplicada.
Comprobar en la terminal (repo JESLY):
`git branch --list 'jesly-test/*'` muestra la rama;
`ls ~/.cache/jesly/worktrees/<id-corto>/docs/verificacion-fork-2026-11-27.md`
existe; y el checkout principal NO tiene el archivo
(`test -f docs/verificacion-fork-2026-11-27.md` en la raíz del repo
debe dar que no existe). Si Aplicar responde 400, leer el motivo:
la tarea queda en planificada (p. ej. fallo de git) y no es un
fallo de la tarjeta.

**Paso 6 — Verificar y Publicar (propuesta A, aplicada).** En la
tarjeta: **Verificar** (el fork manda las comprobaciones locales
por defecto: health de 127.0.0.1:3000 y 127.0.0.1:3003) → debe
verse el resumen del veredicto; un veredicto con fallos llega como
200 con el informe, no como error. **Publicar** → empuja la rama
de prueba a GitHub y NUNCA fusiona a main. Comprobar:
`git branch -r --list 'origin/jesly-test/*'` muestra la rama, y en
github.com/jeslyagent/Jesly-agent-ai existe la rama
`jesly-test/<id-corto>`. **Revertir** → borra rama + worktree:
`git branch --list 'jesly-test/*'` vacío y
`~/.cache/jesly/worktrees/<id-corto>` ya no existe. La tarea queda
en revertida.

**Paso 7 — Chat con modelo real.** Abrir el chat de JESLY (pill
`jesly_chat` → "Chat with JESLY" o la flecha ↗). Enviar: "Hola,
¿qué modelo eres?". Debe verse la respuesta con "proveedor ·
modelo" REAL debajo (p. ej. `ollama-local · qwen3:8b`). Probar el
chip de proveedor (Automático → Ollama → FreeLLMAPI → Groq →
Gemini → OpenRouter): FreeLLMAPI solo responde si su contenedor
Docker está arrancado (puerto 3101, no lo levanta
`arrancar-todo.sh`); si no está, el router usa otro proveedor y la
insignia muestra el que respondió de verdad. Sin ningún proveedor
arriba, el chat muestra el error claro de la isla: es el
comportamiento esperado, no un fallo del fork.

**Paso 8 — Voz.** a) **Micrófono manual:** en el chat, tocar el
micrófono, hablar, y comprobar que transcribe (STT 3001), responde
por chat y suena la voz (TTS 3002); tocar ■ para interrumpir.
b) **"Oye JESLY":** en otra terminal, desde la raíz del repo:
`bash scripts/arrancar-wake-word.sh` (comprueba la salud de
API/STT/TTS antes de arrancar; log en `logs/wake-word.log`).
Decir "Oye JESLY" a distancia normal → pitido → hablar → respuesta
por voz. La isla muestra el estado del demonio ("Escuchando" /
"Escucha en pausa"). La primera vez macOS pide permiso de
micrófono para la Terminal: pulsar Permitir (si se denegó:
Ajustes del Sistema → Privacidad y seguridad → Micrófono →
Terminal). Parar con `bash scripts/parar-wake-word.sh`. Si el
demonio no está instalado en la Mac (sin venv ni modelo Vosk), este
apartado se salta y se anota como pendiente: la isla muestra
"Escucha en pausa" y nada se rompe.

**Paso 9 — Ojos.** Arrastrar una imagen (p. ej. una captura) a la
zona punteada del chat y enviar. Debe verse la insignia "Vio:
proveedor / modelo". Límites del servidor (validados antes de
enviar): imágenes 10 MB, vídeos 50 MB, máx. 4 adjuntos y 1 vídeo
por mensaje. Un archivo mayor se rechaza antes de enviar.

**Paso 10 — Workflows, habilidades, recordatorios.** Ajustes →
JESLY. **Workflows:** la lista carga (incluye "Resumen diario —
buenos días" si está programado). Ejecutar uno: crea una tarea y
su progreso se ve en la tarjeta de sesión en vivo. Probar
Pausar/Reanudar y Borrar en uno de prueba. **Habilidades:** la
lista carga; si hay alguna "en revisión", Probar / Aprobar /
Rechazar; si hay instalada, Desinstalar. Lista vacía = válido si
JC no tiene habilidades instaladas (instalar desde manifiesto aún
no lo soporta la isla). **Recordatorios:** escribir "Recuérdame en
2 minutos que revise la prueba del fork" → Crear → aparece con
fecha y estado pendiente → **Hecho** → estado silenciado (el botón
llama a silenciar el workflow, no hay endpoint "hecho"). Opcional:
esperar los 2 minutos y comprobar que suena.

**Paso 11 — Investigación profunda.** En el chat, tocar la lupa:
el campo dice "Investiga en la web…". Preguntar algo con respuesta
en la web (p. ej. "¿Qué avances hubo en computación cuántica en
2026?"). Debe llegar el informe con las fuentes como enlaces (✓
verificada / ! no verificada) y la línea "Investigación ·
modelo/extractiva · N fuentes · M verificadas · fecha". No se
puede cancelar en vuelo; más de 1000 caracteres responde 400 del
servidor.

**Paso 12 — Cuentas conectadas y resumen diario.** Ajustes →
JESLY. **Cuentas conectadas:** muestra Google/GitHub con scopes y
expiración si JC las conectó; lista vacía = esperado si nunca las
conectó desde la isla (conectarlas no es parte de esta prueba).
**Resumen diario:** "Ver el de hoy" → vista previa con contadores;
programar una hora → el workflow "Resumen diario — buenos días"
aparece en la lista de Workflows con su horario; Apagar → lo borra
(404 si no había ninguno).

**Paso 13 — Limpieza.** En Ajustes → JESLY, **Revocar** la regla
"Siempre" creada en la propuesta D (si no, seguirá auto-aprobando
propuestas del agente `mac`). Parar el demonio de voz
(`bash scripts/parar-wake-word.sh`) y, si quiere, todo el stack
(`bash scripts/parar-todo.sh`). Anotar los ids de las 4 propuestas
y su estado final (A: revertida tras publicar; B: aplicada por
ejecutar o planificada si el agente no escribió nada; C:
cancelada; D: aprobada por Siempre + regla revocada). Mandar el
resultado: qué pasos pasaron y cuáles fallaron, con el mensaje
exacto que se vio.

### 19.4 Si algo no se ve (diagnóstico rápido)

- Pill JESLY en 0 con la API arriba → la pill no está activa
  (paso 2) o la clave del llavero no coincide con el `.env` (401:
  el sondeo marca `apiReachable = false` con el motivo).
- La tarjeta no aparece → esperar un sondeo (5 s) o volver al
  home; la tarjeta no roba otras vistas. Comprobar la propuesta con
  el curl del paso 4.
- Aplicar 400 → leer el motivo en la tarjeta o en `logs/api.log`:
  la tarea queda en planificada.
- Chat sin respuesta → `curl /v1/system/status`: ningún proveedor
  `up` (Ollama apagado o sin modelo `qwen3:8b`).
- "Escucha en pausa" → el demonio Vosk no corre (paso 8b).
- Sesiones CLI (VS Code/Cursor/Codex/Gemini) vacías con los hooks
  instalados → otra app es dueña del socket (aviso en Ajustes →
  Agents, §19.2); cerrar la otra app y reiniciar el fork.
- BUILD FAILED con errores fantasma tras el pull → `xcodegen` +
  Shift+Cmd+K antes de tocar código (lección de la Fase 2).

### 19.5 Para la Fase 6, sesión 2

Aplicar la decisión de JC sobre los hooks (§19.2): si es la A,
nada más (quizá la misma alerta en los instaladores de
Gemini/Codex/Muse, que comparten nb-hook y socket); si es la B,
la sesión de renombre a `jesly-*` (con su prueba de coexistencia);
si es la C, verificar el traspaso en vivo (instalar desde el fork
con Coucou corriendo → alerta → hacerse dueña → Coucou deja de
ver sesiones). Probar la guarda del socket en vivo (arrancar el
fork con Coucou corriendo → aviso en Ajustes → Agents y el fork no
roba el socket). Pendientes sueltos: quitar el paso "Wardrobe
tests" de `.github/workflows/build.yml` en el remoto (la App no
puede, 403); las 3 decisiones de `PRODUCT_NAME`/bundle id; los
instaladores de hooks de los agentes quitados siguen en el código
como funciones sin uso desde Ajustes (limpieza posterior).

## §20. FASE 6, SESIÓN 2 — Decisión A: hooks apagados por defecto

Decisión de JC (2026-11-27): **A — hooks apagados por defecto**. JESLY
funciona completo sin hooks; solo se instalan si JC pulsa Instalar
explícitamente en Ajustes → Agents.

### 20.1 Auditoría de caminos de arranque (veredicto por camino)

- `AppDelegate.setupIsland()` → `HookServer.shared.start()` (único
  arranque del servidor): **INSTALABA SOLO** — llamaba a
  `installHookScript()` en cada arranque (no App Store) y reescribía
  nb-hook/nb-hook.py en el dir compartido aunque JC nunca hubiera
  instalado hooks en el fork. **GUARDA AÑADIDA:** el script solo se
  escribe si este fork es el dueño (`HookServer.jeslyForkOwnsHooks`,
  marca `jeslyForkHooksInstalled` en UserDefaults, que pone
  `confirmInstall()` y quita `uninstallHooks()`). Sin la marca, el
  fork no toca nada compartido al arrancar. La guarda del socket de
  la sesión 1 sigue corriendo igual (no robar nb.sock si otra app
  viva lo tiene).
- Instaladores manuales de Claude / Gemini / Antigravity / Codex /
  Copilot / Muse (`write*Hooks()` en `HookServer.swift`, solo
  llamados desde los botones de confirmar de Ajustes tras ver el
  diff): **NO INSTALAN SOLOS**. Se quedan como están, salvo que
  ahora cada uno escribe el script nb-hook al confirmar (antes lo
  garantizaba `start()`; sin eso, una instalación manual en una
  máquina nueva apuntaría a un script inexistente). El camino App
  Store (`installAndWriteClaudeHooksAppStore`) ya escribía script +
  settings en un solo paso; sin cambios.
- StatusLine (`installStatusLine` / `writeStatusLine`): solo botones
  manuales en Ajustes. Sin cambios.
- Onboarding / primera ejecución: no existe ningún flujo que toque
  hooks (sin `firstLaunch` ni onboarding en el código). Sin cambios.
- Activar una pill de agente: no instala hooks (ninguna llamada a
  instalar fuera de Ajustes). Sin cambios.
- Botón "Update hooks" (`hooksNeedUpdate`): manual, solo lectura
  hasta que JC pulsa. Sin cambios.

### 20.2 Texto visible nuevo

Ajustes → Agents, arriba del cuadro de Claude Code: "Hooks apagados
por defecto: JESLY funciona completo sin ellos. Nada se instala solo
al arrancar — usa Instalar solo si quieres vigilar sesiones de
terminal (Claude Code, Cursor, Codex, Gemini CLI) en la isla."

### 20.3 Cambios de código

- `App/HookServer.swift`: marca de dueña unificada aquí
  (`jeslyForkHooksOwnerKey` / `jeslyForkOwnsHooks`, antes duplicada
  en `SettingsView`); guarda en `start()`; `installHookScript()` al
  inicio de los 6 `write*Hooks()`.
- `App/SettingsView.swift`: la marca vieja (`jeslyForkOwnsClaudeHooks`
  / `Self.jeslyForkHooksOwnerKey`) pasa a leer `HookServer`; texto
  nuevo en `agentsSection`.
- Verificación sin compilar: balance 0 en los 2 archivos (el -6 de
  paréntesis de `HookServer.swift` es ruido del escáner, idéntico en
  el archivo base upstream); 0 restos de la marca vieja; los únicos
  llamadores de `installHookScript()` son `start()` (con guarda) y
  los 6 `write*Hooks()` manuales; `start()` solo se llama desde
  `AppDelegate.setupIsland()`. **Sin compilar: solo la Mac lo
  confirma.** Sospechosos si falla: la guarda de `start()` o el
  texto nuevo de `agentsSection`.

### 20.4 Para cerrar la Fase 6

La verificación en vivo de 14 pasos (§19.3), que corre JC en su Mac
con la API arrancada, más probar la guarda en vivo (arrancar el fork
con Coucou corriendo → aviso en Ajustes → Agents, el fork no roba el
socket ni reescribe el script; instalar desde el fork → alerta "Los
hooks ya tienen dueña"). Pendientes sueltos: quitar el paso "Wardrobe
tests" de `.github/workflows/build.yml` en el remoto (la App no
puede, 403); las 3 decisiones de `PRODUCT_NAME`/bundle id.

## §21. FASE 6 — CORRECCIÓN: `plan` es lista en el servidor, texto en el modelo

### 21.1 Bug confirmado en vivo (2026-11-27)

Durante la verificación en vivo de 14 pasos (§19.3), la tarjeta de
permiso nunca apareció aunque la API tenía 4 propuestas en
`esperando_aprobacion` (verificado por curl: A `bd3a05f2`, B
`28f62b0f`, C `1ed2617f`, D `3ab0da36`). La clave sí estaba guardada
en el llavero (33 caracteres medidos), el stack estaba todo arriba
y el sondeo está bien cableado. La causa era el modelo, no la clave
ni el sondeo.

Evidencia del servidor (`apps/api/src/routes/tasks.ts`, repo
`jeslyagent/Jesly-agent-ai`):

- Línea 71: `plan: unknown;`
- Línea 210: `const plan = Array.isArray(req.body?.plan) ? req.body.plan : [];`
- Línea 282: `JSON.stringify(plan)` (se guarda como lista JSON)

El curl real devuelve `"plan":[]`. Pero el fork declaraba en
`JeslyModels.swift:27` `public var plan: String?`. JSONDecoder no
puede decodificar un array como `String?`: fallaba TODA la
respuesta `TasksResponse`, el poller marcaba `apiReachable=false`,
las listas quedaban vacías, la pill marcaba 0 y la tarjeta no
salía. Es la primera vez que la API devuelve tareas reales; con la
API apagada nunca se vio.

### 21.2 Corrección (1 archivo)

Solo `NotchBuddy/Sources/JeslyIsland/Api/JeslyModels.swift`:
`JeslyTask` gana un `init(from:)` personalizado y un
`decodePlan(from:)` privado. `plan` sigue siendo `String?` por
fuera — `JeslyProposalCardView.swift:119` no se toca.
Decodificación: texto directo → tal cual; lista de textos →
unidos por líneas; cualquier otra forma (lista de objetos, null,
ausente) → nil, sin fallar. El resto de campos se decodifica igual
que antes; `encode(to:)` sigue sintetizado y no hay
construcciones por miembros de `JeslyTask` en el código.

Casos razonados contra el JSON real:

- Tarea A real (`bd3a05f2`, `"plan":[]`, `"result":null`) → `plan`
  nil; la tarea entra en la lista y la tarjeta puede abrirse.
- `"plan":["Crear el archivo","Añadir la línea"]` →
  `"Crear el archivo\nAñadir la línea"`.
- `"plan":"Revisar y aplicar el parche"` → el mismo texto.

Verificación sin compilar: balance 0 en `JeslyModels.swift`
(escáner Swift-aware); `task.plan` sigue siendo `String?` en toda
la UI. **Sin compilar: solo la Mac lo confirma.** Sospechoso si
falla: el `init(from:)` personalizado o el `decodePlan`.

### 21.3 Hallazgo pendiente (otro repo)

La isla actual (`jeslyagent/Jesly-agent-ai`,
`apps/island/Sources/JeslyIsland/Api/JeslyModels.swift`, HEAD
`3e2a59db`) tiene el mismo modelo portado verbatim y por tanto el
mismo bug. Anotado en `FORK-NOTAS.md`; la corrección en ese repo
es trabajo aparte.

**CORREGIDO y VERIFICADO en vivo 2026-11-29** (directo en la Mac de JC, `~/Downloads/Jesly-agent-ai`, sin push): `decodePlan` tolerante en `extension JeslyTask` (en extensión porque el init dentro del struct tumbó 8 tests de `PillCatalogTests`); propuesta `057d3f41` → EN VIVO con badge 1 y tarjeta de permiso, descartada por JC. Hallazgo extra: la isla actual nunca llegaba a la API (`ENABLE_APP_SANDBOX: YES` con entitlements vacío → `Operation not permitted`); se añadió `com.apple.security.network.client`. El multipart de la isla actual está correcto.

### 21.4 Para retomar la verificación en vivo

Tras el pull + build en la Mac de JC, la verificación de 14 pasos
(§19.3) se retoma en el **paso 4** (tarjeta de permiso): la pill
JESLY debe marcar **4** y la tarjeta de la propuesta A debe
abrirse sola. Las 4 propuestas siguen en `esperando_aprobacion`
en la API; no hay que recrearlas.

## §22. FASE 6 — CORRECCIÓN: crash al abrir la tarjeta, `viewLayouts` sin entradas JESLY

### 22.1 Crash confirmado en vivo (2026-11-27)

La app compiló y corrió, el sondeo ya trae las 4 propuestas (la
corrección del `plan` funcionó), pero al abrir la tarjeta la app
se cae. Captura de JC (depurador de Xcode):

- `Thread 1: Fatal error: Unexpectedly found nil while unwrapping an Optional value`
- `NotchBuddy/Sources/App/IslandRootView.swift:526`: el `!` sobre
  `IslandConst.viewLayouts[view]`
- Estado en el depurador: `mode = expanded`, `view = jeslyProposal`.

### 22.2 Causa

`IslandConst.viewLayouts` (`CoucouKit/IslandTypes.swift:244`) NO
tiene entradas para NINGUNA de las tres vistas JESLY
(`.jeslyProposal`, `.jeslySession`, `.jeslyChat` — casos en
`IslandTypes.swift:21-23`). El `!` revienta en cuanto la isla
intenta dibujar una de ellas en modo expandido. Hay un segundo
`!` igual en `IslandWindowController.swift:2257` (`islandSize`,
mismo `case .expanded`). Las Fases 3–4 se "verificaron" con la
API apagada, así que la tarjeta nunca llegó a dibujarse y el
hueco no se vio.

Por qué el chat (Fase 4 s2, verificado "listo" por JC) no se cayó
antes, si tampoco tenía entrada: **no se puede establecer por el
código.** Las tres vistas comparten exactamente el mismo camino
(`IslandViewContent` → `state.view` → `BotPlacement` e
`islandSize`, ambos bajo `mode == .expanded`), así que no hay
razón a nivel de código por la que `.jeslyChat` sobreviviera y
`.jeslyProposal` no. Lo más plausible es circunstancial (que el
modo no fuera `.expanded` cuando JC miró el chat en esas
sesiones), pero eso no se puede comprobar desde el código ni
desde las confirmaciones previas. Queda anotado como no
establecido, no como hecho.

### 22.3 Corrección (3 archivos)

`CoucouKit/IslandTypes.swift`: tres entradas nuevas en
`viewLayouts` tras `.question`, con el layout de `.approval`
como base (height 160, botX 62, botY nil, botDiameter 56,
agentMode .column) — la tarjeta de permiso copia el cromo de
`ApprovalView` y la de sesión y el chat son tarjetas del mismo
tipo — y helper nuevo `IslandConst.layout(for:)`: `viewLayouts[view]
?? viewLayouts[.overview] ?? ViewLayout(...)` con los valores
literales de `.overview`. Una vista sin entrada cae al layout de
`.overview` en vez de reventar.

`App/IslandRootView.swift:526` y
`App/IslandWindowController.swift:2257`:
`IslandConst.viewLayouts[view]!` →
`IslandConst.layout(for: view)`. Ninguna otra lógica se toca.

Verificación sin compilar: balance 0 en los 3 archivos
(escáner Swift-aware); grep: no queda ningún
`viewLayouts[...]!` en el árbol; los dos sitios de llamada usan
`layout(for: view)`. **Sin compilar: solo la Mac lo confirma.**
Sospechoso si falla: el helper `layout(for:)` o las entradas
nuevas del diccionario.

### 22.4 Para retomar la verificación en vivo

Tras el pull + build en la Mac de JC, la verificación de 14 pasos
(§19.3) se retoma en el **paso 4** (tarjeta de permiso): la pill
JESLY debe marcar **4** y la tarjeta de la propuesta A debe
abrirse sola **sin caerse**. Las 4 propuestas siguen en
`esperando_aprobacion` en la API; no hay que recrearlas.

## §23. FASE 6 — CORRECCIÓN: tarjeta de sesión recortada (altura 160) + spinners eternos

### 23.1 Queja de JC en vivo (2026-11-27)

La tarjeta de permiso funcionó (paso 4 PASS) y JC tocó Siempre
en D: la isla pasó a la tarjeta de sesión en vivo. Queja textual:
"Se queda cargando y no se ve bien porque se esconde en la isla.
Hay que modificarlo." En la captura se ven la cabecera y las 4
filas de pasos, pero los botones (Aplicar/Ejecutar) quedan
cortados fuera de la isla.

### 23.2 Defecto 1: altura 160, medida

El layout de `.jeslySession` era height 160, copiado de
`.approval`. Medida del contenido real de `JeslySessionView`
(VStack spacing 8, padding vertical 4+4): cabecera ~16 + 4 filas
× 26 (= 104) + fila de botones ~29 + top 4 + gaps 40 = ~201 en
planificada; aplicada añade 2ª fila (+41) = ~242; más feedback
(+27) = ~269. Cromo fijo de la isla (top 8 + cabecera 34 +
bottom 10) = 52, así que la ventana necesita 253 / 294 / 321.
La tarjeta vive en el marco fijo de 98 pt de `IslandRootView` y
el desborde solo lo recorta la ventana, así que subir la altura
es lo que deja verla entera; `botY` nil sigue auto-centrando y
no rompe `botPosition` ni `islandSize`. **Altura elegida: 330**
(área útil 278, cubre aplicada + feedback con margen).
`.jeslyProposal` no se toca (se vio entera) ni `.jeslyChat` (su
lista es un `ScrollView`, no se recorta).

### 23.3 Defecto 2: spinners eternos en los pasos

`JeslyStepIcon` giraba un `ProgressView` en cada paso en curso,
que puede estar así minutos: se leía como "se queda cargando".
Ahora el paso en curso es un **anillo hueco estático** (mismo
círculo que el terminado, vacío, sin animación). El `ProgressView`
de `working` (acción real en vuelo) se queda.

### 23.4 Para retomar la verificación en vivo

Tras el pull + build en la Mac de JC, la verificación se retoma
en el **paso 5** (Aplicar en la propuesta A): la tarjeta de
sesión debe mostrar las 4 filas Y los botones completos, sin
spinners girando en los pasos. D, C y B ya fueron decididas por
JC; A sigue en planificada con su parche.

## §24. FASE 6 — CORRECCIÓN: chat recortado (altura 160) + lista de mensajes invisible

### 24.1 Queja de JC en vivo (2026-11-27)

Pasos 5-6 cerrados (Aplicar y Revertir PASS). JC abrió el chat
real de JESLY y dijo, textual: "Se ve cortado, se pierden algunas
cosas y el chat, la barra del chat también se pierde. Ajusta todo
para que se vea correctamente." En la captura, con altura 160, se
ven los chips ("Automático", "Oye JESLY · Escucha en pausa"), el
aviso de API y la zona de soltar archivos; la barra de entrada
queda cortada en el borde inferior y el área de mensajes no se ve.
El aviso "La API de JESLY no responde en 127.0.0.1:3000" es
estado del servidor, no parte de esta corrección.

### 24.2 Defecto 1: altura 160, medida

Contenido fijo de `JeslyChatView` (VStack spacing 6, paddings
12+14+10): chips ~22 + zona de soltar ~31 + fila de entrada ~44
+ gaps 18 + paddings 36 = ~151; sin mensajes el aviso (~30)
suma ~181. Cromo fijo de la isla = 52. Con mensajes, el área
útil debe dejar ~120 pt para la lista: 151 + 120 + 52 = 323.
**Altura elegida: 330** (igual que la sesión): área útil 278,
~127 pt de mensajes; con adjuntos o error la lista se estrecha
pero sigue visible y con scroll.

### 24.3 Defecto 2: la lista se aplasta a 0 sin `isTall`

La altura sola NO basta: la lista es un `ScrollView` con
`maxHeight: .infinity` dentro del marco fijo de 98 pt de
`IslandRootView`, donde se aplasta a 0 — los mensajes serían
invisibles aunque la ventana fuera más alta. `.jeslyChat` se
declara vista "alta" en el `isTall` de `IslandRootView`, como
`.prompt` (el otro chat): el marco se vuelve flexible y la lista
llena el área útil. Las altas inactivas colapsan (minHeight 0),
igual que `.prompt`. `botY` nil sigue auto-centrando; no rompe
`botPosition` ni `islandSize`.

### 24.4 Tarjeta de permiso: 160 → 200

`.jeslyProposal` se vio entera en vivo, pero medida con la línea
de feedback se recorta: ~127 sin feedback, ~146 con feedback,
contra área útil 108. **Subida a 200** (área útil 148, cubre 2
líneas + feedback). El contenido va centrado, se ve igual.

### 24.5 Para retomar la verificación en vivo

Tras el pull + build en la Mac de JC, la verificación se retoma
en el **paso 7** (chat: "Hola, ¿qué modelo eres?" con proveedor
Automático): el chat debe mostrar chips + aviso + zona de soltar
+ mensajes + barra de entrada completa, sin nada cortado.

## §25 — Corrección de docs tras el pull grande del servidor (2026-11-29)

- **Prefijo de rama y worktree:** en todo el plan (§19.3, pasos
  5–6) y en el resumen de `FORK-NOTAS.md`, `jarvis-test/` →
  `jesly-test/` y `~/.cache/jarvis/` → `~/.cache/jesly/`.
  Verificado en el código nuevo: `worktree.ts:56` devuelve
  `` `jesly-test/${shortId(taskId)}` `` y `:60` une
  `~/.cache/jesly/worktrees/<id-corto>`.
- **Aclaración histórica (no reescribir):** la verificación en
  vivo del 2026-11-27 SÍ usó `jarvis-test/bd3a05f2` y
  `~/.cache/jarvis/worktrees/bd3a05f2`, porque el servidor viejo
  (22955ad) tenía ese prefijo. El renombre a `jesly-test` llegó
  con el commit `e5cc629` (Fase 2, §2 Manos en la Mac) en la
  línea nueva.
- **Pull grande del servidor (2026-11-29, opción A de JC):** el
  remoto se había creado traspasando solo el contenido de
  22955ad (commit `56d74ea`), sin su historia — por eso no había
  antepasado común y `git pull` no avanzaba. Se guardó la
  historia local en la rama `respaldo-22955ad` (89 commits),
  reset --hard a origin/main `3e2a59d`, stash pop limpio
  (docker-compose.yml + arrancar/parar-todo.sh), migración
  `008_connected_accounts.sql` aplicada (CREATE TABLE + INDEX),
  stack rearrancado (Postgres 5433, Ollama 11434, API 3000,
  STT 3001, TTS 3002, Web 3003), `/health` ok:true,
  Execute/Verify/Publish en código y `GET /v1/workflows` = 200
  (el 404 era del servidor viejo).
- **Retoma de la verificación:** pasos 9–13 en el servidor
  nuevo — 9 ojos, 10 workflows/habilidades/recordatorios,
  11 investigación, 12 cuentas+resumen, 13 limpieza (incluye
  revocar la regla "Siempre" de la D).

## §26 — Auditoría del drop: por qué la imagen termina en el chat nativo (2026-11-29)

- **Síntoma en vivo (paso 9):** JC suelta una imagen con el chat
  de JESLY abierto y la isla lo manda al chat NORMAL de Coucou,
  que además falla ("Qwen API key missing"). JC lo describe como
  función automática del sistema. Es correcto: no es un error de
  puntería, es el flujo de drop de Coucou, que es automático y
  gana siempre.
- **Mecanismo exacto (2 manejadores de drop en todo el árbol;
  ningún otro `.onDrop`, `NSDraggingDestination` ni
  `registerForDraggedTypes` en `NotchBuddy/Sources/`):**
  1. `NotchBuddy/Sources/App/FileDropView.swift:16` —
     `FileDropNSView` (subclase AppKit de `NSView`) se registra
     para el tipo `.fileURL` y cubre TODA la ventana de la isla:
     es hermano de la vista de SwiftUI (`IslandWindowController
     .swift:196-197`, añadido después del hosting = por encima en
     z) y su `hitTest` devuelve nil, así que no interfiere con el
     ratón pero sí recibe los arrastres. El propio código lo
     dice: "AppKit routes NSDraggingDestination events to
     registered views independently of hitTest".
  2. `IslandWindowController.swift:136-148` — `onDragEntered`:
     en cuanto el arrastre ENTRA en la ventana (antes de soltar),
     publica `.hookExpand` con `IslandView.upload` (línea 148;
     la única excepción es el borrador de correo de voz con la
     vista `.mail`). El observador (`:935-939`) llama
     `expand(to: .upload)` → `state.view = .upload`: el chat de
     JESLY se desmonta y lo reemplaza la vista nativa de subida,
     ANTES de que el usuario suelte el archivo.
  3. `IslandWindowController.swift:173-193` — `onFilesDropped`
     → `FileDropHandler.handle(urls:state:)` (`FileDropView.swift
     :66`): pone `state.promptContext = .file(...)` (:75) y
     `state.view = .uploading` (:122) → `.choose` (:161): el
     archivo queda como contexto del prompt del chat NATIVO.
  4. El `.onDrop(of: [.image, .movie])` del chat de JESLY
     (`JeslyChatView.swift:280`, con `handleDrop` → chip
     pendiente → `POST /v1/chat` con adjuntos) NUNCA llega a
     disparar: cuando el usuario suelta, esa vista ya no está en
     pantalla — la cambió el paso 2.
- **Por qué el chat nativo falla después:** el archivo cae en el
  prompt nativo con el proveedor Qwen seleccionado y sin clave
  ("Qwen API key missing. Configure it in Settings."). No es un
  defecto del drop: es que el destino es el chat nativo, que
  pide clave directa de proveedor.
- **Corrección (NO aplicada, en pausa por decisión de JC
  2026-11-29):** la API de JESLY se unificará en el chat
  original de Coucou (Fase 7 del fork) — JESLY como proveedor
  del chat nativo, para que no haya dos chats. Con un solo chat,
  el drop nativo ES el destino correcto y el problema
  desaparece: ya no hay un chat de JESLY separado al que robarle
  el drop. La corrección que se había diseñado (guardia en
  `onDragEntered` cuando la vista es `.jeslyChat` + puente de
  URLs por `AppState` hacia los chips pendientes) queda
  archivada, no implementada: no hacía falta si el chat se
  unifica.
- **Retest del paso 9:** se hará en el CHAT UNIFICADO (Fase 7),
  no en el chat separado de JESLY: soltar la imagen en el chat
  nativo con proveedor JESLY y buscar la insignia
  "Vio: proveedor / modelo".

## §27 — Fase 7: JESLY como proveedor del chat nativo (diseño, 2026-11-29)

Decisión JC 2026-11-29: unificar la API de JESLY en el chat
original de Coucou, un solo chat. Diseño investigado en código
(no implementado aún).

**Puntos de sutura verificados.** `PromptView`
(`IslandViewContent.swift:1350`) envía por una sola llamada:
`ClaudeService.shared.chat(...)` (línea 1564), único llamador.
El dispatcher (`ClaudeService.swift:325`): DemoEngine → modo
Mail → `usesSubscription` → Anthropic → resto por
`chatOpenAICompatible`. Sin clave, esa ruta hace `showError`
("Qwen API key missing…") y `showError` (`:835`) pone
`state.view = .note`: saca del chat. **La ruta JESLY no debe
llamar jamás a `showError`.** `ChatProvider`
(`IslandTypes.swift:118`): 10 casos; los `switch` exhaustivos
están en `displayName`/`accentHex`/`defaultModel`/`keychainKey`,
`subscriptionCLIs` (ChatSubscription.swift:11),
`fetchModelsIfNeeded` y `activeChatModel` (AppState:151/265),
`ModelPickerView` (~1700) y el `switch` de `baseURL` en
`chatOpenAICompatible`. `ModelPickerView` (~1600): chips de
`allCases` + lista de 260 pt desde
`AppState.fetchedProviderModels`, cargada por
`fetchModelsIfNeeded` (locales → `GET /v1/models`; remotos →
**exige clave**). Historial `state.chatHistory: [ChatMessage]`
(AppState:431), solo en memoria; `ChatMessage` es
`{id, role, content}` (11 sitios de construcción).
`viewLayouts[.prompt]` = 160, pero el tamaño real lo manda una
fórmula dinámica en `IslandWindowController` en DOS sitios
(~1490 y ~1627): `h = min(300, 240 + chatHistory.count * 40)`
en `.prompt` expandido; `isTall` ya incluye `.prompt`.
Cliente JESLY sin tocar: `JeslyAPIClient.chat` → `POST /v1/chat`
(sin streaming; respuesta `{text, provider, model, vision?}`);
`JeslyChatProvider.all`: ollama-local (sin visión), freellmapi
(visión), groq (sin visión), gemini (visión), openrouter
(visión). Aviso: la base local sigue con el bug del multipart
en `JeslyAPIClient.swift` (remoto: `e495700`); la Fase 7 no
toca ese archivo.

**Diseño.** Un caso nuevo, no un chat nuevo:
`ChatProvider.jesly` (displayName "JESLY", accent hueso
`#E8E0D0`, `defaultModel ""`, `keychainKey ""`, `isLocal false`,
`pillID ""`, `subscriptionCLIs []`). Rama en `ClaudeService.chat()`
justo después de DemoEngine (antes de Mail, suscripción y
Anthropic): `if chatProvider == .jesly { await chatJesly(...); return }`.
`chatJesly` usa `JeslyAPIClient` tal cual: `stateOverride =
.thinking` mientras espera (sin streaming: la respuesta llega
entera); agrega `ChatMessage` de asistente con `provider`/`model`
reales y `visionBadge`; si falla, mensaje "No pude hablar con la
API. Revisa que esté arrancada." y nunca `showError`; **no toca
`conversationMessages`** (sin contaminación entre cerebros).
Selector en dos niveles: lista estática de `JeslyChatProvider.all`
con "Automático" primera (id `""`); la selección escribe en
`AppState.jeslyChatProvider` (misma clave UserDefaults
`com.jesly.island.chatProvider` del chat separado);
`fetchModelsIfNeeded(.jesly)` pone la lista estática y retorna
**antes** del chequeo de clave (trampa crítica: con
`keychainKey == ""` en la rama remota saldría "No API key").
`ChatMessage` gana 4 campos opcionales (`provider`, `model`,
`visionBadge`, `research`); `ChatBubble` muestra la sub-línea
"proveedor · modelo" (11 pt gris) + insignia "Vio:" + bloque de
investigación con fuentes como `Link` (extraer `ChatMessageMetaView`
compartida si no cuesta más que duplicar). Lupa solo con JESLY →
`POST /v1/investigar` (con adjuntos cae al chat). Micrófono según
proveedor: con JESLY ciclo `VoiceTalker` completo; con los demás,
dictado nativo. Sin API: mensaje de asistente + texto "La API de
JESLY no responde…" en el estado vacío, nunca un aviso de Qwen.
Altura: fórmula en los DOS sitios, base 300 / tope 360 con JESLY
(a confirmar midiendo en vivo). Drop: `.onDrop` en `PromptView`
solo con JESLY (mismos límites: 10 MB imagen / 50 MB video /
máx. 4 / 1 video); con otro proveedor, camino actual
(`FileDropHandler` → `PromptContext.file`); plan B si SwiftUI no
le gana al `dropView`: ramificar en `FileDropHandler` por
proveedor. Transición: `.jeslyChat`, vista, store y pill se quedan
hasta la sesión 5 (la pill se retargetea a `.prompt` + JESLY);
retirada en sesión 6 (borrar vista/store/caso/layout/`isTall`/pill,
salvo decisión de JC). NO se toca: demás proveedores, propuestas,
sesión, pills (salvo `jesly_chat`), hooks, Ajustes → JESLY,
workflows/habilidades/recordatorios, servidor.

**Sesiones.** 1: caso `.jesly` + selector (sin envío aún).
2: envío JESLY por el chat nativo (respuesta + "proveedor ·
modelo" + Vio; API parada → mensaje sin `.note`; Qwen sin clave
sigue con su error; Anthropic/Ollama igual). 3: chrome JESLY en
`PromptView` + altura + drop. 4: investigación y contexto de
archivo. 5: voz unificada y pill. 6: limpieza (solo tras
verificar). 7: retest Fase 6 en el chat unificado (paso 9 ojos,
10 workflows, 11 investigación, 12 cuentas+resumen, 13 limpieza)
+ regresión nativa.

**Riesgos.** (1) Clave vacía: la rama `.jesly` en
`fetchModelsIfNeeded` debe ir antes del chequeo de clave.
(2) `showError` saca del chat: auditar que `chatJesly` no lo
llama en ningún camino. (3) Sin streaming: tres puntos hasta que
llega la respuesta entera (SSE del servidor sería otra fase).
(4) Dos sitios de altura: cambiar ambos o marco y hit-test
discrepan. (5) Precedencia del drop: aplicar el hallazgo de §26.
(6) Contaminación de contexto: no tocar `conversationMessages`.
(7) Base local desactualizada (`JeslyAPIClient.swift` con el bug
del multipart). (8) `chatProvider` persistido: un build viejo
leerá `"jesly"` como nil y caerá a `.anthropic`.

**Decisiones pendientes de JC (2026-11-29).** 1) ¿JESLY por
defecto en el chat? 2) ¿La pill JESLY Chat se queda como atajo?
3) Micrófono con JESLY: ¿ciclo de voz completo o solo dictado?
4) ¿Historial visible compartido entre proveedores, o se limpia
al cambiar? Recomendación del diseño: sí por defecto; sí, que se
quede el atajo; ciclo completo con JESLY; compartir la vista.

## §28 — Fase 7, sesión 1: el caso `.jesly` y el selector (2026-11-29)

Decisiones de JC (2026-11-29, las 4): 1) JESLY por defecto en
el chat, 2) la pill JESLY Chat se queda como atajo, 3) micrófono
con JESLY = ciclo de voz completo, 4) historial visible
compartido entre proveedores. Sin envío aún (sesión 2).

**Archivos tocados (5, sin `JeslyAPIClient.swift` — la base
local aún tiene el bug del multipart, remoto: `e495700`).**
- `CoucouKit/IslandTypes.swift`: caso `jesly` (`"jesly"`,
  "JESLY", `#E8E0D0`, `defaultModel ""`, `keychainKey ""`,
  `pillID ""`; `isLocal` ya lo deja fuera por ser comparación
  con `.ollama`/`.lmstudio`).
- `App/ChatSubscription.swift`: `subscriptionCLIs: []` para
  `.jesly` (el `default:` de `subscriptionName` ya devuelve
  "JESLY", sin cambio); `chatChipLabel` con rama `.jesly`
  ("JESLY · Automático" o "JESLY · \<displayName\> · Auto", misma
  lógica de `JeslyChatStore.providerLabel` con el prefijo JESLY:
  en vivo se verá "JESLY · Local (Ollama) · Auto",
  "JESLY · FreeLLMAPI · Auto", etc.); `pickerModel` devuelve
  `jeslyChatProvider ?? ""` para `.jesly` (con `activeChatModel`
  `""` el Automático quedaría marcado siempre).
- `App/AppState.swift`: `chatProvider` por defecto `.jesly`
  (decisión 1; solo manda sin valor guardado en "chatProvider");
  `jeslyChatProvider: String?` persistido con la MISMA clave
  `com.jesly.island.chatProvider` del chat separado (nil =
  Automático; `UserDefaults.set(nil)` borra la clave, igual que
  `JeslyChatStore`); rama `.jesly` en `fetchModelsIfNeeded` que
  pone la lista estática `[("", "Automático")] +
  JeslyChatProvider.all` y RETORNA ANTES del chequeo de clave
  (la trampa crítica: con `keychainKey == ""` la rama remota
  pondría "No API key — add it in Settings."); casos `.jesly`
  en los dos `switch` remotos (inalcanzables, solo por
  exhaustividad) y `activeChatModel ""` para `.jesly`.
- `App/ClaudeService.swift`: `.jesly` en el grupo `baseURL = ""`
  del `switch` de `chatOpenAICompatible` — solo por
  exhaustividad; la ruta no se alcanza en esta sesión (ver
  abajo). `chat()` y el dispatcher NO se tocaron.
- `App/IslandViewContent.swift`: en `ModelPickerView` el id `""`
  con JESLY ES una elección (Automático → nil) y se guarda; el
  filtro de chips ya deja pasar a JESLY (no es local ni de
  suscripción — verificado por lectura); `case .jesly: break`
  en el `switch` de selección (inalcanzable). En `sendMessage()`:
  con proveedor `.jesly` se añade un mensaje de asistente
  visible — "El envío con JESLY llega en la sesión 2: el chat ya
  muestra JESLY como proveedor, pero todavía no habla con la
  API." — y se devuelve el foco; sin esto, `chat()` caería en
  `chatOpenAICompatible` con `baseURL ""` y el chat se quedaría
  en `.thinking` para siempre, sin respuesta y sin error. Se
  quita en la sesión 2.

**`switch` sobre `ChatProvider` auditados (todos con caso
`.jesly`, salvo los de `default:` deliberado):** `displayName` /
`accentHex` / `defaultModel` / `keychainKey` / `pillID`
(IslandTypes), `subscriptionCLIs` (ChatSubscription;
`subscriptionName` tiene `default:` → sin cambio),
`fetchModelsIfNeeded` ×2 y `activeChatModel` (AppState),
`baseURL` (ClaudeService), selección del picker
(IslandViewContent). `CLIRelay.swift` cambia sobre
`SubscriptionCLI`, no sobre `ChatProvider` (sin cambio).
`ChatProvider.allCases` solo se itera en `ModelPickerView`.
Ajustes → Chat no lista claves por proveedor (sin cambio);
al desconectar Ollama/LM Studio el fallback a `.anthropic`
solo aplica a esos dos.

**Verificación sin compilar:** balance neto 0 en el diff de los
5 archivos (llaves/paréntesis/corchetes); `ChatMessage(role:
.assistant, ...)` válido (`ChatRole` tiene `.user`/`.assistant`).
No se afirma que compila: solo la Mac lo confirma.

**Verificación en vivo (JC, tras pull + build).** Abrir el
selector: la chip JESLY visible (hueso); tocarla: sin error de
clave, lista con Automático + 5 proveedores JESLY (Local
(Ollama), FreeLLMAPI, Groq, Gemini, OpenRouter); elegir Groq →
chip "JESLY · Groq · Auto"; volver a Anthropic → todo igual que
antes (chip con su modelo, sin errores). Enviar con JESLY →
mensaje de asistente visible (sesión 2 pendiente), nunca el
error de clave de otro proveedor ni un `.thinking` eterno.
El chat abre en JESLY por defecto (sin valor guardado previo);
si JC ya tenía otro proveedor guardado, ese se respeta.

## §29 — Fase 7, sesión 2: el envío JESLY por el chat nativo (2026-11-29)

Sesión 1 VERIFICADA en vivo 2026-11-29 (BUILD SUCCEEDED; chat
abre en JESLY por defecto; selector con chip JESLY hueso y lista
Automático + Local (Ollama), FreeLLMAPI, Groq, Gemini,
OpenRouter, sin error de clave; el interceptor muestra el aviso
"El envío con JESLY llega en la sesión 2…").

**Archivos tocados (3, sin `JeslyAPIClient.swift` — se USA tal
cual, no se edita; la base local aún tiene el bug del multipart,
remoto: `e495700`).**
- `App/IslandViewContent.swift`: QUITADO el interceptor de la
  sesión 1 en `sendMessage()` (el aviso "llega en la sesión 2"
  ya no existe en el código). `ChatBubble`: en la rama de
  asistente sin streaming, bajo el contenido, la sub-línea
  `"\(provider) · \(model)"` (11 pt gris `#8E939C`, igual que
  `JeslyChatView`) y la línea de insignia "Vio: proveedor /
  modelo" cuando el mensaje trae `visionBadge`. Solo aparecen
  cuando el mensaje las trae (respuestas de JESLY); los demás
  proveedores dejan los campos en nil. La vista compartida
  `ChatMessageMetaView` NO se extrajo: duplicar estas ~10 líneas
  cuesta menos que refactorizar `JeslyChatView` (ya verificada);
  la extracción queda para la sesión 4, cuando `ChatBubble`
  gane también el bloque de investigación.
- `App/AppState.swift`: `ChatMessage` gana 4 campos opcionales
  con valor por defecto (`provider`, `model`, `visionBadge`,
  `research: JeslyResearchResult?`). Los 6 sitios de
  construcción nativos (`ChatMessage(role:content:)`, en
  `ClaudeService`, `DemoEngine` e `IslandViewContent`) NO
  cambian. `research` solo se añade el campo en esta sesión;
  se usa en la sesión 4.
- `App/ClaudeService.swift`: en `chat()`, justo después del
  chequeo de `DemoEngine` y ANTES de Mail, `usesSubscription`
  y la guarda de Anthropic: `if state.chatProvider == .jesly
  { await chatJesly(query:state:); return }`. `chatJesly`
  (privada) usa `JeslyAPIClient.chat(message:provider:
  state.jeslyChatProvider, attachments:)` — nil = Automático —;
  `attachments` llega vacío en esta sesión (el drop en
  `PromptView` es la sesión 3; el parámetro ya está listo).
  Mientras espera: `state.stateOverride = .thinking` (sin
  streaming: la respuesta llega entera; `defer` lo pone en
  nil). Al responder: `ChatMessage` de asistente con texto,
  `provider`/`model` reales y `visionBadge` ("Vio: proveedor /
  modelo") si trae `vision`. Si falla: mensaje de asistente con
  el texto exacto "No pude hablar con la API. Revisa que esté
  arrancada." El `promptContext` (archivo/ventana) se ignora
  en esta sesión: el mensaje es solo el texto del usuario; ese
  contexto se cablea en la sesión 4.

**Auditoría `showError` (hecha por grep).** `chatJesly` NO
llama a `showError` en ningún camino: el único hit de la
cadena dentro de la función es un comentario ("NUNCA
showError aquí"). Tampoco toca `conversationMessages` (0
hits): los turnos de JESLY no se acumulan en el contexto
crudo nativo; al volver a Anthropic, ese proveedor retoma su
propio contexto sin los turnos de JESLY. El historial visible
(`chatHistory`) sí es compartido (decisión 4 de JC).
`showError` en `ClaudeService.swift` sigue solo en los 16
caminos viejos (Anthropic / OpenAI-compatible / suscripción /
Mail); la ruta JESLY se desvía antes de todos ellos.

**Verificación sin compilar:** balance 0 en los 3 archivos
(escáner Swift-aware, con interpolación); interceptor de la
sesión 1: 0 hits; `JeslyAPIClient.swift` sin tocar. No se
afirma que compila: solo la Mac lo confirma.

**Verificación en vivo (JC, tras pull + build).**
```bash
cd ~/Downloads/jesly-island
git stash
git pull
cd NotchBuddy && xcodegen && open NotchBuddy.xcodeproj
# En Xcode: Shift+Cmd+K, Cmd+B (BUILD SUCCEEDED), Cmd+R
```
Proveedor JESLY, "Hola, ¿qué modelo eres?" → respuesta +
"ollama-local · qwen3:8b" debajo. API parada
(`parar-todo.sh` en `~/Downloads/jesly-ia` + reintento) →
mensaje "No pude hablar con la API…" SIN salto a la vista
`.note` y SIN aviso de Qwen; luego `arrancar-todo.sh` para
seguir. Proveedor Qwen sin clave → el viejo "Qwen API key
missing" sigue apareciendo. Anthropic y Ollama responden como
antes. Cambiar de JESLY a Anthropic a mitad de conversación
no mezcla contextos (Anthropic no ve los turnos de JESLY).

## §30 — Fase 7, sesión 3: chrome JESLY en PromptView + altura + drop (2026-11-29)

Sesión 2 VERIFICADA en vivo 2026-11-29 (BUILD SUCCEEDED; el
chat nativo responde por la API de JESLY con la identidad
correcta y la línea "ollama-local · qwen3:8b" debajo).

**1. Drop con JESLY: Plan B (el Plan A no puede funcionar).**
`FileDropNSView` cubre toda la ventana y su `onDragEntered`
(IslandWindowController) publica `.hookExpand` con `.upload`,
así que el chat se desmonta ANTES de soltar y un `.onDrop` en
`PromptView` nunca dispararía (hallazgo de §26, confirmado
releyendo el código: no se puso `.onDrop` — 0 hits en
`IslandViewContent.swift` — porque sería código muerto).
- `App/IslandWindowController.swift`: guarda en
  `onDragEntered` — con vista `.prompt` y proveedor JESLY no
  se publica `.hookExpand` (el chat se queda; `fileDragOver`
  sí queda en true para el marco punteado). Rama en
  `onFilesDropped` (tras correo y antes de la sesión/nativa)
  — con `.prompt` + JESLY el drop va a `JeslyDropHandler` y
  no a `FileDropHandler.handle`. Con otro proveedor, el camino
  actual intacto (`FileDropHandler.handle` sigue en su sitio;
  `SessionDrop.hit` solo vale con vista `.upload`, así que la
  sesión no puede robar un drop JESLY).
- `JeslyIsland/JeslyDropHandler.swift` (nuevo): convierte los
  `[URL]` del drop en `JeslyDroppedFile` pendientes en
  `AppState.jeslyPendingAttachments` (no persistidos). Mismos
  límites del servidor que en `JeslyChatView`, validados ANTES
  de añadir: imagen 10 MB, video 50 MB, máx. 4, 1 video;
  `mediaType` igual que en el chat separado ("image/png" /
  "video/mp4"); lo que no es imagen ni video se ignora con el
  aviso "Solo imágenes y videos." Sin animación de subida, sin
  sonido, sin cambiar de vista. La lectura es síncrona en el
  actor principal (máx. 50 MB desde disco local).
- `App/AppState.swift`: `jeslyPendingAttachments` +
  `jeslyDropNotice` (aviso visible de límite).
- `App/IslandViewContent.swift` (`PromptView`): fila de chips
  pendientes (nombre + icono foto/film, botón "Quitar") y
  aviso de límite en ámbar, solo con JESLY; marco punteado
  hueso + "Suelta para enviar a JESLY" mientras
  `fileDragOver` con JESLY; `sendMessage()` convierte los
  pendientes a `[ChatAttachment]` y los limpia al enviar
  (como `JeslyChatView`). Sin texto no se envía (el botón ya
  lo impide): mandar solo la imagen queda para después.
- `App/ClaudeService.swift`: `chat()` gana el parámetro
  `attachments: [ChatAttachment] = []` (único llamador:
  `PromptView.sendMessage`) y lo pasa a `chatJesly` (el
  parámetro ya existía desde la sesión 2).

**2. Altura: TRES sitios, no dos.** El diseño (§27) decía dos,
pero la fórmula `min(300, 240 + chatHistory.count * 40)` vive
en tres: `IslandContainer.chatPromptHeight`
(`IslandRootView.swift:90`, la maestra del marco SwiftUI),
`isBotHit` y `IslandPanel.currentIslandFrame`
(`IslandWindowController`). Los tres quedaron con la misma
fórmula nueva: con JESLY base 300 / tope 360 (las respuestas
llegan enteras y son largas, para que la burbuja no recorte
la línea "proveedor · modelo" ni la insignia "Vio:"); si no,
240/300 como antes. Números a confirmar midiendo en vivo.
La fórmula vieja ya no existe en ningún sitio (grep 0).

**3. La píldora "Muse": es el ContextChip, no el modelo.**
Leído en el código, no inventado: la única píldora en la
parte superior de `PromptView` es `ContextChip`
(`IslandViewContent.swift:4510`), que muestra el nombre de
la app/ventana capturada como contexto
(`WindowContextCapture.captureActive`, la app que JC tenía
delante al abrir la pestaña del chat; `TabButton` la captura
cuando `promptContext == nil`). No hay ningún literal "Muse"
en el código ni en las cadenas: es el nombre localizado de
esa app. Por eso no cambia al cambiar de proveedor: es
contexto, no modelo. Comportamiento esperado; NO se toca.
(La sesión 4 cablea ese `promptContext` en `chatJesly`.)

**Verificación sin compilar:** balance 0 en los 6 archivos
(escáner Swift-aware); fórmula idéntica en los 3 sitios;
`FileDropHandler.handle` intacto para los demás proveedores;
`JeslyAPIClient.swift` sin tocar (la base local sigue con el
bug del multipart, remoto: `e495700`). No se afirma que
compila: solo la Mac lo confirma.

**Verificación en vivo (JC, tras pull + build).**
```bash
cd ~/Downloads/jesly-island
git stash
git pull
cd NotchBuddy && xcodegen && open NotchBuddy.xcodeproj
# En Xcode: Shift+Cmd+K, Cmd+B (BUILD SUCCEEDED), Cmd+R
```
Con proveedor JESLY: arrastrar una imagen al chat → marco
punteado hueso + "Suelta para enviar a JESLY" mientras se
arrastra; al soltar, chip pendiente visible con el nombre y
el chat NO cambia a la tarjeta de subida. Escribir algo y
Enviar → respuesta con la insignia "Vio: <proveedor> /
<modelo>" real debajo. Arrastrar con proveedor Anthropic →
el archivo llega como contexto del chat nativo (tarjeta de
subida de siempre), sin chips JESLY. Una respuesta larga de
JESLY no recorta la línea del modelo ni la insignia. Un
video de más de 50 MB o un 5.º archivo → aviso visible y no
se envía. La píldora superior sigue diciendo el nombre de
la app capturada (contexto), no el modelo: esperado.

## §31 — Fase 7, sesión 4: investigación + contexto de archivo en el chat nativo (2026-11-29)

Sesión 3 VERIFICADA en vivo 2026-11-29 (el drop JESLY
funciona en el chat nativo; JC: "Funcion le di una imagen").

**1. Lupa de investigación (solo con JESLY).**
`PromptView` (`IslandViewContent.swift`): botón de lupa junto
al micrófono, solo cuando `state.chatProvider == .jesly`
(círculo de 24 pt, hueso `#E8E0D0` con icono oscuro cuando el
modo está activo; mismo botón que en `JeslyChatView`, a escala
de esta fila; deshabilitado mientras se envía). Activa
`AppState.jeslyResearchMode` (en memoria, sin persistir, como
el modo de `JeslyChatStore`); el placeholder del campo pasa a
"Investiga en la web…". `sendMessage()` decide: con JESLY +
modo + sin adjuntos pendientes → investigación; con adjuntos
pendientes cae al chat normal (como en `JeslyChatView`); el
`promptContext` no se usa para investigar (es una pregunta web;
el contexto de archivo es para el chat).
- `ClaudeService.chat()` gana el parámetro `research: Bool =
  false` (único llamador: `PromptView.sendMessage`); tras el
  chequeo de DemoEngine y solo con JESLY, `if research { await
  chatResearch(...); return }`. Con otro proveedor no se llega
  (la lupa no existe), y si se llegara caería al chat normal.
- `chatResearch` (privada) es el espejo de
  `JeslyChatStore.sendResearch`: `client.investigate(pregunta:
  query, provider: state.jeslyChatProvider)` (nil = Automático);
  `.thinking` mientras espera + `state.jeslyResearching = true`
  (la vista muestra "Investigando en la web… puede tardar unos
  segundos.", como en la vista separada); la respuesta se añade
  como `ChatMessage` de asistente con texto,
  `provider`/`model` reales y `research`; si falla, el mensaje
  "No pude investigar. \(error.localizedDescription)" — nunca
  una respuesta inventada y nunca `showError` (que sacaría al
  usuario a `.note`). No toca `conversationMessages`. La
  investigación NO se puede cancelar en vuelo (no hay task que
  cortar: el envío es un `await` sin streaming, igual que en la
  vista separada).

**2. `ChatMessageMetaView` compartida.** Nueva,
`JeslyIsland/Views/ChatMessageMetaView.swift`: sub-línea
"proveedor · modelo", insignia "Vio:" y bloque de investigación
(cabecera "Investigación · fuente · resumen · día", fuentes como
`Link` con su fecha y ✓/! según verificación, páginas no
leídas), porte verbatim de `JeslyChatView` (Fase 5, sesión 2).
La usan `ChatBubble` y `JeslyChatView` (antes duplicaban las
~10 líneas de modelo + insignia y el bloque entero de
investigación; la sesión 2 dejó la extracción para esta sesión
justo por esto). El llamador la incluye solo cuando el mensaje
tiene meta: propiedad nueva `hasJeslyMeta` en `ChatMessage`
(`AppState.swift`) y en `JeslyChatMessage`
(`JeslyChatStore.swift`). Los demás proveedores dejan los campos
en nil y la vista no se incluye.

**3. Contexto de archivo/ventana en `chatJesly`.**
`chat()` ya recibía `context` y lo pasaba; la sesión 2 lo
ignoraba para JESLY. Ahora `chatJesly(query:context:state:
attachments:)` lo aplica con estas reglas (diseño §27):
- `.window` → prefijo "Contexto — App: \(app), Ventana:
  \(title)" (+ ", URL: \(url)" si la hay), antepuesto al mensaje
  con "\n\n" (mismo texto que el nativo).
- `.file` de texto → contenido inlinado como "Contenido de
  \(name):\n\(texto)", tope **24.000 caracteres**; si se pasa, se
  recorta a los primeros 24.000 y el aviso va en el texto
  ("(recortado a los primeros 24.000 caracteres de N)") y en
  `state.jeslyDropNotice` (la misma fila ámbar del drop).
- `.file` imagen/video → adjunto (`ChatAttachment`), mismos
  límites que el drop: 10 MB imagen / 50 MB video; sin pasar de
  4 adjuntos en total ni de 1 video por mensaje (si choca, el
  adjunto se salta y el aviso visible lo dice). `mediaType` por
  extensión (jpg/jpeg → image/jpeg, png, gif, webp, heic, heif;
  video → video/mp4, como el drop). Sin texto que anteponer en
  este caso (como en el chat separado: el adjunto va con la
  pregunta tal cual).
- Lo que no es texto ni imagen/video (p. ej. PDF) no tiene
  adjunto en `/v1/chat`: solo llega "Archivo: \(name)" y el
  aviso "No pude leer el contenido de \(name).". Sin URL,
  también solo el nombre.
- La lectura es síncrona en el actor principal, como el drop
  (máx. 50 MB desde disco local).
- **El contexto se incluye SOLO la primera vez que se envía con
  JESLY tras cambiar** (`lastJeslyContextKey` en
  `ClaudeService`, clave "window:app:título:url" o
  "file:nombre:url", reseteada en `clearConversation()`): como
  el nativo, que lo manda solo con el primer mensaje porque la
  conversación lo arrastra. Aquí la marca es el cambio de
  contexto, y hace falta porque `promptContext` **nunca se
  limpia** (grep: 0 hits de `promptContext = nil` en el árbol;
  solo se reemplaza al soltar otro archivo o capturar otra
  ventana) — sin la marca, un archivo soltado se reenviaría en
  cada turno hasta que JC soltara otro. Con la marca: soltar un
  archivo → el siguiente mensaje lo usa una vez; los siguientes
  ya no; soltar otro distinto → lo usa una vez. La investigación
  no marca el contexto (no lo usa): el siguiente chat normal sí
  lo usa.

**4. Altura: los dos sitios restantes SE UNIFICAN.** La sesión
3 dejó dos sitios con la fórmula vieja y esta sesión los auditó
leyendo `botPosition` y el uso de `islandH` en cada uno (no se
cambió ninguno a ciegas):
- `IslandRootView.swift:49` (`CornerBot`, la `h` que se pasa a
  `BotPlacement`): **UNIFICADA.** `.prompt` tiene `botY: nil`
  (`IslandTypes.swift:315`), así que `botPosition` centra la
  nube en vertical con `islandH` (`cy = 42 + (islandH - 42 -
  84) / 2 + 42`); con el panel a 360 y `h` a 300 la nube
  quedaría 30 pt alta. Además el `shift` de las esquinas
  inferiores es `h - box` y debe seguir la altura real del
  panel. Misma fórmula JESLY (base 300 / tope 360).
- `VoiceCaptionManager.swift:232` (`reposition`): **UNIFICADA.**
  El subtítulo cuelga justo bajo la isla (`offset = visibleH +
  notchGap`, con `visibleH = max(islandH, notchHeight)`); con
  el panel a 360 y `islandH` a 300 se solaparía con los 60 pt
  de abajo del panel en vez de colgar debajo. También alimenta
  `islandScreenRect` en esquinas. Misma fórmula JESLY.
- Ya no queda ningún sitio con la fórmula vieja (grep 0 de
  `min(300, 240` en código): la fórmula JESLY vive ahora en **5
  sitios** (chatPromptHeight, isBotHit, currentIslandFrame,
  CornerBot, VoiceCaptionManager). El comentario de
  `chatPromptHeight` se actualizó de 3 a 5 sitios.

**Verificación sin compilar:** balance 0 en los 8 archivos
(escáner Swift-aware con interpolación); lupa solo con JESLY
(grep: 1 hit de `magnifyingglass` en `IslandViewContent.swift`,
dentro del `if state.chatProvider == .jesly`); `research` se
renderiza por la misma vista en `ChatBubble` y en
`JeslyChatView` (grep: 2 usos de `ChatMessageMetaView(`);
fórmula vieja 0 hits; `showError` 0 llamadas reales en las
rutas JESLY nuevas (los 2 hits son comentarios); `chat()`
tiene un único llamador; `JeslyAPIClient.swift` sin tocar (se
usa tal cual: `chat` e `investigate` ya existían). No se afirma
que compila: solo la Mac lo confirma.

**Verificación en vivo (JC, tras pull + build).**
```bash
cd ~/Downloads/jesly-island
git stash
git pull
cd NotchBuddy && xcodegen && open NotchBuddy.xcodeproj
# En Xcode: Shift+Cmd+K, Cmd+B (BUILD SUCCEEDED), Cmd+R
```
Con proveedor JESLY: tocar la lupa (junto al micrófono) y
preguntar algo con respuesta verificable (p. ej. "¿Quién ganó
el último Clásico?") → "Investigando en la web…" y respuesta +
fuentes como enlaces (con su fecha y ✓/!). Con adjuntos
pendientes (imagen soltada) la lupa no investiga: cae al chat
normal. Soltar un archivo de texto como contexto (arrastrarlo
al chat con otro proveedor, que es el camino nativo) y cambiar
a JESLY → la respuesta lo usa; un segundo mensaje ya no lo
reenvía; soltar otro archivo distinto → lo usa una vez. Con
proveedor Anthropic la lupa no está (ni investiga). La nube
sigue en su sitio (también en esquina, si la isla vive ahí) y
los subtítulos de voz cuelgan bajo la isla sin solaparse.

**Lupa VERIFICADA en vivo 2026-11-29 (JC: «funciono»):** tras
reiniciar la API con el `searchWeb` de Bing corregido, «quien es
elon musk» con la lupa responde con fuentes.

**Contexto de archivo VERIFICADO en vivo 2026-11-29 (COMPLETO,
3 partes):** (1) archivo B → «verde menta», citando el archivo,
con «ollama-local · qwen3:8b»; (2) archivo distinto C → código
**7713** (solo el código, sin mencionar a Marta); (3) segundo
mensaje sin soltar nada → «No tengo información disponible…»:
el contexto NO se reenvía, se usa una sola vez. **Sesión 4 de
la Fase 7 CERRADA.** Archivos de prueba A/B/C borrados del
Escritorio.

## §32 — Fase 7, sesión 5: voz unificada + pill retargeteada (2026-11-29)

Sesión 4 VERIFICADA en vivo 2026-11-29 (contexto de archivo
COMPLETO: B → «verde menta»; C → 7713; segundo mensaje ya no
sabe la responsable Marta).

**Sesión 5 VERIFICADA en vivo 2026-11-29 (JC):** push
`72003d7c`; micrófono con JESLY habla y responde con audio; el
botón de parar (■) confirmado funcionando en retest (el primer
reporte decía que no aparecía). Falta solo confirmar la pill
retargeteada con un toque.

**1. Micrófono según proveedor (`PromptView`,
`IslandViewContent.swift`).** El botón del micrófono de la fila
de entrada ramifica por proveedor:
- Con JESLY: ciclo completo de `VoiceTalker` (grabar 16 kHz →
  `POST /v1/voice/transcribe` → chat por JESLY → `POST
  /v1/voice/synthesize` → reproducir), espejo de
  `JeslyChatView.micTapped`/`micButton` — mismo botón (24 pt,
  `mic.fill`; grabando: fondo hueso + icono oscuro; pensando:
  spinner; hablando: `stop.fill` para interrumpir), misma línea
  de estado (`jeslyVoiceStatusText`: "Escuchando… toca el
  micrófono para terminar." / "Pensando…" / "Hablando… toca ■
  para interrumpir." / error) y misma guarda `jeslyAnswering`
  contra el doble toque. El intercambio de voz va al historial
  del chat NATIVO (`state.chatHistory`: usuario = lo oído,
  asistente = la respuesta), no al del chat separado; sin modelo
  en la respuesta (el talker solo guarda el texto), como en la
  vista separada. Solo se añade si se oyó algo y hubo respuesta
  (misma guarda que `JeslyChatStore.appendVoiceExchange`).
- Con otro proveedor: el dictado nativo de siempre, VERBATIM en
  el `else` (mismo botón 18 pt, mismo color rojo al grabar,
  mismo menú de idioma con clic derecho, mismo `onChange` del
  transcript). Ni una línea de su camino se tocó.
- El chip «Oye JESLY · \<estado\>» (demonio de escucha) se
  muestra junto al chip de proveedor SOLO con JESLY — porte
  verbatim del chip de `JeslyChatView` (punto hueso cuando
  escucha, gris cuando no, + `WakeStatus.displayText`:
  "Escuchando «Oye JESLY»" / "Te escuchó — pensando…" /
  "Escucha en pausa"). El sondeo cada 5 s ya arranca en
  `AppDelegate`; la vista solo lo observa
  (`@ObservedObject voice`, `talker` aparte como en la vista
  separada). Demonio caído = "Escucha en pausa", nunca un error.
- Sin API: el error llega por `VoiceTalker.phase == .error` a la
  línea de estado (como en la vista separada); nunca `showError`
  (0 hits en los archivos de voz). El ciclo no se reescribió:
  `VoiceTalker.swift` sin tocar.

**2. Proveedor del talker (`JeslyVoiceStore.swift`).**
`prepareTalker(provider:)` nueva: el chat unificado pasa
`AppState.jeslyChatProvider` (nil = Automático). Hacía falta:
los dos proveedores leen la MISMA clave
(`com.jesly.island.chatProvider`) pero son valores en memoria
distintos — `JeslyChatStore.selectedProvider` quedaría viejo si
el selector nativo cambió el proveedor. `prepareTalker()` sin
parámetros se queda tal cual (la vista separada la sigue
usando).

**3. Pill `jesly_chat` retargeteada.** La definición en
`PillCatalog.swift` NO cambia (id/nombre/color/categoría no
codifican el destino). Cambian los DOS sitios donde se resuelve
(`IslandViewContent.swift`): `openAgentTarget` (tarea de la
pill) y el botón "Chat with JESLY" de la tarjeta — los dos
llaman ahora a `switchChatProvider(.jesly)`, que pone el
proveedor y abre `.prompt`, como las demás pills de chat (con su
pop y emote de siempre). La tarjeta sigue diciendo "Ready · no
setup needed" (`statusLabel`, sin cambio: sigue sin pedir
clave) y Ajustes → Active pills no cambia (la guarda de
`pillRow` sigue vigente). La vista vieja `.jeslyChat`,
`JeslyChatView` y `JeslyChatStore` se QUEDAN funcionando: el
caso del router (`IslandViewContent.swift:16`), el layout 330 y
el `isTall` no se tocaron (grep: 0 destinos `view =
.jeslyChat` restantes). Su retirada es la sesión 6.

**Sin tocar:** `JeslyAPIClient.swift` (la base local sigue con
el bug del multipart; remoto: `e495700`), demás proveedores,
`LocalChat`, propuestas/tarjeta de sesión, guarda de hooks,
Ajustes → JESLY, workflows/habilidades/recordatorios, servidor.

**Verificación sin compilar:** balance 0 en los 2 archivos
(escáner Swift-aware; el `()` +4 de `IslandViewContent.swift`
es artefacto preexistente del escáner con interpolaciones —
idéntico en la base upstream); `switch` sobre
`VoiceTalker.Phase` exhaustivos (estado y ayuda cubren los 5
casos; el botón usa `default:` como `JeslyChatView`); la rama
JESLY del micrófono y el chip "Oye JESLY" solo existen con
`state.chatProvider == .jesly` (grep); el dictado nativo está
verbatim en el `else`. No se afirma que compila: solo la Mac
lo confirma.

**Verificación en vivo (JC, tras pull + build).**
```bash
cd ~/Downloads/jesly-island
git stash
git pull
cd NotchBuddy && xcodegen && open NotchBuddy.xcodeproj
# En Xcode: Shift+Cmd+K, Cmd+B (BUILD SUCCEEDED), Cmd+R
```
Con proveedor JESLY: junto al chip de proveedor se ve «Oye
JESLY · Escucha en pausa» (o «Escuchando «Oye JESLY»» si el
demonio corre). Tocar el micrófono → fondo hueso + "Escuchando…
toca el micrófono para terminar."; hablar y tocarlo otra vez →
"Pensando…" y luego la respuesta SE OYE y queda en el historial
del chat nativo (lo oído como mensaje propio, la respuesta
debajo, sin línea de modelo — como en el chat separado).
Mientras habla, tocar el ■ la interrumpe. Con el demonio
apagado el chip dice "Escucha en pausa" y el micrófono manual
sigue funcionando (la API sí está arriba). Con proveedor
Anthropic: el micrófono es el dictado de siempre (escribe en el
campo, menú de idioma con clic derecho, sin chip "Oye JESLY" y
sin línea de estado de voz). Tocar la pill JESLY Chat (isla o
tarjeta "Chat with JESLY") → abre el chat NATIVO con el chip
"JESLY · …", no la vista separada. La vista separada sigue
existiendo (su retirada es la sesión 6).


## §33 — Fase 7, sesión 6: limpieza, retirada de la vista separada (2026-11-29)

Sesión 5 VERIFICADA en vivo 2026-11-29 (voz unificada; pill
pendiente de confirmar con un toque).

**Sesión 6 VERIFICADA en vivo 2026-11-29 (JC: «funciona bien
igual»):** 3 commits (`8360d125` + borrados `4f48fdbc` y
`085ffc69`, HEAD final `085ffc69`); el chat unificado sigue
igual tras la limpieza (incl. la pill, que abre el chat
nativo).

**1. Borrados (los hace el agente principal, un commit por
archivo).** `JeslyChatView.swift` (454 l.) y
`JeslyChatStore.swift` (207 l.) — la vista y el store del chat
separado, sin uso desde que la sesión 5 retargeteó la pill y
unificó el micrófono.

**2. Quitado del código.** Caso `.jeslyChat` del enum
`IslandView`, su rama en el router (`IslandViewContent`), su
entrada en `IslandConst.viewLayouts` y su mención en `isTall`
(`IslandRootView` — ahora solo `.prompt` es siempre alto).
`layout(for:)` ya tenía respaldo a `.overview`: 0
`viewLayouts[...]!` restantes.

**3. Hallazgo: `JeslyDroppedFile` vivía en la vista.** El tipo
de los adjuntos pendientes (`AppState.jeslyPendingAttachments`,
`JeslyDropHandler`) estaba definido en `JeslyChatView.swift:448`.
Se movió verbatim a `JeslyDropHandler.swift` (quien lo
construye). Tras el borrado queda 1 sola definición.

**4. `prepareTalker()` sin parámetros.** Su único llamador era
la vista separada, así que se quitó con ella; no hizo falta
re-cablear nada. Queda solo `prepareTalker(provider:)` con
`AppState.jeslyChatProvider`.

**5. Referencias.** 0 menciones a `JeslyChatView` /
`JeslyChatStore` / `.jeslyChat` en `.swift` (fuera de los 2
archivos a borrar); los comentarios se reescribieron como "la
vista separada (retirada en la sesión 6)". Las menciones en los
`.md` se quedan como historia. `jeslyChatProvider` (propiedad de
`AppState`) no es el caso retirado y se queda. La pill
`jesly_chat` SE QUEDA (decisión 2 de JC). Sin tocar
`JeslyAPIClient.swift`.

**Verificación en vivo (JC, tras pull + build).**
```bash
cd ~/Downloads/jesly-island
git stash
git pull
cd NotchBuddy && xcodegen && open NotchBuddy.xcodeproj
# En Xcode: Shift+Cmd+K, Cmd+B (BUILD SUCCEEDED), Cmd+R
```
El chat unificado con JESLY sigue exactamente igual:
proveedor JESLY responde con «ollama-local · qwen3:8b»;
micrófono con voz + ■ para interrumpir; chip «Oye JESLY»;
lupa con fuentes; drop de imagen con insignia «Vio:»;
contexto de archivo una sola vez. La vista separada ya no
existe: no hay forma de abrirla (la pill abre el chat nativo).
Si el pull trae un error de archivo no encontrado tras el
borrado, regenerar con `xcodegen` y limpiar antes de compilar.

**Sesión 6 VERIFICADA en vivo 2026-11-29 (JC: «funciona bien
igual»).**

## §34 — Fase 7, sesión 7: retest pasos 9–13 + regresión nativa (2026-11-29)

Retest en vivo en el chat unificado, sin construir nada nuevo.
Pasos 9–13 de la Fase 6 y regresión nativa.

- **Paso 9 (ojos) VERIFICADO:** soltar imagen en el chat con
  JESLY → responde correctamente y sale la insignia «Vio:»
  (en captura: «Vio: gemini / gemini-3.5-flash-lite»).
- **Paso 10 (workflows/habilidades/recordatorios) VERIFICADO:**
  las 3 secciones cargan sin error (listas vacías);
  recordatorio «Recuérdame mañana a las 9 que revise el
  fork» → «te avisaré el lunes, 30 de noviembre, 09:00»,
  fila en pendiente con Hecho/Borrar.
- **Paso 11 (investigación):** ya verificado con la lupa.
- **Paso 12 (cuentas + resumen diario) VERIFICADO:** cuentas
  sin cuentas, carga bien; resumen diario «Ver el de hoy»
  muestra el informe real (propuestas 0, pendientes 1, hoy 0,
  recuerdos 0).
- **Paso 13 (limpieza) VERIFICADO:** regla «Siempre» (mac ·
  propuesta) revocada, desapareció de la lista.
- **Regresión nativa — Ollama VERIFICADO:** conectado en
  Ajustes (`http://127.0.0.1:11434`), proveedor Ollama:
  «hola» → respuesta nativa con modelo `qwen3:8b` (sin chip
  JESLY ni «Oye JESLY»). El «hola» anterior por JESLY ·
  Local (Ollama) NO contaba como Ollama nativo.
- **Regresión nativa — Qwen sin clave VERIFICADO:** «Qwen
  API key missing. Configure it in Settings.» (su error de
  siempre, sin respuesta y sin sacar del chat).
- **Regresión nativa — dictado VERIFICADO (JC: «si lo hace
  bien»):** con otro proveedor activo, mantener el
  micrófono transcribe en la caja sin que JESLY hable.
- **Regresión nativa — drop con otro proveedor: FALLO REAL,
  diagnóstico CONFIRMADO:** con Ollama, soltar
  `prueba-contexto-D.txt` pone el chip del archivo, pero al
  preguntar «¿cuál es el animal favorito del proyecto?» el
  modelo responde «No tengo información… ya que no se ha
  proporcionado contexto». Causa en código:
  `chatOpenAICompatible` (y la rama Anthropic) solo
  anteponen el contexto `if conversationMessages.isEmpty` —
  solo en el PRIMER mensaje de la conversación. Primera
  prueba de confirmación inválida: el «+» de la isla abre
  la vista `.upload`, no una conversación nueva (la nueva es
  **Cmd+K** → `clearConversation`). Retest correcto con
  Cmd+K → soltar el archivo ANTES de escribir nada →
  «El animal favorito del proyecto AVENCEX-7 es el colibrí,
  según el contenido del archivo proporcionado.» El chip
  visible a mitad de conversación es engañoso: el contenido
  nunca llega. **Arreglo pendiente (sesión futura):**
  mandar el contexto cuando CAMBIA (como la sesión 4 con
  JESLY), no solo con historial vacío. Archivos de prueba
  A/B/C/D borrados del Escritorio.
- **Regresión nativa — Anthropic con clave:** no probado (JC
  no tiene clave).
- **HALLAZGO:** la isla muestra el aviso de actualización de
  upstream «Ya salió Coucou 0.7.0 — Tienes la 0.6.2».
  **NO aplicar:** reemplazaría la app por el upstream sin
  JESLY. Tocar «Más tarde». Pendiente: desactivar o
  reorientar el chequeo de actualizaciones del fork.

**Sesión 7 CERRADA 2026-11-29. Fase 6 y Fase 7 CERRADAS.**

## §35 — Fase 7, sesión 8: fix — contexto nativo cuando cambia (2026-11-29)

**El bug y su evidencia en vivo.** En el chat nativo, soltar
un archivo a mitad de conversación muestra el chip del
archivo pero su contenido nunca llega al modelo: el modelo
responde «No tengo información… ya que no se ha
proporcionado contexto». Causa: el contexto solo se
anteponía `if conversationMessages.isEmpty` (solo el primer
mensaje de la conversación), en la rama Anthropic y en
`chatOpenAICompatible`. Confirmado en vivo en la sesión 7:
con Cmd+K (conversación nueva) + soltar el archivo ANTES de
escribir nada, el modelo sí responde con el contenido («el
colibrí»). El «+» de la isla NO es conversación nueva (abre
la vista `.upload`); la nueva es Cmd+K →
`clearConversation()`.

**Diseño (espejo de la sesión 4).** El mecanismo JESLY ya
existía y es la referencia exacta: `lastJeslyContextKey` +
`jeslyContextKey(for:)` (ventana por app+título+URL; archivo
por nombre+URL) + reset en `clearConversation()`; en
`chatJesly`, si la clave cambió se guarda y se incluyen las
partes, si es igual no se reenvía. La sesión 8 aplica el
mismo patrón a las dos ramas API nativas, con su propia
marca (`lastNativeContextKey`) para no mezclar estados:
JESLY y nativo guardan su clave por separado; cambiar de
proveedor no hace que el nativo crea que el contexto ya se
mandó por JESLY, ni al revés.

**Cambios (solo 1 archivo de código:
`NotchBuddy/Sources/App/ClaudeService.swift`).**

1. `jeslyContextKey(for:)` renombrado a `contextKey(for:)`
   (nombre neutro) y su único llamador en `chatJesly`
   actualizado. Junto a `lastJeslyContextKey` se añadió
   `private var lastNativeContextKey: String?` con comentario
   que lo describe como espejo nativo del mecanismo JESLY
   para las dos ramas API.
2. Rama Anthropic en `chat()` (~línea 393): `if
   conversationMessages.isEmpty, let context = context {`
   → `if let context, Self.contextKey(for: context) !=
   lastNativeContextKey {` + guardar la clave. El `switch`
   interior queda verbatim (`.window` → texto de contexto;
   `.file` → `readFileAsBlock` + «File: \<nombre\>»).
3. `chatOpenAICompatible` (~línea 694): mismo cambio por
   clave, con la lógica interior verbatim (`.window` →
   prefijo; `.file` local con texto inlinado tope 24.000 /
   binarios solo nombre; no local → solo nombre).
4. `clearConversation()` (~línea 224): `lastNativeContextKey
   = nil` junto al reset de `lastJeslyContextKey`, con
   comentario.

**Qué NO se tocó y por qué.** `chatJesly` (salvo el renombre
de su llamador a `contextKey`), `chatResearch`, y
`chatThroughSubscription`: la vía de suscripción CLI tiene
su propio `relayHistory` y su aislamiento `readDir`, con el
mismo patrón de primer mensaje pero mecanismo distinto —
fuera de alcance. Tampoco `JeslyAPIClient.swift` (bug del
multipart local; el fix `e495700` solo está en el remoto),
`JeslyDropHandler.swift`, `FileDropHandler` /
`FileDropView.swift`, vistas, pills, hooks,
`JeslyModels.swift`, `AppState.swift`, `project.yml` ni
workflows.

**Semántica de error (aceptada, igual que JESLY).** La clave
se guarda al incluir el contexto, antes de la llamada; si la
llamada falla y se hace `conversationMessages.removeLast()`,
la clave queda puesta: el reintento no reenvía el archivo.
El modelo lo tiene en el historial visible solo si llegó.
No se intenta corregirlo.

**Verificación sin compilar.** Balance 0 (escáner
Swift-aware) en `ClaudeService.swift`; 0 restos de
`conversationMessages.isEmpty, let context` /
`conversationMessages.isEmpty, let ctx` en las dos ramas;
`contextKey(for:)` con 5 expresiones en 3 sitios
(`chatJesly` 1, Anthropic 2, OpenAI-compatible 2) + 1
definición; `lastNativeContextKey` con 1 declaración, 1
reset en `clearConversation`, 2 escrituras y 2 lecturas; 0
`showError` nuevos; `JeslyAPIClient.swift` sin tocar (diff
vacío). No se afirma que compila: solo la Mac lo confirma.

**Verificación en vivo (JC, tras pull + build).**
```bash
cd ~/Downloads/jesly-island
git stash
git pull
cd NotchBuddy && xcodegen && open NotchBuddy.xcodeproj
# En Xcode: Shift+Cmd+K, Cmd+B (BUILD SUCCEEDED), Cmd+R
```
Con proveedor Ollama activo: (1) REGRESIÓN: Cmd+K, soltar
el archivo de prueba primero, preguntar por su contenido →
debe responder con el contenido (como antes). (2) EL FIX:
SIN Cmd+K, en esa misma conversación, soltar un archivo
DISTINTO y preguntar por su contenido → ahora DEBE
responder con el contenido del nuevo archivo (antes decía
«no tengo información»). (3) SIN resends: preguntar algo
más sin soltar nada → responde normal, sin que el archivo
se reenvíe (el modelo lo tiene en el historial). (4) JESLY
intacto: cambiar a JESLY, soltar un archivo, preguntar →
responde con el contenido una sola vez, como en la sesión
4. Los archivos de prueba los crea el agente principal en
el Escritorio de la Mac de JC en ese momento.

**VERIFICADA en vivo 2026-11-29 (JC).** Archivos: E
(«El postre favorito del proyecto AVENCEX-7 es el flan.»)
y F («La mascota del proyecto AVENCEX-7 es un perro llamado
Rocky.»). (1) REGRESIÓN PASS: con Ollama, Cmd+K + E →
«el flan». (2) EL FIX PASS: sin borrar el chat, F →
«un perro llamado Rocky» (JC: «respondio diciendo que es
un perro llamado rocky»). Dos falsos negativos antes del
PASS: el primer intento corrió con JESLY activo y el modelo
respondió con el contexto viejo D (colibrí) — con JESLY, un
.txt no cambia el contexto por diseño («Solo imágenes y
videos»); y JC probó primero sin haber hecho el pull
(`git log` mostraba HEAD `085ffc6`, sin `beccaa5a`) — tras
el pull + build, el paso 2 pasó. Lección: ante «solo
funciona si borras el chat», comprobar el HEAD antes de
diagnosticar el fix. Paso (3) VERIFICADO 19:03 AST: «qué
día es hoy» sin soltar nada → respuesta normal, sin
reenviar el archivo (el chip seguía en F). Paso (4)
cubierto sin prueba dedicada: el build nuevo compila (el
renombre a `contextKey` es consistente por tipado — si no,
no compilaría) y la respuesta de las 19:03 llegó por JESLY
en el build nuevo («ollama-local · qwen3:8b» debajo). E y F
borrados del Escritorio tras la verificación.

## §36 — Fase 7, sesión 9: aviso de actualización a Coucou 0.7.0, quitado (2026-11-29)

**El aviso y por qué había que quitarlo.** La isla mostraba
«Ya salió Coucou 0.7.0 — Memory · Tienes la 0.6.2» con
Actualizar ahora / Novedades / Más tarde. El fork se queda
en 0.6.2 a propósito: aplicar esa actualización descargaría
el Coucou original desde GitHub y reemplazaría la app
instalada, perdiendo todo el fork (JESLY). JC ordenó
quitar el aviso para que no vuelva a aparecer nunca.

**Cómo funcionaba el chequeo.** `MacUpdater` (solo build
GitHub, `#if !APPSTORE`):
- `AppDelegate` llama `MacUpdater.shared.start()` al
  arrancar. `start()` programaba un primer `tick` a los 30 s
  y un `Timer` cada hora.
- `tick`: sin consentimiento (`updateCheckConsent` nil),
  `askIfFree()` abría la tarjeta de pregunta (`.asking`,
  vista `.update`); con consentimiento, `check()` hacía
  `GET https://api.github.com/repos/Louis-CFM/coucou/releases?per_page=20`
  y `MacUpdate.latest()` elegía el release Mac más nuevo
  (tag `vX.Y.Z` con `Coucou.zip`).
- Si era más nuevo que la versión local,
  `announceIfFree()` mostraba la tarjeta `.available` (una
  vez al día como máximo por versión) y `latest` quedaba
  guardado: `hintActive` ponía azul el icono de la barra de
  menú, `defaultView()` abría la isla en `.update` primero y
  el menú mostraba la entrada de actualización.
- Entradas manuales: el interruptor y el botón «Comprobar
  ahora» de Ajustes → General → Actualizaciones
  (`UpdateSettingsSection`, `setEnabled` / `check(manual:
  true)`).

**Cambios (solo 1 archivo de código:
`NotchBuddy/Sources/App/MacUpdater.swift`).**

1. `start()` → no-op con comentario: sin primer tick, sin
   timer, sin pregunta de consentimiento, sin fetch. La
   firma se mantiene (AppDelegate la sigue llamando).
2. `check(manual:)` → `return` inmediato con comentario,
   antes del `guard` y del fetch: el botón «Comprobar ahora»
   y el interruptor de Ajustes quedan inertes a propósito —
   sin petición, sin comparación, sin cambio de estado.
   El cuerpo original del fetch queda tras el `return`
   (inalcanzable) para una futura reactivación; el
   compilador puede avisar de código inalcanzable y de
   miembros privados ahora sin uso (`tick`, `askIfFree`,
   `announceIfFree`, `timer`): son warnings, no errores.

Con esto `latest` queda en nil para siempre: `hintActive`
en false, `defaultView()` nunca devuelve `.update`, la
entrada del menú queda oculta y la tarjeta no puede
aparecer por ninguna vía, automática o manual.

**Qué NO se tocó y por qué.** `MacUpdate.swift` (reglas
puras + URL de upstream: sigue ahí, sin uso), `MacUpdateViews.swift`
(la tarjeta `UpdateCardView` y la sección de Ajustes quedan
en su sitio, muertas pero compilando), `IslandViewContent.swift`
(caso `.update` intacto), `IslandWindowController.swift`
(`defaultView`), `AppDelegate.swift` (sigue llamando a
`start()`), `WhatsNew.swift` / `WhatsNewViews.swift` /
`whats-new.json` (el «Novedades» local es otro flujo: solo
se muestra cuando la versión que corre es más nueva que la
última vista, y el fork no cambia de versión; además el
botón «Novedades» de la tarjeta abría la página de releases
en el navegador, no la tarjeta local). Tampoco
`JeslyAPIClient.swift` (intacto), pills, hooks, vistas de
chat ni propuestas. **No se reorientó el chequeo a los
releases del fork (`jeslyagent/jesly-island`)**: queda como
opción posterior, anotada aquí — hacerlo exigiría cambiar
`MacUpdate.owner`/`repo`, el requisito de firma (bundle id
y team id de Louis) y el flujo de instalación, no solo la
URL.

**Verificación sin compilar.** Balance 0 con escáner
Swift-aware en `MacUpdater.swift` (llaves 120/120,
corchetes 9/9, paréntesis 187/187); `git diff` de
`MacUpdater.swift` muestra solo las 2 ediciones;
`JeslyAPIClient.swift` con diff vacío; llamadores
confirmados: `AppDelegate:374` → `start()` (no-op),
`MacUpdateViews.swift:133` → `check(manual: true)`
(retorno inmediato); caso `.update` del router intacto;
`releasesURL` solo aparece dentro del cuerpo inalcanzable
de `check()`. No se afirma que compila: solo la Mac lo
confirma.

**Verificación en vivo (JC, tras pull + build).**
```bash
cd ~/Downloads/jesly-island
git stash
git pull
cd NotchBuddy && xcodegen && open NotchBuddy.xcodeproj
# En Xcode: Shift+Cmd+K, Cmd+B (BUILD SUCCEEDED), Cmd+R
```
Que el aviso NO aparezca: ni al arrancar, ni a los 30 s,
ni al cabo de un rato (el timer viejo disparaba cada hora),
ni al abrir la isla (antes se abría en `.update` primero si
el icono estaba azul). Si el aviso ya estaba en pantalla
antes del pull, debe desaparecer tras reiniciar la app (la
fase y `latest` viven solo en memoria). Opcional: en
Ajustes → General → Actualizaciones, tocar «Comprobar
ahora»: no debe pasar nada (ni petición, ni tarjeta, ni
cambio de estado).

**VERIFICADA en vivo 2026-11-29 (JC: «no» — el aviso ya no
sale).** Incidencia: tras el pull (`576f45c1` confirmado)
el aviso volvió a salir porque el proceso que corría era de
las 11:35 a.m. (PID 807, DerivedData del fork) — el Cmd+R
no lo había reemplazado — y su `MacUpdater` viejo seguía
con el timer horario. El Coucou viejo
(`/Applications/Coucou.app`) NO corría (descartado por
`ps aux`). Solución: `kill 807` + Cmd+R; tras el
relanzamiento limpio, el aviso ya no aparece. Lección: ante
un aviso que reaparece con el fix pusheado, comprobar con
`ps aux` la hora de inicio del proceso antes de
diagnosticar el código.

## §37 — «Oye JESLY» en vivo (2026-11-29)

Último paso sin probar de la Fase 6. Todo en `~/Downloads/jesly-ia` (el servidor, no el fork).

Vosk pequeño NO puede con el nombre: en archivo lo transcribe «es el y», «explica», «incumplimiento»… y alucina palabras del silencio. Modelo grande `vosk-model-es-0.42` (1.4 GB): lo oye como «jesse» (toma 2) y «jess» (toma 3) — raíz estable «jess». Detector con `jesse|jess|jessica` (más las variantes del pequeño: `es el y|es el i|esly|esli`). Cambio: `mv vosk-es vosk-es-small && mv vosk-es-large vosk-es` (el pequeño queda de respaldo). Pin roto en `requirements.txt`: `vosk>=0.3.45` no existe para macOS arm64 + 3.12 → `vosk==0.3.44`. `--test-wav` con el grande: «¡Oye JESLY!» + ciclo OK (50.1s, hablado).

**VERIFICADA en vivo 2026-11-29:** primer despertar en vivo 20:23:13 (#1) con el modelo grande + detector corregido; ciclo completo (grabado 2.0s, transcrito 40, respuesta 403, hablado, 46.0s). En silencio, JC: «me respondió bien». Con ruido de fondo las respuestas salían de otro tema (Amara, Sobremar): STT y chat verificados por separado y están bien (STT: «¿Qué hora es?» exacto en 1s; chat por texto: «No tengo acceso a la hora actual») — era el audio de fondo colándose en la grabación.

Hallazgo al cierre: el chat no sabe la hora (el modelo nunca recibe la fecha/hora). Fix aplicado: `timeAnswer()` en `apps/api/src/personal/digest.ts` + intercept en `apps/api/src/routes/chat.ts` (mismo patrón que «buenos días»): «¿qué hora es?» → hora real de Santo Domingo; también «¿qué día es hoy?». «¿Qué hora es la reunión?» sigue yendo al modelo. Probado en simulación (Node). VERIFICADO por voz 2026-11-29 (JC: «me respondió bien con la hora actual»). Incidencia: la primera versión solo aceptaba «¿qué hora es?» exacto y la pregunta por voz fue al modelo, que se negó; se amplió a las formas naturales (dame/dime la hora, me puedes dar/decir la hora, tienes la hora, la hora…). «¿Qué hora es la reunión?» sigue yendo al modelo.

Demonio al cierre: corre con el modelo grande (reiniciado 20:22:51). Cambios locales sin commitear en `jesly-ia`: `requirements.txt`, `detector.py`, `digest.ts` + `chat.ts` (hora/fecha). Nota: `arrancar-wake-word.sh` solo espera 3 s a /status; el modelo grande tarda ~30 s en cargar — si dice FALLO, esperar y comprobar con curl.

## §38 — Botón Ejecutar: cuerpo `{"task": ...}` que faltaba (2026-11-29)

**Bug (real, verificado por lectura de código en ambos lados):** el botón Ejecutar de la tarjeta de sesión siempre daba 400. El servidor exige cuerpo `{"task": "<instrucción para el agente>"}` en `POST /v1/tasks/:id/execute` (400 "Falta 'task'" sin él), pero la isla mandaba cuerpo vacío para TODAS las acciones (`proposalAction` con `jsonBody: [:]`).

**Contrato real del servidor** (`routes/tasks.ts` + `agents/approved-run.ts`): solo vale para propuesta en `planificada`, agente `mac`, SIN parche (409 si no). Crea rama `jesly-test/<id-corto>` + worktree, corre el agente `mac` con esa instrucción y allowlist confinado al worktree, y commitea lo escrito como "JESLY (agent)" (`planificada` → `aplicada`). Si el agente no escribe nada: `applied:false`, se borra la rama y la tarea sigue en `planificada`. Si el run falla: 503, la tarea sigue en `planificada`. El checkout principal nunca se toca.

**Fix (2 archivos de código, nada más):**
- `JeslyAPIClient.swift` — `proposalAction` gana el parámetro opcional `instruction: String? = nil`: solo con `.execute` y una instrucción no vacía manda `["task": instruction]`; en cualquier otro caso (otra acción, o instrucción vacía/falta) manda el cuerpo vacío de siempre y el servidor responde su 400, que el store muestra en `lastError`. Nunca se inventa texto.
- `JeslyProposalStore.swift` — `act(_:on:)` pasa `task.proposal` (el texto que JC aprobó) cuando la acción es `.execute`, y `nil` en las demás.
- Las demás acciones (approve/reject/discard/apply/revert) quedan intactas con cuerpo vacío. El multipart de `transcribe` NO se tocó: el fix `e495700` sigue intacto en local (verificado por lectura: `Content-Type: audio/wav\r\n\r\n` seguido directo de `audioData`).

**Verificación en local (sin compilar):** balance 0 con escáner Swift-aware en los 2 archivos; greps: único llamador variable de `proposalAction` es `act` (el otro es `.approve` fijo, sin tocar); `["task": ...]` solo existe en `proposalAction`; el store pasa `task.proposal` solo para `.execute`. No se afirma que compila: solo la Mac lo confirma.

**Verificación en vivo (JC, tras pull + build).** Primero crear una propuesta de prueba SIN parche (el servidor viejo la descartó; la B original ya no existe), por curl con la clave:
```bash
set -a; source .env; set +a
curl -s -X POST http://127.0.0.1:3000/v1/tasks \
  -H "Authorization: Bearer $JESLY_API_KEY" -H "Content-Type: application/json" \
  -d '{"title":"Prueba Ejecutar (Fase 6)","kind":"propuesta","agent_id":"mac","proposal":"Crea el archivo docs/verificacion-ejecutar-2026-11-29.md con una línea que diga que Ejecutar funciona."}'
```
1. En la isla, la tarjeta de permiso muestra la propuesta → tocar **Permitir** (pasa a `planificada`; la tarjeta de sesión muestra **Ejecutar / Descartar**).
2. Tocar **Ejecutar**: la tarjeta pasa a "Ejecutando en la rama de prueba." — tarda (el agente corre de verdad; minutos, no segundos).
3. Cuando termina, la tarjeta muestra la tarea `aplicada` con el diff. Comprobar en terminal: `git branch --list 'jesly-test/*'` muestra `jesly-test/<corto>`; el worktree `~/.cache/jesly/worktrees/<corto>` tiene `docs/verificacion-ejecutar-2026-11-29.md`; el commit es de `JESLY (agent)`; el checkout principal NO tiene el archivo (main intacto).
4. Tocar **Revertir**: rama y worktree desaparecen (`git branch --list 'jesly-test/*'` vacío).
5. Si algo falla: un 400 ya no puede ser el cuerpo vacío (ese bug está muerto); el error que salga en la tarjeta (`lastError`) es del servidor y se diagnostica con él.

**Resultado 2026-11-29: VERIFICADO.** Propuesta `c57ddabb` (sin parche) → Permitir → Ejecutar: tarea `aplicada`, rama `jesly-test/c57ddabb`, commit `fa6114c0` de JESLY (agent), archivo `docs/verificacion-ejecutar-2026-11-29.md` con «Ejecutar funciona.» (18 bytes, sin salto final — por eso el `cat` no salía en su propia línea) en el worktree, main intacto en `3e2a59d`; Revertir borró rama + worktree (lista vacía). Incidencias: el primer toque dio 400 porque corría el build viejo (misma trampa que la sesión 9: comprobar la instancia que corre antes de diagnosticar); la petición de Ejecutar tarda minutos y la isla deja de esperar a los 60 s (timeout por defecto de URLSession) aunque el servidor termina y el poller muestra la tarea aplicada — defecto cosmético pendiente: sesión dedicada con timeout largo para Ejecutar.

## §39 — Timeout largo para Ejecutar (2026-11-29)

**Problema (verificado en vivo 2026-11-29, propuesta `c57ddabb`):** la petición Ejecutar usa el timeout por defecto de URLSession (60 s sin recibir datos) y el run del agente en el servidor tarda minutos. La petición expiraba a los 60 s y la tarjeta mostraba "La API de JESLY no responde" (`ClientError.serverUnreachable`: `send()` convierte CUALQUIER error de URLSession en ese error), aunque el servidor seguía trabajando y terminaba bien — la tarea pasaba a `aplicada` y el poller la mostraba. Solo cosmético, pero confunde: parece que la API se cayó cuando no es así.

**Cambio (1 archivo, 1 función, nada más):** `JeslyAPIClient.proposalAction` construye la petición como `var urlRequest` y, solo cuando la acción es `.execute`, fija `urlRequest.timeoutInterval = 600`. Las demás acciones (approve/reject/discard/apply/revert/verify/publish) quedan con el timeout por defecto de 60 s. No se toca el store (`JeslyProposalStore`), la tarjeta, el poller, ni `send()`. El multipart de `transcribe` NO se tocó (fix `e495700` intacto, verificado por lectura directa: `Content-Type: audio/wav\r\n\r\n` seguido directo de `audioData`).

**Por qué 600 s (10 minutos):** el run de `c57ddabb` tardó minutos (la isla expiró a los 60 s mientras el servidor terminó). 10 minutos cubre un run normal con margen. Si un run lo superara, volvería el mismo error cosmético (y el poller seguiría mostrando el resultado). Alternativa a futuro, no hecha aquí: disparar y sondear en vez de esperar la respuesta.

**Verificación en local (sin compilar):** balance 0 con escáner Swift-aware en `JeslyAPIClient.swift` (llaves 75/75, paréntesis 155/155, corchetes 47/47); grep: UNICO `timeoutInterval` en todo el árbol `JeslyIsland` (línea 219, dentro de `proposalAction`); `send()` sin tocar; multipart intacto por lectura. No se afirma que compila: solo la Mac lo confirma.

**Verificación en vivo (JC, tras pull + build).** Crear una propuesta de prueba SIN parche por curl (igual que en §38, otro archivo de prueba):
```bash
set -a; source .env; set +a
curl -s -X POST http://127.0.0.1:3000/v1/tasks \
  -H "Authorization: Bearer $JESLY_API_KEY" -H "Content-Type: application/json" \
  -d '{"title":"Prueba timeout Ejecutar","kind":"propuesta","agent_id":"mac","proposal":"Crea el archivo docs/verificacion-timeout-ejecutar-2026-11-29.md con una línea que diga que el timeout largo funciona."}'
```
1. En la isla, la tarjeta de permiso muestra la propuesta → tocar **Permitir** (pasa a `planificada`; la tarjeta de sesión muestra **Ejecutar / Descartar**).
2. Tocar **Ejecutar** y vigilar la tarjeta pasado el minuto: **NO** debe salir el error "La API de JESLY no responde" a los 60 s; el spinner/estado de ejecución sigue mientras el agente corre.
3. Cuando termina, la tarjeta muestra la tarea `aplicada` con el diff. Comprobar en terminal: `git branch --list 'jesly-test/*'` muestra `jesly-test/<corto>`; el worktree `~/.cache/jesly/worktrees/<corto>` tiene `docs/verificacion-timeout-ejecutar-2026-11-29.md`; el commit es de `JESLY (agent)`; el checkout principal NO tiene el archivo (main intacto).
4. Tocar **Revertir**: rama y worktree desaparecen (`git branch --list 'jesly-test/*'` vacío).
5. Si sale el error a los 60 s: el build que corre no tiene el fix — comprobar el HEAD con `git log --oneline -1` (misma trampa que las sesiones 9 y 38: la instancia vieja) antes de diagnosticar el código.

**Resultado (verificado por el log de la API, 2026-11-29, propuesta `5944b960`):** TRES ejecuciones. #1 (02:25:12) devolvió **200 en 124,5 s** — la isla esperó más de 60 s sin el error «la API no responde»: **el timeout largo queda VERIFICADO**. #2 (02:25:44, 32 s después, en paralelo con la #1) devolvió **503 en 121,8 s** («git falló sin mensaje»): JC tocó Ejecutar dos veces y el segundo run chocó con el primero (`createTestBranch` borra la rama+worktree del run en curso). #3 (02:34:08) devolvió **200 en 298,9 s** — el timeout de 600 s aguantó un run de ~5 min. Pendiente: confirmar en la tarjeta si la tarea quedó `aplicada` y Revertir. Seguimiento: bloquear el botón Ejecutar mientras trabaja (doble toque) — sin sesión asignada.

## §40 — Fase 7, sesión 10: pills propias = agentes para trabajos específicos, con historial (2026-11-29)

**Decisión de JC (2026-11-29, en el chat):** las 9 pills del catálogo se quedan todas (sin quitar ninguna) y se añade una función para crear pills propias en Ajustes (no en la isla): cada pill propia es un AGENTE para un trabajo específico y GUARDA todo lo que se haga con él. Antes de construirlo, JC preguntó qué es una pill — la respuesta quedó en el chat: cada pastilla de la isla es la puerta a una cosa (JESLY, JESLY Voz, GitHub…) y al tocarla abre su vista.

**Diseño v1 (solo fork, sin tocar el servidor):**

1. **Modelo** `JeslyCustomAgent` (nuevo, en CoucouKit a propósito: `PillCatalog` también vive ahí y los targets de iPhone compilan CoucouKit sin JeslyIsland — el modelo no puede depender de nada de la isla): id UUID (string), name, color (paleta fija de 6 hueso/neutros, sin picker libre), `trabajo` (instrucciones), `mostrar` (la pill aparece), `funciona` (habilitada; apagada = pausada). Claves UserDefaults en el propio modelo: `com.jesly.island.customAgents` (lista), `com.jesly.island.customAgentHistories` (historiales), `com.jesly.island.activeCustomAgent` (agente activo).
2. **Store** `JeslyCustomAgentsStore` (nuevo, `@MainActor`, `shared`): CRUD completo en UserDefaults JSON Codable (mismo patrón que `AlwaysRule`) + historial por agente. Cada cambio llama a `AppState.loadIntegrationTasks()` para que la pill aparezca/desaparezca en la isla. Al borrar un agente se borra su historial guardado. `start()` se llama desde `AppDelegate.setupIsland` (recarga pills + restaura el historial del agente activo si quedó uno al relanzar).
3. **Catálogo fusionado** (`PillCatalog`): `all` NO cambia (la vista previa del iPhone lo usa y no compila el store). El punto de fusión es `allMerged` = `all` + `customAgents` (leídos de UserDefaults, solo con `mostrar` en true, id `custom_<uuid>`, categoría `.agent`, su color): `available` y `definition(for:)` usan el fusionado. Por eso los ids `custom_*` sobreviven al filtro de `loadIntegrationTasks` (que poda los ids guardados contra el catálogo). El máximo de 4 activas se mantiene; las propias cuentan igual (el toggle de Active pills y su guarda `atMax` ya las cubren sin tocar nada). `sessionSubtitle` dice "Agente propio" para las `custom_*`.
4. **Abrir un agente:** tocar su pill (botón ↗ de la tarjeta o `openAgentTarget`) → `AppState.setActiveCustomAgent(id)` + `switchChatProvider(.jesly)`. El envío usa el campo `messages` de `POST /v1/chat` (`[{role:"system",content:<trabajo>},{role:"user",content:<mensaje>}]` — `routes/chat.ts` lo acepta; NO hay campo `system` suelto): `JeslyAPIClient.chat` gana el parámetro opcional `system: String? = nil` y solo con system no vacío cambia el cuerpo a `messages`; sin agente el cuerpo es el `message` de siempre (el chat JESLY normal no cambia). El chat muestra el agente activo con el chip "Agente: `<nombre>`" junto al chip de proveedor (con su color y una X para volver al chat general). Con agente apagado no se llama a la API: el aviso claro "Este agente está apagado. Enciéndelo en Ajustes → JESLY → Mis agentes." (mensaje de asistente, nunca `showError` — mismo patrón que `chatJesly`). La lupa de investigación y el drop siguen el mismo camino que con JESLY (la investigación no usa el `trabajo`: es una pregunta web; solo se guarda el intercambio). El micrófono con agente = ciclo completo de voz (`VoiceTalker` gana `system`, `prepareTalker(provider:system:)`), con la misma guarda de apagado en `jeslyMicTapped` (el talker llama al chat directo y no pasa por `chatJesly`).
5. **"Guardan todo" — historial POR AGENTE, guardado en local:** mientras un agente está activo, los mensajes del chat nativo se guardan bajo su id (UserDefaults JSON, tope de 100 mensajes, los últimos) y se restauran al reabrirlo; cambiar de agente cambia el historial visible. Sin agente activo, el chat general mantiene el historial compartido de hoy (decisión 4 de la Fase 7: historial compartido entre proveedores — eso NO se toca; el eje nuevo es por agente, no por proveedor). El historial general se guarda en memoria mientras un agente está activo (`stashedGeneralHistory`) y vuelve al desactivarlo (el general no se persiste, como hoy). Se guarda al terminar cada intercambio (chat, investigación, voz) y al cambiar de agente. Cmd+K con un agente activo borra TAMBIÉN su historial guardado (si no, al reabrirlo volvería lo borrado). Al borrar un agente se borra su historial. El activo persiste entre relanzamientos (su id en UserDefaults; si el agente ya no existe, se limpia el id).
6. **Ajustes → JESLY → "Mis agentes":** crear (nombre + color de la paleta + trabajo), editar, borrar (con confirmación: se borra la pill y su historial); por agente, dos toggles: "Mostrar" y "Funciona".

**NO tocado:** las 9 pills del catálogo, propuestas/tarjeta de sesión, guarda de hooks, workflows, el servidor, bundle id, entitlements, `project.yml` (la carpeta `Sources` entera ya entra sola: los 3 archivos nuevos no necesitan registro).

**Archivos (3 nuevos + 9 tocados):**
- Nuevos: `NotchBuddy/Sources/CoucouKit/JeslyCustomAgent.swift`, `NotchBuddy/Sources/JeslyIsland/JeslyCustomAgentsStore.swift`, `NotchBuddy/Sources/JeslyIsland/Views/JeslyCustomAgentsViews.swift`.
- Tocados: `NotchBuddy/Sources/CoucouKit/PillCatalog.swift` (fusión), `NotchBuddy/Sources/App/AppState.swift` (agente activo + intercambio de historiales), `NotchBuddy/Sources/JeslyIsland/Api/JeslyAPIClient.swift` (`system:` en `chat`), `NotchBuddy/Sources/App/ClaudeService.swift` (agente en `chatJesly` + guardado), `NotchBuddy/Sources/JeslyIsland/Voice/VoiceTalker.swift` (`system`), `NotchBuddy/Sources/JeslyIsland/JeslyVoiceStore.swift` (`prepareTalker`), `NotchBuddy/Sources/App/IslandViewContent.swift` (abrir agente, chip, micrófono, Cmd+K, tarjeta), `NotchBuddy/Sources/App/SettingsView.swift` (grupo "Mis agentes"), `NotchBuddy/Sources/App/AppDelegate.swift` (arranque del store).

**Verificación en local (sin compilar):** balance 0 con escáner Swift-aware en los 12 archivos (llaves/paréntesis/corchetes); grep: 1 definición de `JeslyCustomAgent` y 1 de `JeslyCustomAgentsStore`; `prepareTalker(` solo lo llama `IslandViewContent` (el hit en `JeslyChatView.swift:427` es el archivo local viejo, borrado del remoto en la sesión 6, fuera del build); `updateClient(` solo `JeslyVoiceStore`; `"messages"` solo en la rama con system de `JeslyAPIClient.chat` (línea 246); `system:` solo se pasa desde `chatJesly` (`agent?.trabajo`) y el talker; 0 `showError` nuevos en los caminos de agente. No se afirma que compila: solo la Mac lo confirma.

**Verificación en vivo (JC, tras pull + build).** 1. Ajustes → JESLY → Mis agentes → **Crear agente**: nombre "Prueba Ventas", color hueso, trabajo "Eres el agente de ventas de JC. Responde siempre empezando por 'VENTAS:'." → Guardar. 2. En Ajustes → Active pills (sección Agents) debe aparecer "Prueba Ventas" — activarla (si ya hay 4 activas, desactivar una primero). 3. En la isla, tocar su pill → se abre el chat nativo con proveedor JESLY y el chip "Agente: Prueba Ventas". Preguntar "hola" → la respuesta debe empezar por "VENTAS:". 4. Cambiar al chat general (X del chip) → el historial de "Prueba Ventas" desaparece y vuelve el general; volver a tocar la pill → el intercambio anterior sigue ahí (historial guardado). 5. Apagar el agente (toggle "Funciona" en Mis agentes) → la tarjeta dice "Pausado"; tocar la pill y enviar → el aviso de apagado, sin llamar a la API. Volver a encenderlo. 6. Borrar el agente en Mis agentes (confirmar) → su pill desaparece de Active pills y su historial se borra (al recrear uno con el mismo nombre, el historial está vacío). 7. Regresión: el chat JESLY sin agente sigue igual (sin chip de agente, cuerpo `message`); el micrófono con JESLY sigue con el ciclo completo; la lupa sigue investigando.

**Resultado parcial en vivo 2026-11-29 (JC, 23:19–23:25 AST):** JC creó el agente «Revisor Infinite Smells» con las instrucciones de revisar la tienda (https://infinite-smells-gmss.vercel.app) y le pidió que la revisara — **funcionó: le entregó un informe de estado con lo roto y lo que funciona**. JC paró ahí el trabajo de JESLY («no vamos a seguir con jesly»). Pendientes sin verificar: historial al reabrir el agente, toggle Pausado, borrado del agente y la regresión del chat general.

## §41 — Fase 7, sesión 11: UNA sola pill JESLY (2026-11-30)

**Decisión de JC (2026-11-30, en el chat):** hoy hay tres pills JESLY — JESLY (propuestas), JESLY Chat y JESLY Voz — y las tres tienen que ser LO MISMO: una sola pill JESLY.

**Diseño (solo fork, sin servidor):**
- La pill única es `jesly_propuestas` (id intacto: los Ajustes guardados, el sondeo del poller y la tarjeta de permiso/sesión no se tocan). `jesly_chat` y `jesly_voz` salen de `PillCatalog.all`. El catálogo pasa de 9 pills a 7 + las propias de la sesión 10. El máximo de 4 activas se mantiene: ahora JESLY ocupa 1 sitio en vez de 3.
- Tocar la pill JESLY abre el chat nativo (`.prompt`) con proveedor JESLY: el `case "jesly_chat"` de `openAgentTarget` (la flecha ↗) pasa a ser `case "jesly_propuestas"`, y el botón "Chat with JESLY" de la tarjeta hace lo mismo. El chat ya es el sitio único: ahí viven el micrófono de voz (sesión 5), la lupa, el drop y el chip "Oye JESLY · <estado>".
- Las propuestas NO se pierden: la tarjeta de permiso/sesión se sigue abriendo SOLA cuando hay propuestas esperando (`JeslyProposalStore.syncIsland`, sin tocar su lógica).
- La voz NO se pierde: el sondeo del demonio (`JeslyVoiceStore`, arranque en `AppDelegate`) y el micrófono del chat quedan intactos. Solo se quita `jesly_voz` como puerta separada.
- `SettingsView.pillRow`: el bloque `if def.category == .ai` se quita entero — ya no hay pills `.ai` en el catálogo (la única puerta de JESLY es `.agent` y no pide clave). Su guarda especial para `jesly_chat` muere con él.
- `statusLabel`: la guarda `task.id == "jesly_chat"` ("Ready · no setup needed") se retargetea a `jesly_propuestas` — sin ella, la tarjeta de la pill única diría "Key not configured".

**Verificado por lectura (no inventado):**
- Los ids viejos guardados se podan solos: `AppState.loadIntegrationTasks` filtra `activeIntegrations` contra `PillCatalog.available` (`activeIntegrations.filter { catalogIds.contains($0) }`). Si JC tenía `jesly_chat` y `jesly_voz` activas, desaparecen y liberan 2 sitios.
- El poller no cambia: corre cuando `jesly_propuestas` está en `activeIntegrations` y su id no se tocó (`JeslyProposalsPoller.pillId`).
- **Contador: la pill JESLY NO tiene badge hoy.** Nadie llama a `setPillBadge` para `jesly_propuestas` (solo GitHub y los hooks lo usan). El conteo vive solo en la cabecera de la tarjeta ("1/N", `JeslyProposalStore.totalCount` → `JeslyProposalCardView:55-56`), que esta sesión no toca. La pill única no pierde ningún contador porque no tenía ninguno.
- **Detalle conocido (preexistente, no se arregla aquí):** el punto de estado de la tarjeta JESLY es rojo (`statusDot` usa `isConfigured`, que devuelve `false` por defecto para `jesly_propuestas`), aunque la etiqueta diga "Ready · no setup needed". Es la misma contradicción que ya tenía `jesly_chat`; queda anotada para decidir después si `isConfigured` gana un caso JESLY.

**Archivos (3 tocados + docs):** `CoucouKit/PillCatalog.swift` (quitan `jesly_voz` y `jesly_chat`; comentario de unificación en `jesly_propuestas`), `App/IslandViewContent.swift` (3 retargeteos: `openAgentTarget`, `statusLabel`, botón "Chat with JESLY"), `App/SettingsView.swift` (fuera el bloque `.ai`). NO tocado: `jesly_propuestas` como id, propuestas/tarjeta de sesión, guarda de hooks, workflows, el servidor, las pills propias (`custom_*` siguen abriendo su agente), bundle id, entitlements, `project.yml`, `JeslyVoiceStore`/`VoiceTalker`.

**Verificación en local (sin compilar):** balance 0 con escáner Swift-aware en los 3 archivos; grep: 0 hits de `jesly_chat` / `jesly_voz` en Swift (los únicos restos son comentarios históricos en FORK-NOTAS y README, fuera del build); 1 definición de la pill JESLY (`jesly_propuestas`); el contador de la tarjeta sigue alimentado desde `totalCount` como hoy. No se afirma que compila: solo la Mac lo confirma.

**Verificación en vivo (JC, tras pull + build).** 1. Ajustes → Active pills: UNA sola fila JESLY (sin "JESLY Chat" ni "JESLY Voz"); si tenía las dos viejas activas, desaparecen y quedan 2 sitios libres. 2. En la isla, tocar la pill JESLY → se abre el chat nativo con proveedor JESLY (chip "JESLY · Automático") y el micrófono con el chip "Oye JESLY" a la vista. 3. Crear una propuesta de prueba por curl → la tarjeta de permiso se abre SOLA (las propuestas no se perdieron). 4. Decir "Oye JESLY" → el chip cambia de estado y el ciclo de voz responde (la voz no se perdió). 5. Regresión: una pill propia (`custom_*`) sigue abriendo su agente con su chip; el chat JESLY sin agente sigue igual; GitHub/Vercel intactos.

## §42 — Fase 7, sesión 12: el principal puede ser CUALQUIER pill (2026-11-30)

**Decisión de JC (2026-11-30, en el chat):** el selector de pill Principal en Ajustes solo muestra 3 (VS Code, Cursor, Codex) y JC quiere poder elegir CUALQUIERA de la lista como principal.

**Causa (verificada por lectura):** la restricción era la categoría `.workspace`, en CUATRO sitios (no tres): (1) el Picker de `SettingsView.swift:621` filtraba `PillCatalog.available.filter { $0.category == .workspace && !$0.comingSoon }`; (2) el `init` de `AppState` (~línea 694) solo restauraba el `mainPill` guardado si era `.workspace`; (3) la validación en `AppState.loadIntegrationTasks` (~línea 824) reseteaba `mainPillId` al default si no era `.workspace`; (4) `AppState.setMainPill` (~línea 853) rechazaba todo lo que no fuera `.workspace`. Las pills `.workspace` son solo 3: VS Code, Cursor, Codex.

**Diseño (solo fork, sin servidor):**
- Picker: lista TODAS las pills disponibles no-comingSoon, de todas las categorías, en el orden del catálogo — JESLY (`jesly_propuestas`, `.agent`), GitHub/Vercel (`.service`) y las pills propias `custom_*` de la sesión 10 (que ya vienen en `PillCatalog.available` vía `allMerged`). El texto del Picker (`settings.main-pill`) no cambia.
- `setMainPill`: acepta cualquier id en `PillCatalog.available` que no sea comingSoon (sin exigir `.workspace`). El resto queda igual (saca el id de `activeIntegrations`, recarga, `setFocus`).
- `loadIntegrationTasks` e `init`: la validación acepta cualquier pill del catálogo no-comingSoon como principal; el fallback `defaultMainPillId` (`integration_claude`) se queda para cuando el id guardado ya no existe.
- NO cambia nada del significado de principal: sigue siendo la pill siempre activa (siempre cargada como tarea, nunca en `activeIntegrations`, y `focusId` cae a ella). La invariante "mainPillId nunca en activeIntegrations" se queda. El máximo de 4 activas se mantiene.

**Verificado por lectura (no inventado):**
- `DemoEngine` usa `mainPillId` solo como id de tarea (`tasks.first(where: { $0.id == s.mainPillId })`, foco por defecto): no asume categoría — un principal `.agent`/`.service`/`custom_*` funciona igual, porque `loadIntegrationTasks` siempre carga la pill principal como tarea.
- `removeTask`: `isProtected = id == mainPillId` (por id, no por categoría) — un principal de cualquier categoría se resetea en vez de borrarse, como hoy.
- `sortTasksByCatalog`: ordena por el orden del catálogo; su caso especial solo mueve las tareas no declaradas detrás de `integration_claude` — orden, no categoría del principal. No se rompe.
- `pillRow` ("Main") y `toggleIntegration` comparan por id (`def.id == state.mainPillId`, `id != mainPillId`) — sin categoría. No se rompen.
- `agentSessionActive` (`IslandViewContent:2313`): el layout de ticker solo aplica a pills `.workspace`/`.agent` con sesión activa — un principal `.service` simplemente no muestra ese layout (correcto: los servicios no tienen sesiones). No se rompe.
- Los demás `.workspace` del árbol (`IntentParser`, `SharedSessions`, sección de Ajustes) no tocan el principal: resolución de voz por categoría, orden y agrupación. Sin tocar.

**Archivos (2 tocados + docs):** `App/SettingsView.swift` (Picker sin filtro `.workspace`), `App/AppState.swift` (init, validación de `loadIntegrationTasks`, `setMainPill` y comentario de `removeTask`). NO tocado: el máximo de 4 activas, la fusión `allMerged`, propuestas/tarjeta de sesión, guarda de hooks, workflows, el servidor, bundle id, entitlements, `project.yml`, `DemoEngine`, `sortTasksByCatalog`.

**Verificación en local (sin compilar):** balance 0 con escáner Swift-aware en los 2 archivos; grep: 0 restos del filtro `.workspace` en el Picker, `setMainPill` y las validaciones de `loadIntegrationTasks` e `init`; el Picker lista las 7 estáticas + las propias. No se afirma que compila: solo la Mac lo confirma.

**Verificación en vivo (JC, tras pull + build).** 1. Ajustes → Active pills → Principal: la lista trae TODAS las pills (VS Code, Cursor, Codex, Gemini CLI, JESLY, Vercel, GitHub y las propias). 2. Elegir JESLY como principal → la pill JESLY queda siempre activa (etiqueta "Main" en su fila, nunca en activeIntegrations) y la isla la muestra como foco. 3. Cerrar y reabrir la app → JESLY sigue siendo el principal (persistió). 4. Elegir otra (p. ej. una propia) y volver a VS Code → cambia sin errores. 5. Regresión: el máximo de 4 activas sigue, las propuestas se abren solas, el chat JESLY y "Oye JESLY" intactos.

## §43 — Fase 8, pill Jesly Code: manos en la Mac con carpetas enlazadas (2026-11-30)

**Decisiones de JC (2026-11-30, en el chat):** (1) darle manos a JESLY para que toque la Mac como Claude Code → pill "Jesly Code"; (2) modo DIRECTO en el principal (sin rama de prueba), no el modo rama; (3) primera prueba en Infinite Smells; (4) CAMBIO DE ALCANCE: la pill NO lleva un repo fijo — JC enlaza CARPETAS desde el chat y cada carpeta se trabaja por separado, sin mezclar temas ni contextos.

**Contrato con el servidor (leído, no inventado):** el modo directo ya existe en `jesly-ia` (sin commitear): `POST /v1/tasks/:id/execute-direct` (Body `{task, provider?, repo?}`; repo = nombre simple o ruta absoluta dentro de `JESLY_ALLOWED_DIRS`; respuesta con la misma forma que `/execute` pero `branch: null`, `commit: null`, `files: [...]`) y `POST /v1/tasks/:id/revert-direct` (solo tareas aplicadas con `result.mode === 'direct'`). `POST /v1/tasks` con `{title, kind: "propuesta", agent_id: "mac", proposal}` crea la tarea en `esperando_aprobacion` (201) SIN disparar ningún run — el run es el execute. `POST /v1/chat` con `tools: true` corre `chatWithTools` (herramientas de LECTURA; la escritura sigue vetada sin tarea aprobada). `JESLY_ALLOWED_DIRS` es comma-separated; JC ya añadió Infinite Smells.

**Diseño (solo fork, sin tocar el servidor):**
- Pill estática `jesly_code` en `PillCatalog.all` (categoría `.agent`, hueso `#E8E0D0`, nombre "Jesly Code"). NO activa por defecto (JC la activa; el máximo de 4 activas intacto). `jesly_code` NO lleva el prefijo `custom_`: el agente integrado vive en `JeslyCustomAgent.jeslyCode` (id `"jesly-code"`, siempre funciona, `trabajo` base fijo) y `JeslyCustomAgentsStore.agent(id:)` lo resuelve — así `activeCustomAgent`, el chip "Agente:", la voz y la restauración lo ven como un agente más, sin tocar la lista persistida (no aparece en Mis agentes, no se edita ni se borra).
- Carpetas enlazadas (`JeslyCodeFolder` + `JeslyCodeFoldersStore`, patrón sesión 10): id UUID, name, path absoluto, createdAt; UserDefaults JSON (`com.jesly.island.codeFolders`); siembra una sola vez de Infinite Smells (`/Users/jordanycastanosgenao/Downloads/infinite-smells`, se lista aunque no exista en disco; el servidor valida). Ajustes → JESLY → GroupBox "Carpetas enlazadas": lista con borrar por fila, campo de ruta + Examinar (NSOpenPanel, solo carpetas) + nombre (por defecto, el último componente) + Añadir. La isla NO valida que la carpeta esté en `JESLY_ALLOWED_DIRS` (no conoce la lista): fuera de la lista, el execute-direct da 400 y la isla muestra ese error tal cual.
- Historial AISLADO por carpeta (patrón sesión 10, `setActiveCustomAgent` con `stashedGeneralHistory`): cada carpeta tiene su historial (tope 100, clave `com.jesly.island.codeFolderHistories`); `AppState.setActiveCodeFolder` guarda el saliente y carga el entrante; `setActiveCustomAgent`/`saveActiveAgentHistory`/`restoreActiveAgentHistory` se ramifican por `jeslyCodeId` (historial por carpeta, no por agente); al salir de Jesly Code vuelve el general. Cmd+K borra el historial guardado de la carpeta activa. El system prompt de cada carpeta nombra SU carpeta (`jeslyCodeSystemPrompt(folderName:folderPath:)`); sin carpeta enlazada, el modelo explica cómo enlazar una en Ajustes → JESLY.
- Chrome del chat: chip "Agente: Jesly Code" (el de la sesión 10, con X) + chip de la carpeta activa (Menu con las enlazadas; solo con Jesly Code activo y carpeta enlazada). La voz usa el mismo system (`prepareTalker` con `activeAgentSystemPrompt`).
- Crear la propuesta: botón "Crear propuesta" en el chat de código (solo con Jesly Code activo + carpeta enlazada + último mensaje del asistente no vacío). Título = primera línea del texto (tope 80, prefijo "Jesly Code: "); propuesta = texto completo (tope 20 000, el máximo del servidor). `JeslyAPIClient.createTask` manda exactamente `{title, kind: "propuesta", agent_id: "mac", proposal}`. Al crearla, el id entra en el set directo con SU carpeta: el execute irá a esa carpeta aunque JC cambie de carpeta después. La tarjeta de permiso se abre sola por el sondeo.
- Ejecutar/Revertir directos: `JeslyDirectTasks` (UserDefaults `com.jesly.island.directTaskIds` + `com.jesly.island.directTaskRepos`, id → ruta). En `JeslyProposalStore.act`, si la acción es `.execute`/`.revert` y el id está en el set → `proposalActionDirect` (endpoint `"<acción>-direct"`, execute con `{task: proposal, repo}` y timeout 600 s; revert sin cuerpo). Si no → la ruta en rama de siempre. Al revertir o descartar, el id sale del set. La tarjeta de sesión muestra "Directo · <carpeta> · sin commitear" junto a la rama (vacía) y el feedback de Ejecutar dice "Ejecutando directo en el principal (sin commitear)."

**Archivos (2 nuevos + 10 tocados + docs):** nuevos `JeslyIsland/JeslyCodeFoldersStore.swift` (modelo + store) y `JeslyIsland/Views/JeslyCodeFoldersViews.swift` (vista de Ajustes); tocados `CoucouKit/JeslyCustomAgent.swift` (agente integrado + system prompt por carpeta), `CoucouKit/PillCatalog.swift` (pill `jesly_code`), `App/AppState.swift` (`activeCodeFolderId`, `setActiveCodeFolder`, `activeCodeFolder`, `activeAgentSystemPrompt`, ramificación en `setActiveCustomAgent`/`saveActiveAgentHistory`, restore en init), `App/AppDelegate.swift` (arranque del store), `App/SettingsView.swift` (GroupBox "Carpetas enlazadas"), `App/IslandViewContent.swift` (caso `jesly_code` en `openAgentTarget`, guarda en `statusLabel`, botón "Chat with Jesly Code", chip de carpeta, botón "Crear propuesta" + `createJeslyCodeProposal`, `prepareTalker` con el system por carpeta, Cmd+K por carpeta), `App/ClaudeService.swift` (`chatJesly` con `system` por carpeta + `tools: true` con Jesly Code), `JeslyIsland/Api/JeslyAPIClient.swift` (`chat(tools:)`, `createTask`, `proposalActionDirect`), `JeslyIsland/JeslyProposalStore.swift` (`JeslyDirectTasks`, ruta directa en `act`), `JeslyIsland/JeslyCustomAgentsStore.swift` (`agent(id:)` resuelve el integrado, `restoreActiveAgentHistory` por carpeta), `JeslyIsland/Views/JeslyProposalCardView.swift` (insignia directa + feedback). NO tocado: máximo de 4 activas, `allMerged`, propuestas en rama, guarda de hooks, workflows, bundle id, entitlements, `project.yml`, el servidor.

**Verificación en local (sin compilar):** balance 0 con escáner Swift-aware en los 13 archivos; grep: 1 definición de la pill `jesly_code` (`PillCatalog:106`); `proposalActionDirect` solo se llama desde `act()` bajo el chequeo del set directo; `createTask` manda exactamente `title`/`kind`/`agent_id`/`proposal`; `infinite-smells` solo aparece en la siembra del store; 1 definición de cada tipo nuevo. No se afirma que compila: solo la Mac lo confirma.

**Verificación en vivo (JC, tras pull + build).** 1. Ajustes → Active pills: la pill "Jesly Code" existe y se puede activar (no activa por defecto). 2. Ajustes → JESLY → Carpetas enlazadas: "Infinite Smells" ya está (siembrada) con su ruta; añadir una segunda carpeta por Examinar y borrarla. 3. Tocar la pill Jesly Code → chat con chip "Agente: Jesly Code" + chip "Infinite Smells"; decirle que revise algo de la tienda → responde con la carpeta en contexto (herramientas de lectura). 4. Botón "Crear propuesta" → la tarjeta de permiso se abre sola; Aprobar → Ejecutar → el cambio queda DIRECTO en el principal de Infinite Smells, sin commitear (verificar con `git status`/`git diff` en `~/Downloads/infinite-smells`); la tarjeta muestra "Directo · Infinite Smells · sin commitear". 5. Revertir → `git status` limpio de esos archivos. 6. Cambiar de carpeta con el chip → el historial cambia (sin mezclar); volver → vuelve su historial. 7. Regresión: el chat JESLY general intacto, una pill propia sigue abriendo su agente, las propuestas en rama (Ejecutar normal) intactas, "Oye JESLY" intacto.

## §44 — Sesión 13: la respuesta en vuelo ya no cae en el agente nuevo (2026-11-30)

**Reporte de JC (2026-11-30, en el chat):** al cambiar de un agente a otro, el chat muestra los mensajes del otro agente, y se acumulan sucesivamente — le pasa en AMBOS sentidos (B muestra lo de A y A muestra lo de B).

**Causa (verificada por lectura):** el cambio de agente en sí estaba bien (`setActiveCustomAgent` guarda el saliente y carga el entrante). La fuga era la respuesta EN VUELO: `sendMessage` dispara un `Task` async (`ClaudeService.chat` → `chatJesly` / investigación / nativo) que al completarse hacía `state.chatHistory.append(...)` + `saveActiveAgentHistory()` SIN comprobar si el agente activo seguía siendo el que preguntó. Con Ollama local la respuesta tarda ~17 s y la voz 46-50 s — tiempo de sobra para cambiar de agente. La respuesta aterrizaba en el chat visible del agente nuevo y se guardaba bajo él; al volver al primero, su respuesta estaba en el otro, y la siguiente vuelta sumaba otra. Los dos casos del reporte son el mismo bug.

**Diseño (solo fork, sin servidor):** captura del contexto al ENVIAR y enrutado al completar.
- `sendMessage` captura `askedAgentId`/`askedFolderId` en el mismo turno que el mensaje del usuario (antes del `Task`) y los pasa a `ClaudeService.chat(...)`, que los hila a todas sus ramas (`chatJesly`, `chatResearch`, `chatThroughSubscription`, `chatOpenAICompatible`, `handleChatResult`). La voz captura igual al parar de grabar (antes del `await` de `stopListeningAndAnswer`). Todo corre en `@MainActor`, así que entre la captura y el primer `await` no se puede colar un cambio de agente.
- Cápsula única en `AppState`: `appendChatReply(_:fromAgent:folder:)` (y su espejo `removeChatReply(id:fromAgent:folder:)` para el marcador de streaming). Todos los puntos async la usan; la lógica no se duplica por sitio. Reglas: mismo agente y misma carpeta (o general en ambos) → visible + guardar, como hoy; otro agente (u otra carpeta en Jesly Code) → su historial GUARDADO (la respuesta aparece al reabrirlo); preguntó el general y ahora hay un agente → `stashedGeneralHistory` (vuelve al salir del agente, sin perderse). El error ("No pude hablar con la API", "No pude investigar", el error de crear propuesta) también es una respuesta: se enruta igual. El error de crear propuesta se enruta con LA carpeta de la propuesta (el `folder` del botón), no con la activa.
- Stores: `appendHistory(_:for:)` en `JeslyCustomAgentsStore` y `appendHistory(_:forFolder:)` en `JeslyCodeFoldersStore` (carga, append, guarda, tope 100; no-op si el agente/carpeta ya no existe), más `removeHistoryMessage(_:for:)` / `(_:forFolder:)` para el marcador de streaming fallido. Para que la final del stream sustituya al marcador guardado (y no duplique parcial + final), el mensaje guardado lleva su `id` (`SavedChatMessage`/`SavedCodeMessage` ganan `var id: String? = nil`; `saveHistory` lo registra y `history(for:)` lo reconstruye). Los historiales guardados antes de esta sesión decodifican igual (id nil → id nuevo al reconstruir).
- Streaming (Ollama/LM Studio, camino nativo): el marcador solo se añade al visible si el contexto no cambió desde el envío; los parciales solo se escriben si el agente/carpeta siguen siendo los que preguntaron; al completar, mismo contexto → el marcador se completa en el visible y queda guardado (el streaming no guardaba nunca: ahora sí); otro → la final sustituye al marcador guardado, por id. En error, el marcador se quita de donde preguntó. La final no-streaming (Google/OpenAI) y `handleChatResult` (Anthropic) se enrutan con el helper; el camino de suscripción (CLI) también (antes quedaba solo en el visible y sin guardar con un agente activo).
- NO cambia cuando no hay cambio de agente (el caso normal queda idéntico: visible + guardar). Sin tocar: `setActiveCustomAgent`, `setActiveCodeFolder`, el catálogo, las pills, `saveActiveAgentHistory` (la usa el helper en el caso mismo), `conversationMessages` (el contexto crudo nativo sigue compartido entre proveedores por diseño de la Fase 7 — límite conocido: con un proveedor nativo y un agente activo por cambio manual de proveedor, el contexto del modelo no es por agente; fuera de esta sesión), `DemoEngine` (demo guionada, sin agentes), los appends síncronos (mensaje del usuario en `sendMessage`, aviso de agente apagado, Cmd+K).

**Archivos (5 tocados + docs):** `App/AppState.swift` (`appendChatReply`, `removeChatReply`), `App/ClaudeService.swift` (parámetros `askedAgent`/`askedFolder` en `chat` y las 5 hojas; enrutado en suscripción, JESLY ok/error, investigación ok/error, stream — marcador, parciales, final y errores —, no-streaming y `handleChatResult`), `App/IslandViewContent.swift` (captura en `sendMessage`, captura + enrutado del intercambio de voz, error de crear propuesta con su carpeta), `JeslyIsland/JeslyCustomAgentsStore.swift` (`id` en `SavedChatMessage`, `savedMessage`, `appendHistory`, `removeHistoryMessage`), `JeslyIsland/JeslyCodeFoldersStore.swift` (lo mismo para carpetas). NO tocado: `setActiveCustomAgent`, `setActiveCodeFolder`, catálogo, pills, `saveActiveAgentHistory`, `conversationMessages`, `DemoEngine`, el servidor.

**Verificación en local (sin compilar):** balance 0 con escáner Swift-aware en los 5 archivos (controles: 2 archivos no tocados también en 0); grep: 1 definición de cada helper (`appendChatReply`, `removeChatReply`, `appendHistory` x2, `removeHistoryMessage` x2); 0 llamadas internas a `chatJesly`/`chatResearch`/`chatThroughSubscription`/`chatOpenAICompatible`/`handleChatResult` sin los parámetros nuevos; único caller de `chat(` es `sendMessage` (con captura); los `chatHistory.append` que quedan en `ClaudeService` son el aviso síncrono de agente apagado y el marcador de streaming (con guarda); en `IslandViewContent` quedan el mensaje del usuario y el aviso síncrono de micrófono apagado. No se afirma que compila: solo la Mac lo confirma.

**Verificación en vivo (JC, tras pull + build).** 1. En el agente A, mandar un mensaje y cambiar al B ANTES de que responda → la respuesta de A NO aparece en B; al volver a A, está ahí. 2. Repetir al revés (B → A). 3. Lo mismo con voz si es simple: hablarle a A, cambiar a B mientras piensa → el intercambio de voz aparece en A al volver, no en B. 4. Con Jesly Code: preguntar en una carpeta, cambiar a otra antes de la respuesta → la respuesta queda en la primera. 5. Regresión: chat normal sin cambiar (texto, investigación, voz) idéntico a hoy; el general sin agente sigue igual; las propuestas se abren solas.

## §45 — Sesión 14: la pill JESLY sale del agente (2026-11-30)

**Reporte de JC (2026-11-30):** dijo «hola» en el chat del agente Revisor Infinite Smells, entró al chat de JESLY y le apareció la misma conversación. No se separaban.

**Causa:** la pill JESLY (`openAgentTarget`, caso `jesly_propuestas`) y el botón «Chat with JESLY» de la tarjeta solo llamaban `switchChatProvider(.jesly)`: cambiaban el proveedor y abrían el chat, pero NO salían del agente activo. El chat que se veía seguía siendo el del agente (mismo `chatHistory`, mismo chip «Agente: ...»). La única salida era la X del chip, que JC no tenía por qué ver. Distinto de la sesión 13 (respuesta en vuelo): aquí no había nada en vuelo, el general nunca se abría.

**Arreglo (2 líneas):** en los dos sitios, `AppState.shared.setActiveCustomAgent(nil)` ANTES de `switchChatProvider(.jesly)`. Eso guarda el historial del agente (o de la carpeta, con Jesly Code) y restaura el general guardado aparte. La pill JESLY es el chat general: entrar a un agente sigue siendo por su pill, salir es por la pill JESLY o por la X. Sin tocar: `setActiveCustomAgent`, el resto de pills, el catálogo, la sesión 13.

**Archivos (1 tocado + docs):** `App/IslandViewContent.swift` (caso `jesly_propuestas` en `openAgentTarget` + botón «Chat with JESLY»).

**Verificación en local (sin compilar):** balance 0 con escáner Swift-aware en el archivo; grep: 3 sitios `setActiveCustomAgent(nil)` (pill JESLY, botón «Chat with JESLY», X del chip preexistente); los caminos de agente (`custom_*`, `jesly_code`) siguen con su `setActiveCustomAgent(id)`. No se afirma que compila: solo la Mac lo confirma.

**Verificación en vivo (JC, tras pull + build).** 1. En el agente, mandar «hola» → tocar la pill JESLY → el chat general NO muestra el «hola» (muestra el historial general). 2. Volver al agente → el «hola» sigue ahí. 3. Lo mismo con el botón «Chat with JESLY» de la tarjeta. 4. Regresión: entrar y salir varias veces no mezcla nada; la sesión 13 (respuesta en vuelo) sigue igual.

**Resultado en vivo 2026-11-30 (JC): VERIFICADO.** «Los chats quedan limpios cuando escribo en el del otro»: el general ya no muestra la conversación del agente y viceversa.

## §46 — Sesión 15: el chat general de JESLY persiste su historial (2026-11-30)

**Reporte de JC (2026-11-30):** al chatear con JESLY o con Jesly Code el chat sale en blanco, pero al chatear con el agente Infinite Smells aparece el historial de un chat viejo.

**Causa (verificada por lectura):** el historial del agente es correcto — los agentes (`com.jesly.island.customAgentHistories`) y las carpetas de Jesly Code (`com.jesly.island.codeFolderHistories`) sí persisten. El chat general no tenía donde guardarse: `chatHistory` nunca se escribía en UserDefaults y `stashedGeneralHistory` es solo memoria. Cada relanzamiento lo vaciaba. El chat de Jesly Code sale en blanco por lo mismo en su primera carpeta (sin historial guardado aún, no es un bug aparte).

**Arreglo:** el general persiste como los agentes, reutilizando `SavedChatMessage` (con su `id`) y `savedMessage(_:)`, con tope de 100 mensajes (los últimos).
- `JeslyCustomAgentsStore`: clave `generalHistoryKey = "com.jesly.island.generalChatHistory"` + `saveGeneralHistory(_:)` + `generalHistory() -> [ChatMessage]` + `clearGeneralHistory()` (Cmd+K sin agente).
- `AppState`: `setActiveCustomAgent` persiste el general al apartarlo y, al volver al general con el stash vacío (relanzamiento con un agente activo), lo carga de lo guardado; `saveActiveAgentHistory` guarda el general cuando no hay agente activo (antes salía sin guardar: ahí se perdía cada intercambio del general); el `init` restaura el general si no hay agente activo (con agente no toca nada: su historial lo restaura `start()` como hoy); `appendChatReply` persiste el general en vuelo (la final sustituye al marcador por id, como `appendHistory` en los agentes — si no, quedarían marcador vacío + final); `removeChatReply` persiste tras quitar el marcador.
- `IslandViewContent` (Cmd+K): sin agente, borra también el general guardado (si no, al relanzar volvería lo borrado).

**Archivos (3 tocados + docs):** `JeslyIsland/JeslyCustomAgentsStore.swift` (clave + 3 funciones), `App/AppState.swift` (5 sitios + comentario de `stashedGeneralHistory`), `App/IslandViewContent.swift` (Cmd+K general). Sin tocar: el swap de agentes, `setActiveCodeFolder`, el catálogo, las pills, `conversationMessages`, ni el historial de agentes/carpetas. No se afirma que compila: solo la Mac lo confirma.

**Verificación en local (sin compilar):** balance 0 con escáner Swift-aware en los 3 archivos; grep: `saveGeneralHistory`/`generalHistory` existen y se llaman en los 4 sitios (stash, `saveActiveAgentHistory`, `init`, en vuelo); ningún otro `chatHistory =` sin cubrir para el general (los que quedan son carpetas, agentes, `DemoEngine` guionada y Cmd+K).

**Verificación en vivo (JC, tras pull + build).** 1. Chatear en el general, relanzar la app → el historial sigue ahí. 2. Entrar al agente y volver al general → el general sigue, el agente sigue con lo suyo. 3. Mandar un mensaje en el general y cambiar al agente ANTES de que responda → al volver al general aparece la respuesta, una sola vez (sin duplicar el marcador). 4. Cmd+K en el general y relanzar → sigue en blanco. 5. Regresión: sesiones 13 y 14 (en vuelo entre agentes, pill JESLY sale del agente) igual que antes.

**Resultado parcial en vivo 2026-11-30 (JC):** punto 2 VERIFICADO («los chats quedan limpios cuando escribo en el del otro»: entrar al agente y volver al general sin mezclar). Pendientes: punto 1 (relanzar), punto 3 (en vuelo al general sin duplicar), punto 4 (Cmd+K).

## §47 — Sesión 16: punto rojo/verde en «Oye JESLY» y menú en el chip del agente (2026-11-30)

**Qué pidió JC (con captura):** en la fila de chips se veía «Oye JESLY / Escucha en pausa» y el chip «Agente: Jesly Code» con X. (1) Borrar el texto de estado de escucha y que el estado se vea solo con el punto de color: rojo cuando NO escucha, verde cuando escucha (ahorra espacio). (2) Que el chip del agente sea un menú como el de proveedores de IA (y como el chip de carpeta): tocarlo lista los agentes para cambiar, y al cambiar sale el chat de ese agente.

**Qué se cambió (solo `App/IslandViewContent.swift`):**
- Chip «Oye JESLY»: fuera el `Text(voice.wakeStatus.displayText)` (el «Escucha en pausa»); el punto pasa a verde `#34C759` cuando `voice.wakeStatus.listening` y rojo `#FF3B30` cuando no (antes hueso `#E8E0D0` / gris `#6B7079`). Se mantienen el texto «Oye JESLY», el punto de 5 y el resto del chip. La propiedad `displayText` NO se tocó (`JeslyModels.swift:258`).
- Chip «Agente: <nombre>»: ahora es un `Menu` como el chip de carpeta: las opciones son los propios del store (`customAgents.agents`) + Jesly Code (`JeslyCustomAgent.jeslyCode`) y cada una llama a `state.setActiveCustomAgent(id)` — el swap de `AppState` guarda el historial del saliente y carga el del entrante, así que al cambiar sale el chat de ese agente. El chip sigue mostrando el agente activo con su punto de color, su nombre y el sufijo « · Pausado» si está apagado. La X sigue volviendo al chat general (`setActiveCustomAgent(nil)`) y va FUERA del `Menu`: un botón dentro de la etiqueta del menú no recibiría el toque. Sin agente activo o con el agente borrado, no hay chip (como hoy). Sin opción «chat general» en el menú: la X ya lo cubre.
- Sin tocar: banner «Falta un permiso» / Accesibilidad, chip de proveedor, chip de carpeta, `setActiveCustomAgent`, stores, `conversationMessages`.

**Verificación en local (sin compilar):** balance 0 con escáner Swift-aware en `IslandViewContent.swift`; grep: 0 `displayText` en `IslandViewContent.swift` (sigue en `JeslyModels.swift:258`); el chip del agente es un `Menu` con `setActiveCustomAgent` en las opciones (propios + Jesly Code) y la X intacta; hex nuevos `#34C759` / `#FF3B30`. No se afirma que compila: solo la Mac lo confirma.

**Verificación en vivo (JC, tras pull + build).** 1. Decir «Oye JESLY» → el punto se pone verde; en pausa → rojo; sin texto de estado en el chip. 2. Tocar el chip del agente → menú con los agentes (propios + Jesly Code) → elegir otro → sale su chat con su historial. 3. La X → vuelve al chat general. 4. Regresión: proveedor, carpeta, propuestas, sesiones 13/14/15 (en vuelo, salida del agente, general persiste).

## §48 — Sesión 17: el punto de «Oye JESLY» nunca se ponía verde (2026-11-30)

Reporte JC: el demonio responde por voz pero el punto del chip se queda rojo. Causa: `WakeStatus.uptimeSeconds` era `Int?` y el demonio/API devuelven segundos con decimales (`282.7`); el `JSONDecoder` estándar rechaza un decimal en un `Int` y cada sondeo (cada 5 s) caía en el `catch` que deja `wakeStatus = .down` — el punto nunca podía ponerse verde, desde antes de la sesión 16 (el texto «Escucha en pausa» tampoco reflejaba el estado real; la verificación del 29-nov era del ciclo de voz, no del punto). Arreglo: `uptimeSeconds: Double?` en `JeslyModels.swift` (una palabra; nada más usa ese campo). Sin tocar: sondeo, chip, demonio, API.

**Verificación en local (sin compilar):** balance 0 con escáner Swift-aware en `JeslyModels.swift`; grep: único uso de `uptimeSeconds` fuera de la definición es el `.down` (nil, sigue válido); el JSON de la API (`listening`, `state`, `engine`, `uptimeSeconds` decimal, `wakeCount` entero, `error`) casa con los tipos de `WakeStatus`. No se afirma que compila: solo la Mac lo confirma.

**Verificación en vivo (JC, tras pull + build).** 1. Con el demonio arriba, el punto se pone verde en ≤5 s sin decir nada. 2. Decir «Oye JESLY» → responde y el punto sigue verde. 3. Parar el demonio (`bash scripts/parar-wake-word.sh`) → el punto vuelve a rojo en ≤5 s. 4. Regresión: sesión 16 (menú de agentes, sin texto de estado).

## §49 — Sesión 18: animaciones de Coucou para la nube de JESLY, todo junto (2026-11-30)

**Qué pidió JC:** agregarle a las nubes las animaciones que tenía Coucou. Eligió «Todo junto en una tanda».

**Qué tenía Coucou y se perdió en la Fase 2, sesión 3** (`BotEngine.swift`): tabla `BotStates` (11 estados con tinte, ojos, insignia, brillo, rebotes, escaneo, respiración, Z, sudor, inclinación), `triggerEmote` (8 emotes con tweens y partículas), `applyDance` (112 BPM), `squash`/`doRoll` (vuelta), `morph` a buzón y partículas (corazón, estrella, chispa, sudor, Z). La nube solo conservaba respiración, parpadeo, ojos que siguen el cursor, saltito de alegría y sonrisa al escuchar.

**Diseño (decisión del encargo, no reabierta):** la nube sigue BLANCA. El estado se muestra con ojos + halo teñido + insignia, nunca tiñendo el cuerpo. Matemática pura en `SmokeCharacter`, dibujo solo en `SmokeCloudView`; los parámetros nuevos de `SmokeCloudView` tienen todos default (ningún llamador se rompe).

**Archivos (5 tocados + 2 nuevos + docs):**
- `JeslyIsland/Character/SmokeCharacter.swift` (+202 l.): tipos nuevos `SmokeEyeShape` / `SmokeMouth` / `SmokeParticleKind` / `SmokeParticleFrame` / `SmokeDanceFrame` / `SmokeMorphFrame` (todos valores `Sendable`) y funciones puras: `breathScale(at:slow:)`, `eyeOpenness(for:blink:)`, `lookOffset(thinking:scanning:at:)`, `bounceHeight`, `shakeOffset`, `spinAngle`, `danceFrame` (112 BPM), `morphFrame`, `squashScale`, `isEmoteActive` (1,8 s), `particleFrame`, `ambientParticle`, `sweatFrame`, `badgeDotOpacity`. Sin `BotState`/`BotEmote` a propósito: así el archivo se prueba solo con `swiftc`.
- `JeslyIsland/Character/SmokeCloudView.swift` (151 → 682 l.): parámetros nuevos con default (`state: BotState = .idle`, `emote: BotEmote? = nil`, `emoteSince: Date? = nil`, `isDancing: Bool = false`, `morph: CGFloat = 0`). Tabla `cloudStyle` estado → ojos/halo/insignia (colores de `BotStates` y del halo que ya usa `BotPlacement`); el emote manda sobre ojos/boca/rubor/inclinación. Dibujo: halo de estado, vuelta + inclinación + aplastar alrededor del centro (la insignia y las partículas no giran), ojos por forma (píldora, ancha, punto, línea, plana, feliz, cerrada, espiral, cansada, guiño por ojo), bocas (sonrisa, grande, "o", abierta, plana), rubor, ranura de buzón al hacer morph, insignia (3 puntos que laten en trabajando, "!" en aprobación) y partículas como paths (corazones, estrellas, chispas, sudor, Z; sin imágenes). `stateSince` interno para la vuelta; `morphSmooth` con animación de 0,25 s.
- `App/BotCanvasView.swift`: la isla pasa `state.effectiveState` (tarea enfocada o `stateOverride` — la fuente viva que ya alimenta el halo de `BotPlacement` y el engine del flotante), `morph: state.fileDragOver ? 1 : 0` y el emote de prueba; tocar la nube expandida cicla guiño → feliz → enamorada → orgullosa → sorprendida → nada (`cycleDemoEmote`). Las minis pasan `task.state` + `isDancing` (ya llegaba y se ignoraba).
- `App/DesktopMochi.swift`: `DesktopBotViewState` gana `lastFinishedAt` / `lastSurprisedAt` (`@Published`); el flotante muestra `isSleeping ? .sleeping : effectiveState` y el emote más reciente (feliz al terminar, sorprendida al saltar una alerta); los dos sinks que ya disparaban `triggerEmote` en el engine ahora también fechan el `viewState`. El engine sigue intacto (sonidos incluidos).
- `App/FlowHubMochis.swift`: `HubLiveMochi` pasa su parámetro `state` (ya existía y se ignoraba).
- Nuevos: `tests/SmokeCharacterTests.swift` (16 grupos de casos, patrón `@main` + `precondition` como `DesktopMochiTests`; valores verificados a mano con Python) + `scripts/test-smoke-character.sh` (compila solo `SmokeCharacter.swift` + el test con `swiftc`).

**Estados (11):** idle solo respira; working puntos que laten + halo azul; thinking mirada arriba + halo violeta; searching ojos que escanean + halo índigo; approval rebote + "!" + halo ámbar; question inclinación 0,17 + halo cian; error sacudida + ojos planos + halo rojo; finished vuelta completa + chispas + ojos felices + sonrisa grande (también dispara el emote feliz 1,8 s); ratelimit ojos cansados + gota de sudor + halo naranja; sleeping ojos cerrados + Z + respiración lenta 5 s; dizzy ojos espiral + doble vuelta + balanceo.

**Emotes (8):** love rubor + 4 corazones; surprised ojos grandes + boca en "o"; proud aplastar + 5 estrellas + inclinación; wink un ojo cerrado + inclinación; yawn estirón + boca abierta + 2 Z; happy rubor + ojos felices; annoyed ojos línea + boca plana; listening inclinación + ojos abiertos + sonrisa (la de hoy). Duran 1,8 s como en `BotEngine`.

**Baile y morph:** rebote/balanceo/giro a 112 BPM con `isDancing` (minis con música sonando; la isla no tiene señal de música y no baila). Morph 0→1: la nube se ensancha, se achata, aparecen el rectángulo redondeado y la ranura; los ojos bajan y se achatan como en `BotEngine.drawEyes`.

**Qué quedó cableado y qué es pendiente explícito:**
- Cableado: isla (estado + morph + emotes de prueba por toque), minis (estado + baile), flotante (estado + dormido + feliz/sorprendida), Flow Hub (estado).
- Pendiente explícito: el morph en la secuencia clásica de subida. `state.fileDragOver` es la señal limpia y la nube hace morph mientras se arrastra un archivo sobre el chat JESLY (ahí la nube sigue visible: el arrastre no cambia de vista en el chat nativo, Fase 7 §26). En la ruta clásica, al entrar el archivo la isla pasa a la vista `.upload` y `UploadCanvasView` toma el control y oculta la nube (`BotPlacement` opacidad 0), así que el morph solo se ve durante el fundido de 0,25 s. Llevar el morph al canvas de subida es trabajo aparte (ese canvas dibuja su propio Mochi, no la nube). La notificación `.botMorphTo` que ya existe (1 al entrar, 0 al salir) sigue sin observadores: nadie la lee desde que la isla dejó de usar `BotEngine`.
- Sin disparador en vivo para `love`/`proud`/`yawn`/`annoyed` fuera del toque de prueba: no hay endpoint ni evento del servidor que los dispare; el toque en la nube expandida los muestra todos salvo `yawn` y `annoyed` (están en la tabla y en el render, sin botón; el ciclo de prueba cubre guiño, feliz, enamorada, orgullosa y sorprendida).

**Verificación en local (sin compilar):** balance 0 con escáner Swift-aware en los 6 archivos Swift (2 de Character, `BotCanvasView`, `DesktopMochi`, `FlowHubMochis`, test); grep: los 4 llamadores de `SmokeCloudView` siguen válidos con los nuevos parámetros con default; los 11 casos de `BotState` y los 8 de `BotEmote` aparecen con sus nombres exactos en la tabla; ningún identificador nuevo colisiona (`drawEye`/`drawBadge`/`drawParticles` son métodos privados de `SmokeCloudView`; `drawEyeShape`/`drawBadge` de `BotEngine`/`UploadCanvasView` son otros nombres/firmas). Los valores de los tests se comprobaron con Python (vuelta, baile, partícula a mitad de vida, sudor, puntos de insignia). El script de tests NO corre en esta VM (no hay toolchain Swift); corre en la Mac con `bash scripts/test-smoke-character.sh`. No se afirma que compila: solo la Mac lo confirma.

**Verificación en vivo (JC, tras pull + build).** Reinstalar con el ciclo de siempre (sesiones 16+17 van en el mismo build, HEAD `8b840671` + esta sesión).
1. Estados en la isla: abrir el chat de JESLY y mandar un mensaje → mientras piensa, halo violeta y mirada arriba; al trabajar, 3 puntos latiendo + halo azul; al terminar, vuelta + chispas + sonrisa grande. Pedir aprobación (una propuesta) → rebote + "!" ámbar. Forzar un error (API apagada al enviar) → sacudida + ojos planos + halo rojo.
2. Emotes: tocar la nube expandida 1 vez → guiño; 2 → feliz con rubor; 3 → enamorada con corazones; 4 → orgullosa con estrellas; 5 → sorprendida con boca en "o"; 6 → vuelve a normal. Cada uno dura 1,8 s.
3. Baile: poner música (Spotify/Música) y abrir una pill con su mini → la mini rebota al ritmo; al pausar, se queda quieta.
4. Morph: arrastrar un archivo sobre el chat de JESLY (sin soltar) → la nube se achata y aparece la ranura de buzón; al sacar el archivo, vuelve. Soltar el archivo → el chat lo toma como adjunto (Plan B, sin cambio).
5. Dormida: dejar la isla quieta sin agente activo → ojos cerrados + Z subiendo + respiración lenta. Flotante: instalarlo en el escritorio, esperar a que un agente termine → sonrisa + chispas; que salte una aprobación → sorprendida (el panel se retrae como hoy).
6. Regresión: sesiones 11–17 (una pill JESLY, principal cualquiera, Jesly Code, en vuelo, general persiste, punto rojo/verde, menú de agentes) igual que antes; CPU en reposo sin cambios (30 fps plegada, 60 abierta, 0 oculta).

## §50 — Sesión 19: aplicar el modelo aprobado de animaciones (2026-12-03)

**Qué pidió JC:** primero modelar en videos cómo se verían las animaciones y luego aplicarlas. El modelo interactivo (variante Propuesta, nube real con la misma matemática) se aprobó: la variante Actual se REEMPLAZA, no hay toggle en la app. JC pidió además que Trabajando, Pensando y Buscando fueran mucho más notorios, y luego que Pregunta y Buscando mejoraran aún más.

**Qué cambió por estado (todo en la Propuesta; `SmokeCharacter` gana las funciones puras, `SmokeCloudView` solo dibuja):**
- General: todo hop (saltito de alegría + rebote) × 1,6; el squash usa factor 1,5 (`squashScale(hopHeight:factor:)` con default 1,0); la inclinación de un estado × 1,5 cuando no es cero (emote: orgullosa −0,14 → −0,21; guiño 0,12 → 0,18; escuchando −0,07 → −0,105).
- Trabajando: rebote rítmico constante (`bounceHeight(at:amplitude: 4.0)`, periodo 0,9 s, sumado al hop antes del × 1,6); el halo respira (`haloPulse`, 0,75 ± 0,25 cada 0,9 s); cada punto de la insignia baja con su propio rebote (`dotBob`, 4 pt, escalonado 0,3 s).
- Pensando: inclinación −0,10 (se reclina); el halo respira lento (`haloPulse`, 0,8 ± 0,2 cada 2,4 s); 3 burbujas de pensamiento blancas que suben en bucle de 2 s (`thoughtDot`, `SmokeThoughtDot`).
- Buscando: la nube entera se balancea (`searchSway`, ±0,20·baseRadius a 2,6 rad/s) y se inclina con el balanceo (`searchTilt`, ±0,12); la mirada salta de lado a lado en vez de deslizarse (`searchLookX`, se queda en cada extremo; `lookOffset` delega en ella al escanear); radar índigo girando a 1,2 rad/s (`radarSweepAngle`, radio 1,55·baseRadius, arco 0,9 rad alfa 0,55 + estela tenue alfa 0,25, extremos redondos).
- Pregunta: ojos anchos cuando no hay emote activo (en `cloudStyle`, la insignia nueva `.question`); inclinación curiosa (`questionTilt`, 0,25 + 0,08·sin(1,5·t), sustituye la fija 0,17); signo "?" flotando sobre la nube (cian, 0,7·baseRadius, negrita, sube y baja ±0,05·baseRadius y late 0,7 + 0,3·sin(2·t)).

**Baile (la nube grande también baila):** `BotCanvasView` pasa `isDancing` a la nube grande con la fuente combinada `state.musicPlaying || SpotifyController.shared.isPlaying || NowPlayingController.shared.isPlaying` (misma fuente que las minis; en APPSTORE, `false`). Las minis suman el Now Playing a su fuente: MusicPill `musicPlaying || nowPlaying.isPlaying`, SpotifyPill `controller.isPlaying || nowPlaying.isPlaying`.

**Baile con YouTube (nuevo `App/NowPlayingController.swift`):** el Now Playing del sistema vía el framework privado MediaRemote, cargado por `dlopen` (sin enlazarlo en el proyecto) con todos los nil-checks: si el framework no carga, si falta un símbolo (`MRMediaRemoteGetNowPlayingInfo`, `MRMediaRemoteRegisterForNowPlayingNotifications`) o si no hay nada sonando, `isPlaying` es `false` y nada cambia — nunca un crash. Publica `isPlaying` (`@Published`, `@MainActor`, singleton, `#if !APPSTORE` como los otros controladores de música). Se entera por `MRMediaRemoteGetNowPlayingInfo` (tasa > 0 = suena; la tasa se extrae como `NSNumber` antes de saltar a @MainActor) + notificación Darwin `kMRMediaRemoteNowPlayingInfoDidChangeNotification` + sondeo cada 5 s por si una app no avisa. No toca `MusicController.trackTitle`: la voz sigue leyendo solo Apple Music. El flotante (`DesktopMochi`) no recibe `isDancing` (fuera de alcance; sus parámetros siguen con default).

**Archivos (6 tocados + 1 nuevo + tests + docs):**
- `JeslyIsland/Character/SmokeCharacter.swift`: `SmokeThoughtDot` + `haloPulse`, `thoughtDot`, `searchSway`, `searchTilt`, `searchLookX`, `questionTilt`, `radarSweepAngle`, `dotBob`; `squashScale` gana `factor` (default 1,0); `lookOffset` al escanear usa `searchLookX`.
- `JeslyIsland/Character/SmokeCloudView.swift`: `SmokeFrame` gana `thoughtDots` + `radarAngle`; insignia `.question`; `cloudStyle` pregunta con ojos anchos + insignia; `makeFrame` con hop × 1,6, bounce de trabajo, tilt × 1,5 / `questionTilt` / −0,10 / `searchTilt`, squash factor 1,5, balanceo en el centro, halo que respira; dibujo de radar y burbujas (`drawRadar`, `drawThoughtDots`), puntos que saltan y "?" en `drawBadge`. `state`/`emote`/`init` siguen internos (fix de build sesión 18).
- `App/NowPlayingController.swift` (nuevo): controlador del Now Playing del sistema (ver arriba).
- `App/BotCanvasView.swift`: la nube grande recibe `isDancing` (fuente combinada, con `#else false` para APPSTORE).
- `App/IslandViewContent.swift`: la mini de Música baila también con el Now Playing.
- `App/SpotifyViews.swift`: la mini de Spotify baila también con el Now Playing.
- `tests/SmokeCharacterTests.swift`: 8 grupos nuevos (`testHaloPulse`, `testThoughtDot`, `testSearch`, `testQuestionTilt`, `testRadar`, `testDotBob`, `testSquashFactor` + un caso de `lookOffset` con la mirada que salta); valores verificados con Python.

**Verificación en local (sin compilar):** balance 0 con escáner Swift-aware en los 7 archivos Swift tocados; grep: los 4 llamadores de `SmokeCloudView` siguen válidos y el de la isla pasa `isDancing` en el orden de la declaración; `public` en `SmokeCloudView` solo expone tipos públicos (`state`/`emote`/`init` internos); ningún identificador nuevo colisiona. El script de tests NO corre en esta VM (no hay toolchain Swift); corre en la Mac con `bash scripts/test-smoke-character.sh`. No se afirma que compila: solo la Mac lo confirma.

**Verificación en vivo (JC, tras pull + build).** Reinstalar con el ciclo de siempre.
1. Estados más notorios: mandar un mensaje → pensando: nube reclinada, burbujas subiendo, halo violeta que respira; trabajando: rebote rítmico, halo azul que respira, 3 puntos que saltan; pedir una búsqueda → nube que se balancea entera, mirada que salta, radar índigo girando; pedir una pregunta → "?" flotando, balanceo curioso, ojos abiertos.
2. Baile en la nube grande: poner música (Apple Music o Spotify) → la nube de la isla baila a 112 BPM; al pausar, se queda quieta. Las minis igual que antes.
3. Baile con YouTube: poner un video en Safari (YouTube) → la nube grande Y las minis bailan; al pausar el video, se quedan quietas. Si no bailan, es que MediaRemote no entrega el estado en esa versión de macOS (el controlador no rompe nada: solo queda en `false`).
4. Tests en la Mac: `bash scripts/test-smoke-character.sh` (debe decir `SmokeCharacter: all cases passed`).
5. Regresión: sesiones 11–18 igual que antes; CPU en reposo sin cambios.

## §51 — Sesión 20: morph de subida + emotes que faltan (2026-12-03)

**Qué pidió JC:** el morph de subida y los emotes que no tenían botón.

**Morph en la subida clásica (cierra el pendiente explícito de §49):** hasta ahora la subida clásica ocultaba la nube (fundido de 0,25 s) y el canvas dibujaba el Mochi viejo (gris). Ahora la nube de JESLY ES el Mochi de la subida: `UploadCanvasView` pone un overlay `SmokeCloudView` en la posición del motor (`f.x`, `f.y + f.hop`, giro `f.tilt`, aplastar `f.sx`/`f.sy`, tamaño `f.d`, `compact: true`, `state: .idle`), con el morph del motor (`f.morph`: 0→1 buzón al entrar, 1→0 bola en la barra, 0→1 buzón al elegir) y sin hit-testing (los botones de elegir van encima). `drawMochi`, `drawEyeShape` y `usBodyPath` se eliminaron del canvas (solo los usaba él); el archivo sigue entrando por `f.mouthRect` (lo calcula el motor, no el dibujo) y la barra, el texto y el elegir no se tocan. La ranura del buzón va sobre la boca del motor: la nube se sube `0,20·d·morph` (boca en −0,404·d, ranura en −0,198·d del centro; verificado con Python: con el shift la ranura queda a −24,68 pt frente a la boca a −25,04 pt con d = 62). El morph del motor no necesita función pura nueva: la expresión va inline con la derivación en el comentario. `BotPlacement` sigue oculto durante la subida (el overlay es la nube visible; no hay dos bots). Los ojos del motor (pill → cup → content) no se mapean: la nube lleva sus ojos de idle (el motor sigue calculando `f.eye`, sin lector).

**`.botMorphTo` por fin tiene observador (hallazgo):** los 6 posts existentes (1 al entrar el arrastre, 0 al salir/soltar/adjuntar) ESPEJAN `state.fileDragOver` en cada sitio — la notificación no lleva información distinta. Aun así se cablea como pide la sesión: `BotCanvasView` gana `morphTo` (`@State`, con `withAnimation` 0,25 s desde el `CGFloat` del `object`) y el morph es `max(fileDragOver ? 1 : 0, morphTo)` (1 si cualquiera lo pide).

**`.triggerEmote` por fin tiene observador en la isla (hallazgo):** nadie leía la notificación — todos los posts (feliz al terminar, sorprendida al alertar, orgullosa al investigar, enamorada al hover/arrastrar, molesto al silenciar…) se perdían. `BotCanvasView` gana `liveEmote`/`liveEmoteSince` (`@State`) por `.onReceive`; se muestra el vivo si llegó hace ≤ 1,8 s (`shownEmote`/`shownEmoteSince`), si no el de prueba. El toque despeja el vivo (una línea en `cycleDemoEmote`: sin ella, un `love` de hover taparía el ciclo hasta 1,8 s después). El ciclo de toque no cambia (mismo orden). Todos los que postean son @MainActor, así que el observador llega en el hilo principal.

**Bostezo y molesto:** `onChange(of: state.effectiveState)` en `BotCanvasView` (solo dispara al cambiar): `.sleeping` → post `.triggerEmote(.yawn)`, `.error` → `.triggerEmote(.annoyed)`. Alcance real: `.error` SÍ llega (p. ej. `ClaudeService.showError` pone `stateOverride = .error`); `.sleeping` NO lo pone nada en la isla hoy (ni `stateOverride` ni `focusTask.state` llegan a `.sleeping`; solo el flotante y el Flow Hub lo usan) — el bostezo queda cableado pero sin disparador vivo hasta que algo lleve a la isla a dormir.

**Enamorada:** disparador elegido: la palabra «gracias» en el mensaje de JC en el chat (`sendMessage`, `IslandViewContent`): por palabras (`components(separatedBy: .letters.inverted)`), no por subcadena — «desgracias» no dispara. Justificación: es un momento humano real (JC agradece y la nube reacciona), no hace falta gesto nuevo; el long-press se descartó (el toque ya cicla los emotes y un gesto oculto no se descubre). El hover de 1,9 s y el arrastre de la nube ya posteaban `love` y reviven con el mismo cable.

**Orgullosa:** NO se tocó. `ClaudeService.swift:1139` (`handleResult`, al mostrar un resultado de investigación: `state.view = .result` + post `.triggerEmote(.proud)`) ya dispara proud en vivo; con el cable de `.triggerEmote` llega a la nube sin más cambios.

**Archivos (3 tocados + docs):**
- `App/BotCanvasView.swift`: `liveEmote`/`liveEmoteSince` + `morphTo` (`@State`), `shownEmote`/`shownEmoteSince`, observadores `.triggerEmote` y `.botMorphTo`, `onChange` de `effectiveState` (yawn/annoyed), morph compuesto, una línea en `cycleDemoEmote` (despeja el vivo).
- `App/IslandViewContent.swift`: «gracias» en `sendMessage` → `.triggerEmote(.love)`.
- `App/UploadCanvasView.swift`: overlay `SmokeCloudView` con el morph del motor; fuera `drawMochi`/`drawEyeShape`/`usBodyPath` (120 + 20 líneas); el resto del canvas intacto (archivo, barra, elegir, `f.mouthRect`).

**Verificación en local (sin compilar):** balance 0 con escáner Swift-aware en los 3 archivos Swift; grep: 0 referencias a `drawMochi`/`drawEyeShape`/`usBodyPath` fuera de comentarios y de otros archivos (`FlowHubRoom`, `GreetingCanvasView`, `BotEngine` tienen los suyos); `SmokeCloudView` llamado con los labels en el orden de la declaración (`size`, `compact`, `state`, `morph`); `.triggerEmote` y `.botMorphTo` con observador solo en `BotCanvasView`; «gracias» solo en `sendMessage`; `BotState` es enum sin asociados (Equatable para `onChange`); todos los que postean `.triggerEmote`/`.botMorphTo` son @MainActor. Sin tests nuevos (no se añadió función pura a `SmokeCharacter`); el shift −0,20·d se verificó con Python. No se afirma que compila: solo la Mac lo confirma.

**Verificación en vivo (JC, tras pull + build).** Reinstalar con el ciclo de siempre.
1. Morph de subida clásica: arrastrar un archivo sobre la isla (ruta clásica, fuera del chat JESLY) → la nube blanca se transforma en buzón siguiendo el cursor; al soltar, el archivo entra por la ranura, la nube se hace bola y viaja por la barra, y vuelve a buzón en «¿Qué quieres hacer?»; al elegir, vuelve el chat con la nube normal.
2. «gracias» en el chat → enamorada (rubor + ojos felices + sonrisa) 1,8 s.
3. Investigación con la lupa → al mostrar resultados, orgullosa (rubor + sonrisa + inclinación).
4. Error → molesto: forzar un error (p. ej. pedir algo con la API caída) → ojos de línea + boca plana 1,8 s.
5. Hover 1,9 s sobre la nube expandida → enamorada (el hover-love revive).
6. Bostezo: NO verificable hoy — nada lleva a la isla a dormir; queda cableado para cuando algo lo haga.
7. Regresión: toque de prueba cicla los 6 emotes; baile con música; estados; arrastre sobre el chat JESLY sigue con morph (marco punteado); la subida clásica ya no muestra el Mochi gris.

## §52 — Sesión 21: Pausado y borrado de agentes (2026-12-03)

**Qué pidió JC:** cerrar los pendientes de la sesión 10 (toggle Pausado, borrado del agente, historial al reabrir, regresión del chat general).

**Auditoría (sin código nuevo): los tres pendientes YA existían y funcionan de punta a punta — no se tocó ningún archivo Swift.**

**Pausado (existe, en vivo):** en Ajustes → JESLY → Mis agentes cada fila tiene los dos interruptores rápidos: «Mostrar» y «Funciona» (`JeslyCustomAgentsViews.swift`, `agentRow`: el toggle escribe `store.update(draft)` → `agents[idx]` → `didSet` guarda en UserDefaults y `loadIntegrationTasks()` refresca; persiste). El editor de crear/editar trae los mismos dos toggles. El chip lo muestra en vivo: `IslandViewContent.swift:1436` observa el store directamente (`@ObservedObject private var customAgents`) y `:1557` dice «Agente: \<nombre\> · Pausado»; la fila de la pill dice «Pausado» (`:2517-2521`). Con el agente apagado, el chat se bloquea con el aviso y sin llamar a la API (`ClaudeService.swift:473`, `chatJesly`), y el micrófono también (`IslandViewContent.swift:1918`, `jeslyMicTapped` — el ciclo de voz no pasa por `chatJesly`, por eso la guarda va ahí). Tocar la pill de un agente pausado abre igual el chat con el chip en «Pausado» (`openAgentTarget`, `:283-284`). Al reanudar, todo vuelve sin tocar nada más.

**Borrado (existe, con confirmación):** la fila tiene «Borrar» → alerta «Borrar agente» («Se borra la pill y su historial guardado. No se puede deshacer.») → `JeslyCustomAgentsStore.remove` (Store): si era el activo, primero `setActiveCustomAgent(nil)` (su historial visible se guarda y luego se borra con él, vuelve al chat general); borra el agente, su historial (`deleteHistory`) y llama `loadIntegrationTasks()`, que sanea `activeIntegrations`, quita la tarea de la pill y, si era la principal, `mainPillId` cae a `defaultMainPillId` (`integration_claude`, `PillCatalog`). El catálogo fusionado lee UserDefaults en vivo (`PillCatalog.customAgents`), así que la pill desaparece de inmediato. Jesly Code NO se puede borrar: no vive en `store.agents` (se resuelve aparte) y nunca aparece en Mis agentes. Si el foco quedaba en la pill borrada, `focusTask` cae a la primera tarea (`AppState.swift:864-865`); no hay force-unwraps de `focusId`/`focusTask` en el árbol.

**Historial al reabrir (existe):** `AppState` init restaura `activeCustomAgentId` (`AppState.swift:800`); `AppDelegate.setupIsland` llama `JeslyCustomAgentsStore.shared.start()` (`AppDelegate.swift:354`); `restoreActiveAgentHistory()` carga `history(for:)` y limpia el id si el agente ya no existe (borrado = sin activo fantasma). El historial se guarda tras cada intercambio (`saveActiveAgentHistory()`: `ClaudeService.swift:478` y `:824`, `IslandViewContent.swift:1923`, `AppState.appendChatReply:247`), tope 100 mensajes. Al reabrir un agente que no era el activo, `setActiveCustomAgent` carga su historial guardado.

**Regresión del chat general:** no se tocó `setActiveCustomAgent`, el swap de historiales ni la persistencia del general (sesiones 13/14/15). Pausar o borrar no toca el general: solo se vuelve a él al desactivar el agente borrado.

**Verificación en local (sin compilar):** balance 0 con escáner Swift-aware en los archivos auditados (sin cambios); greps: 0 force-unwraps de `focusId`/`focusTask`; `store.remove` + alerta existen; `start()` se llama desde `setupIsland`; `funciona` se lee en chip, fila, chat y voz. No se afirma que compila: solo la Mac lo confirma (pero no hay código nuevo que compilar).

**Verificación en vivo (JC).**
1. Pausar: en Mis agentes, apaga «Funciona» del Revisor → el chip dice «· Pausado», su pill dice «Pausado», enviar por texto muestra «Este agente está apagado…» sin responder; el micrófono, lo mismo.
2. Reanudar: enciende «Funciona» → el chip pierde el «· Pausado» y el chat responde.
3. Borrar: crea un agente de prueba, chatea algo, bórralo (tiene que pedir confirmación) → vuelve al chat general, su pill desaparece y al reabrirlo su historial no vuelve.
4. Borrar la principal: pon un agente como pill principal, bórralo → la principal vuelve a VS Code (`integration_claude`).
5. Historial al relanzar: chatea con un agente, cierra la app del todo, reábrela → el agente sigue activo con su historial.
6. Regresión: el chat general queda intacto al pausar o borrar; Jesly Code no aparece en Mis agentes y no se puede borrar.

## §53 — Sesión 22: bloquear el botón Ejecutar mientras trabaja (2026-12-03)

**Qué pidió JC:** que un doble toque a Ejecutar no lance dos runs (tarea `5944b960`, 2026-11-29: ejecución #1 200 en 124,5 s, #2 503 por doble toque — dos runs concurrentes chocan y el segundo borra la rama del primero —, #3 200 en 298,9 s).

**Guarda por tarea en el store:** `JeslyProposalStore` (`@MainActor`) gana `executingTaskIds: Set<String>` (`@Published private(set)`) + `isExecuting(taskId:)`. `act` es el embudo único de todas las acciones (normal y directo pasan por ahí, incluido `proposalActionDirect`), así que la guarda vive ahí y no en la vista: dos tarjetas pueden mostrar la misma tarea y el doble toque puede ganarle a la UI. `act` ahora devuelve `Bool` (`@discardableResult`): si la tarea ya está ejecutándose, cualquier acción sobre ella se ignora (`false`); si es `.execute`, el id se marca antes de la llamada y se quita en `defer` — con éxito, error y timeout (el cliente tiene timeout de 600 s). Solo vive en memoria: al relanzar está vacío, así que nunca deja un botón muerto. La comprobación y la inserción son atómicas: `act` corre en @MainActor y no hay `await` entre ambas. Los llamadores internos (`answerPermission` → approve/reject) no cambian: el `@discardableResult` los cubre, y una tarea en espera nunca está ejecutándose.

**Botón bloqueado en las dos tarjetas:** `JeslyProposalView` y `JeslySessionView` (las dos muestran Ejecutar, cada una con su propio `working` local) hacen lo mismo: la fila de acciones se bloquea con `.disabled(working || store.isExecuting(taskId: task.id))` — todos los botones DE LA MISMA tarea (Aprobar, Descartar, Aplicar, Revertir) mientras su Ejecutar corre, porque actúan sobre la misma tarea y chocarían con el run; otras tareas no se tocan. El botón Ejecutar dice «Ejecutando…» mientras su tarea ejecuta (`buttonTitle`, en ambas vistas). El `run` de ambas vistas hace pre-chequeo (`if store.isExecuting { return }`) antes de tocar `working` ni el feedback, y respeta el `false` del store (`guard await store.act(...) else { return }`). El spinner vive mientras haya algo ejecutándose (`working || !store.executingTaskIds.isEmpty`), así que no se apaga antes si un segundo toque cae en el hueco. La fila de Verificar/Publicar no se toca: solo aparece con la tarea en `aplicada`, y Ejecutar no corre sobre aplicadas. El «Ejecutar» de workflows (`JeslyWorkflowsSkillsViews.swift`, `POST /v1/workflows/:id/run`) es otra acción y otro endpoint: fuera de alcance, no se toca.

**Archivos (3 tocados + docs):**
- `JeslyIsland/JeslyProposalStore.swift`: `executingTaskIds` + `isExecuting(taskId:)`, guarda en `act` + `-> Bool`.
- `JeslyIsland/Views/JeslyProposalCardView.swift`: `buttonTitle`, fila bloqueada, pre-chequeo en `run`, spinner por el store.
- `JeslyIsland/Views/JeslySessionCardView.swift`: lo mismo que en la tarjeta de propuesta.
- Docs: §53 + entrada «Sesión 22» en `FORK-NOTAS.md`.

**Verificación en local (sin compilar):** balance 0 con escáner Swift-aware en los 3 archivos Swift; greps: `act` solo la llaman los dos `run` y `answerPermission` (interno, cubierto por `@discardableResult`); `executingTaskIds`/`isExecuting` solo en los 3 archivos; el Ejecutar de workflows sigue en su store aparte. No se afirma que compila: solo la Mac lo confirma.

**Verificación en vivo (JC, tras pull + build).** Reinstalar con el ciclo de siempre.
1. Doble toque a Ejecutar (planificada sin parche) → un solo run en `logs/api.log` (un solo `POST /v1/tasks/:id/execute`); el segundo toque no hace nada y el feedback no cambia.
2. Durante la ejecución, el botón dice «Ejecutando…» y toda la fila (incluido Descartar) está bloqueada; otra tarea sigue ejecutable (su fila no se bloquea).
3. Si la ejecución falla o agota el tiempo (600 s), el botón se desbloquea solo y se puede reintentar.
4. Ejecutar directo (Jesly Code, en el principal de su carpeta) igual: doble toque → un solo run.
5. Regresión: Aprobar, Descartar, Aplicar y Revertir siguen funcionando con normalidad cuando nada ejecuta; Verificar/Publicar intactos en tareas aplicadas.

## §54 — Sesión 23: bostezo con disparador vivo — la isla se duerme sola (2026-12-03)

**Qué pidió JC:** que el bostezo tenga disparador vivo (la sesión 20 lo cableó al entrar a `.sleeping`, pero nada llevaba a la isla a dormir).

**Diseño:** la isla se duerme tras **5 min sin interacción**. El flotante usa 2 min (`DesktopMochiLogic.sleepTimeout` + ratón a ≥150 pt + sin agente activo); la isla espera más porque es la superficie principal y JC lee en ella. `AppState.noteInteraction()` central: actualiza `lastInteractionAt` y despierta si `stateOverride == .sleeping`. Un `Timer` de 30 s (`startSleepTimer`, desde `init`, `[weak self]` + `MainActor.assumeIsolated` como el sondeo de `IslandWindowController`, tolerancia 5 s, modo `.common`) llama a `checkSleep()`. Condiciones, que leen el estado real y no un flag que se pueda quedar desincronizado: override nil (regla de oro: nunca se pisa un `.error` ni ningún otro override), plegada (`mode != .expanded`), sin voz, sin aprobación ni pregunta pendiente, ninguna tarea en working/thinking/searching, la enfocada no está en error, y 5 min desde la última interacción. Al dormirse, `stateOverride = .sleeping` → el `onChange` de la sesión 20 dispara el bostezo y luego el render de dormida (sesión 18: ojos cerrados + Z + respiración lenta).

**Puntos de interacción:** `didSet` de `mode` (a expandida), `voiceActive` (al activarse), `pendingApproval` y `pendingQuestion` (al aparecer); `sendMessage` (primera línea); `syncPill` en `HookServer` (el embudo vivo de la actividad de tarea por hooks); el poller de propuestas (una pendiente nueva). NO se enganchan el sondeo del ratón ni `lastActivity`: ese campo solo se escribe al expandir y su `resetActivity()` no lo llama nadie. Tampoco se engancharon `addTask`/`updateTask` de `AppState`: no tienen llamadores (el camino vivo de los estados de tarea es `HookServer`, no ellos). El flotante, el Flow Hub y el render de dormida no se tocan; el `onChange` del bostezo (sesión 20) tampoco.

**Archivos (4 tocados + docs):**
- `App/AppState.swift`: constantes `sleepAfterInactivity` (300) / `sleepCheckInterval` (30), `lastInteractionAt`, `sleepTimer`, `noteInteraction()`, `wakeIfSleeping()`, `startSleepTimer()`, `checkSleep()`; `didSet` en `mode`, `voiceActive`, `pendingApproval`, `pendingQuestion`; arranque del temporizador en `init`.
- `App/IslandViewContent.swift`: `noteInteraction()` en la primera línea de `sendMessage`.
- `App/HookServer.swift`: `noteInteraction()` al inicio de `syncPill` (`@MainActor`).
- `JeslyIsland/Api/JeslyProposalsPoller.swift`: propuesta pendiente nueva → `noteInteraction()`.

**Verificación en local (sin compilar):** balance 0 con escáner Swift-aware en los 4 archivos Swift; greps: `noteInteraction` solo en los puntos listados; `syncPill` es `@MainActor` (la llamada directa es válida); `updateTask`/`addTask` sin llamadores; `resetActivity()` sin llamadores; el flotante y el Flow Hub intactos. No se afirma que compila: solo la Mac lo confirma.

**Verificación en vivo (JC, tras pull + build).** Reinstalar con el ciclo de siempre. Dejar la isla plegada 5 min sin tocarla es la prueba larga; para no esperar, el plan cubre cada camino:
1. Dormir: dejar la isla plegada 5 min sin tocarla → bostezo (rubor + boca abierta 1,8 s) y luego dormida (ojos cerrados + Z + respiración lenta).
2. Despertar al abrir: tocar la isla dormida → despierta al instante (nube normal, sin Z).
3. Despertar al escribir: escribirle dormida → despierta y responde.
4. No se duerme trabajando: con una tarea en working/thinking/searching, 5 min después sigue despierta.
5. No se duerme abierta: con la isla expandida, 5 min después sigue despierta.
6. El error manda: con un error encima (override `.error`), la isla no se duerme ni se despierta por inactividad.
7. Regresión: estados, emotes (toque, «gracias», lupa), baile con música.

## §55 — Sesión 24: Mensajeros por API (2026-12-04)

**Qué pidió JC:** una pestaña nueva en la isla, «Mensajeros», al lado de casita / chat / + / terminal. Cada mensajero se crea con un encargo específico y hace pedidos dentro de la web que JC quiera (p. ej. registrar una venta en Infinite Smells). Decisión de JC (2026-12-04): en vez de permisos sueltos o sesiones de login en la isla, cada web habilita SU propia API y el mensajero la llama; LOS PERMISOS VIVEN EN LA API (la web decide qué puede hacer cada clave).

**Diseño:** un mensajero es un perfil guardado: nombre, web (nombre + `apiBase`, la URL completa del endpoint de mensajeros), encargo (instrucciones en palabras de JC) y esquema (texto con las acciones del sitio y sus campos). La clave API va en el llavero (`ApiKeyStore`, cuenta `messenger-api-key-<id>`), nunca en UserDefaults, en código, en docs ni en el chat. La isla no valida el alcance (lo hace la API); solo guarda la clave y la manda como Bearer.

**REGLA DE SEGURIDAD (lección C-01 de la auditoría de Infinite Smells del 2026-12-04, donde una clave maestra en el código permitía borrar todo):** nunca clave maestra ni clave que salte el tenant; cada clave tiene alcance (p. ej. solo registrar ventas en el negocio de JC, nunca borrar, nunca leer otros negocios).

**Run v1:** JC escribe el pedido en palabras en el chat del mensajero → se manda al chat JESLY con system prompt = encargo + esquema + reglas (responder SOLO con `{"accion": "...", "parametros": {...}}` cuando el pedido esté completo; si falta un dato, preguntar en texto normal, sin inventar nada) → JESLY devuelve la acción JSON → la isla hace `POST {apiBase}` con `Authorization: Bearer <clave>` y cuerpo `{accion, parametros}` → muestra el recibo (`{ok: true, recibo}`) o el error (`{ok: false, error}`). Si la web todavía no tiene su API (ninguna la tiene hoy), el run termina con un mensaje claro («esta web todavía no tiene su API de mensajeros») y muestra la acción JSON que habría enviado, para depurar el encargo sin ejecutar nada. Sin clave, mismo mensaje con el paso para pegarla en Ajustes. Mensajero en pausa: el run se bloquea con aviso, sin llamar a JESLY ni a la API. Un run por mensajero a la vez.

**Contrato API v1 (lo que la tienda debe implementar):**
- `POST {apiBase}` (la web elige el path; el piloto propone `/api/mensajeros`), `Content-Type: application/json`, `Authorization: Bearer <clave>`, cuerpo `{"accion": "<nombre>", "parametros": {...}}`.
- Respuesta 200 `{"ok": true, "recibo": {...}}` (el recibo es libre: lo que la acción devuelve) o `{"ok": false, "error": "..."}`. HTTP no-2xx o no-JSON = error que la isla muestra tal cual.
- Cada acción define sus campos y su alcance en el esquema del mensajero; la API es la autoridad: una clave solo hace lo que su alcance permite (una acción fuera de alcance responde `ok: false`). Nunca clave maestra, nunca cross-tenant.
- Piloto — `registrar_venta` (Infinite Smells): campos `cliente` (texto), `productos` (lista de `{nombre, cantidad, precio}`), `total` (número, RD$), `pago` (texto: efectivo, transferencia o tarjeta). Alcance: solo registrar ventas en el negocio de JC. Nunca borrar ni modificar ventas, nunca leer otros negocios.

**La API de Infinite Smells NO se construye en esta sesión:** vive en el repo de la tienda y ese trabajo está en plena remediación de la auditoría (el modelo de permisos se está rehaciendo ahora); la tienda la implementa encima del modelo remediado siguiendo este contrato. La sesión deja la isla lista para llamarla.

**Archivos (3 nuevos + 6 tocados):**
- Nuevos: `JeslyIsland/JeslyMessengersStore.swift` (modelo `JeslyMessenger`, store en UserDefaults + historial de runs por mensajero + run v1 + system prompt + parse de la acción JSON), `JeslyIsland/Api/JeslyMessengerClient.swift` (POST con Bearer + parse de `{ok, recibo}`), `JeslyIsland/Views/JeslyMessengersViews.swift` (pestaña: lista + chat de run; Ajustes: CRUD + editor con clave en SecureField).
- `JeslyIsland/Api/ApiKeyStore.swift`: claves por mensajero (`messengerKey` / `saveMessengerKey` / `deleteMessengerKey`, cuenta `messenger-api-key-<id>`); las funciones de la clave JESLY usan los mismos helpers privados.
- `CoucouKit/IslandTypes.swift`: `IslandView.messengers` + layout (330, como la tarjeta de sesión).
- `App/IslandRootView.swift`: `TabButton` «paperplane.fill» → `.messengers` (siempre visible, junto a casita/chat/+); `.messengers` en `isTall` (vista alta y flexible como el chat).
- `App/IslandViewContent.swift`: `case .messengers` en el despacho.
- `App/AppDelegate.swift`: `JeslyMessengersStore.shared.start()` (siembra el piloto).
- `App/SettingsView.swift`: GroupBox «Mensajeros» tras «Carpetas enlazadas» (`.settingsAnchor("jesly.messengers")`).
- Piloto sembrado una vez: «Ventas Smells» (Infinite Smells, `https://infinite-smells-gmss.vercel.app/api/mensajeros`, encargo y esquema de `registrar_venta`).

**Verificación en local (sin compilar):** balance 0 con escáner Swift-aware en los 9 archivos Swift; greps: claves por mensajero solo por llavero (0 `print` de claves, 0 claves en UserDefaults/docs); `.messengers` en tab, `isTall`, despacho y layout; `ChatRole` con `.user`/`.assistant`; los 3 switches sobre `IslandView` con `default` no se rompen con el caso nuevo. No se afirma que compila: solo la Mac lo confirma.

**Verificación en vivo (JC, tras pull + build).** Reinstalar con el ciclo de siempre.
1. Pestaña: el icono de avión de papel aparece junto a casita/chat/+ y abre la lista con «Ventas Smells» ya sembrado.
2. Clave: en Ajustes → Mensajeros → Ventas Smells, pegar una clave de prueba → «Clave guardada»; la clave no se ve en ningún sitio (ni en el campo, que queda vacío, ni en logs).
3. Run sin API: escribir «registra una venta de 2 perfumes a María por RD$3,500 en efectivo» → JESLY pregunta lo que falte o devuelve la acción; como la tienda aún no tiene su API, el mensaje dice claro que falta la API y muestra el JSON que habría enviado.
4. Pausar/borrar: apagar «Funciona» → el run se bloquea con aviso; borrar pide confirmación y borra mensajero + historial + clave.
5. Historial: runs de Ventas Smells quedan guardados al cambiar de mensajero y al relanzar.
6. End-to-end con la tienda: PENDIENTE de que Infinite Smells construya su API según este contrato (encima del modelo remediado); cuando exista, el mismo run tiene que devolver el recibo real.
7. Regresión: las demás pestañas, el chat general y los agentes no cambian.

## §56 — Sesión 25: Voz integrada de Coucou, adaptada a JESLY (2026-12-04)

**Qué pidió JC:** Coucou ya trae un sistema de voz integrado y bueno — no hacía falta el nuestro. Revisarlo y, si es bueno, solo modificarlo. Decisión JC (2026-12-04): el demonio de wake-word (Vosk, puerto 3004, `arrancar-wake-word.sh`) y el STT/TTS del servidor se jubilan en favor de la voz integrada (`Sources/App/Voice/`, ~7.000 líneas, viva en el fork). Solo se modifica, no se reescribe.

**Lo que Coucou ya traía (sin tocar):** `VoiceEngine` (siempre escuchando, con VAD, backoff, watchdog y baja de música), `WakeSpotter` (reconocedor de Apple, ventana continua, pasa a comando en la misma sesión), `VoiceSpeaker` (voces del sistema o ElevenLabs), `IntentParser`/`VoiceActionRunner` (acciones por voz: música, pills, apps, búsqueda), `VoiceBrain` (modelo local de Apple, macOS 26 + Apple Intelligence), `ClaudeVoiceBrain` (Claude como cerebro), `ParakeetEngine` (dictado de Flow, otra cosa). El demonio NO se apaga en esta sesión: sigue instalado y funcionando; se apaga SOLO cuando la voz nueva esté verificada en vivo.

**Las 6 piezas modificadas:**
1. **Palabra de activación** (`Voice/WakePhrase.swift`): patrones «ok coucou»/«hey coucou» → «oye jesly» con las variantes del detector Vosk («jesse»/«jess»/«jessica»/«jessie»/«jesli»/«yesly», normalizadas a «jesly», largas primero para que «jessica» no sea «jeslyica») + «hey jesly»/«hey jesse». Textos visibles «OK Coucou» → «Oye JESLY» (Ajustes → Voice, muestra de voz, buscador de ajustes).
2. **Español** (`Voice/VoiceSettings.swift`, `VoiceEngine.suitableLocale`, `TurnEndPolicy`): idioma de respuesta «es» (default en el fork; `answerLocale` es-ES), escucha «es» (es-ES/es-MX, con `supportsOnDeviceRecognition`), pickers de Ajustes con Español + recarga del reconocedor al cambiar la escucha (`reloadLanguage`), frases para terminar la conversación en español («eso es todo», «nada más», «gracias», «adiós», «chao»).
3. **El cerebro es JESLY** (`IslandWindowController.handleVoiceCommand`, seam): con proveedor JESLY, la rama de Claude queda cerrada (antes ganaba siempre que hubiera clave de Anthropic); el parser local corre primero (música, pills y apps siguen funcionando); lo desconocido va al chat JESLY (`handleWithJesly`, espejo de `handleWithClaude`: mismo camino que el chat escrito, `JeslyAPIClient.chat(message:system:)`, system corto en español, respuesta hablada). Si JESLY no responde, cae al modelo local de abajo. `ClaudeVoiceBrain`, `VoiceBrain`, `IntentParser` y `VoiceActionRunner` NO se tocan.
4. **Sin markdown en voz alta** (`JeslyVoiceBridge`, `JeslySpeechText.stripMarkdown`): porte Swift de `strip-markdown.ts` del servidor (sin regex); se aplica a cada respuesta de JESLY antes de hablarla y a los prompts de confirmación. La limpieza del servidor NO se toca (sigue sirviendo a la PWA en la nube).
5. **Confirmación «¿Te entendí bien?»** (puente + controlador): porte del flujo del demonio (`cycle.py`) dentro de la app — tras «Oye JESLY», en turno fresco, se habla «Te entendí: {texto}. ¿Es eso?» y se escucha la respuesta con `startListeningDirectly`; sí (sí/si/correcto/exacto/eso es/así es/ajá/vale) → se responde la pregunta con JESLY; no/no claro/silencio → «Dímelo otra vez, por favor» y se graba la pregunta nueva, máx. 2 re-preguntas; al agotarlas, «No te estoy entendiendo bien. Escríbeme en el chat y te ayudo.» y se cierra el turno. En conversación (repregunta de JESLY), sin confirmación: directo al chat. El silencio se intercepta en la rama vacía de `.voiceFinished`.
6. **Punto rojo/verde y micrófono** (`JeslyVoiceBridge`, `IslandViewContent`): el punto ya no lee el sondeo al demonio cada 5 s, sino el motor real (`VoiceEngine`: encendido + no en pausa + reconocedor disponible + sin error de audio, o en comando). El micrófono manual usa la escucha directa del motor en vez del STT del servidor (`VoiceTalker` ya no se usa desde esta vista); el intercambio va también al historial del chat (con el contexto de agente/carpeta capturado al tocar, como en la sesión 13) y un segundo toque interrumpe. `JeslyVoiceStore` (sondeo) y `VoiceTalker` quedan sin uso desde la vista, sin borrarse: el demonio sigue en pie hasta la verificación.

**Archivos (1 nuevo + 9 tocados):**
- Nuevo: `JeslyIsland/Voice/JeslyVoiceBridge.swift` (puente: `JeslySpeechText.stripMarkdown`, máquina de confirmación + clasificador sí/no, `askJesly`, contexto del micrófono, espejo del motor para el punto; las referencias a `VoiceEngine`/`VoiceSpeaker` van bajo `#if !APPSTORE` para no romper la configuración App Store).
- `App/Voice/WakePhrase.swift`: patrones «oye jesly» + normalización de variantes.
- `App/Voice/VoiceSettings.swift`: idioma «es» (default), `answerLocale` es-ES, escucha «es».
- `App/Voice/VoiceEngine.swift`: `suitableLocale` con es-ES/es-MX (+ es-ES en el fallback de auto).
- `App/Voice/TurnEndPolicy.swift`: frases de fin en español.
- `App/IslandWindowController.swift`: intercepción de la confirmación al inicio de `handleVoiceCommand`, puerta de Claude cerrada con JESLY, rama JESLY en lo desconocido, `handleWithJesly` + `speakThenListen` + `handleJeslyConfirmation`/`runJeslyConfirmationStep`, gancho de silencio en `.voiceFinished`, `clearMicTurn` en `closeVoiceTurn`.
- `App/IslandViewContent.swift`: chip con `voiceBridge.engineListening`, micrófono con el puente (fuera `talker`, `jeslyAnswering` y el sondeo `voice`).
- `App/SettingsView.swift`: muestra de voz en español («Hola, soy JESLY…»), título «Oye JESLY», pickers con Español, voz del sistema por `VoiceSettings.answerLocale`, recarga del reconocedor al cambiar la escucha.
- `App/SettingsSearch.swift`: «Oye JESLY» en el índice de ajustes.
- `App/Voice/WakeSpotter.swift`: comentario de cabecera («Oye JESLY»).

**Verificación en local (sin compilar):** balance 0 con escáner Swift-aware en los 10 archivos Swift; greps: todas las llamadas al puente resuelven (`isConfirming`, `beginConfirmation`, `step`, `stepForSilence`, `stripMarkdown`, `askJesly`, `takeMicTapContext`, `clearMicTurn`, `startMicListen`, `stopMicListen`, `engineListening`, `micActive`); 0 referencias restantes a `talker`/`jeslyAnswering`/sondeo en `IslandViewContent`; `appendChatReply` con sus etiquetas (`fromAgent:`/`folder:`) y `ChatMessage(role:content:)` confirmados; `IslandWindowController` es `@MainActor` en clase, así que el puente (también `@MainActor`) se llama sin saltos. No se afirma que compila: solo la Mac lo confirma. Riesgos de build a vigilar: los sinks de Combine sobre `VoiceEngine` (`$isEnabled`, `$isListeningForCommand`, `$recognizerUnavailable`, `$audioError`) y el `Task { @MainActor in }` dentro de ellos; el `switch` de `ConfirmationStep` con dos casos en una rama (`case .confirm(let prompt), .reask(let prompt)`); que `SFSpeechRecognizer` con es-ES tenga `supportsOnDeviceRecognition` en la Mac de JC (si no, `recognizerUnavailable = true` y la voz no arranca — se ve en Ajustes → Voice).

**Verificación en vivo (JC, tras pull + build).** ANTES: en Ajustes → Voice, conceder micrófono + reconocimiento de voz y encender «Enable voice command» (la voz integrada viene apagada por defecto). Para probar independencia, APAGAR el demonio (`bash scripts/parar-wake-word.sh` en `~/Downloads/jesly-ia`) — la voz nueva no debe necesitarlo.
1. Punto: con la voz encendida, el punto «Oye JESLY» está verde; apagándola en Ajustes, rojo.
2. Despertar: decir «Oye JESLY» y una pregunta («¿qué hora es?») → JESLY confirma («Te entendí: … ¿Es eso?»), decir «sí» → responde en español y la hora es correcta.
3. Confirmación «no»: decir «Oye JESLY» + pregunta, responder «no» → «Dímelo otra vez, por favor» → repetir la pregunta → confirma de nuevo → «sí» → responde.
4. Dos «no»: responder «no» dos veces → al segundo «Dímelo otra vez» + «no» → «No te estoy entendiendo bien. Escríbeme en el chat y te ayudo.» y se cierra el turno.
5. Sin «asterisco»: pregunta cuya respuesta tenga negritas o enlaces («¿cómo se llama el papá de Juan Pablo Duarte?») → la dice sin leer marcas.
6. Micrófono manual: tocar el micrófono del chat, hablar, soltar por silencio → responde y el intercambio queda en el historial del chat; tocarlo mientras habla → interrumpe.
7. Acciones por voz: «Oye JESLY, pon música» y «Oye JESLY, abre la pill de GitHub» siguen funcionando como antes (parser local, sin confirmación).
8. Regresión: chat escrito, propuestas, «Oye JESLY» con el demonio vuelto a encender (no debe duplicar respuestas), voz con otro proveedor (Claude) sin cambios.
9. Cuando TODO lo anterior pase: apagar el demonio para siempre (quitarlo de `arrancar-wake-word.sh` / no volver a arrancarlo) y registrarlo aquí.
