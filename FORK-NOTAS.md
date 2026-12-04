# FORK-NOTAS.md — JESLY Island (fork de Coucou), Fase 1

Fecha: 2026-11-27. Estado: **base limpia local, SIN publicar, SIN integrar JESLY todavía.**

Origen: `Louis-CFM/coucou`, clon `--depth 1`, commit `202082ee0204bbc4fb78d8178cea3f0c6fcc34e4`,
versión `0.6.2` (24-nov-2026, `CFBundleVersion 28`). Código MIT; nombre, Mochi, icono,
sonidos y media © Louis Raillé (`LICENSE-ASSETS.md`).

## Medidas reales (depth 1)

| Medida | Valor |
| --- | --- |
| Total en disco (con `.git`) | 60 MB |
| Árbol de trabajo (sin `.git`) | 39 MB |
| `.git` (depth 1, 1 commit) | 21 MB |
| Archivos totales | 1.374 |
| Archivos Swift | 301 (84.646 líneas) |
| — `NotchBuddy/Sources` | 233 archivos (75.415 líneas) |
| — `tests/` + `NotchBuddy/Tests` | 68 archivos (8.018 líneas en `tests/`) |
| Kotlin (Android) | 266 archivos (31.251 líneas) |
| Rust (Windows/Tauri) | 97 archivos |
| `NotchBuddy/` | 15 MB (Resources 6,8 MB; Sources 3,7 MB; PhoneAssets 2,5 MB; Assets 1,3 MB) |
| `docs/` | 8,0 MB (de ellos `docs/media` 7,7 MB, 22 archivos) |
| `design/` | 3,1 MB (40 archivos) |
| `windows/` | 5,9 MB · `android/` 6,3 MB · `relay/` 84 KB · `scripts/` 324 KB |

Alcance del renombre (sin `.git`): `coucou` aparece 10.990 veces en 770 archivos;
`mochi` 3.909 veces en 397 archivos; `fr.louisraille` 105 veces; `NotchBuddy` 326 veces.
No es un buscar-reemplazar: la mayoría son identificadores, claves de localización
(16 idiomas) y nombres de tipos.

## Lo que SE hizo en esta fase

1. Clon `--depth 1` en `~/workspace/coucou-fork/`. No se hizo clon completo
   (1.211 commits): para medir y planear basta el depth 1; el historial completo
   solo agrandaría el `.git`.
2. **Remote `origin` eliminado** (editando `.git/config` directamente, sin correr
   git dentro del repo — ver nota de seguridad abajo). `git push` / `fetch` ya no
   tienen a dónde ir. La sección `[branch "main"]` aún dice `remote = origin`,
   pero ese remoto no existe: es inofensivo y se reescribirá al crear el remoto real.
3. Renombres mínimos y seguros (solo lo visible, nada de identificadores):
   - `README.md`: título `# JESLY Island — fork de Coucou` + banner de fork Fase 1.
   - `NotchBuddy/project.yml` línea 141: `CFBundleDisplayName: Coucou` → `JESLY`
     (solo el target principal; los otros 4 `CFBundleDisplayName` — líneas 234, 320,
     402, 447, targets AppStore/Phone/Widgets/Notification — siguen en Coucou).
4. Nada más. No se borró ningún archivo, no se tocó código Swift, no se compiló.

## Lo que NO se hizo (a propósito)

- No se creó repo remoto ni se pusheó nada a GitHub.
- No se borró Mochi: borrar a ciegas rompería el build (86 archivos Swift en
  `Sources` + `tests` mencionan `mochi`; el personaje está entrelazado con
  `MochiRoom`, `DesktopMochi`, `MochiWardrobe`, estados de ánimo y sonidos).
- No se cambió el bundle id (`fr.louisraille.NotchBuddy`, `project.yml:142,177`,
  `bundleIdPrefix: fr.louisraille`, línea 3). NO es obvio ni seguro: los
  entitlements Cloud (`CoucouCloud.entitlements`, `CoucouAppStoreCloud.entitlements`)
  referencian contenedores CloudKit de Louis Raillé; cambiar el id sin tocarlos
  rompería la compilación Cloud y el acceso a Keychain/iCloud.
- No se renombraron targets (`NotchBuddy`, `CoucouAppStore`, `CoucouPhone`),
  ni archivos (`Coucou.entitlements`, `CoucouKit`, `Coucoudoro*`), ni `PRODUCT_NAME`.
- No se tocó Windows / Linux / Android / `relay/` (fuera de alcance: solo Mac).
- No se intentó compilar en esta VM: no hay toolchain Swift aquí.

## Archivos de Mochi / sonido / icono QUE HAY QUE REEMPLAZAR (no borrar aún)

Según `LICENSE-ASSETS.md`: nombre "Coucou"/"Mochi", el personaje, el icono de la app
y de la barra de menú, los sonidos y las imágenes/GIF/videos de `docs/media/` y `design/`.

| Qué | Dónde | Tamaño / nº |
| --- | --- | --- |
| Sonidos (28 WAV + `greeting.wav` = 29) | `NotchBuddy/Resources/sounds/` | 3,8 MB |
| Icono app + icono barra de menú | `NotchBuddy/Assets.xcassets/AppIcon.appiconset/`, `MenuBarIcon.imageset/` | 1,3 MB (Assets total) |
| Iconos iPhone (variantes de color) | `NotchBuddy/PhoneAssets.xcassets/` | 2,5 MB |
| Habitación de Mochi | `NotchBuddy/Assets.xcassets/Room/MochiRoom*.imageset` | — |
| Media demo / Botan | `docs/media/` (22 archivos), `design/` (40 archivos) | 7,7 MB + 3,1 MB |
| Copias en Android/Windows | `android/app/src/main/res/`, `windows/` (p. ej. `windows/mochi.html`, `windows/src/mochi/`) | — |
| Código del personaje | `Sources/CoucouKit/Mochi*.swift` (5), `Sources/App/DesktopMochi*.swift`, `MochiRoom.swift`, `FlowHubMochis.swift`, `Sources/Phone/Mochi*.swift`, `Sources/Widgets/MochiLiveActivity.swift` | 43 rutas con `mochi` en el nombre |
| Tests del personaje | `tests/DesktopMochiTests.swift`, `MochiRoomTests.swift`, `MochiWardrobeTests.swift`, `scripts/test-desktop-mochi.sh`, `scripts/test-mochi-room.sh` | — |

Reemplazo previsto: la nube de puntos blanca de JESLY (portar
`Sources/JeslyIsland/Character/` — `SmokeCharacter.swift` + `SmokeCloudView.swift` —
desde `jeslyagent/Jesly-agent-ai`, `apps/island/`). Sonidos: JESLY no tiene sonidos
propios; decisión pendiente: silencio por defecto o sonidos nuevos.

## Renombres pendientes (con ubicación exacta)

- `project.yml`: `bundleIdPrefix: fr.louisraille` (l. 3) → `com.jesly`;
  `CFBundleIdentifier: fr.louisraille.NotchBuddy` (l. 142) y
  `PRODUCT_BUNDLE_IDENTIFIER` (l. 177) → `com.jesly.island`;
  `PRODUCT_NAME: Coucou` (l. 178) → `JeslyIsland`; `CFBundleName` (l. 140);
  los 4 `CFBundleDisplayName` restantes (ll. 234, 320, 402, 447);
  nombre del proyecto/target `NotchBuddy` (l. 1, 65, 117) — solo junto con
  el renombre de los archivos `.entitlements` (`Resources/Coucou*.entitlements`,
  8 archivos) y de la carpeta `Sources/CoucouKit` si se decide.
- `HookServer.swift`: `supportDir` `NotchBuddy` → `JeslyIsland`,
  socket `nb.sock` → `jesly.sock`, hook `nb-hook` → `jesly-hook`,
  ruta `~/.claude/coucou/` → `~/.claude/jesly/` (solo si se mantiene el
  soporte a Claude Code; ver plan).
- `Localizable.xcstrings`: todas las cadenas con "Coucou" / "Mochi" /
  "OK Coucou" (16 idiomas) → "JESLY" / "Oye JESLY".
- `Casks/coucou.rb` (Homebrew), `linux/arch/coucou.desktop`,
  `docs/` (`index.html`, `privacy.html`, `terms.html`, `legal.html`).

## Nota de seguridad (check de ejecución)

La salida del `git clone` disparó un check de riesgo de ejecución en este entorno.
Por eso en esta fase NO se corrió ningún comando git dentro del repo (ni `status`,
`log`, `diff`, `fetch`, `remote`), NO se ejecutó ningún script de `scripts/`,
NO se compiló nada y NO se copió ningún archivo del fork a otro repo, a `~`,
a config ni al PATH. Solo se leyó texto plano (lectura de archivos, `find`/`du`/
`grep`/`wc` de medición) y se editaron 3 archivos de texto (`README.md`,
`project.yml`, `.git/config`). Si JC autoriza seguir, el trabajo Swift se hace
en su Mac, no aquí.

## Para probar la base en la Mac de JC (sin repo remoto todavía)

```bash
git clone --depth 1 https://github.com/Louis-CFM/coucou.git ~/Downloads/jesly-island
cd ~/Downloads/jesly-island
# Quitar el remoto para no pushear por accidente al repo de Louis:
git remote remove origin
brew install xcodegen
cd NotchBuddy && xcodegen && open NotchBuddy.xcodeproj
# En Xcode: Product > Run (Cmd+R). Requisitos: macOS 15+, Xcode 16+.
```

Eso compila Coucou original (con Mochi). La base local de esta VM (`~/workspace/coucou-fork/`)
tiene solo los 2 renombres de arriba; para llevarla a la Mac hace falta primero
crear el repo remoto (pregunta pendiente: cuenta `jeslyagent` o `NEXORA16-admin` —
ver plan) o pasar la carpeta por otro medio que JC autorice.

---

## FASE 2, SESIÓN 1 — 2026-11-27 (sin pushear, sin compilar)

**Repo remoto ya existe:** JC lo creó en la web, `jeslyagent/jesly-island`, y la
Fase 1 se pusheó y se verificó (commit `62ced5b2`). Esta sesión trabaja sobre
la base local; NADA de esta sesión está pusheado todavía.

### Auditoría Mochi (medido de nuevo, sin `.git`)

- `mochi`: **3.939 ocurrencias en 400 archivos** (Fase 1 decía 3.909/397; la
  diferencia es este mismo archivo `FORK-NOTAS.md`).
- `coucou`: **11.007 ocurrencias**.
- Por carpeta: `android` 178 archivos, `windows` 89, `NotchBuddy` 86,
  `docs` 12, `tests` 6, `scripts` 6, `design` 5, `.github` 4, `linux` 3,
  `relay` 2. En `NotchBuddy/Sources`: 698 ocurrencias en 80 archivos Swift.
- Archivos con `mochi` en el nombre: 43. `Localizable.xcstrings`: 314 `mochi`
  + 1.484 `coucou`. `whats-new.json`: 152 `mochi`. `PillCatalog.swift`: 0
  menciones a Mochi. Ningún test referencia la cadena `"Coucou"`.

### Cambios de esta sesión

1. `NotchBuddy/project.yml`: `CFBundleName` del target principal `Coucou` →
   `JESLY` (l. 140) y `CFBundleDisplayName` de los 5 targets → `JESLY`
   (ll. 141, 234, 320, 402, 447). Bundle id, `PRODUCT_NAME` y entitlements SIN tocar.
2. Cadenas visibles (Mac, target principal): `AppDelegate.swift` 5×
   `accessibilityDescription`, `FlowHub.swift` título + cabecera,
   `SettingsView.swift` cabecera, `WeeklyRecapView.swift` imagen para compartir:
   `"Coucou"` → `"JESLY"`.
3. Personaje portado, byte a byte, sin adaptar el código:
   `NotchBuddy/Sources/JeslyIsland/Character/SmokeCharacter.swift` (74 l.) y
   `SmokeCloudView.swift` (140 l.), desde `jeslyagent/Jesly-agent-ai`
   `apps/island/Sources/JeslyIsland/Character/` HEAD `3e2a59d`. El target los
   compila solo (grupo `Sources` en `project.yml`). **No están conectados:**
   ninguna vista los usa todavía. Detalle y mapa de reemplazo en
   `NotchBuddy/Sources/JeslyIsland/README-FASE2.md`.
4. `PRODUCT_NAME` NO se cambió: `scripts/cloud-test-build.sh`,
   `scripts/dev-install.sh` y `scripts/release.sh` hardcodean `Coucou.app`;
   va junto con esos 3 scripts en la sesión 2.
5. `Localizable.xcstrings` NO se tocó: hay que cambiar solo valores, nunca
   claves, y la frase `"OK Coucou"` va junto con `WakePhrase.swift`.
6. Bundle id, entitlements, `HookServer` (socket/hook/protocolo),
   `project.pbxproj`, zona CloudKit `"Coucou"`, `CHANGELOG.md`: NO tocados,
   clasificados peligrosos sin compilar (ver README-FASE2 §4).

### Para la sesión 2

Ver `NotchBuddy/Sources/JeslyIsland/README-FASE2.md` §5: build de la sesión 1
en la Mac, conectar `SmokeCloudView` en isla / flotante / Flow Hub, borrar
`MochiOutfitDrawing.swift` (1.464 l.) y `MochiWardrobe.swift`, xcstrings en
inglés, `PRODUCT_NAME` + 3 scripts, verificación en vivo.

---

## FASE 2, SESIÓN 2 — 2026-11-27 (local, SIN pushear, SIN compilar)

Sesión 1 verificada en vivo antes de empezar esta: BUILD SUCCEEDED 12:28 AST,
app Running Coucou, abre desde Aplicaciones y queda abierta sin Xcode
(commit remoto `55708958`).

### 1. Nube conectada en UN solo sitio: `HubLiveMochi`

- `NotchBuddy/Sources/App/FlowHubMochis.swift:215`: el cuerpo de
  `HubLiveMochi` pasa de `HubMochiScene` (mini Mochi vía `BotEngine`) a
  `SmokeCloudView(size: size)`. API intacta (`color`, `size`, `state`,
  `outfit`) para no tocar llamadores; `color` y `outfit` se ignoran (nube
  blanca, sin ropa). Heredan la nube: `FlowHub.swift:277` (cabecera, 28 pt),
  `HubEmptyState` (54 pt), `FlowHubNotes.swift:207` (54 pt, outfit
  `.roundGlasses` ignorado). `BotState` no tiene caso `.listening`, así que
  la sonrisa de escucha no se usa aquí todavía.
- Verificación sin compilar: balance de llaves/paréntesis/corchetes 0 en
  `FlowHubMochis.swift`; `project.yml` YAML válido (5 targets).

### 2. NO se borraron `MochiOutfitDrawing.swift` ni `MochiWardrobe.swift`

El grep exhaustivo demostró que NO se cumple la condición de borrado del
encargo. `Outfit`: 95 referencias en 7 archivos (`AppState`,
`BotEngine.setOutfit` + `drawOutfitBehind/Front`, `BotCanvasView`,
`DesktopMochi`, `FlowHubMochis`, `IslandViewContent` con el selector de
guardarropa, más `tests/MochiWardrobeTests.swift` y
`scripts/test-wardrobe.sh`). `drawOutfit*Static`: 6 llamadores. Borrarlos
sin reescribir todo eso rompe el build con certeza. Queda para la sesión 3
con build en la Mac (ver README-FASE2 §5.2).

### 3. `Localizable.xcstrings`: 100 valores en inglés → JESLY

Script `/tmp/fase2s2-xcstrings.py` (edición línea a línea, solo valores `en`).
Diff exacto 100 líneas. Claves intactas (1.149), otros 15 idiomas intactos,
JSON válido. Quedan 14 hits en inglés, todos intencionados: 3 `Coucoudoro`
(nombre de función), `whatsnew.botan` (historia), rutas reales
(`~/.claude/coucou/nb-hook`, `Application Support/Coucou`, 4 rutas de
plugins), y la frase de activación `« OK Coucou »` (intacta, con
`WakePhrase.swift`). Feo conocido: `voice.setting-web` dice "Claude as
JESLY's brain" — se corrige en Fase 4 con la voz por API.

### 4. `PRODUCT_NAME` + 3 scripts: APLAZADO a la sesión 3

`cloud-test-build.sh`, `dev-install.sh` y `release.sh` dependen de la
identidad de firmado y del contenedor iCloud de Louis Raillé
(`PROFILE_NAME="Coucou Developer ID"`, `iCloud.fr.louisraille.Coucou`,
`pgrep -x Coucou`), que no cambian en esta fase. Renombrar el producto sin
su identidad de firmado es el cambio con más riesgo de romper el build en
la nube. Va junto con la decisión de bundle id, con build en la Mac.

### 5. Qué queda de Mochi y por qué

- Isla animada: `BotCanvasView` / `MiniBotCanvasView` (`IslandRootView`,
  `IslandWindowController:1648`, `CornerIsland`) siguen con `BotEngine`.
- Flotante: `DesktopMochi.swift` sigue con `BotEngine` + outfits.
- Escenas Flow Hub: `HubMochiScene` / `HubHero` (tropa que camina) siguen
  con `BotEngine.draw`; `MochiRoom`, `MochiStill` (Phone/Widgets),
  `MochiMood`, sonidos 29 WAV, `whats-new.json`: intactos.
- `AndroidLinkProtocol.swift:140`: nombre de instancia por defecto
  `"Coucou"` si el Mac no tiene nombre (sesión 3).

---

## FASE 2, SESIÓN 3 — 2026-11-27 (local, SIN pushear, SIN compilar)

Sesión 2 verificada corriendo en la Mac de JC antes de empezar (13:20 AST,
pull Fast-forward a `5cc5fd0`, menú y ventana dicen JESLY, nube en Flow Hub).

### 1. Isla del notch → nube

- `NotchBuddy/Sources/App/BotCanvasView.swift`: `BotCanvasView` y
  `MiniBotCanvasView` ya no dibujan con `BotEngine`: `GeometryReader` +
  `SmokeCloudView(size: min(ancho, alto))`, `listening: state.voiceActive`
  en la principal. API intacta para no tocar llamadores (`IslandRootView`,
  `IslandWindowController:1648`, `CornerIsland`, `CoucoudoroViews`,
  `FlowPill`, `SpotifyViews`, `IslandViewContent`). `paused` → `Color.clear`.
- Se pierde sin equivalente en la nube: estados de ánimo, baile con música,
  morph de subida, emotes (slap/greet/blink/gulp). Los minis animan ahora a
  60 fps en vez de 30 (vigilar CPU en vivo).
- `BotEngine` sigue en el árbol pero ya no dibuja la isla.

### 2. Flotante → nube

- `NotchBuddy/Sources/App/DesktopMochi.swift`: `DesktopBotView` =
  `SmokeCloudView(size: 120, listening: appState.voiceActive)` + hover 1.07.
  `engine` se mantiene como parámetro; el controlador sigue creándolo para
  emotes/sonidos, que ya no se ven ni se oyen. Doble clic sigue volviendo a
  casa. `viewState.paused` ya no pausa el dibujo.
- Claves `UserDefaults` `desktopMochiX/Y` + `mochiOnDesktop` NO renombradas
  (dato persistido: renombrar huérfana la posición guardada).

### 3. Guardarropa: selector quitado, archivos NO borrados

- `BotEngine.setOutfit` → no-op (`outfit = .none`, `outfitPresence = 0`).
- `AppState`: quitados `mochiOutfitSelection`, `wardrobePreviewOutfit`,
  `resolvedOutfit`, `_seasonalCache` y la línea de init. Grep después: 0 refs.
- `IslandViewContent.swift`: `WardrobeView` → aviso ("JESLY no tiene ropa:
  la nube es la nube." + Volver). Borrados `OutfitPillView` y
  `drawOutfitIcon`. Ruta `.wardrobe`, atajo ⌃⌥G y handlers siguen y muestran
  el aviso.
- ❌ **NO se borraron `MochiOutfitDrawing.swift`, `MochiWardrobe.swift`,
  `tests/MochiWardrobeTests.swift` ni `scripts/test-wardrobe.sh`**: la
  condición (grep 0) NO se cumple. `Outfit` sigue en `FlowHubMochis.swift`
  (escenas `HubHero` con `.bow`, `.roundGlasses`, `.crown`, etc.) y en
  `BotEngine` (8 refs internas). Para borrarlos (sesión 4): reemplazar o
  quitar `HubHero`/`HubMochiScene` y destripar `BotEngine`.

### 4. AndroidLinkProtocol

- Nombre de instancia por defecto `"Coucou"` → `"JESLY"`.

### 5. PRODUCT_NAME + bundle id: NO tocados

Decisión pendiente de JC documentada en `README-FASE2.md` §8: firmado
Developer ID, contenedores CloudKit nuevos o iCloud apagado, y nombre final
del `.app`. Sin esas respuestas no se toca nada.

### 6. Qué queda de Mochi

- Escenas `HubMochiScene`/`HubHero` (Flow Hub), `MochiRoom`/`FlowHubRoom`,
  `MochiStill` (Phone/Widgets), `BotEngine` en el árbol, 29 WAV,
  `whats-new.json`: intactos, quedan para la sesión 4.

### 7. Archivos cambiados (6)

`BotCanvasView.swift`, `DesktopMochi.swift`, `BotEngine.swift`
(`setOutfit` no-op), `IslandViewContent.swift`, `AppState.swift`,
`AndroidLink/AndroidLinkProtocol.swift`. Balance 0 en los 6; grep de lo
quitado = 0. **Sin compilar: solo la Mac lo confirma.**

## FASE 2, SESIÓN 4 — nube cortada en el notch + CPU (2026-11-27, local, SIN pushear, SIN compilar)

Bug de JC en vivo: nube cortada en el notch plegado hasta abrir la isla,
y ~45 % de CPU en reposo.

### 1. Geometría medida (no adivinada)

Isla plegada 344×32 pt (`notchHeight` 32 fallback, `notchWidth` 184).
`BotPlacement`: canvas 33,3 × 73,3 (40 de overhang) en (40, −4);
máscara de 32 pt. Mochi compensaba con `cy = H/2 + overhang/2` → y=16.
La nube de la sesión 3 iba centrada → centro en y≈−4, solo se veía de
0 a ~7 pt (el tercio de abajo). Al abrir (160 pt) no hay corte.

### 2. Arreglo

- `SmokeCloudView.swift`: parámetro `compact` — 30 fps plegada, 60
  abierta (intervalo `0.9/fps`, como `MochiFrameClock`).
- `BotCanvasView.swift`: nube alineada ABAJO del frame (misma
  compensación que BotEngine: centro en y=16, nube 2,4–26,8 dentro de
  la tira de 32); `compact` según `mode != .expanded`; minis a 30 fps;
  oculta en notch no anima (`Color.clear`, salvo esquina y arrastre).
- Sin tocar `SmokeCharacter`, bundle id, entitlements, `HookServer`,
  `project.yml` ni la isla actual.

### 3. FPS por estado

Abierta 60, plegada 30, oculta en notch 0, baldosa en esquina 30,
minis 30, flotante/Flow Hub 60.

### 4. Archivos cambiados (2)

`SmokeCloudView.swift`, `BotCanvasView.swift` (+ docs). Balance 0 en
los 2; llamadores viejos (`DesktopMochi`, `FlowHubMochis`) intactos por
el valor por defecto. **Sin compilar: solo la Mac lo confirma.**

## FASE 2, SESIÓN 5 — Flow Hub sin Mochis + outfit borrado (2026-11-27, local, SIN pushear, SIN compilar)

Sesión 4 verificada en vivo antes de empezar (13:38 AST: tras BUILD FAILED
por proyecto Xcode viejo y limpiar con Shift+Cmd+K, la nube se ve completa
en el notch cerrado).

### 1. Flow Hub sin Mochis

- `FlowHubMochis.swift` (531 → 338 l.): borrados `HubMochiSpec`,
  `HubMochiTroupe` (+ `Walker`) y `HubMochiScene` (tropa que caminaba con
  `BotEngine.draw`, emotes y `poke`). `HubHero` queda como banda de color +
  título + subtítulo + acción, con su fondo de partículas (que ya parecían
  nube de puntos); el `Spacer(minLength: 290/350)` que reservaba sitio a la
  tropa pasa a `Spacer()`. API intacta: los 3 llamadores no se tocaron.
- `HubHeroTheme`: solo color por página (mismos colores, sin `cast`).
- `HubLiveMochi`: sin parámetro `outfit`; `FlowHubNotes.swift:207` deja de
  pasar `outfit: .roundGlasses`.

### 2. BotEngine destripado del outfit

Borrados `outfit`, `outfitPresence`, `outfitTarget`, `setOutfit` (no-op
desde sesión 3), `drawOutfitBehind`, `drawOutfitFront` (ya eran código
muerto: `draw()` nunca los llamaba), `outfitFollowsRoll`, los casos
`"outfitPresence"` de `setProperty`/`getProperty`, y el impulso
centrífugo (`centrifugal` + `rollVel` + `prevRoll`). `pumpkinColors` →
`false`; ojos con `+ roll` directo (sin `rigidRoll`).

### 3. Hallazgo: MochiOutfitDrawing.swift NO era solo ropa

El archivo guardaba también la geometría de cabeza/ojos que
`BotEngine.drawEyes` necesita (`MochiH`, `EyeFrame`, `mEyeFrames`).
Borrarlo a ciegas habría roto los ojos de Mochi. La geometría se extrajo
verbatim a `NotchBuddy/Sources/CoucouKit/MochiHeadGeometry.swift`
(verificado por `diff` contra las líneas 1–77 del original; fuera solo
`kEXP` y `kACC_PITCH`, que solo usaban los helpers 3D del outfit).

### 4. Archivos borrados (6 + 2 de tooling)

`MochiOutfitDrawing.swift`, `MochiWardrobe.swift` (tipo `Outfit`),
`tests/MochiWardrobeTests.swift`, `scripts/test-wardrobe.sh`,
`scripts/RenderOutfits.swift`, `scripts/render-outfits.sh` (render de
planchas de outfits, fuera de CI). Además `.github/workflows/build.yml`
pierde el paso `Wardrobe tests` (único sitio de CI que corría ese script;
YAML validado).

### 5. Condición de borrado: CUMPLIDA en el ámbito Mac

Grep `Outfit`/`setOutfit`/`drawOutfit` en `NotchBuddy/Sources` + `tests/`
+ `scripts/` + `.github/`: **0 en código** (solo 2 comentarios de
documento). Balance 0 en los 5 Swift tocados. **Sin compilar: solo la
Mac lo confirma.**

Fuera del grep (a propósito, no tocado): ropa de Android (Kotlin) y
Windows (TS), `CHANGELOG.md:441` (historia), valores muertos de nombres
de ropa en `Localizable.xcstrings`, y `project.pbxproj` (trackeado,
generado por XcodeGen) que todavía referencia los 6 borrados hasta que
JC corra `xcodegen` en su Mac — imprescindible en la verificación, junto
con Shift+Cmd+K (lección de la sesión 4).

### 6. Qué queda de Mochi

`MochiRoom`/`FlowHubRoom`, `MochiStill`, `MochiMood`, `BotEngine`
(sigue dibujando a Mochi en habitación, pills y resumen semanal), 29 WAV,
`whats-new.json`: intactos por decisión del encargo. `WardrobeView`
sigue como aviso y la ruta `.wardrobe` sigue existiendo. `PRODUCT_NAME`
+ bundle id + firmado: NO tocados (ver README-FASE2 §8).

---

## FASE 3, SESIÓN 1 — cliente API + pill `jesly_propuestas` (2026-11-27, local, SIN pushear, SIN compilar)

Fase 2 verificada completa en la Mac de JC antes de empezar (sesiones 1–5
corriendo; última 14:09 AST, Running Coucou, 0 errores, Flow Hub sin Mochis).

### 1. Cliente portado (origen: isla actual, HEAD `3e2a59db`)

`jeslyagent/Jesly-agent-ai`, `apps/island/Sources/JeslyIsland/Api/`
(el `3e2a59d` corto no resuelve como ref en el conector; SHA completo
`3e2a59db612ac5c623d79ea601bcfe8768ce18fd`).

- `NotchBuddy/Sources/JeslyIsland/Api/JeslyAPIClient.swift` (nuevo, 169 l.):
  transporte + errores + **solo propuestas**. Endpoints exactos como en la
  isla (grep contra el origen): `GET /v1/tasks?status=esperando_aprobacion&kind=propuesta`,
  `GET /v1/tasks?status=planificada&kind=propuesta`,
  `GET /v1/tasks?status=aplicada&kind=propuesta`,
  `POST /v1/tasks/:id/<acción>` (`approve`/`reject`/`discard`/`apply`/`revert`/`execute`).
  La decisión vale para el `task id` exacto, sin hook (documentado en el archivo).
  Chat, workflows, habilidades y voz NO se portan en esta sesión (Fases 4–5).
- `NotchBuddy/Sources/JeslyIsland/Api/JeslyModels.swift` (nuevo, 197 l.):
  `JeslyTask` (+ `availableActions`), `ProposalAction`, `ChatResponse`,
  `ChatAttachment`, `JeslyWorkflow`, `JeslySkill`, `WakeStatus`. Los 4 últimos
  sin uso hasta Fases 4–5; son datos puros.
- `NotchBuddy/Sources/JeslyIsland/Api/ApiKeyStore.swift` (nuevo, 77 l.):
  copia verbatim. Llavero servicio `com.jesly.island`, cuenta `jesly-api-key`;
  fallback `JESLY_API_KEY`; sin clave la API local acepta igual. Clave nunca
  hardcodeada ni en logs. Nota: el servicio de llavero es solo un nombre de
  clave y no depende del bundle id del build (hoy `fr.louisraille.NotchBuddy`),
  así que la clave guardada por la isla actual se lee igual desde el fork.
- `NotchBuddy/Sources/JeslyIsland/Api/JeslyProposalsPoller.swift` (nuevo, 82 l.):
  sondeo cada 5 s de `pendingProposals()`; publica `proposals`,
  `apiReachable`, `lastError`. Solo sondea con la pill activa
  (`activeIntegrations` contiene `jesly_propuestas`) y respetando
  `DemoEngine.isPollerPaused`. Cliente nuevo por sondeo (relee la clave
  del llavero cada vez). Con la API apagada: `apiReachable = false`,
  `lastError` con el motivo, lista anterior conservada — la pill muestra
  0 propuestas, sin error que rompa nada.

### 2. `ChatProvider` NO se porta (colisión de nombres, deliberado)

Coucou ya tiene `enum ChatProvider` (`IslandTypes.swift:115`). El struct
de la isla con ese nombre se porta en la Fase 4 como `JeslyChatProvider`.
Ningún método de esta sesión lo usa. Verificado por grep.

### 3. Pill registrada

- `PillCatalog.swift`: `jesly_propuestas`, nombre `JESLY`, color `#E8E0D0`
  (hueso, halo de la nube), categoría `.agent`, subtítulo `"Agent"`
  (clave existente; no hay `"Proposals"` en `xcstrings`), `source: .agent`
  (metadato; los datos vienen del sondeo, no de un hook).
- `AppDelegate.swift` (`setupIsland`, tras `GithubPoller`):
  `JeslyProposalsPoller.shared.start()`.
- La pill aparece en Ajustes → Active pills (categoría Agents). OJO: solo
  caben 4 activas y por defecto ya hay 4 (Resend, n8n, Vercel, GitHub):
  para activar `jesly_propuestas` hay que desactivar una. Sin tarjeta
  (sesión 2) la pill no pone ninguna `AgentTask` en la isla.
- NO tocados: `ApprovalQueue`, `AskQuestion`, `ChatProvider`, voz, ojos,
  workflows, bundle id, entitlements, `HookServer`, `project.yml`,
  `project.pbxproj`.

### 4. Verificación sin compilar (hecha)

Balance 0 en los 6 archivos; endpoints idénticos a la isla; sin colisión
de nombres; `project.yml` sin tocar (el grupo `Sources` ya incluye
`Sources/JeslyIsland/Api/`). **Sin compilar: solo la Mac lo confirma.**

### 5. Para la sesión 2

Tarjeta Propuesta/Permiso (UI de `ApprovalQueue` + `AskQuestion.swift`,
backend `proposalAction(taskId:)`); entrada de la clave en Ajustes
(`ApiKeyStore.save`); acciones por estado según `availableActions`
(+ "Siempre" como regla revocable). Riesgos: API apagada = pill vacía
(por diseño); si la Fase 6 cambia el grupo de acceso del llavero,
revisar `ApiKeyStore`.

## FASE 3, SESIÓN 2 — tarjeta Propuesta/Permiso + clave en Ajustes + "Siempre" (2026-11-27, local, SIN pushear, SIN compilar)

### 1. Archivos nuevos (2)

- `NotchBuddy/Sources/JeslyIsland/JeslyProposalStore.swift`: `AlwaysRule`
  (verbatim de la isla actual, misma clave UserDefaults) +
  `JeslyProposalStore` (singleton @MainActor): `current` (primera
  propuesta: esperando → planificada → aplicada), `act` /
  `answerPermission` por `proposalAction(taskId:)` con el task id
  exacto, `applyAlwaysRules` (auto-aprobación por endpoint real +
  `autoApprovedLog`), `syncIsland()` (abre/cierra la tarjeta).
- `NotchBuddy/Sources/JeslyIsland/Views/JeslyProposalCardView.swift`:
  `JeslyProposalView`, mismo cromo que `ApprovalView` (fondo ámbar,
  `AgentWho` JESLY hueso, "1/N", botones píldora en verbatim). El
  task id se captura al dibujar; el clic se ignora si la tarjeta ya
  pasó a la siguiente.

### 2. Botones por estado

- esperando → Permitir / Denegar / Siempre (crea la regla y aprueba esta).
- planificada con parche → Aplicar / Descartar; sin parche → Ejecutar / Descartar.
- aplicada → Revertir. Primaria = primera no destructiva.

### 3. Cableado

- `IslandTypes.swift`: caso nuevo `IslandView.jeslyProposal` (sin
  switch exhaustivo que romper; `IslandRootView` itera `allCases`).
- `IslandViewContent.swift`: dispatch a `JeslyProposalView()`.
- `AppDelegate.setupIsland`: `JeslyProposalStore.shared.start()`.
- `JeslyProposalsPoller`: ahora trae las tres listas a la vez; con la
  API apagada no hay tarjeta nueva ni errores (0 propuestas).
- `SettingsView`: fila JESLY (tras Agents) con clave API (SecureField
  + Guardar/Borrar al llavero `com.jesly.island`, `refreshNow()` sin
  reiniciar) y reglas "Siempre" con Revocar + últimas 5 auto-aprobadas.

### 4. Verificación sin compilar (hecha)

Balance 0 en los 7 archivos (scanner con interpolación); cada acción
pasa por `proposalAction(taskId: task.id)`; sin hook en el camino de
JESLY; sin colisión de nombres; `project.yml` sin tocar. **Sin
compilar: solo la Mac lo confirma.**

### 5. Para la sesión 3

Tarjeta de sesión en vivo (pasos + diff real, sin inventar pasos de
terminal); verificación/publicación en la tarjeta (Fase 4);
pill `jesly_chat` + `JeslyChatProvider` (Fase 4). Riesgos: la tarjeta
no roba otras vistas (aparece al volver al home o en el siguiente
sondeo); sin badge en la pill; con la API apagada tras actuar, los
ids decididos se guardan hasta el primer sondeo bueno.

## FASE 3, SESIÓN 3 — tarjeta de sesión en vivo JESLY (2026-11-27, local, SIN pushear, SIN compilar)

### 1. Hallazgo: sin endpoint nuevo

La isla actual (`IslandHomeView.swift`, HEAD `3e2a59db`) deriva la
sesión en vivo de las tres listas ya sondeadas
(`GET /v1/tasks?status=...&kind=propuesta`); NO usa
`GET /v1/tasks/:id`. Pasos = tareas (aplicadas hechas, planificadas
+ en espera en curso); diff = `patch` de la primera tarea con
parche, contado de verdad. Nada inventado, ningún paso de terminal
fabricado.

### 2. Archivos nuevos/cambiados

- Nuevo: `Views/JeslySessionCardView.swift` (`JeslySessionView` +
  porte verbatim de `PatchStats` y de los pasos/hora de la isla;
  cromo Coucou: `CardBackground(wash: nil)`, botones píldora
  verbatim, padding 116).
- `IslandTypes.swift`: caso `IslandView.jeslySession`.
- `IslandViewContent.swift`: dispatch a `JeslySessionView()`.
- `JeslyProposalStore.swift`: `syncIsland` elige por estado —
  esperando → `.jeslyProposal` (sesión 2 intacta);
  planificada/aplicada → `.jeslySession`, que lleva los mismos
  botones de esa tarea (Aplicar/Ejecutar/Descartar/Revertir).
  La rama planificada/aplicada de `JeslyProposalView` ya no se
  alcanza por `syncIsland`; sus botones viven en la sesión.

### 3. Qué muestra y de dónde sale

Cabecera "Sesión en vivo" + rama ("rama X" / "Sin sesión activa" /
"API local sin responder") + diff real (archivo +N −M, sin contar
cabeceras `+++`/`---`); pasos máx. 4 (✓ aplicadas, spinner en
curso, HH:mm de `updatedAt`); sin tareas: "Nada en curso…".
Con la API apagada: nada nuevo, sin errores.

### 4. Verificación sin compilar (hecha)

Balance 0 en los 4 archivos (scanner con interpolación); sin
endpoint nuevo ni datos hardcodeados (grep); sin hook en el camino
de JESLY (solo comentarios y `.hookExpand`, como la sesión 2); sin
colisión de nombres; `project.yml` sin tocar. **Sin compilar: solo
la Mac lo confirma.**

### 5. Para la Fase 4

Verificación/publicación en la tarjeta (`POST /v1/tasks/:id/verify`,
`/publish`); pill `jesly_chat` + `JeslyChatProvider`; voz "Oye
JESLY"; ojos. Riesgos: la tarjeta no roba otras vistas; pasos
derivados de las listas (una tarea recién decidida puede verse un
instante en curso); sin badge en la pill.

## FASE 4, SESIÓN 1 — Verificar/Publicar + chat (proveedor y pill)

### 1. Archivos nuevos/cambiados

- `JeslyIsland/Api/JeslyAPIClient.swift`: `chat()` (porte verbatim
  de la isla) + `verify(taskId:)` y `publish(taskId:)` nuevos.
- `JeslyIsland/Api/JeslyModels.swift`: `JeslyChatProvider` (porte
  verbatim del struct de la isla, renombrado) +
  `JeslyVerificationReport` / `JeslyVerificationCheck` /
  `JeslyPublishRecord`.
- `JeslyIsland/JeslyProposalStore.swift`: `verify(task:)` y
  `publish(task:)` + `lastVerification` / `lastPublish`.
- `JeslyIsland/Views/JeslySessionCardView.swift`: botones Verificar
  y Publicar solo si la tarea está en `aplicada`, con feedback del
  resumen.
- `CoucouKit/PillCatalog.swift`: pill `jesly_chat` (`.ai`, hueso).
- `App/SettingsView.swift`: guarda en el hint — JESLY no pide clave
  (sin ella pediría la de OpenAI).
- Docs: `README-FASE2.md` §14.

### 2. Verificación/publicación: evidencia

- NO los usa el cliente de la isla, pero SÍ existen en el servidor
  del mismo repo, HEAD `3e2a59db`: `apps/api/src/routes/tasks.ts:779`
  (`verify`) y `:868` (`publish`); plan v2 §8/§9. Solo `aplicada`
  (409 si no). `verify` exige `checks` no vacío (400 si falta): se
  mandan los defaults locales del servidor (health 3000 + 3003).
  `publish` sin cuerpo usa los defaults del servidor (detecta
  `cloud/`). Veredicto con fallos = 200, no excepción. Nunca se
  fusiona a main.

### 3. El chat en esta sesión

- Transporte + proveedor + pill: `JeslyAPIClient.chat`,
  `JeslyChatProvider.all` (5 proveedores), pill `jesly_chat` en
  Ajustes → Active pills → "AI for the chat". Sin modelo fijo: el
  router elige. Sin API no hay chat y no hay errores. La vista de
  chat con selector e historial es la sesión 2.

### 4. Verificación sin compilar (hecha)

Balance 0 en los 6 archivos (scanner con interpolación anidada);
`verify`/`publish` con task id exacto (grep); un solo enum
`ChatProvider` + un solo struct `JeslyChatProvider` (grep); pill en
el catálogo (grep); sin hook en el camino de JESLY (solo
comentarios). `project.yml` sin tocar. **Sin compilar: solo la Mac
lo confirma.**

### 5. Para la Fase 4, sesión 2

Vista de chat JESLY (selector de proveedor, historial, modelo
real); voz "Oye JESLY" y ojos después. Riesgos: `verify` con checks
locales no dice nada de lo desplegado si la tarea toca `cloud/` —
ahí el botón correcto es Publicar; la pill `jesly_chat` aún no abre
vista; sin badge en la pill.

## FASE 4, SESIÓN 2 — Vista de chat JESLY (2026-11-27, local, SIN pushear, SIN compilar)

### 1. Qué se hizo

- `JeslyChatView` nueva (`Views/JeslyChatView.swift`): selector de
  proveedor (chip que cicla: Automático → Ollama → FreeLLMAPI →
  Groq → Gemini → OpenRouter), historial, entrada y envío por
  `JeslyAPIClient.chat`. Cromo de `PromptView` de Coucou. Debajo de
  cada respuesta de JESLY, el modelo REAL (`ChatResponse.model` +
  proveedor), nunca inventado.
- `JeslyChatStore` nuevo (singleton `@MainActor`): historial en el
  store, no en la vista; proveedor elegido persistido en
  UserDefaults (`com.jesly.island.chatProvider`); sin API, el envío
  falla con el mensaje claro de la isla actual.
- Apertura por las dos vías de Coucou: botón "Chat with JESLY" en
  la tarjeta de la pill (sin puerta de `isConfigured`: no pide
  clave) y la flecha ↗ (`openAgentTarget`). Caso nuevo
  `IslandView.jeslyChat` + dispatch.
- La tarjeta de la pill ya no dice "Key not configured":
  `statusLabel` devuelve "Ready · no setup needed" para
  `jesly_chat` (antes caía ahí porque `isConfigured` es false por
  defecto y `ChatProvider(pillID:)` es nil).

### 2. Qué pasa con la API apagada

Nada roto: la vista lo dice claro antes del primer envío
(127.0.0.1:3000 + cómo arrancar la API) y si el envío falla la
respuesta es el mensaje de la isla actual. Sin errores en la
interfaz.

### 3. Qué NO se hizo

Sin ojos (soltar archivos) ni micrófono/voz; sin workflows ni
habilidades; sin tocar bundle id, entitlements, `HookServer`,
`PillCatalog` ni `project.pbxproj`. Tarjetas de permiso y sesión
intactas: `syncIsland` no roba la vista de chat.

### 4. Verificación sin compilar (hecha)

Balance 0 en los 5 archivos (escáner por líneas; falso +1 inicial
por interpolación anidada, comparado contra el HEAD); el chat usa
`JeslyChatProvider`, ningún uso del `ChatProvider` de Coucou en el
camino de JESLY (grep); sin respuestas hardcodeadas (grep).
`project.yml` sin tocar. **Sin compilar: solo la Mac lo
confirma.** Sospechosos: `JeslyChatView` o el switch nuevo en
`IslandViewContent`.

### 5. Para la Fase 4, sesión 3

Voz "Oye JESLY" (mapa E) y ojos (mapa C: soltar archivo →
`POST /v1/chat` con attachments). Riesgos: el historial no
persiste entre arranques; sin badge en la pill.

## FASE 4, SESIÓN 3 — Voz "Oye JESLY" + ojos (2026-11-27, local, SIN pushear, SIN compilar)

### 1. El endpoint de wake SÍ existe (con evidencia)

`GET /v1/voice/wake/status` en el servidor, HEAD `3e2a59db`:
`apps/api/src/routes/voice.ts:57` → `getWakeStatus`
(`apps/api/src/voice/wake.ts`). Demonio Vosk aparte
(`services/wake-word/daemon.py`) en `127.0.0.1:3004/status`,
timeout 2 s. Respuesta: `{listening, state, engine, uptimeSeconds,
wakeCount, error}`; caído = listening false con 200, nunca 500.
El demonio hace el ciclo STT → chat → TTS del lado del servidor
(`services/wake-word/cycle.py`) cuando oye "Oye JESLY": la app NO
graba cuando el demonio oye la frase, solo sondea el estado cada
5 s y lo muestra.

### 2. Archivos nuevos/cambiados

- NUEVO `JeslyIsland/Voice/VoiceTalker.swift`: porte verbatim de
  la isla (grabar 16 kHz mono → transcribe → chat → synthesize,
  recortado a 1800 → reproducir WAV). `interrupt()` corta voz y
  grabación. Audio solo en memoria. Sin sonidos de Mochi.
- NUEVO `JeslyIsland/JeslyVoiceStore.swift`: sondea `wakeStatus`
  cada 5 s (`.down` por defecto), dueño del talker. Arranque en
  `AppDelegate.setupIsland`.
- `Api/JeslyAPIClient.swift`: `wakeStatus()`, `transcribe()`,
  `synthesize()` (verbatim de la isla).
- `CoucouKit/PillCatalog.swift`: pill `jesly_voz` (`.agent`,
  hueso). Los ojos NO tienen pill: son la zona de soltar del chat.
- `JeslyIsland/JeslyChatStore.swift`: `send(_:attachments:)`,
  `visionBadge` ("Vio: proveedor / modelo"),
  `appendVoiceExchange` (historial de voz sin modelo).
- `JeslyIsland/Views/JeslyChatView.swift`: indicador del demonio,
  micrófono (grabar / ■ interrumpir / spinner), zona de soltar
  con borde punteado + fila de adjuntos, `.onDrop([.image,
  .movie])`. Límites: imágenes 10 MB, videos 50 MB, máx. 4
  adjuntos y 1 video; formato `attachments: [{kind, mediaType,
  data(base64)}]`, exacto de la isla.
- Permiso de micrófono: ya existe en `project.yml` (3 targets).
  Sin permisos nuevos.

### 3. Verificación sin compilar (hecha)

Balance 0 en los archivos nuevos/tocados (escáner Swift-aware);
la voz usa el endpoint real de la isla (grep) y los adjuntos el
formato real de `POST /v1/chat` (grep). `project.yml` sin tocar.
**Sin compilar: solo la Mac lo confirma.** Sospechosos:
`VoiceTalker` (AVFoundation) o `JeslyChatView` (UTType, drop).

### 4. Para la Fase 5

Workflows, habilidades y recordatorios (mapas B y F); decidir qué
pills de Coucou quedan. Riesgos: el demonio no lo arranca la app;
el intercambio de voz queda sin modelo en el historial.

## FASE 5, SESIÓN 1 — Workflows, habilidades y recordatorios

### 1. Qué se hizo

- `JeslyIsland/Api/JeslyAPIClient.swift`: `sendVoid` + workflows (`workflows`,
  `runWorkflow`, `setWorkflowEnabled`, `deleteWorkflow`), habilidades (`skills`,
  `testSkill`, `approveSkill`, `rejectSkill`, `uninstallSkill`) y recordatorios
  (`reminders`, `createReminder`, `silenceReminder`, `deleteReminder`).
- `JeslyIsland/Api/JeslyModels.swift`: modelo nuevo `JeslyReminder` (forma exacta
  de `ReminderView`); comentarios "sin uso" de `JeslyWorkflow`/`JeslySkill` a Fase 5.
- `JeslyIsland/JeslyWorkflowsStore.swift` (nuevo): singleton `@MainActor`, sondeo
  cada 15 s como la isla, best-effort; `JeslySkillAction`.
- `JeslyIsland/Views/JeslyWorkflowsSkillsViews.swift` (nuevo): `JeslyWorkflowsView`,
  `JeslySkillsView`, `JeslyRemindersView` (porte de la isla; la de recordatorios
  sigue su estilo, la isla no tiene vista propia).
- `App/SettingsView.swift`: tres GroupBox en la sección JESLY (Workflows,
  Habilidades, Recordatorios). `App/AppDelegate.swift`: `JeslyWorkflowsStore.shared.start()`.

### 2. Endpoints (todos existen, con evidencia)

- Workflows `routes/workflows.ts`: `GET /v1/workflows`, `POST /v1/workflows/:id/run`,
  `PATCH /v1/workflows/:id { enabled }`, `DELETE /v1/workflows/:id`.
- Habilidades `routes/skills.ts`: `GET /v1/skills`, `POST /v1/skills/:id/test|approve|reject|uninstall`.
  Instalar desde manifiesto es follow-up (`POST /v1/skills/install` existe, la isla
  aún no sube manifiestos).
- Recordatorios `routes/reminders.ts`: `POST /v1/reminders { text }` → 201,
  `GET /v1/reminders`, `POST /v1/reminders/:id/silence`, `DELETE /v1/reminders/:id`.
- Hallazgo: no hay endpoint "hecho". El botón "Hecho" llama a silence (desactiva el
  workflow para que no suene más). No se inventó otra ruta.

### 3. Verificación sin compilar (hecha)

Balance 0 en los 6 archivos nuevos/tocados (escáner Swift-aware); cada endpoint usado
existe en la isla y en el servidor (grep); sin colisión de nombres. `project.yml` sin
tocar. **Sin compilar: solo la Mac lo confirma.** Sospechosos:
`JeslyWorkflowsSkillsViews.swift` o el store nuevo.

### 4. Para la Fase 5, sesión 2

Decidir con JC qué pills de Coucou quedan (Flow, Mail, música, WhatsApp, demo,
semanal) y quitar o dejar las demás; investigación profunda (`POST /v1/investigar`) y
cuentas conectadas; resumen diario. Riesgos: el run tarda un sondeo en verse como
tarea en curso; sin instalar habilidades desde manifiesto.

### 5. Corrección tras la verificación de JC (2026-11-27 19:01 AST)

JC compiló bien pero no veía las secciones en la ventana que él usa. Causa real:
la fila JESLY solo existía en la ventana de Ajustes suelta (`SettingsView`); la
ventana que JC usa es el Flow window (`FlowHub`), cuyo menú NO tenía caso `jesly`
en `HubPage`, así que la sección era inalcanzable desde ahí (su `forSettings`
caía en `.general`). Corrección: caso `jesly` nuevo en `HubPage`
(`FlowHub.swift`: enum, `notchPages` tras `.agents`, `settingsSection` → "jesly",
título "JESLY", símbolo `cloud.fill`) + color hueso `#E8E0D0` en
`HubHeroTheme.of` (`FlowHubMochis.swift`, switch exhaustivo — sin ese caso no
compila). El `default:` de la vista de página ya renderiza
`SettingsView(embeddedSection: "jesly")`. Ahora la fila JESLY aparece en el
menú NOTCH del Flow window, entre Agentes y Chat.

## FASE 5, SESIÓN 2 — Investigación profunda, cuentas conectadas, resumen diario

### 1. Archivos nuevos/cambiados (7, sin push)

- `Api/JeslyModels.swift`: `JeslyResearchSource`, `JeslyFailedPage`,
  `JeslyResearchResult`, `JeslyConnectedAccount`, `JeslyDailyDigest`,
  `JeslyDigestWorkflowToday`, `JeslyDigestScheduleResponse`.
- `Api/JeslyAPIClient.swift`: `investigate(pregunta:provider:)`,
  `connectedAccounts()`, `dailyDigest()`, `scheduleDailyDigest(hour:)`,
  `deleteDailyDigest()`.
- `JeslyChatStore.swift`: modo investigar (`researchMode`,
  `researching`, `toggleResearchMode()`, `sendResearch(_:)`); el
  mensaje guarda el informe (`JeslyChatMessage.research`).
- `Views/JeslyChatView.swift`: botón de lupa junto al micrófono,
  indicador "Investigando en la web…", fuentes como enlaces con su
  fecha y verificación.
- `JeslyWorkflowsStore.swift`: `accounts`, `dailyDigest`,
  `digestHour` + refrescos en el sondeo de 15 s; acciones
  `scheduleDailyDigest(hour:)` / `deleteDailyDigest()`.
- `Views/JeslyWorkflowsSkillsViews.swift`: `JeslyAccountsView`,
  `JeslyDailyDigestView`.
- `App/SettingsView.swift`: GroupBox "JESLY — Cuentas conectadas" y
  "JESLY — Resumen diario" tras "JESLY — Recordatorios".
- Docs: `README-FASE2.md` §18 (con el inventario completo de pills)
  y esta sección.

### 2. Endpoints (todos existen y están montados, con evidencia)

`apps/api/src/index.ts`: digest :153, investigar :158, cuentas :160.
- `POST /v1/investigar { pregunta, provider? }` → 200 `{ respuesta,
  fuentes, fechaConsulta, consultas, paginasFallidas, fuente,
  provider?, model? }`; 400 sin pregunta o >1000 caracteres; 503 sin
  web. `fuente` "modelo" o "extractiva". `MAX_PAGES = 8`.
- `GET /v1/cuentas` → `{ cuentas }` (PublicAccount, sin tokens).
  Solo lectura: conectar/desconectar existen en el servidor pero no
  se cablean aquí (OAuth con redirect / token fine-grained).
- `GET /v1/resumen-diario` (vista previa), `POST /v1/resumen-diario
  { hora }` → 201/200 (crea o actualiza el workflow "Resumen diario
  — buenos días"), `DELETE /v1/resumen-diario` (apagar, 404 si no hay
  ninguno). La hora del resumen se deriva del workflow programado
  (cron `M H * * *`), nunca se inventa.

### 3. Hallazgos

- La isla actual NO tiene botón de investigar ni vista de cuentas ni
  de resumen: su agente investiga con la herramienta interna, su
  pill "Correo" es "Próximamente — cuentas conectadas (§11)" y el
  resumen llega por chat/push. Todo lo de esta sesión es UI nueva
  en el fork sobre endpoints que ya existían.
- El resumen programado ES un workflow: se ve en la lista de
  workflows con su horario.
- La investigación no se puede cancelar en vuelo; preguntas de más
  de 1000 caracteres fallan con 400 del servidor.

### 4. Inventario de pills (resumen; la tabla completa está en README-FASE2.md §18.4)

33 pills en `PillCatalog.all`. Recomendación: quedarse 3
incondicionales (jesly_propuestas, jesly_voz, jesly_chat) + 6
condicionales (VS Code, Cursor, Codex, Gemini CLI si JC los usa;
GitHub y Vercel si se cablea su feed de n8n) + quitar 24 (el resto
de agentes CLI, los 5 chats directos de Coucou, Resend/n8n/Notion/
Cal.com/Stripe, música, Mail, WhatsApp, Crypto, Coucoudoro,
Portfolio). No son pills: Flow (Dictado quedarse, Notetaker a
decidir), modo demo (quitar del producto final), resumen semanal
(no se porta: lo sustituye el resumen diario). **Aplicado en la
Fase 5, sesión 3 (ver abajo): las 24 se quitaron; las 6
condicionales quedan pendientes de la confirmación de JC.**

### 5. Verificación sin compilar (hecha)

Balance 0 en los 7 archivos (escáner Swift-aware); cada endpoint
existe en el servidor y está montado; formas de respuesta
verificadas contra las rutas y los tipos TS; sin colisión de
nombres. `project.yml` sin tocar. **Sin compilar: solo la Mac lo
confirma.** Sospechosos: `JeslyChatView.swift` o
`JeslyWorkflowsSkillsViews.swift`.

### 6. Para la Fase 5, sesión 3

Aplicar la decisión de pills de JC (quitar las que diga, con sus
borrados y verificación); conectar cuentas desde la isla si JC lo
pide; resto del mapa F si queda algo; luego Fase 6 (verificación en
vivo + conflicto de hooks).

### 6. Corrección tras BUILD FAILED de JC (2026-11-27 19:23 AST)

1 error, 8 warnings (los warnings son viejos, no de JESLY). Error:
`Stored property 'workflow' of 'Sendable'-conforming struct
'JeslyDigestScheduleResponse'` — `JeslyDigestScheduleResponse` es `Sendable`
y guarda `workflow: JeslyWorkflow`, pero `JeslyWorkflow` no era `Sendable`.
Corrección: `JeslyWorkflow: Codable, Identifiable, Equatable, Sendable`
(todas sus propiedades son `String?`/`Bool?`, así que es seguro).

## Fase 5, sesión 3 — Quitar las 24 pills (2026-11-27, sin pushear)

Quitar = sacar del catálogo y de todo sitio que las referencie, sin
dejar referencias rotas. Verificación sin compilar: balance 0 en
los 28 archivos tocados (escáner Swift-aware); grep final con 0
hits de los 24 ids en `NotchBuddy/Sources` y `NotchBuddy/Tests`
(salvo `README-FASE2.md` §18.4, que es la especificación); las 3
de JESLY y las 6 condicionales siguen presentes en `PillCatalog`.
**Sin compilar: solo la Mac lo confirma.**

### Pills quitadas (24)

Otros agentes CLI: `agent_antigravity`, `agent_copilot`,
`agent_muse`, `agent_opencode`, `agent_amp`, `agent_hermes`,
`agent_claude-desktop`. Chats directos de Coucou: `ai_anthropic`,
`ai_google`, `ai_openai`, `ai_ollama`, `ai_lmstudio`. Servicios:
`integration_resend`, `integration_n8n` (solo la pill; el poller
sigue alimentando `n8nRuns` para el Flow window),
`integration_notion`, `integration_calcom`, `integration_stripe`,
`integration_music`, `integration_spotify`, `integration_mail`,
`integration_whatsapp`, `integration_crypto`,
`integration_coucoudoro`, `integration_portfolio`.

### Pills que quedan (9)

3 de JESLY: `jesly_propuestas`, `jesly_voz`, `jesly_chat`.
6 condicionales, pendientes de la confirmación de JC:
`integration_claude` (VS Code), `agent_cursor`, `agent_codex`,
`agent_gemini`, `integration_vercel`, `integration_github`.

### Archivos cambiados (28)

- `CoucouKit/PillCatalog.swift`: 24 entradas quitadas de `all`.
- `CoucouKit/IslandTypes.swift`: `ChatProvider.pillID` e
  `init?(pillID:)` sin los 5 casos `ai_*`.
- `App/AppState.swift`: activas por defecto solo vercel + github.
- `App/Voice/EntityResolver.swift`: alias de voz quitados.
- `App/FlowHubRoom.swift`: `isPlan` sin Antigravity; "Always"
  solo vetado para Codex.
- `App/DemoEngine.swift`: rotación solo `integration_vercel`.
- `CoucouKit/ServiceSnapshot.swift`: `phoneServices` solo
  github + vercel.
- `Widgets/CoucouWidgets.swift`: `regulars` solo
  github/vercel/codex.
- `Widgets/TeamConfiguration.swift`: casos de enum quitados
  (antigravity, stripe, resend, calcom, n8n, notion).
- `App/N8nPoller.swift`: quitado el bloque que actualizaba la
  tarea de n8n; el poller sigue alimentando `n8nRuns`.
- `App/Voice/IntentParser.swift`: destino de música por nombre
  "spotify"/"apple music"; `musicServicePillIds` vacío.
- `App/IslandViewContent.swift`: casos de `openAgentTarget`,
  tarjeta de aprobación, ramas "Open Claude", `openClaudeDesktopApp`,
  switches `isConfigured`/`openURL`/`statusDot`/`statusLabel`,
  `isHooks`, helpers de datos (`n8nHasActivity`, `resendHasData`,
  `stripeHasData`, `calcomHasData`, `notionHasData`, `musicIsActive`,
  `mailHasData`, `isSpotify`), tarjetas y botones de los servicios
  quitados, `pill()` y `hideJumpButton`.
- `App/HookServer.swift`: `validateAgent` rechaza los agentes
  quitados (con `removedAgentNames`); la ruta de permisos les
  responde "ask" en su terminal; la rama `agy_pre_tool` responde
  "ask" sin tarjeta; borrados `agyApprovalGate` y
  `processAgyApproval`; casos de `handledNote`/`waitingNote`;
  cláusula de `agent_claude-desktop`; bloque de plataforma de
  Hermes. Se dejan `agyApprovalsKey`, `agyApprovalHookTimeout` y
  los instaladores de hooks (los `@State` de Ajustes aún los
  referencian; limpieza posterior).
- `App/SettingsView.swift`: 6 GroupBoxes de hooks de agentes
  quitados, `ClaudeDesktopChatSettingsSection`, sección y ajustes
  de Coucoudoro, hints de `pillRow`, clave `ai_*` del chat.
- Controladores (sin borrar enteros: sus funciones viven fuera de
  la pill): `MusicController` y `SpotifyController` siguen el
  seguimiento para la voz, sin `pillId`/`isPillActive`/`syncTaskName`;
  `MailController` sondea mientras Mail corre (páginas del Flow
  window); `WhatsAppController` arranca solo con el ajuste y sus
  helpers de insignia quedan vacíos; `CryptoController` y
  `PortfolioController` quedan sin sondeo en vivo (`refresh()` por
  llamada sigue sirviendo). Vistas: colores literales en
  `CryptoViews`/`PortfolioViews`, `"Integration"` en
  `SpotifyViews`, sin aviso de slot en `WhatsAppViews`.
- `App/PhoneLink/ServiceDetailRunner.swift`: casos y funciones
  `stripe`/`resend`/`calcom`/`n8n`/`notion` quitados; quedan
  vercel/github.
- `App/PhoneLink/ServicePublisher.swift`: funciones `stripe`/
  `resend`/`calcom`/`n8n`/`notion` quitadas; `all(from:)` solo
  github + vercel.
- `App/AppDelegate.swift`: arranques de los pollers/watcher/
  controlador borrados.
- `App/SettingsSearch.swift`: 6 entradas de agentes quitados y
  palabras clave de Coucoudoro quitadas.

### Archivos borrados (9, exclusivos de una pill quitada)

`StripePoller.swift`, `CalcomPoller.swift`, `NotionPoller.swift`,
`ResendPoller.swift`, `ClaudeDesktopChatWatcher.swift`,
`CoucoudoroEngine.swift`, `CoucoudoroController.swift`,
`CoucoudoroViews.swift`, `Tests/CoucoudoroEngineTests.swift`.
Justificación: cada uno solo servía a su pill; nada más los
referenciaba salvo comentarios (`AppState`, `VoiceDataSources`) y
los campos de clave de API en Ajustes, que se quedan (son claves,
no pills).

### Qué NO se tocó

Bundle id, entitlements, `project.pbxproj`, modo demo, `ChatProvider`
(como enum se queda; solo perdió su mapeo a pills), `MochiRoom`,
`MochiMood`, `BotEngine`, WAV, `whats-new.json`, `PRODUCT_NAME`,
nada de JESLY, nada de Windows/Linux/Android. Los campos de clave
de API (Stripe, Resend, Cal.com, Notion) siguen en Ajustes →
Integrations aunque sus pills ya no existan.

### Qué debe verse tras verificar

Ajustes → Active pills: solo 9 pills — 3 de JESLY
(`jesly_propuestas`, `jesly_voz`, `jesly_chat`) + 6 condicionales
(VS Code, Cursor, Codex, Gemini CLI, Vercel, GitHub). Las
activas por defecto son solo Vercel y GitHub. Con la API apagada
nada cambia: las pills de JESLY muestran 0 propuestas sin
errores, como antes.

### Pendiente

Verificación en la Mac de JC (pull + `xcodegen` + Shift+Cmd+K +
Cmd+B + Cmd+R). Si BUILD SUCCEEDED: sesión verificada; luego
Fase 6 (verificación en vivo + conflicto de hooks).

### 7. Corrección tras BUILD FAILED de JC (2026-11-27 20:00 AST)

2 errores en `IslandViewContent`, ambos "Expected expression" en
`AgentPillsView.pill(_:)`: al quitar las ramas de Coucoudoro/Música/Spotify
quedaron dos `else {` huérfanos sin `if` previo (uno por rama `#if
!APPSTORE` / `#else`). Corrección: quitar los dos `else {` y dejar el
`AgentPill` directo. Balance 0 verificado tras la corrección; no quedaba
ningún otro `else {` huérfano en los archivos tocados.

### 8. Corrección tras BUILD FAILED de JC (2026-11-27 20:02 AST)

2 errores en `HookServer`, ambos "Cannot find 'isCopilotRequest' /
'isMuseRequest' in scope": al quitar las definiciones de esos dos flags
(agentes Copilot y Muse ya no existen) quedó su único uso en el timeout de
seguridad de la cola de permisos. Corrección: timeout fijo de 115 s, sin la
rama de 110 s que era solo para esos dos agentes.

## FASE 6, SESIÓN 1 — Plan de verificación en vivo + conflicto de hooks (2026-11-27, local, SIN pushear, SIN compilar)

Fase 5 verificada completa en la Mac de JC antes de empezar (sesión 3:
24 pills quitadas, quedan 9; HEAD remoto `0650ee9b`). El plan completo
y ordenado está en `README-FASE2.md` §19; aquí el resumen.

### 1. El conflicto de hooks: hallazgos

- **La isla actual NO instala hooks.** Búsqueda en todo
  `jeslyagent/Jesly-agent-ai`: 0 referencias a `settings.json`,
  `.claude`, `nb-hook` o `claude` en `apps/island/`. Solo habla con
  su API por HTTP. **No hay conflicto fork ↔ isla actual**: pueden
  correr a la vez (misma API, misma clave de llavero, mismas
  propuestas); solo las reglas "Siempre" son por app (UserDefaults
  distintos), y conviene actuar solo en una para no confundirse.
- **El conflicto real es fork ↔ Coucou original.** El fork usa las
  rutas EXACTAS de upstream (renombre aplazado): support dir
  `NotchBuddy`, socket `nb.sock`, script `nb-hook`, entradas en
  `~/.claude/settings.json` (+ Gemini y Muse). Tres mecanismos
  silenciosos: (1) **robo de socket al arrancar** — `start()` borra
  y re-enlaza `nb.sock`, la última app que arranca se queda con
  todos los eventos; (2) **reescritura del script en cada arranque**
  — `installHookScript()` escribe `nb-hook`/`nb-hook.py` en el dir
  compartido; (3) **`settings.json` no distingue dueña** — el fork
  y Coucou escriben el mismo comando, `claudeHooksInstalled()` da
  true para cualquiera.
- **JESLY no necesita hooks.** Todo va por la API; los hooks solo
  alimentan las pills de sesiones CLI (VS Code, Cursor, Codex,
  Gemini CLI).

### 2. Solución propuesta (decisión de JC)

- **A. Recomendada: hooks APAGADOS por defecto.** No instalarlos
  hasta que JC confirme que vigila sesiones de terminal en el fork.
- **B. Renombrar a `jesly-*`** (sesión posterior): `jesly-hook`,
  `jesly.sock`, `~/.claude/jesly/`. Pero Claude Code dispararía
  AMBOS hooks por evento (dos entradas) y un permiso podría
  responderse dos veces: no recomendado sin probarlo.
- **C. Traspaso explícito:** "Hacerse dueña" desde la alerta,
  cerrando la otra app.

### 3. Código implementado en esta sesión (sin instalar hooks)

- `App/HookServer.swift`: guarda del socket en `serverThread()` —
  antes de borrar y enlazar `nb.sock`, sondea si un servidor vivo
  ya responde; si responde, NO toma el socket (log + marca
  `jeslySocketTakenByOtherApp` en UserDefaults, limpia en cada
  arranque). Archivo huérfano = se sigue el camino de siempre.
  Clave `socketTakenKey`.
- `App/SettingsView.swift`: alerta "Los hooks ya tienen dueña" en
  `installHooks()` si `settings.json` ya tiene nb-hook y no lo
  instaló este fork (marca propia `jeslyForkHooksInstalled`: se
  pone al instalar, se quita al desinstalar); aviso visible en
  Ajustes → Agents cuando el socket lo tenía otra app al arrancar.
- Verificación sin compilar: balance 0 en los 2 archivos (el -6 de
  paréntesis de `HookServer.swift` es ruido del escáner, idéntico en
  el archivo base upstream); sin referencias rotas (grep).
  **Sin compilar: solo la Mac lo confirma.** Los instaladores de
  Gemini/Codex/Muse comparten nb-hook y socket: la guarda del
  socket los cubre en el mecanismo; sus alertas propias quedan
  como follow-up.

### 4. Plan de verificación en vivo (resumen)

Detalle completo en `README-FASE2.md` §19.3. Stack con
`bash scripts/arrancar-todo.sh` (Postgres 5433, Ollama 11434, API
3000, STT 3001, TTS 3002, Web 3003); activar la pill JESLY;
crear 4 propuestas por `POST /v1/tasks` (A con parche que crea
`docs/verificacion-fork-2026-11-27.md`, B/C/D sin parche;
`agent_id: "mac"`, clave Bearer del `.env` si existe); Permitir →
Aplicar (rama `jesly-test/<id-corto>`, worktree en
`~/.cache/jesly/worktrees/<id-corto>`, main intacto) → Verificar
(checks locales 3000+3003) → Publicar (push de la rama, nunca
merge a main) → Revertir (borra rama + worktree); chat con modelo
real; voz manual + demonio Vosk (`arrancar-wake-word.sh`); ojos
(soltar imagen, insignia "Vio: proveedor / modelo"); workflows /
habilidades / recordatorios; lupa de investigación; cuentas y
resumen diario; limpieza (revocar la regla "Siempre", parar el
demonio y el stack).

### 5. Para la Fase 6, sesión 2

Aplicar la decisión de JC (§2); probar la guarda en vivo (fork con
Coucou corriendo → aviso en Ajustes → Agents, sin robo de socket;
instalar → alerta → hacerse dueña). Pendientes sueltos: [HECHO 2026-11-29: paso "Wardrobe tests" quitado del remoto por JC a mano en la web]; las 3
decisiones de `PRODUCT_NAME`/bundle id; instaladores de hooks de
agentes quitados como código muerto (limpieza posterior).

## FASE 6, SESIÓN 2 — Decisión A: hooks apagados por defecto (2026-11-27)

Decisión de JC: **A — hooks apagados por defecto**. Sin push, sin compilar.

### 1. Auditoría de caminos de arranque

- `AppDelegate.setupIsland()` → `HookServer.shared.start()` (único
  arranque): **INSTALABA SOLO** — `installHookScript()` en cada
  arranque reescribía nb-hook/nb-hook.py en el dir compartido aunque
  JC nunca hubiera instalado hooks en el fork. **GUARDA AÑADIDA:**
  el script solo se escribe si `HookServer.jeslyForkOwnsHooks`
  (marca `jeslyForkHooksInstalled`, que pone `confirmInstall()` y
  quita `uninstallHooks()`). La marca vivía duplicada en
  `SettingsView`; ahora vive solo en `HookServer` y Ajustes la lee
  de ahí. La guarda del socket de la sesión 1 sigue igual.
- Instaladores manuales Claude/Gemini/Antigravity/Codex/Copilot/
  Muse (`write*Hooks()`): **NO INSTALAN SOLOS** — solo desde los
  botones de confirmar de Ajustes tras ver el diff. Se quedan como
  están, salvo que cada uno escribe ahora el script nb-hook al
  confirmar (antes lo garantizaba `start()`; sin eso, una
  instalación manual en máquina nueva apuntaría a un script
  inexistente). App Store ya escribía script + settings en un paso.
- StatusLine, botón "Update hooks", activar pills: manuales o solo
  lectura. Onboarding/primera ejecución que toque hooks: no existe.
  Sin cambios en ninguno.

### 2. Texto visible nuevo

Ajustes → Agents, arriba del cuadro de Claude Code: "Hooks apagados
por defecto: JESLY funciona completo sin ellos. Nada se instala solo
al arrancar — usa Instalar solo si quieres vigilar sesiones de
terminal (Claude Code, Cursor, Codex, Gemini CLI) en la isla."

### 3. Verificación sin compilar (hecha)

Balance 0 en `HookServer.swift` y `SettingsView.swift` (el -6 de
paréntesis de `HookServer.swift` es ruido del escáner, idéntico en
el archivo base upstream); 0 restos de la marca vieja
(`jeslyForkOwnsClaudeHooks` / `Self.jeslyForkHooksOwnerKey`);
`installHookScript()` solo se llama desde `start()` (con guarda) y
los 6 `write*Hooks()` manuales; `start()` solo se llama desde
`AppDelegate.setupIsland()`. **Sin compilar: solo la Mac lo
confirma.** Sospechosos: la guarda de `start()` o el texto nuevo.

### 4. Para cerrar la Fase 6

Verificación en vivo de 14 pasos (README-FASE2.md §19.3) con la API
arrancada, que corre JC en su Mac; probar la guarda en vivo (fork
con Coucou corriendo → aviso, sin robo de socket ni reescritura del
script; instalar → alerta "Los hooks ya tienen dueña"). Pendientes
sueltos: [HECHO 2026-11-29: paso "Wardrobe tests" quitado del remoto por JC a mano en la web];
las 3 decisiones de `PRODUCT_NAME`/bundle id.

## FASE 6 — CORRECCIÓN: `plan` es lista en el servidor, texto en el modelo (2026-11-27, sin pushear, sin compilar)

### 1. Bug confirmado en vivo

Durante la verificación en vivo de 14 pasos (§19.3), la tarjeta de
permiso nunca apareció aunque la API tenía 4 propuestas en
`esperando_aprobacion` (verificado por curl: A `bd3a05f2`, B
`28f62b0f`, C `1ed2617f`, D `3ab0da36`). La clave sí estaba guardada
en el llavero (33 caracteres medidos con `security … | wc -c`), el
stack estaba todo arriba y el sondeo está bien cableado
(`AppDelegate.setupIsland` arranca poller + store). La causa era el
modelo, no la clave ni el sondeo.

### 2. Evidencia del servidor

`apps/api/src/routes/tasks.ts` (repo `jeslyagent/Jesly-agent-ai`):

- Línea 71: `plan: unknown;`
- Línea 210: `const plan = Array.isArray(req.body?.plan) ? req.body.plan : [];`
- Línea 282: `JSON.stringify(plan)` (se guarda como lista JSON)

El curl real devuelve `"plan":[]`. Pero el fork declaraba en
`NotchBuddy/Sources/JeslyIsland/Api/JeslyModels.swift:27`
`public var plan: String?`. JSONDecoder no puede decodificar un
array como `String?`: fallaba TODA la respuesta `TasksResponse`,
el poller marcaba `apiReachable=false`, las listas quedaban vacías,
la pill marcaba 0 y la tarjeta no salía. Es la primera vez que la
API devuelve tareas reales; con la API apagada nunca se vio.

### 3. Corrección (1 archivo)

Solo `NotchBuddy/Sources/JeslyIsland/Api/JeslyModels.swift`:
`JeslyTask` gana un `init(from:)` personalizado y un
`decodePlan(from:)` privado. `plan` sigue siendo `String?` por
fuera — `JeslyProposalCardView.swift:119` (`if let plan = task.plan,
!plan.isEmpty { return plan }`) no se toca. Decodificación:

- Texto directo → tal cual.
- Lista de textos → unidos por líneas (`\n`).
- Cualquier otra forma (lista de objetos, null, ausente) → nil,
  sin fallar.

El resto de campos se decodifica igual que antes (id, title,
status, kind obligatorios; plan, result, agentId, proposal, patch,
branch, commitSha, createdAt, updatedAt opcionales; el decoder
sigue usando `convertFromSnakeCase` en `JeslyAPIClient`).
`encode(to:)` sigue sintetizado (nada codifica un `JeslyTask` en
el fork) y no hay construcciones por miembros de `JeslyTask` en
el código (grep: 0), así que el `init(from:)` personalizado no
rompe ningún llamador.

Casos razonados contra el JSON real (simulados, misma lógica):

- Tarea A real (`bd3a05f2`, `"plan":[]`, `"result":null`) → `plan`
  nil; el resto decodifica igual que antes. La tarea entra en la
  lista y la tarjeta puede abrirse.
- `"plan":["Crear el archivo","Añadir la línea"]` →
  `"Crear el archivo\nAñadir la línea"`.
- `"plan":"Revisar y aplicar el parche"` → el mismo texto.
- Extra: lista de objetos o `plan` ausente → nil.

### 4. Hallazgo pendiente (OTRO REPO, no se corrige aquí)

La isla actual (`jeslyagent/Jesly-agent-ai`,
`apps/island/Sources/JeslyIsland/Api/JeslyModels.swift`, HEAD
`3e2a59db`) tiene el mismo modelo portado verbatim y por tanto el
mismo bug: su `plan: String?` también romperá al decodificar las
tareas reales. Anotado aquí; la corrección en ese repo es trabajo
aparte.

**CORREGIDO 2026-11-29 en la Mac de JC (directo en `~/Downloads/Jesly-agent-ai`, sin push):** `decodePlan` tolerante en `extension JeslyTask` (pasos unidos con ", "). Primer intento con el `init(from:)` dentro del struct tumbó 8 tests de `PillCatalogTests` ("Extra arguments", el init por miembros desaparece) — BUILD SUCCEEDED tras moverlo a extensión. **VERIFICADO en vivo:** propuesta `057d3f41` ("Prueba plan isla actual", `plan:[]`) → la isla actual mostró EN VIVO con badge 1 y la tarjeta de permiso; JC la descartó. **Hallazgo extra:** la isla actual NUNCA llegaba a la API — `ENABLE_APP_SANDBOX: YES` con entitlements vacío → `Operation not permitted` en cada llamada; se añadió `com.apple.security.network.client` a `JeslyIsland.entitlements`. El multipart de `transcribe` en la isla actual está CORRECTO (el bug del fork nació en el port, no venía de la isla). Cambios locales sin commitear en `~/Downloads/Jesly-agent-ai` (JeslyModels.swift + entitlements); si se commitean o no es decisión de JC. Nota: el fork tiene el mismo patrón (init dentro del struct) pero sus tests no construyen JeslyTask, así que compila; si un test futuro lo construye, mover a extensión.

### 5. Verificación sin compilar (hecha)

Balance llaves/paréntesis/corchetes **0** en `JeslyModels.swift`
(escáner Swift-aware); `task.plan` sigue siendo `String?` en toda
la UI (único uso: `JeslyProposalCardView.swift:119`, sin tocar).
**Sin compilar: solo la Mac lo confirma.** Sospechoso si falla:
el `init(from:)` personalizado (p. ej. `CodingKeys` sintetizado)
o el `decodePlan`.

### 6. Para retomar la verificación en vivo

Tras el pull + build en la Mac de JC, la verificación de 14 pasos
(§19.3) se retoma en el **paso 4** (tarjeta de permiso): la pill
JESLY debe marcar **4** y la tarjeta de la propuesta A debe
abrirse sola. Las 4 propuestas siguen en `esperando_aprobacion`
en la API; no hay que recrearlas.

## FASE 6 — CORRECCIÓN: crash al abrir la tarjeta, `viewLayouts` sin entradas JESLY (2026-11-27, sin pushear, sin compilar)

### 1. Crash confirmado en vivo (2026-11-27)

La app compiló y corrió, el sondeo ya trae las 4 propuestas (la
corrección del `plan` funcionó), pero al abrir la tarjeta la app
se cae. Captura de JC (depurador de Xcode):

- `Thread 1: Fatal error: Unexpectedly found nil while unwrapping an Optional value`
- `NotchBuddy/Sources/App/IslandRootView.swift:526`: `let layout = IslandConst.viewLayouts[view]!`
- Estado en el depurador: `mode = expanded`, `view = jeslyProposal`.

### 2. Causa

`IslandConst.viewLayouts`
(`NotchBuddy/Sources/CoucouKit/IslandTypes.swift:244`) NO tiene
entradas para NINGUNA de las tres vistas JESLY
(`.jeslyProposal`, `.jeslySession`, `.jeslyChat` — casos
declarados en `IslandTypes.swift:21-23`). El `!` revienta en
cuanto la isla intenta dibujar una de ellas en modo expandido.
Hay un segundo `!` igual en
`NotchBuddy/Sources/App/IslandWindowController.swift:2257`
(`islandSize`, mismo `case .expanded`).

Las Fases 3–4 se "verificaron" con la API apagada, así que la
tarjeta nunca llegó a dibujarse y el hueco no se vio.

Por qué el chat (Fase 4 s2, verificado "listo" por JC) no se cayó
antes, si tampoco tenía entrada: **no se puede establecer por el
código, y no se inventa una razón.** Lo establecido es que las
tres vistas comparten exactamente el mismo camino:
`IslandViewContent` (caso → vista) → `state.view` →
`BotPlacement` (`IslandRootView.swift:406`) e `islandSize`
(`IslandWindowController.swift:1233/1490/1627`), y los dos `!`
están bajo `mode == .expanded`. No hay ninguna razón a nivel de
código por la que `.jeslyChat` sobreviviera y `.jeslyProposal`
no. Lo más plausible es circunstancial (que en esas sesiones el
modo no fuera `.expanded` cuando JC miró el chat), pero eso no
se puede comprobar desde el código ni desde las confirmaciones
previas, que no dejan constancia de la isla expandida sobre la
vista de chat. Queda anotado como no establecido.

### 3. Corrección (3 archivos, solo esto)

`NotchBuddy/Sources/CoucouKit/IslandTypes.swift`:

- Tres entradas nuevas en `viewLayouts`, tras `.question`, con
  el layout de `.approval` como base (height 160, botX 62,
  botY nil, botDiameter 56, agentMode .column): la tarjeta de
  permiso copia el cromo de `ApprovalView`, y la de sesión y el
  chat son tarjetas del mismo tipo.
  - `.jeslyProposal` (Fase 3), `.jeslySession` (Fase 3,
    sesión 3), `.jeslyChat` (Fase 4, sesión 2), cada una con su
    comentario de fase como hacen las demás.
- Helper nuevo `IslandConst.layout(for:)` tras el diccionario:
  `viewLayouts[view] ?? viewLayouts[.overview] ?? ViewLayout(...)`
  con los valores literales de `.overview`. Una vista sin entrada
  usa el layout de `.overview` (que siempre existe) en vez de
  reventar; el último `??` es inalcanzable en la práctica y
  existe solo para no dejar ningún `!` en la búsqueda.

`NotchBuddy/Sources/App/IslandRootView.swift:526` y
`NotchBuddy/Sources/App/IslandWindowController.swift:2257`:
`IslandConst.viewLayouts[view]!` → `IslandConst.layout(for: view)`.
Ninguna otra lógica de esos archivos se toca.

### 4. Verificación sin compilar (hecha)

Balance llaves/paréntesis/corchetes **0** en los 3 archivos
(escáner Swift-aware); grep: no queda ningún `viewLayouts[...]!`
en el árbol (el único `viewLayouts[` que queda es el del helper,
con `??`); los dos sitios de llamada usan `layout(for: view)`.
**Sin compilar: solo la Mac lo confirma.** Sospechoso si falla:
el helper `layout(for:)` o las entradas nuevas del diccionario.

### 5. Para retomar la verificación en vivo

Tras el pull + build en la Mac de JC, la verificación de 14 pasos
(§19.3) se retoma en el **paso 4** (tarjeta de permiso): la pill
JESLY debe marcar **4** y la tarjeta de la propuesta A debe
abrirse sola **sin caerse**. Las 4 propuestas siguen en
`esperando_aprobacion` en la API; no hay que recrearlas.

## FASE 6 — CORRECCIÓN: tarjeta de sesión recortada (altura 160) + spinners eternos en los pasos (2026-11-27, sin pushear, sin compilar)

### 1. Queja de JC en vivo (2026-11-27, verificación Fase 6)

La tarjeta de permiso FUNCIONÓ (paso 4 PASS: "JESLY necesita
permiso 1/4", D primero). JC tocó Siempre en D y la isla pasó a
la tarjeta de sesión en vivo (`JeslySessionView`). Su queja,
textual: "Se queda cargando y no se ve bien porque se esconde en
la isla. Hay que modificarlo." Captura: se ven la cabecera
("Sesión en vivo", diff +1 −0) y las 4 filas de pasos, pero los
botones de abajo (Aplicar/Ejecutar) quedan cortados fuera de la
isla.

### 2. Defecto 1: altura 160, medida

El layout de `.jeslySession` en `IslandConst.viewLayouts`
(`NotchBuddy/Sources/CoucouKit/IslandTypes.swift`) era height
160, copiado de `.approval`. Pero la tarjeta de sesión lleva
cabecera + hasta 4 filas de pasos + botones (+ feedback), mucho
más alta que 160.

Medida del contenido real de `JeslySessionView` (VStack spacing
8, padding vertical 4+4; botón = texto 12.5 pt + padding
vertical 7+7 ≈ 29 pt):

- Cabecera: texto 13 pt ≈ 16.
- Fila de paso: texto 13 pt ≈ 16 + padding vertical 5+5 = 26.
  ×4 = 104.
- Fila de botones: ~29 + padding top 4 = 33.
- Gaps (spacing 8): planificada 5 gaps = 40; aplicada 6 = 48.
- Padding vertical del VStack: 8.

Totales y altura de ventana necesaria (cromo fijo de la isla:
padding top 8 + cabecera 34 + padding bottom 10 = 52):

- Planificada (4 pasos + 1 fila de botones): ~201 → ≥ 253.
- Aplicada (4 pasos + 2 filas de botones): ~242 → ≥ 294.
- Aplicada + línea de feedback (+27): ~269 → ≥ 321.

Detalle de geometría que importa: `islandSize` (modo
`.expanded`) devuelve `layout.height` tal cual, y la tarjeta
vive en el marco fijo de 98 pt de `IslandRootView` (solo
`.prompt`, `.mail`, `.whatsNew` y `.overview` en esquina son
"altas" y flexibles); el desborde del marco NO se recorta ahí,
solo lo recorta la ventana, y el contenido queda centrado en el
área útil (altura − 52). Por eso con 160 se veían cabecera y
filas pero los botones quedaban fuera, y por eso subir la altura
de la ventana es lo que deja ver la tarjeta entera. `botY` nil
(auto-centrado) sigue igual: la altura no rompe `botPosition`
(usa `islandH` para centrar) ni `islandSize`. `.jeslyProposal`
NO se toca (la tarjeta de permiso se vio entera y bien).
`.jeslyChat` tampoco: su lista de mensajes es un `ScrollView`
con `maxHeight: .infinity` y la fila de entrada queda siempre
abajo — el chat no se recorta, desplaza.

Altura elegida: **330** (área útil 278). Cubre aplicada +
feedback (~269) con ~9 pt de margen. Solo el spinner de
`working` (transitorio, una fracción de segundo, redundante con
los botones deshabilitados) podría recortarse; no es estado
estable. Nota para un lote posterior: lo limpio sería declarar
`.jeslySession` vista "alta" en el `isTall` de `IslandRootView`
(como `.mail`/`.whatsNew`) en vez de fijar la altura a mano;
esta sesión se limitó a `IslandTypes.swift` +
`JeslySessionCardView.swift` por encargo.

### 3. Defecto 2: spinners eternos en los pasos

`JeslyStepIcon` (al final de `JeslySessionCardView.swift`)
dibujaba un `ProgressView` girando en TODOS los pasos en curso
(planificados + en espera). Como esos pasos pueden estar así
minutos, JC lo leía como "se queda cargando". Corrección: el
paso en curso ahora es un **anillo hueco ESTÁTICO** — el círculo
del ZStack (relleno transparente, borde `#6B7079`), sin nada
dentro, mismo estilo que el círculo de los pasos terminados
pero vacío, sin animación. El `ProgressView` pequeño de
`working` (`JeslySessionView`, acción real en vuelo:
Aplicar/Ejecutar/Verificar/Publicar) SE QUEDA: ese sí es carga
real y debe verse.

### 4. Archivos tocados (solo 2)

- `NotchBuddy/Sources/CoucouKit/IslandTypes.swift`:
  `.jeslySession` height 160 → **330** (mismo botX/botY/
  botDiameter/agentMode), con el desglose de la medida en el
  comentario. `.jeslyProposal` y `.jeslyChat` intactas en 160.
- `NotchBuddy/Sources/JeslyIsland/Views/JeslySessionCardView.swift`:
  `JeslyStepIcon` sin `ProgressView` (anillo hueco estático) +
  comentario en la cabecera del archivo ("(spinner)" →
  "(anillo hueco estático)").

### 5. Verificación sin compilar (hecha)

Balance llaves/paréntesis/corchetes **0** en los 2 archivos
(escáner Swift-aware); grep: queda UN solo `ProgressView()` en
`JeslySessionCardView.swift` (línea 163, el de `working`); en
`JeslyStepIcon` no queda ninguno. **Sin compilar: solo la Mac
lo confirma.** Sospechoso si falla: la altura nueva o el icono.

### 6. Para retomar la verificación en vivo

Tras el pull + build en la Mac de JC, la verificación de 14
pasos (§19.3) se retoma en el **paso 5** (Aplicar en la
propuesta A): la tarjeta de sesión debe mostrar las 4 filas Y
los botones completos, sin spinners girando en los pasos. Las
propuestas D (Siempre), C (Denegar) y B (Permitir) ya fueron
decididas por JC; A sigue en planificada con su parche.

## FASE 6 — CORRECCIÓN: chat recortado (altura 160) + lista de mensajes invisible (2026-11-27, sin pushear, sin compilar)

### 1. Queja de JC en vivo

Tras cerrar los pasos 5-6 (Aplicar + Revertir PASS), JC abrió el
chat real de JESLY (`JeslyChatView`, vista `.jeslyChat`) y dijo,
textual: "Se ve cortado, se pierden algunas cosas y el chat, la
barra del chat también se pierde. Ajusta todo para que se vea
correctamente." En la captura, con altura 160, se ven los chips
de arriba ("Automático", "Oye JESLY · Escucha en pausa"), el
aviso de API y la zona de soltar archivos, pero la barra de
entrada ("Pregúntale algo a JESLY..." con lupa/micrófono/enviar)
queda cortada en el borde inferior y el área de mensajes no se ve.

Nota: en la captura también se leía "La API de JESLY no responde
en 127.0.0.1:3000" — eso es estado del servidor (la API estaba
abajo en ese momento), NO parte de esta corrección de layout; no
se tocó en código.

### 2. Defecto 1: altura 160, medida

Medida del contenido real de `JeslyChatView` (VStack spacing 6,
padding top 12 + bottom 14 + outer bottom 10; cromo fijo de la
isla = top 8 + cabecera 34 + bottom 10 = 52):
chips ~22 + zona de soltar ~31 + fila de entrada ~44 + gaps 18 +
paddings 36 = **~151 fijo**; sin mensajes el aviso (~30, 2 líneas)
suma ~181. Con mensajes, el área útil debe dejar ~120 pt para la
lista: 151 + 120 + 52 = 323. **Altura elegida: 330** (igual que la
sesión): área útil 278, deja ~127 pt de mensajes; con fila de
adjuntos o línea de error la lista se estrecha pero sigue visible
y con scroll. `.jeslySession` queda en 330 (ya verificada).

### 3. Defecto 2 (el importante): la lista se aplasta a 0 sin `isTall`

Subir la altura sola NO arregla el chat. La lista de mensajes es
un `ScrollView` con `maxHeight: .infinity` dentro del marco fijo
de **98 pt** de `IslandRootView`: en un marco de 98 el ScrollView
recibe 98 − 141 (contenido fijo) < 0 y se aplasta a 0 — los
mensajes serían invisibles aunque la ventana fuera más alta.
Corrección: `.jeslyChat` se declara vista "alta" en el `isTall`
de `IslandRootView`, como `.prompt` (el otro chat): el marco pasa
a ser flexible (`maxHeight: .infinity`) y la lista llena el área
útil. Las vistas altas inactivas colapsan (minHeight 0), igual
que `.prompt`, así que no empuja el ZStack. `botY` nil sigue
auto-centrando; la altura no rompe `botPosition` (usa
`layout(for:)`) ni `islandSize` (devuelve `layout.height` tal
cual). Pendiente general anotado antes: hacer lo mismo con
`.jeslySession` en un lote posterior (hoy funciona por desborde
sin recorte, como se verificó en vivo).

### 4. Tarjeta de permiso: 160 → 200 (medida con feedback)

`.jeslyProposal` se vio entera en vivo (20:59 AST), pero medida
con la línea de feedback se recorta: cabecera ~22 + cuerpo 2
líneas ~34 + sub ~15 + botones ~29 + top 4 + gaps 15 + padding 8
= ~127; con feedback (+~19) = ~146 > área útil 108. **Subida a
200** (área útil 148, cubre 2 líneas + feedback). El contenido
va centrado, así que la tarjeta se ve igual, solo con más aire.

### 5. Archivos tocados (solo 2)

- `NotchBuddy/Sources/CoucouKit/IslandTypes.swift`:
  `.jeslyChat` height 160 → **330** y `.jeslyProposal` 160 →
  **200** (mismos botX/botY/botDiameter/agentMode), con el
  desglose de la medida en el comentario.
- `NotchBuddy/Sources/App/IslandRootView.swift`: `.jeslyChat`
  añadido al `isTall` junto a `.prompt` + comentario.

### 6. Verificación sin compilar (hecha)

Balance llaves/paréntesis/corchetes **0** en los 2 archivos
(escáner Swift-aware). **Sin compilar: solo la Mac lo
confirma.** Sospechosos si fallan: la altura nueva o el `isTall`.

### 7. Para retomar la verificación en vivo

Tras el pull + build en la Mac de JC, la verificación de 14
pasos (§19.3) se retoma en el **paso 7** (chat: "Hola, ¿qué
modelo eres?" con proveedor Automático): el chat debe mostrar
chips + aviso + zona de soltar + mensajes + barra de entrada
completa, sin nada cortado. Pasos 5-6 ya cerrados (Aplicar y
Revertir PASS); Ejecutar/Verificar/Publicar y el 404 de
workflows quedan para el pull grande del servidor (jesly-ia
atrás 20+ commits, origin/main `3e2a59d`).

### Corrección de docs tras el pull grande del servidor (2026-11-29)

- Prefijo de rama y worktree en el plan (§19.3 pasos 5–6) y en
  el resumen de arriba: `jarvis-test/` → `jesly-test/` y
  `~/.cache/jarvis/` → `~/.cache/jesly/` (verificado en
  `worktree.ts:56` y `:60` del código nuevo).
- Aclaración histórica: la verificación en vivo del 2026-11-27
  SÍ usó `jarvis-test/bd3a05f2` (servidor viejo 22955ad); el
  renombre a `jesly-test` llegó con el commit `e5cc629`.
- Pull grande (opción A de JC): el remoto se creó traspasando
  solo el contenido de 22955ad (`56d74ea`), sin historia — sin
  antepasado común, el pull no avanzaba. Historia local guardada
  en `respaldo-22955ad` (89 commits); reset --hard a origin/main
  `3e2a59d`; stash pop limpio; migración
  `008_connected_accounts.sql` aplicada; stack rearrancado
  (API 3000 PID 4114); `/health` ok:true; Execute/Verify/Publish
  en código; `GET /v1/workflows` = 200 (el 404 era del servidor
  viejo).
- Retoma: pasos 9–13 en el servidor nuevo (ojos, workflows/
  habilidades/recordatorios, investigación, cuentas+resumen,
  limpieza con revocación de la regla "Siempre" de la D).

### Auditoría del drop: por qué la imagen termina en el chat nativo (2026-11-29, §26)

- Síntoma (paso 9): JC suelta una imagen con el chat de JESLY
  abierto y la isla lo manda al chat NORMAL de Coucou, que falla
  por falta de clave de Qwen. Es función automática del sistema,
  no puntería: el flujo de drop de Coucou gana siempre.
- Mecanismo (2 manejadores en todo el árbol, ningún otro):
  `FileDropNSView` (`FileDropView.swift:16`, registrado para
  `.fileURL`, cubre toda la ventana por encima del hosting,
  `hitTest` → nil) → `onDragEntered`
  (`IslandWindowController.swift:136-148`) publica
  `.hookExpand` con `IslandView.upload` (:148; solo exceptúa el
  borrador de correo con vista `.mail`) → el observador (:935)
  pone `state.view = .upload` y el chat de JESLY se desmonta
  ANTES de soltar → `onFilesDropped` (:173-193) →
  `FileDropHandler.handle` (`FileDropView.swift:66`):
  `promptContext = .file(...)` (:75), `view = .uploading`
  (:122) → `.choose` (:161): el archivo es contexto del prompt
  NATIVO. El `.onDrop` del chat de JESLY
  (`JeslyChatView.swift:280`) nunca dispara porque esa vista ya
  no está en pantalla. El fallo de Qwen después es consecuencia:
  el destino es el chat nativo sin clave.
- Corrección NO aplicada (en pausa por decisión de JC
  2026-11-29): la API de JESLY se unifica en el chat original
  de Coucou (Fase 7 del fork) — JESLY como proveedor del chat
  nativo, un solo chat. El drop nativo pasa a ser el destino
  correcto y el problema desaparece; la corrección diseñada
  (guardia en `onDragEntered` con vista `.jeslyChat` + puente de
  URLs por `AppState` a los chips pendientes) queda archivada.
- Retest del paso 9: en el CHAT UNIFICADO (Fase 7), soltando la
  imagen en el chat nativo con proveedor JESLY y buscando la
  insignia "Vio: proveedor / modelo".

### Fase 7 — JESLY como proveedor del chat nativo (diseño, 2026-11-29)

Decisión JC: un solo chat. `ChatProvider.jesly` (hueso
`#E8E0D0`, sin clave) + rama en `ClaudeService.chat()` antes de
todo lo nativo, usando `JeslyAPIClient.chat` tal cual (sin
streaming; `thinking` mientras espera; error como mensaje de
asistente, nunca `showError` — que saca a `.note`). Selector de
dos niveles con lista estática (Automático + 5 proveedores) y
`fetchModelsIfNeeded(.jesly)` antes del chequeo de clave.
`ChatMessage` + 4 campos opcionales; `ChatBubble` con sub-línea
"proveedor · modelo" + "Vio:" + bloque de investigación. Lupa
solo con JESLY; micrófono con ciclo `VoiceTalker` solo con
JESLY, dictado con los demás. Altura base 300 / tope 360 con
JESLY (dos sitios de la fórmula). Drop con la precedencia de
§26 (plan B: ramificar en `FileDropHandler`). El chat separado
se queda hasta la sesión 5 (pill retargeteada) y se retira en
la 6. Sesiones: 1 caso+selector, 2 envío, 3 chrome+altura+drop,
4 investigación+contexto, 5 voz+pill, 6 limpieza, 7 retest
Fase 6 (pasos 9–13) + regresión nativa. Riesgos: clave vacía,
`showError`, sin streaming, dos sitios de altura, precedencia
del drop, contaminación de contexto, base local con el bug del
multipart. Decisiones pendientes de JC: 1) ¿JESLY por defecto?
2) ¿Pill como atajo? 3) ¿Voz completa o dictado con JESLY?
4) ¿Historial compartido entre proveedores? (Recomendación:
sí, sí, voz completa, compartir.) Detalle en README-FASE2.md
§27.

### Fase 7, sesión 1 — El caso `.jesly` y el selector (2026-11-29)

Decisiones JC (las 4): 1) JESLY por defecto, 2) pill JESLY Chat
como atajo, 3) voz completa con JESLY, 4) historial compartido.
Sin envío aún (sesión 2). Archivos: `IslandTypes.swift` (caso
`jesly`: "JESLY", `#E8E0D0`, sin clave ni modelo fijo);
`ChatSubscription.swift` (`subscriptionCLIs: []`, chip "JESLY ·
Automático" / "JESLY · \<displayName\> · Auto", `pickerModel`
`jeslyChatProvider ?? ""`); `AppState.swift` (`chatProvider`
por defecto `.jesly`, `jeslyChatProvider` con la misma clave
`com.jesly.island.chatProvider`, lista estática en
`fetchModelsIfNeeded` ANTES del chequeo de clave,
`activeChatModel ""`); `ClaudeService.swift` (`.jesly` en
`baseURL = ""`, solo exhaustividad; `chat()` intacto);
`IslandViewContent.swift` (id `""` = Automático y se guarda;
`sendMessage()` con JESLY responde con el aviso visible de que
el envío llega en la sesión 2 — sin eso el chat se quedaría en
`.thinking` para siempre). Sin tocar `JeslyAPIClient.swift`
(bug del multipart en la base local). `switch` auditados: todos
con caso `.jesly` salvo `subscriptionName` (`default:`).
Verificación: chip JESLY visible, sin error de clave, lista
Automático + 5, Groq → "JESLY · Groq · Auto", Anthropic igual
que antes; Enviar con JESLY → aviso visible. Detalle en
README-FASE2.md §28.

### Fase 7, sesión 2 — El envío JESLY por el chat nativo (2026-11-29)

Sesión 1 VERIFICADA en vivo 2026-11-29 (BUILD SUCCEEDED; chat
en JESLY por defecto; selector con Automático + 5, sin error de
clave; interceptor con el aviso de sesión 2).

- `IslandViewContent.swift`: interceptor de la sesión 1
  QUITADO de `sendMessage()`; `ChatBubble` muestra la
  sub-línea "proveedor · modelo" (11 pt gris) y la insignia
  "Vio:" cuando el mensaje las trae. Sin vista compartida
  `ChatMessageMetaView` (duplicar ~10 líneas cuesta menos que
  refactorizar `JeslyChatView`; queda para la sesión 4).
- `AppState.swift`: `ChatMessage` + 4 campos opcionales
  (`provider`, `model`, `visionBadge`, `research`); los
  sitios de construcción no cambian; `research` se usa en la
  sesión 4.
- `ClaudeService.swift`: rama `.jesly` en `chat()` tras
  DemoEngine y antes de Mail/suscripción/Anthropic;
  `chatJesly` (privada) usa `JeslyAPIClient.chat` tal cual
  (proveedor `state.jeslyChatProvider`, nil = Automático;
  adjuntos vacíos — el drop es la sesión 3); `.thinking`
  mientras espera (sin streaming); respuesta con
  `provider`/`model` reales + `visionBadge`; fallo → mensaje
  "No pude hablar con la API. Revisa que esté arrancada."
  Auditoría por grep: 0 llamadas a `showError` en `chatJesly`
  (1 hit solo en comentario) y 0 toques a
  `conversationMessages`. Sin tocar `JeslyAPIClient.swift`.
- Verificación: JESLY "Hola, ¿qué modelo eres?" → respuesta +
  "ollama-local · qwen3:8b"; API parada → mensaje de error
  SIN `.note` ni aviso de Qwen; Qwen sin clave sigue con su
  error viejo; Anthropic/Ollama igual; cambiar de proveedor
  no mezcla contextos. Detalle en README-FASE2.md §29.

### Fase 7, sesión 3 — Chrome JESLY en PromptView + altura + drop (2026-11-29)

Sesión 2 VERIFICADA en vivo 2026-11-29 (BUILD SUCCEEDED; el
chat nativo responde por la API de JESLY con la identidad
correcta y la línea "ollama-local · qwen3:8b" debajo).

- **Drop con JESLY: Plan B** (el Plan A no puede funcionar:
  `FileDropNSView` + `onDragEntered` publican `.hookExpand`
  con `.upload` y el chat se desmonta ANTES de soltar, así
  que un `.onDrop` en `PromptView` nunca dispararía — §26
  confirmado releyendo el código; no se puso `.onDrop`, 0
  hits). Guarda en `onDragEntered` (con `.prompt` + JESLY no
  se cambia a `.upload`; `fileDragOver` sí queda para el
  marco punteado) + rama en `onFilesDropped` (tras correo,
  antes de sesión/nativa) → `JeslyDropHandler.handle` nuevo
  (`JeslyIsland/JeslyDropHandler.swift`): `[URL]` a
  `jeslyPendingAttachments` en `AppState` (no persistidos),
  mismos límites que `JeslyChatView` (imagen 10 MB, video
  50 MB, máx. 4, 1 video; "Solo imágenes y videos." si no
  lo es), sin animación ni cambio de vista. `PromptView`:
  fila de chips pendientes + aviso de límite + marco
  punteado hueso "Suelta para enviar a JESLY" + `sendMessage`
  convierte a `[ChatAttachment]` y limpia al enviar.
  `chat()` gana `attachments: [ChatAttachment] = []`
  (único llamador) y lo pasa a `chatJesly`. Con otro
  proveedor, el drop sigue el camino actual intacto.
- **Altura: TRES sitios, no dos** (§27 decía dos): la fórmula
  vive en `chatPromptHeight` (IslandRootView, la maestra),
  `isBotHit` y `currentIslandFrame`. Los tres con la misma
  fórmula nueva: JESLY base 300 / tope 360 (respuestas
  enteras y largas, sin recortar "proveedor · modelo" ni
  "Vio:"); si no, 240/300. Números a confirmar en vivo.
- **La píldora "Muse" es el ContextChip, no el modelo**
  (leído en el código: única píldora superior de `PromptView`,
  muestra la app/ventana capturada como contexto por
  `WindowContextCapture`; no hay literal "Muse" en el código
  ni en las cadenas). No cambia con el proveedor porque es
  contexto. Comportamiento esperado; NO se toca. La sesión 4
  cablea ese `promptContext` en `chatJesly`.
- Sin tocar `JeslyAPIClient.swift`. Balance 0 en los 6
  archivos. Verificación: con JESLY, arrastrar imagen →
  marco punteado + chip pendiente, sin tarjeta de subida;
  Enviar → respuesta con "Vio: proveedor / modelo" real;
  con Anthropic, el drop sigue siendo contexto nativo;
  respuesta larga sin recortar la línea del modelo; vídeo
  >50 MB o 5.º archivo → aviso visible. Detalle en
  README-FASE2.md §30.

### Fase 7, sesión 4 — Investigación + contexto de archivo en el chat nativo (2026-11-29)

Sesión 3 VERIFICADA en vivo 2026-11-29 (el drop JESLY funciona
en el chat nativo; JC: "Funcion le di una imagen").

- **Lupa de investigación** (`IslandViewContent.swift`,
  `PromptView`): botón junto al micrófono, SOLO con proveedor
  JESLY (círculo hueso cuando el modo está activo, como en
  `JeslyChatView`, a escala de la fila: 24 pt). Activa
  `AppState.jeslyResearchMode` (en memoria, sin persistir, como
  en `JeslyChatStore`); el placeholder pasa a "Investiga en la
  web…". El envío con la lupa va por `POST /v1/investigar`
  (`ClaudeService.chatResearch`, espejo de
  `JeslyChatStore.sendResearch`: proveedor elegido, nil =
  Automático; respuesta con `provider`/`model` reales +
  `research`; error → "No pude investigar. …", nunca `showError`
  ni respuesta inventada). Con adjuntos pendientes la lupa cae al
  chat normal; el `promptContext` no se usa para investigar. La
  investigación no se puede cancelar en vuelo;
  `jeslyResearching` muestra "Investigando en la web… puede
  tardar unos segundos." mientras espera. `chat()` gana el
  parámetro `research: Bool = false` (único llamador:
  `PromptView.sendMessage`); la ruta va tras DemoEngine y solo
  con JESLY.
- **`ChatMessageMetaView`** (nueva,
  `JeslyIsland/Views/ChatMessageMetaView.swift`): vista compartida
  entre `ChatBubble` y `JeslyChatView` — sub-línea "proveedor ·
  modelo", insignia "Vio:" y bloque de investigación (cabecera +
  fuentes como `Link` con fecha y verificación + páginas no
  leídas), porte verbatim de la vista separada. El llamador la
  incluye solo con `hasJeslyMeta` (propiedad nueva en
  `ChatMessage` y en `JeslyChatMessage`).
- **Contexto de archivo/ventana en `chatJesly`**
  (`ClaudeService.swift`): `.window` → prefijo "Contexto — App:
  …, Ventana: …" (+ URL) antepuesto al mensaje. `.file` de texto
  → contenido inlinado (tope 24.000 caracteres; si se pasa, se
  recorta y el aviso va en el texto y en `jeslyDropNotice`).
  `.file` imagen/video → adjunto (mismos límites que el drop:
  10 MB imagen / 50 MB video; sin pasar de 4 adjuntos ni de 1
  video por mensaje; mediaType por extensión). Lo que no es texto
  ni imagen/video (p. ej. PDF) no tiene adjunto en `/v1/chat`:
  solo llega el nombre y el aviso visible. Sin URL, también solo
  el nombre. **El contexto se incluye SOLO la primera vez que se
  envía con JESLY tras cambiar** (`lastJeslyContextKey` en
  `ClaudeService`, reseteada en `clearConversation`): como el
  nativo, que lo manda solo con el primer mensaje — y aquí hace
  falta la marca porque `promptContext` nunca se limpia (0 hits
  de `promptContext = nil` en el árbol), así que sin ella un
  archivo soltado se reenviaría en cada turno.
- **Altura: LOS DOS SITIOS RESTANTES SE UNIFICAN.** La sesión 3
  dejó dos sitios con la fórmula vieja y esta sesión los auditó
  leyendo `botPosition` y el uso de `islandH`:
  - `IslandRootView.swift:49` (`CornerBot`, la `h` que se pasa a
    `BotPlacement`): UNIFICADA. `.prompt` tiene `botY: nil`
    (`IslandTypes.swift:315`), así que `botPosition` centra la
    nube en vertical con `islandH`; con el panel a 360 y `h` a
    300 la nube quedaría 30 pt alta. Además el `shift` de las
    esquinas inferiores es `h - box` y debe seguir la altura
    real del panel. Misma fórmula JESLY (base 300 / tope 360).
  - `VoiceCaptionManager.swift:232` (`reposition`): UNIFICADA.
    El subtítulo cuelga justo bajo la isla (`offset = visibleH
    + notchGap`); con el panel a 360 y `islandH` a 300 se
    solaparía con los 60 pt de abajo del panel. También alimenta
    `islandScreenRect` en esquinas. Misma fórmula JESLY.
  Ya no queda ningún sitio con la fórmula vieja (grep 0): la
  fórmula JESLY vive ahora en 5 sitios (chatPromptHeight,
  isBotHit, currentIslandFrame, CornerBot, VoiceCaptionManager).
  El comentario de `chatPromptHeight` se actualizó a 5 sitios.
- Sin tocar `JeslyAPIClient.swift` (se usa tal cual: `chat` e
  `investigate` ya existían). Balance 0 en los 8 archivos
  (escáner Swift-aware con interpolación); `showError` 0 llamadas
  reales en las rutas JESLY nuevas (solo comentarios); lupa solo
  con JESLY (grep); `research` se renderiza por la misma vista en
  `ChatBubble` y en `JeslyChatView` (grep).
- Verificación: con JESLY, tocar la lupa y preguntar algo con
  respuesta verificable → "Investigando en la web…" y respuesta +
  fuentes como enlaces (con su fecha y ✓/!); con adjuntos
  pendientes la lupa no investiga (cae al chat normal); soltar un
  archivo de texto como contexto → la respuesta lo usa (y un
  segundo mensaje ya no lo reenvía; soltar otro archivo distinto
  sí lo usa una vez); con Anthropic la lupa no está. La nube sigue
  en su sitio (esquinas incluidas) y los subtítulos de voz cuelgan
  bajo la isla. Detalle en README-FASE2.md §31.
- **Lupa VERIFICADA en vivo 2026-11-29 (JC: «funciono»):** tras
  reiniciar la API con el `searchWeb` de Bing corregido, «quien es
  elon musk» con la lupa responde con fuentes.
- **Contexto de archivo VERIFICADO en vivo 2026-11-29 (COMPLETO,
  3 partes):** (1) con JESLY y `prueba-contexto-B.txt` como
  contexto, «¿cuál es el color del proyecto?» → «El color del
  proyecto AVENCEX-7 es **verde menta**, según el contenido del
  archivo `prueba-contexto-B.txt`», con «ollama-local · qwen3:8b»
  debajo; (2) archivo distinto `prueba-contexto-C.txt`: «¿cuál es
  el código del almacén? Dime solo el código.» → «El código del
  almacén es **7713**.» (solo el código, sin mencionar a Marta);
  (3) segundo mensaje sin soltar nada: «¿quién es la responsable
  del almacén?» → «No tengo información disponible…» — el
  contexto NO se reenvía. La respuesta genérica anterior («Los
  colores existen en una gama infinita…») NO era de JESLY (sin
  línea de proveedor debajo): vino del otro proveedor antes de
  cambiar. **Sesión 4 de la Fase 7 CERRADA.** Archivos de prueba
  A/B/C borrados del Escritorio.
- **Hallazgo abierto (selector, 2026-11-29 17:18 AST):** el chip
  JESLY desapareció del selector con Google (Gemini CLI) como
  proveedor actual y reapareció al tocar Anthropic; el filtro de
  `ModelPickerView` dice que JESLY siempre se muestra — causa no
  establecida. Vigilar en la sesión 5.

### Fase 7, sesión 5 — Voz unificada + pill retargeteada (2026-11-29)

Sesión 4 VERIFICADA en vivo 2026-11-29 (contexto de archivo
COMPLETO). Construida en local, sin push y sin compilar.

- **Micrófono según proveedor** (`PromptView`,
  `IslandViewContent.swift`): con JESLY, ciclo completo de
  `VoiceTalker` (grabar 16 kHz → transcribir → chat → sintetizar
  → reproducir, con interrupción), espejo de `JeslyChatView` —
  mismo botón (24 pt, grabando hueso, pensando spinner, hablando
  ■), misma línea de estado y misma guarda `jeslyAnswering`; el
  intercambio va al historial del chat NATIVO (`state.chatHistory`,
  sin línea de modelo, como en la vista separada), solo si se oyó
  algo y hubo respuesta. Con otro proveedor, el dictado nativo
  VERBATIM en el `else` (botón, color rojo, menú de idioma,
  `onChange` — sin tocar). El chip «Oye JESLY · \<estado\>»
  (demonio) se muestra junto al chip de proveedor SOLO con JESLY
  (porte verbatim de la vista separada; sondeo ya en
  `AppDelegate`; demonio caído = "Escucha en pausa"). Sin API, el
  error va a la línea de estado; nunca `showError`.
  `VoiceTalker.swift` sin tocar.
- **`prepareTalker(provider:)` nueva** (`JeslyVoiceStore.swift`):
  el chat unificado pasa `AppState.jeslyChatProvider` — hacía
  falta porque `JeslyChatStore.selectedProvider` lee la misma
  clave pero es otro valor en memoria y quedaría viejo si el
  selector nativo cambió el proveedor. La `prepareTalker()` sin
  parámetros se queda (la vista separada la usa).
- **Pill `jesly_chat` retargeteada:** `PillCatalog.swift` sin
  cambio (la definición no codifica el destino); los DOS sitios
  de resolución (`openAgentTarget` y el botón "Chat with JESLY"
  de la tarjeta) llaman a `switchChatProvider(.jesly)` → abre
  `.prompt` con proveedor JESLY. La tarjeta sigue en "Ready · no
  setup needed" y Ajustes sin cambio. La vista vieja `.jeslyChat`,
  `JeslyChatView` y `JeslyChatStore` se QUEDAN (retirada: sesión
  6); grep: 0 destinos `view = .jeslyChat`.
- Sin tocar `JeslyAPIClient.swift` (bug del multipart local;
  remoto: `e495700`), demás proveedores, `LocalChat`,
  propuestas/sesión, hooks, Ajustes → JESLY,
  workflows/habilidades/recordatorios, servidor.
- **VERIFICADA en vivo 2026-11-29 (JC):** push `72003d7c`;
  micrófono con JESLY habla y responde con audio; el botón de
  parar (■) no se veía en el primer reporte, retest de JC:
  **sí funciona**. Sesión 5 CERRADA (falta solo confirmar la
  pill retargeteada con un toque).
- Verificación sin compilar: balance 0 en los 2 archivos
  (el `()` +4 es artefacto preexistente del escáner con
  interpolaciones, idéntico en la base); `switch` de
  `VoiceTalker.Phase` exhaustivos; JESLY solo con
  `state.chatProvider == .jesly`. Detalle y plan de verificación
  en vivo en README-FASE2.md §32.

### Fase 7, sesión 6 — Limpieza: retirada de la vista separada (2026-11-29)

Sesión 5 VERIFICADA en vivo 2026-11-29 (voz unificada; pill
pendiente de confirmar con un toque). Construida en local, sin
push y sin compilar.

- **Borrados (los hace el agente principal con la herramienta
  de borrado, un commit por archivo — NO van por push-files):**
  - `NotchBuddy/Sources/JeslyIsland/Views/JeslyChatView.swift`
    (454 l.)
  - `NotchBuddy/Sources/JeslyIsland/JeslyChatStore.swift` (207 l.)
- **Quitado del código:** caso `.jeslyChat` del enum
  `IslandView` (`IslandTypes.swift`), su rama en el router
  (`IslandViewContent.swift`), su entrada en
  `IslandConst.viewLayouts` (+ el comentario largo de la altura
  330), y su mención en `isTall` (`IslandRootView.swift` — ahora
  solo `.prompt` es siempre alto). `layout(for:)` ya tenía
  respaldo a `.overview`, así que no queda ningún
  `viewLayouts[...]!` (grep: 0).
- **Hallazgo al borrar: `JeslyDroppedFile` vivía en
  `JeslyChatView.swift:448`** y lo usan `AppState`
  (`jeslyPendingAttachments`) y `JeslyDropHandler` — borrar el
  archivo sin moverlo habría roto el build. Se movió verbatim al
  final de `JeslyDropHandler.swift` (su casa natural: es quien lo
  construye). OJO: mientras el borrado no se aplique, el tipo
  está definido 2 veces; tras borrar `JeslyChatView.swift`
  queda 1 sola definición.
- **`prepareTalker()` sin parámetros** (`JeslyVoiceStore`):
  su único llamador era `JeslyChatView:427`, así que se quitó
  con la vista (no hizo falta re-cablear nada). Queda solo
  `prepareTalker(provider:)` con `AppState.jeslyChatProvider`,
  que usa el micrófono unificado.
- **Comentarios:** todas las menciones a `JeslyChatView` /
  `JeslyChatStore` / `.jeslyChat` en `.swift` se reescribieron
  como "la vista separada (retirada en la sesión 6)" — grep
  final: 0 referencias en código (fuera de los 2 archivos a
  borrar). Las menciones en los `.md` se quedan como historia.
  `jeslyChatProvider` (propiedad de `AppState`, el proveedor del
  chat unificado) NO es el caso retirado y se queda.
- **Switches sobre `IslandView`:** `HookServer`,
  `VoiceWakeFilter` y `JeslyProposalStore` tienen `default:` —
  quitar el caso no los rompe. `project.yml` no lista los
  archivos (carpeta `Sources` entera), no necesita cambio.
- Sin tocar: la pill `jesly_chat` (SE QUEDA retargeteada a
  `.prompt` + JESLY, decisión 2 de JC), micrófono unificado y
  chip «Oye JESLY», `JeslyAPIClient.swift` (bug del multipart
  local; remoto: `e495700`), demás proveedores,
  propuestas/sesión, hooks, Ajustes → JESLY, workflows,
  servidor.
- Verificación sin compilar: balance 0 en los 9 archivos
  tocados; grep de referencias 0; `JeslyDroppedFile` 1 definición
  tras el borrado. No se afirma que compila: solo la Mac lo
  confirma. Detalle y plan de verificación en vivo en
  README-FASE2.md §33.
- **ORDEN PARA EL PADRE:** los 2 borrados tienen que ir con el
  push (antes o después da igual, pero los 3 commits antes de
  que JC haga pull): si `JeslyChatView.swift` quedara en el
  remoto, no compilaría — llama a `prepareTalker()` sin
  parámetros, ya quitado — y el tipo `JeslyDroppedFile`
  quedaría duplicado.
- **VERIFICADA en vivo 2026-11-29 (JC: «funciona bien igual»):**
  3 commits (`8360d125` + borrados `4f48fdbc` y `085ffc69`,
  HEAD final `085ffc69`); el chat unificado sigue igual tras
  la limpieza (incl. la pill, que abre el chat nativo).
  Sesión 6 CERRADA.

### Fase 7, sesión 7 — Retest pasos 9–13 + regresión nativa (2026-11-29)

Retest en vivo en el chat unificado, sin construir nada nuevo.

- **Paso 9 (ojos) VERIFICADO 2026-11-29 (JC):** soltar imagen
  en el chat con JESLY → responde correctamente con la imagen
  y sale la insignia **«Vio:»** debajo.
- **Paso 10 (workflows/habilidades/recordatorios) VERIFICADO
  2026-11-29 (JC):** las 3 secciones cargan sin error (listas
  vacías); recordatorio creado «Recuérdame mañana a las 9 que
  revise el fork» → «te avisaré el lunes, 30 de noviembre,
  09:00», fila en pendiente con Hecho/Borrar.
- **Paso 12 (cuentas + resumen diario) VERIFICADO 2026-11-29
  (JC):** cuentas: sin cuentas, carga bien; resumen diario:
  «Ver el de hoy» muestra el informe real (propuestas 0,
  pendientes 1, hoy 0, recuerdos 0). Paso 11 (investigación)
  ya estaba verificado con la lupa.
- **Paso 13 (limpieza) VERIFICADO 2026-11-29 (JC):** regla
  «Siempre» (mac · propuesta) revocada, desapareció de la
  lista. Pasos 9–13 CERRADOS; queda la regresión nativa.
- **HALLAZGO (2026-11-29, en plena regresión):** la isla muestra
  el aviso de actualización de upstream «Ya salió Coucou
  0.7.0 — Tienes la 0.6.2» (Actualizar ahora / Novedades /
  Más tarde). **NO aplicar:** es el Coucou original y
  reemplazaría la app por el upstream sin JESLY — se perdería
  todo el fork en la app instalada. Tocar «Más tarde».
  Pendiente para una sesión futura: desactivar o reorientar el
  chequeo de actualizaciones del fork.
- **Regresión nativa — Ollama VERIFICADO 2026-11-29 (JC):**
  Ollama conectado en Ajustes (`http://127.0.0.1:11434`),
  proveedor Ollama seleccionado en el chat: «hola» →
  respuesta nativa con modelo **qwen3:8b** (sin chip JESLY
  ni «Oye JESLY», nube JESLY visible = es el fork, no el
  Coucou viejo). El «hola» anterior por JESLY · Local
  (Ollama) NO contaba como Ollama nativo. La insignia «Vio:
  gemini / gemini-3.5-flash-lite» del paso 9 confirma visión
  con proveedor y modelo reales.
- **Regresión nativa — Qwen sin clave VERIFICADO 2026-11-29
  (JC):** con proveedor Qwen, «hola» → aviso «Qwen API key
  missing. Configure it in Settings.» (su error de siempre,
  sin respuesta y sin sacar del chat).
- **Regresión nativa — dictado VERIFICADO 2026-11-29 (JC:
  «si lo hace bien»):** con otro proveedor activo, mantener
  el micrófono transcribe en la caja sin que JESLY hable.
- **Regresión nativa — drop con otro proveedor: FALLO REAL
  2026-11-29 (JC):** con Ollama, soltar
  `prueba-contexto-D.txt` pone el chip del archivo arriba
  del chat, pero al preguntar «¿cuál es el animal favorito
  del proyecto?» el modelo responde «No tengo información…
  ya que no se ha proporcionado contexto». **Diagnóstico por
  código:** `chatOpenAICompatible` (y la rama Anthropic)
  solo anteponen el contexto `if conversationMessages.isEmpty`
  — solo en el PRIMER mensaje de la conversación; JC ya había
  dicho «hola» a Ollama antes de soltar el archivo, así que
  el contenido nunca llegó al modelo aunque el chip siga
  visible. Es conducta de upstream, no algo que tocara el
  fork. **ERROR MÍO en la prueba de confirmación:** le dije
  tocar «+» para nueva conversación, pero el «+» de la isla
  abre la vista `.upload` (`IslandRootView:727`); la
  conversación nueva es **Cmd+K** (`IslandWindowController:
  848`, `.islandNewConversation` → `clearConversation`).
  Por eso el retest «dice lo mismo»: el historial nunca se
  limpió. **CONFIRMADO 2026-11-29 (JC: «si respondio bien»):**
  Cmd+K → soltar el archivo ANTES de escribir nada →
  «El animal favorito del proyecto AVENCEX-7 es el colibrí,
  según el contenido del archivo proporcionado.» El
  diagnóstico queda confirmado: el contexto nativo solo
  llega en el primer mensaje de una conversación nueva.
  **Arreglo pendiente (sesión futura):** mandar el contexto
  cuando CAMBIA (como la sesión 4 de la Fase 7 con JESLY),
  no solo con historial vacío. Archivo de prueba D borrado
  del Escritorio.
- **Sesión 7 CERRADA 2026-11-29.** Pasos 9–13 verificados;
  regresión nativa verificada (Ollama, Qwen sin clave,
  dictado, drop con otro proveedor con el fallo documentado;
  Anthropic con clave no probado, sin clave). **Fase 6 y
  Fase 7 CERRADAS.**

### Fase 7, sesión 8 — Fix: contexto nativo cuando cambia (2026-11-29)

Bug verificado en vivo en la sesión 7: soltar un archivo a
mitad de conversación nativa muestra el chip pero el
contenido nunca llega al modelo (solo se anteponía con
`conversationMessages.isEmpty`). Fix en local, SIN push y
SIN compilar: espejo del mecanismo JESLY de la sesión 4 en
`NotchBuddy/Sources/App/ClaudeService.swift` (único archivo
de código).

- `jeslyContextKey(for:)` → `contextKey(for:)` (neutro);
  llamador en `chatJesly` actualizado.
- Nueva `lastNativeContextKey` (marca propia por rama, para
  no mezclar estados JESLY/nativo); reset en
  `clearConversation()` junto a `lastJeslyContextKey`.
- Rama Anthropic y `chatOpenAICompatible`: la guarda pasa de
  `conversationMessages.isEmpty` a «clave distinta de la
  última enviada»; el interior de cada `switch` queda
  verbatim. Si la clave es igual, no se añade nada.
- Semántica de error aceptada (igual que JESLY): la clave se
  guarda antes de la llamada; si falla y se hace
  `removeLast()`, el reintento no reenvía el archivo.
- NO tocado: `chatJesly`, `chatResearch`,
  `chatThroughSubscription` (suscripción CLI: `relayHistory`
  + `readDir`, mecanismo distinto, fuera de alcance),
  `JeslyAPIClient.swift` (diff vacío),
  `JeslyDropHandler.swift`, `FileDropHandler`/`FileDropView`,
  vistas, pills, hooks, `JeslyModels.swift`, `AppState.swift`,
  `project.yml`, workflows.
- Verificación: balance 0 (escáner Swift-aware); 0 restos
  de `isEmpty, let context/ctx` en las dos ramas;
  `contextKey(for:)` 5 expresiones en 3 sitios + 1
  definición; `lastNativeContextKey` 1 decl + 1 reset + 2
  escrituras + 2 lecturas; 0 `showError` nuevos. No se
  afirma que compila: solo la Mac lo confirma. Detalle y
  plan de verificación en vivo en README-FASE2.md §35.

**VERIFICADA en vivo 2026-11-29 (JC: «respondio diciendo
que es un perro llamado rocky»).** El primer intento corrió
con JESLY activo (chip «JESLY · Local (Ollama)») y el modelo
respondió con el contexto viejo D (colibrí): con JESLY, un
.txt no cambia el contexto por diseño («Solo imágenes y
videos») — no era el fix. El segundo intento corrió con
Ollama tras Cmd+K + soltar E: «el flan» (regresión OK). El
tercer intento, sin borrar el chat, soltó F y preguntó por
la mascota → «un perro llamado Rocky»: **el fix funciona**.
Incidencia en el camino: JC probó primero sin haber hecho
el pull — `git log` mostraba HEAD `085ffc6` (sesión 6), sin
`beccaa5a`; tras el pull + build, el paso 2 pasó. Lección:
ante «solo funciona si borras el chat», comprobar el HEAD
antes de diagnosticar el fix. Archivos de prueba E y F
borrados del Escritorio tras la verificación. Paso 3
verificado 19:03 AST («qué día es hoy» sin soltar nada →
respuesta normal, sin reenviar el archivo; el chip seguía
en F). Paso 4 cubierto sin prueba dedicada: el build nuevo
compila y la respuesta de las 19:03 llegó por JESLY en el
build nuevo.

### Fase 7, sesión 9 — Quitar el aviso de actualización a Coucou 0.7.0 (2026-11-29)

JC ordenó quitarlo: la isla mostraba «Ya salió Coucou
0.7.0 — Memory · Tienes la 0.6.2» (Actualizar ahora /
Novedades / Más tarde) y aplicar esa actualización
reemplazaría la app por el Coucou original sin JESLY. El
fork se queda en 0.6.2 a propósito.

Cómo funcionaba: `AppDelegate` → `MacUpdater.shared.start()`
al arrancar (primer `tick` a los 30 s + timer cada hora) →
sin consentimiento, tarjeta de pregunta `.asking`; con
consentimiento, `check()` hacía GET a
`api.github.com/repos/Louis-CFM/coucou/releases` y si había
versión más nueva, `announceIfFree()` abría la tarjeta
`.available` (1 vez/día por versión) y `latest` activaba el
icono azul, `defaultView()` en `.update` y la entrada del
menú. Entradas manuales: interruptor y «Comprobar ahora»
en Ajustes → General → Actualizaciones.

Cambios (solo `NotchBuddy/Sources/App/MacUpdater.swift`, 2
ediciones): `start()` → no-op con comentario (sin tick, sin
timer, sin pregunta, sin fetch); `check(manual:)` →
`return` inmediato antes del `guard` y del fetch (el botón
de Ajustes y el interruptor quedan inertes a propósito).
El cuerpo del fetch queda tras el `return` (inalcanzable,
para una futura reactivación). Con esto `latest` queda en
nil siempre: ni tarjeta, ni icono azul, ni `.update` en
`defaultView()`, ni entrada del menú.

NO tocado: `MacUpdate.swift`, `MacUpdateViews.swift`
(tarjeta y sección de Ajustes quedan, muertas),
`IslandViewContent.swift` (caso `.update`),
`IslandWindowController.swift`, `AppDelegate.swift`,
`WhatsNew.swift`/`WhatsNewViews.swift`/`whats-new.json`
(el «Novedades» local es otro flujo y el fork no cambia de
versión), `JeslyAPIClient.swift` (diff vacío), pills,
hooks, chat, propuestas. No se reorientó el chequeo a los
releases del fork (`jeslyagent/jesly-island`): opción
posterior anotada en §36 — exigiría cambiar owner/repo,
requisito de firma (bundle id y team id de Louis) e
instalación, no solo la URL.

Verificación sin compilar: balance 0 con escáner
Swift-aware en `MacUpdater.swift` (120/120, 9/9, 187/187);
diff solo con las 2 ediciones; llamadores confirmados
(`AppDelegate:374` → `start()`; `MacUpdateViews.swift:133`
→ `check(manual: true)`); `releasesURL` solo dentro del
cuerpo inalcanzable de `check()`. Posibles warnings (no
errores): código inalcanzable tras el `return` y miembros
privados ahora sin uso (`tick`, `askIfFree`,
`announceIfFree`, `timer`). No se afirma que compila: solo
la Mac lo confirma. Plan de verificación en vivo en
README-FASE2.md §36 (que el aviso no aparezca al arrancar,
a los 30 s ni al cabo de un rato; si estaba en pantalla,
desaparece tras reiniciar; «Comprobar ahora» no hace nada).

**VERIFICADA en vivo 2026-11-29 (JC: «no» — el aviso ya no
sale).** Incidencia en el camino: tras el pull (`576f45c1`
confirmado en `git log`) el aviso volvió a salir. Causa: el
proceso que corría era de las 11:35 a.m. (PID 807, ruta
DerivedData del fork) — el Cmd+R no lo había reemplazado —
y su `MacUpdater` viejo seguía con el timer horario. El
Coucou viejo (`/Applications/Coucou.app`) NO estaba
corriendo (descartado por `ps aux`). Solución: `kill 807` +
Cmd+R en Xcode; tras el relanzamiento limpio, el aviso ya
no aparece. Lección: ante un aviso que reaparece con el
fix ya pusheado, comprobar con `ps aux` la hora de inicio
del proceso antes de diagnosticar el código — un Cmd+R no
siempre reemplaza la instancia que corre.

## Prueba «Oye JESLY» en vivo — VERIFICADA 2026-11-29

Último paso sin probar de la Fase 6. Todo en `~/Downloads/jesly-ia` (el servidor, no el fork).

Instalación: `brew install python@3.12 portaudio` → venv 3.12 → `pip install -r services/wake-word/requirements.txt` (pin roto: `vosk>=0.3.45` no existe para macOS arm64 + 3.12; cambiado a `vosk==0.3.44`, cambio local sin commitear) → modelo pequeño `vosk-model-small-es-0.42` → `bash scripts/arrancar-wake-word.sh` (PID 14567, 19:33 AST).

Vosk pequeño NO puede con el nombre: en archivo lo transcribe «es el y», «explica», «incumplimiento»… y alucina palabras del silencio («calculadora gratuita…»). Variantes añadidas al detector (`detector.py`, cambio local sin commitear): `es el y|es el i|esly|esli`. El arreglo casaba en archivo pero en vivo nunca despertó (wakeCount 0; el pitido que oyó JC no era del demonio — el log no tenía línea de despertar).

Modelo grande `vosk-model-es-0.42` (1.4 GB, WER 7.50/5.84 frente a 16.02/11.21; ~4 GB de RAM): lo oye como «jesse» (toma 2) y «jess» (toma 3, parcial «jéssica») — raíz estable «jess». Detector con `jesse|jess|jessica`. Cambio de modelo: `mv vosk-es vosk-es-small && mv vosk-es-large vosk-es` (el pequeño queda de respaldo). `--test-wav` con el grande: «¡Oye JESLY!» + ciclo OK (50.1s, transcrito 40, respuesta 398, hablado).

VERIFICADA en vivo 2026-11-29: primer despertar en vivo 20:23:13 (#1) con el modelo grande + detector corregido; ciclo completo (grabado 2.0s, transcrito 40, respuesta 403, hablado, 46.0s). En silencio, JC: «me respondió bien». Con ruido de fondo las respuestas salían de otro tema (Amara, Sobremar): el STT y el chat se verificaron por separado y están bien (STT: «¿Qué hora es?» exacto en 1s; chat por texto: «No tengo acceso a la hora actual») — era el audio de fondo colándose en la grabación.

Hallazgo al cierre: el chat no sabe la hora (el modelo nunca recibe la fecha/hora). Fix aplicado en el servidor: `timeAnswer()` en `apps/api/src/personal/digest.ts` + intercept en `apps/api/src/routes/chat.ts` (mismo patrón que «buenos días»): «¿qué hora es?» → «Son las 8 y 33 de la noche.» (reloj del servidor, zona America/Santo_Domingo); también «¿qué día es hoy?». «¿Qué hora es la reunión?» sigue yendo al modelo. Probado en simulación (Node). VERIFICADO por voz 2026-11-29 (JC: «me respondió bien con la hora actual»). Incidencia en el camino: la primera versión del detector solo aceptaba «¿qué hora es?» exacto y la pregunta de JC por voz fue al modelo, que se negó diciendo que está especializado en sus proyectos. Se amplió el detector a las formas naturales (dame/dime la hora, me puedes dar/decir la hora, tienes la hora, la hora, qué hora es ahora mismo…); «¿qué hora es la reunión?» sigue yendo al modelo.

Demonio al cierre: corre con el modelo grande (reiniciado 20:22:51). Cambios locales sin commitear en `jesly-ia`: `requirements.txt` (vosk==0.3.44), `detector.py` (variantes), `apps/api/src/personal/digest.ts` + `apps/api/src/routes/chat.ts` (hora/fecha). Scripts de diagnóstico en /tmp de la Mac: `grabar-prueba.py`, `que-oye-vosk.py`, `grabar-pregunta.py`. Nota: `arrancar-wake-word.sh` solo espera 3 s a /status; el modelo grande tarda ~30 s en cargar — si dice FALLO, esperar y comprobar con curl.

## Fix Ejecutar — cuerpo `{"task": ...}` que faltaba (2026-11-29)

Bug real (lectura de código, ambos lados): el botón Ejecutar siempre daba 400. El servidor exige cuerpo `{"task": "<instrucción>"}` en `POST /v1/tasks/:id/execute` (400 sin él), pero la isla mandaba `jsonBody: [:]` para todas las acciones. Contrato del servidor: solo `planificada`, agente `mac`, sin parche (409 si no); crea rama `jesly-test/<corto>` + worktree, corre el agente `mac` confinado al worktree y commitea como "JESLY (agent)" (→ `aplicada`); si no escribe nada, `applied:false`, rama borrada, sigue en `planificada`; si el run falla, 503, sigue en `planificada`; main nunca se toca.

Fix (2 archivos): `JeslyAPIClient.proposalAction` gana `instruction: String? = nil` y solo con `.execute` e instrucción no vacía manda `["task": instruction]`; si no, cuerpo vacío y el servidor responde su 400 (nunca se inventa texto). `JeslyProposalStore.act` pasa `task.proposal` cuando la acción es `.execute`. Las demás acciones intactas. El multipart de `transcribe` NO se tocó (fix `e495700` intacto, verificado por lectura).

Verificación en local: balance 0 con escáner Swift-aware en los 2 archivos; greps: único llamador variable de `proposalAction` es `act`; `["task": ...]` solo en `proposalAction`; el store pasa `task.proposal` solo para `.execute`. Sin compilar: no se afirma que compila.

Verificación en vivo (plan en README-FASE2.md §38): crear propuesta de prueba sin parche por curl, Permitir en la isla, Ejecutar (tarda minutos), comprobar rama `jesly-test/<corto>` + worktree con el archivo nuevo + commit de JESLY (agent) + main intacto, y Revertir borra rama + worktree.

VERIFICADO en vivo 2026-11-29 (commit `3c117121`): propuesta `c57ddabb` → aplicada, rama `jesly-test/c57ddabb`, commit `fa6114c0` de JESLY (agent), archivo con «Ejecutar funciona.» (18 bytes, sin salto final) en el worktree, main intacto en `3e2a59d`; Revertir borró rama + worktree (lista vacía). Incidencias: primer toque 400 por correr el build viejo (misma trampa que la sesión 9); la petición de Ejecutar tarda minutos y la isla deja de esperar a los 60 s (timeout de URLSession) aunque el servidor termina — defecto cosmético pendiente: timeout largo para Ejecutar.

## Timeout de Ejecutar — 600 s solo para `.execute` (2026-11-29)

Problema verificado en vivo con `c57ddabb`: la petición Ejecutar expiraba a los 60 s (timeout por defecto de URLSession) mientras el run del agente tarda minutos; la tarjeta mostraba "La API de JESLY no responde" (`send()` convierte cualquier error de URLSession en `serverUnreachable`) aunque el servidor terminaba bien y el poller mostraba la tarea aplicada. Solo cosmético, pero confunde.

Fix (1 archivo, 1 función): `JeslyAPIClient.proposalAction` construye la petición como `var urlRequest` y solo con `.execute` fija `urlRequest.timeoutInterval = 600`. Las demás acciones quedan en 60 s. Store, tarjeta, poller y `send()` sin tocar. El multipart de `transcribe` NO se tocó (fix `e495700` intacto, verificado por lectura).

Verificación en local: balance 0 con escáner Swift-aware (`JeslyAPIClient.swift`); grep: único `timeoutInterval` en todo el árbol `JeslyIsland`; `send()` sin tocar. Sin compilar: no se afirma que compila.

Verificación en vivo (plan en README-FASE2.md §39): crear propuesta de prueba sin parche por curl, Permitir en la isla, Ejecutar y vigilar la tarjeta pasado el minuto: sin error "API no responde" a los 60 s, el spinner sigue, la tarea pasa a aplicada; luego Revertir borra rama + worktree. Si el error sale a los 60 s, comprobar el HEAD antes de diagnosticar (misma trampa que las sesiones 9 y 38: instancia vieja corriendo).

**Resultado (verificado por el log de la API, 2026-11-29, propuesta `5944b960`):** tres ejecuciones. #1 (02:25:12) → **200 en 124,5 s**: la isla esperó más de 60 s sin el error — **timeout VERIFICADO**. #2 (02:25:44, en paralelo) → **503 en 121,8 s** («git falló sin mensaje»): JC tocó Ejecutar dos veces; el segundo run chocó con el primero (`createTestBranch` borra la rama+worktree del run en curso). #3 (02:34:08) → **200 en 298,9 s**: el timeout de 600 s aguantó un run de ~5 min. Pendiente: confirmar en la tarjeta si la tarea quedó `aplicada` y Revertir. Seguimiento: bloquear Ejecutar mientras trabaja (doble toque) — sin sesión asignada.

## Renombre a "Jesly Agent" (2026-11-29, sin pushear, sin compilar)

Decisiones de JC (2026-11-29, firmes): 1) firmado ad-hoc, sin cuenta de desarrollador (no se publica JESLY por ahora); 2) sin contenedores CloudKit (iCloud sin usar); 3) la app se llama "Jesly Agent" en vez de "Coucou". El BUNDLE ID SE QUEDA (`fr.louisraille.*`): cambiarlo borraría preferencias y reglas "Siempre" (UserDefaults por bundle id). Solo cambia el NOMBRE visible.

Cambio (4 archivos):
- `NotchBuddy/project.yml:178`: `PRODUCT_NAME: Coucou` → `Jesly Agent` (solo el target principal `NotchBuddy`). El esquema sigue `NotchBuddy`.
- `scripts/cloud-test-build.sh`: `APP` → `.../Jesly Agent.app`; nota DORMIDO (exige Developer ID + CloudKit, ambos declinados); `PROFILE_NAME`/`CONTAINER` de Louis documentados como no usados.
- `scripts/dev-install.sh`: `BUILT`/`TARGET` → `Jesly Agent.app` (también `~/Applications`), `pgrep`/`pkill -x "Jesly Agent"`, glob de viejos builds entrecomillado (`.../*/"Jesly Agent.app"`), ecos → "Jesly Agent". La guarda de bundle id se queda (la App Store sigue siendo `Coucou.app`, ya no choca por nombre).
- `scripts/release.sh`: `APP`/`ZIP` → `Jesly Agent.app`/`.zip`, título y notas → "Jesly Agent $VERSION"; nota DORMIDO (exige Developer ID + notarización + iCloud; `--repo Louis-CFM/coucou` sigue apuntando al upstream).

NO tocado a propósito: targets `CoucouAppStore` (:268), `CoucouPhone` (:355), `CoucouWidgets` (:413), `CoucouNotificationContent` (:462); bundle id; entitlements CloudKit; `CFBundleDisplayName` (ya `JESLY`); esquema `coucou://`; Keychain; código Swift (`JeslyAPIClient.swift` sin tocar). Con el nombre viejo y sin efecto: `Casks/coucou.rb`, descripciones "generated by Coucou.app" en `HookServer.swift`, fixtures `Coucou.app` en `tests/MacUpdateTests.swift` (actualizador neutralizado en sesión 9), `DERIVED=.../CoucouDev` en dev-install.sh.

Verificación en local: grep `Coucou.app` = 0 en los 4 archivos tocados (salvo el comentario de dev-install.sh sobre la App Store); bundle id sin cambios; `bash -n` OK en los 3 scripts; glob probado contra directorios reales en /tmp (casa Debug y Release); YAML parse OK con PyYAML, sin tabs. Sin compilar: no se afirma que compila.

Verificación en vivo (plan en README-FASE2.md §8): pull + build; el `.app` debe ser `Jesly Agent.app`; los diálogos de permisos deben decir "Jesly Agent"; las reglas "Siempre" y la clave guardada deben seguir ahí (bundle id intacto).

## Fase 7, sesión 10 — Pills propias: agentes para trabajos específicos, con historial (2026-11-29, pusheado `a463f6ef`; verificado parcial en vivo)

Decisión de JC (2026-11-29): las 9 pills del catálogo se quedan todas y se crea en Ajustes (no en la isla) la función de pills propias: cada una es un AGENTE para un trabajo específico y GUARDA todo lo que se haga con él.

Diseño v1 (solo fork, sin servidor):
- Modelo `JeslyCustomAgent` (nuevo, en CoucouKit: `PillCatalog` también vive ahí y los targets de iPhone compilan CoucouKit sin JeslyIsland): id UUID, name, color (paleta fija de 6 hueso/neutros), `trabajo` (instrucciones), `mostrar`, `funciona`. Claves UserDefaults en el modelo: `com.jesly.island.customAgents`, `...customAgentHistories`, `...activeCustomAgent`.
- Store `JeslyCustomAgentsStore` (nuevo): CRUD en UserDefaults JSON (patrón `AlwaysRule`) + historial por agente; cada cambio recarga las pills (`loadIntegrationTasks`); al borrar un agente se borra su historial; `start()` en `AppDelegate.setupIsland` (recarga pills + restaura el historial del activo al relanzar).
- Catálogo fusionado: `all` NO cambia (lo usa la vista previa del iPhone); `allMerged` = `all` + propias visibles (`custom_<uuid>`, categoría .agent) alimenta a `available` y `definition(for:)` — por eso los ids `custom_*` sobreviven al filtro de `loadIntegrationTasks`. Máximo de 4 activas intacto (las propias cuentan igual).
- Abrir: tocar la pill → `setActiveCustomAgent(id)` + `switchChatProvider(.jesly)`. El `trabajo` va como system: `JeslyAPIClient.chat` gana `system:` opcional y solo con system cambia el cuerpo a `messages` (`routes/chat.ts` lo acepta; sin campo `system` suelto); sin agente, cuerpo `message` de siempre. Chip "Agente: <nombre>" junto al chip de proveedor, con X para volver al chat general. Agente apagado: aviso claro, sin llamar a la API y sin `showError`. Lupa y drop como con JESLY (la lupa no usa el `trabajo`); micrófono con agente = ciclo completo (`VoiceTalker.system` + `prepareTalker(provider:system:)`).
- Historial POR AGENTE (UserDefaults JSON, tope 100 mensajes): se guarda al terminar cada intercambio (chat, investigación, voz) y al cambiar de agente; cambiar de agente cambia el historial visible; el general se guarda en memoria (`stashedGeneralHistory`) y vuelve al desactivar (decisión 4 de la Fase 7 intacta: el eje es por agente, no por proveedor). Cmd+K con agente activo borra también su historial guardado. El activo persiste entre relanzamientos.
- Ajustes → JESLY → "Mis agentes": crear (nombre + color + trabajo), editar, borrar (con confirmación); toggles "Mostrar" y "Funciona" por agente.

Archivos (3 nuevos + 9 tocados): nuevos `CoucouKit/JeslyCustomAgent.swift`, `JeslyIsland/JeslyCustomAgentsStore.swift`, `JeslyIsland/Views/JeslyCustomAgentsViews.swift`; tocados `CoucouKit/PillCatalog.swift`, `App/AppState.swift`, `JeslyIsland/Api/JeslyAPIClient.swift`, `App/ClaudeService.swift`, `JeslyIsland/Voice/VoiceTalker.swift`, `JeslyIsland/JeslyVoiceStore.swift`, `App/IslandViewContent.swift`, `App/SettingsView.swift`, `App/AppDelegate.swift`. NO tocado: las 9 pills, propuestas/tarjeta, hooks, workflows, servidor, bundle id, entitlements, `project.yml`.

Verificación en local: balance 0 Swift-aware en los 12 archivos; grep: 1 definición de cada tipo nuevo; `"messages"` solo en la rama con system; `system:` solo desde `chatJesly` y el talker; 0 `showError` nuevos. Los hits en `JeslyChatView.swift:427` y `JeslyChatStore.swift:137` son los archivos locales viejos, borrados del remoto en la sesión 6 (fuera del build). Sin compilar: no se afirma que compila.

Verificación en vivo (plan en README-FASE2.md §40): crear "Prueba Ventas" (trabajo: responder empezando por "VENTAS:"), activarla en Active pills, abrirla desde la isla, comprobar el chip y la respuesta con "VENTAS:", cambiar al general y volver (historial guardado), apagarla (tarjeta "Pausado" + aviso al enviar), borrarla (pill e historial desaparecen); regresión del chat JESLY sin agente.

**Resultado parcial en vivo 2026-11-29 (JC, 23:19–23:25 AST):** JC creó el agente «Revisor Infinite Smells» con las instrucciones de revisar la tienda (https://infinite-smells-gmss.vercel.app) y le pidió que la revisara — **funcionó: le entregó un informe de estado con lo roto y lo que funciona**. JC paró ahí el trabajo de JESLY («no vamos a seguir con jesly»). Pendientes sin verificar: historial al reabrir el agente, toggle Pausado, borrado del agente y la regresión del chat general. Esta nota queda solo en local hasta la próxima sesión (no se pushea ahora).

## Fase 7, sesión 11 — UNA sola pill JESLY (2026-11-30, sin pushear, sin compilar)

Decisión de JC (2026-11-30): hoy hay tres pills JESLY — JESLY (propuestas), JESLY Chat y JESLY Voz — y las tres tienen que ser LO MISMO: una sola pill JESLY.

Diseño v1 (solo fork, sin servidor):
- La pill única es `jesly_propuestas` (id intacto: Ajustes guardados, poller y tarjeta no se tocan). `jesly_chat` y `jesly_voz` salen de `PillCatalog.all`: el catálogo pasa de 9 pills a 7 + las propias de la sesión 10. Máximo de 4 activas intacto (JESLY ocupa 1 sitio en vez de 3).
- Tocar la pill JESLY abre el chat nativo con proveedor JESLY: el `case "jesly_chat"` de `openAgentTarget` (flecha ↗) y el botón "Chat with JESLY" de la tarjeta pasan a `jesly_propuestas`. El chat ya es el sitio único (micrófono, lupa, drop, chip "Oye JESLY").
- Las propuestas NO se pierden: la tarjeta de permiso/sesión se sigue abriendo sola (`JeslyProposalStore.syncIsland`, sin tocar). La voz NO se pierde: `JeslyVoiceStore` y el micrófono del chat intactos; solo se quita `jesly_voz` como puerta.
- `SettingsView.pillRow`: fuera el bloque `if def.category == .ai` entero — ya no hay pills `.ai` (la única puerta de JESLY es `.agent` y no pide clave).
- `statusLabel`: la guarda `task.id == "jesly_chat"` ("Ready · no setup needed") pasa a `jesly_propuestas`.

Verificado por lectura: los ids viejos guardados se podan solos (`AppState.loadIntegrationTasks` filtra `activeIntegrations` contra el catálogo). El poller no cambia (id intacto). **Contador: la pill JESLY NO tiene badge hoy** — nadie llama a `setPillBadge` para `jesly_propuestas` (solo GitHub y los hooks); el conteo vive solo en la cabecera de la tarjeta ("1/N", `totalCount` → `JeslyProposalCardView:55-56`), sin tocar. **Detalle conocido (preexistente):** el punto de estado de la tarjeta es rojo (`isConfigured` devuelve false por defecto) aunque la etiqueta diga "Ready · no setup needed" — la misma contradicción que tenía `jesly_chat`; queda anotado para después.

Archivos (3 tocados): `CoucouKit/PillCatalog.swift` (quitan `jesly_voz` y `jesly_chat`), `App/IslandViewContent.swift` (3 retargeteos: `openAgentTarget`, `statusLabel`, botón "Chat with JESLY"), `App/SettingsView.swift` (fuera el bloque `.ai`). NO tocado: `jesly_propuestas` como id, propuestas/tarjeta, hooks, workflows, servidor, pills propias (`custom_*`), bundle id, entitlements, `project.yml`, `JeslyVoiceStore`/`VoiceTalker`.

Verificación en local: balance 0 Swift-aware en los 3 archivos; grep: 0 hits de `jesly_chat` / `jesly_voz` en Swift (restos solo en comentarios históricos de docs, fuera del build); 1 definición de la pill JESLY. Sin compilar: no se afirma que compila.

Verificación en vivo (plan en README-FASE2.md §41): Ajustes → Active pills con UNA sola JESLY (las viejas desaparecen y liberan 2 sitios); tocar la pill abre el chat con JESLY + micrófono y chip "Oye JESLY"; propuesta de prueba → la tarjeta se abre sola; "Oye JESLY" responde; regresión: pill propia abre su agente, chat sin agente igual, GitHub/Vercel intactos.

## Fase 7, sesión 12 — El principal puede ser CUALQUIER pill (2026-11-30, sin pushear, sin compilar)

Decisión de JC (2026-11-30): el selector de pill Principal en Ajustes solo muestra 3 (VS Code, Cursor, Codex) y quiere poder elegir CUALQUIERA de la lista como principal.

Causa (verificada por lectura): la restricción era la categoría `.workspace`, en CUATRO sitios (no tres): (1) el Picker de `SettingsView.swift:621`; (2) el `init` de `AppState` (~694) al restaurar el `mainPill` guardado; (3) la validación en `AppState.loadIntegrationTasks` (~824); (4) `AppState.setMainPill` (~853). Las `.workspace` son solo 3: VS Code, Cursor, Codex.

Diseño v1 (solo fork, sin servidor):
- Picker: TODAS las disponibles no-comingSoon, todas las categorías, en el orden del catálogo — JESLY (`.agent`), GitHub/Vercel (`.service`) y las propias `custom_*` (ya en `available` vía `allMerged`). Texto del Picker sin cambiar.
- `setMainPill`, `loadIntegrationTasks` e `init`: aceptan cualquier pill del catálogo no-comingSoon; el fallback `defaultMainPillId` (`integration_claude`) se queda para ids guardados que ya no existen.
- El significado de principal no cambia: siempre activa, nunca en `activeIntegrations`, `focusId` cae a ella. Máximo de 4 activas intacto.

Verificado por lectura: `DemoEngine` usa `mainPillId` solo como id de tarea (sin categoría); `removeTask`, `pillRow` y `toggleIntegration` comparan por id; `sortTasksByCatalog` solo ordena; `agentSessionActive` solo deja sin ticker a un principal `.service` (correcto). Los demás `.workspace` (`IntentParser`, `SharedSessions`, sección de Ajustes) no tocan el principal.

Archivos (2 tocados): `App/SettingsView.swift` (Picker sin filtro `.workspace`), `App/AppState.swift` (init, validación de `loadIntegrationTasks`, `setMainPill`, comentario de `removeTask`). NO tocado: máximo de 4 activas, `allMerged`, propuestas/tarjeta, hooks, workflows, servidor, bundle id, entitlements, `project.yml`, `DemoEngine`, `sortTasksByCatalog`.

Verificación en local: balance 0 Swift-aware en los 2 archivos; grep: 0 restos del filtro `.workspace` en el Picker, `setMainPill` y las validaciones; el Picker lista las 7 estáticas + las propias. Sin compilar: no se afirma que compila.

Verificación en vivo (plan en README-FASE2.md §42): Principal lista TODAS las pills; elegir JESLY como principal (etiqueta "Main", siempre activa); persiste al relanzar; cambiar a otra y volver sin errores; regresión: máximo de 4 activas, propuestas se abren solas, chat y "Oye JESLY" intactos.

## Fase 8, pill Jesly Code — manos en la Mac con carpetas enlazadas (2026-11-30, sin pushear, sin compilar)

Decisiones de JC: (1) darle manos a JESLY como Claude Code → pill "Jesly Code"; (2) modo DIRECTO en el principal (sin rama de prueba); (3) primera prueba en Infinite Smells; (4) CAMBIO DE ALCANCE: la pill NO lleva un repo fijo — JC enlaza CARPETAS desde el chat y cada carpeta se trabaja por separado, sin mezclar temas ni contextos.

Contrato del servidor (leído, no inventado): modo directo ya existe en `jesly-ia` (`execute-direct` + `revert-direct`); `POST /v1/tasks` crea la propuesta en espera SIN disparar run (el run es el execute); `POST /v1/chat` con `tools: true` corre `chatWithTools` (solo lectura). `JESLY_ALLOWED_DIRS` es comma-separated; JC ya añadió Infinite Smells.

Diseño v1 (solo fork, sin servidor): pill estática `jesly_code` (`.agent`, hueso, no activa por defecto). Jesly Code es un agente INTEGRADO (`JeslyCustomAgent.jeslyCode`, id `"jesly-code"`): `agent(id:)` lo resuelve para que el chip, la voz y la restauración lo vean como un agente más, sin tocar la lista persistida (no aparece en Mis agentes). Carpetas enlazadas (`JeslyCodeFolder` + `JeslyCodeFoldersStore`, patrón sesión 10): UserDefaults JSON, siembra una sola vez de Infinite Smells; Ajustes → JESLY → GroupBox "Carpetas enlazadas" (ruta + Examinar con NSOpenPanel + nombre + Añadir, borrar por fila). La isla NO valida JESLY_ALLOWED_DIRS: fuera de la lista, el execute-direct da 400 y se muestra tal cual. Historial AISLADO por carpeta (tope 100, clave `com.jesly.island.codeFolderHistories`): `setActiveCodeFolder` guarda el saliente y carga el entrante; `setActiveCustomAgent`/`saveActiveAgentHistory`/`restoreActiveAgentHistory` se ramifican por carpeta; al salir vuelve el general; Cmd+K borra el historial de la carpeta activa. El system prompt nombra SU carpeta; sin carpeta, el modelo explica cómo enlazar una. Chrome del chat: chip "Agente: Jesly Code" + chip de la carpeta activa (Menu para cambiar). Botón "Crear propuesta" (solo con carpeta + último mensaje del asistente): título = primera línea (tope 80), propuesta = texto completo (tope 20 000); `createTask` manda exactamente `{title, kind: "propuesta", agent_id: "mac", proposal}`; el id entra en el set directo CON su carpeta. `JeslyDirectTasks` (ids + id → ruta): en `act`, `.execute`/`.revert` con id en el set → `proposalActionDirect` (`"<acción>-direct"`, execute con `{task, repo}` y timeout 600 s); al revertir o descartar, sale del set. La tarjeta muestra "Directo · <carpeta> · sin commitear".

Archivos (2 nuevos + 10 tocados): nuevos `JeslyIsland/JeslyCodeFoldersStore.swift` y `JeslyIsland/Views/JeslyCodeFoldersViews.swift`; tocados `CoucouKit/JeslyCustomAgent.swift` (integrado + system por carpeta), `CoucouKit/PillCatalog.swift` (pill), `App/AppState.swift` (carpeta activa, `setActiveCodeFolder`, `activeAgentSystemPrompt`, ramificación), `App/AppDelegate.swift` (arranque), `App/SettingsView.swift` (GroupBox), `App/IslandViewContent.swift` (caso pill, etiqueta, botón tarjeta, chip carpeta, botón Crear propuesta, `prepareTalker`, Cmd+K), `App/ClaudeService.swift` (system + `tools: true`), `JeslyIsland/Api/JeslyAPIClient.swift` (`chat(tools:)`, `createTask`, `proposalActionDirect`), `JeslyIsland/JeslyProposalStore.swift` (`JeslyDirectTasks`, ruta en `act`), `JeslyIsland/JeslyCustomAgentsStore.swift` (integrado en `agent(id:)`, restore por carpeta), `JeslyIsland/Views/JeslyProposalCardView.swift` (insignia + feedback). NO tocado: máximo de 4 activas, `allMerged`, propuestas en rama, hooks, workflows, bundle id, entitlements, `project.yml`, servidor.

Verificación en local: balance 0 Swift-aware en los 13 archivos; grep: 1 definición de la pill `jesly_code`; `proposalActionDirect` solo desde `act()` bajo el set directo; `createTask` con los 4 campos exactos; `infinite-smells` solo en la siembra. Sin compilar: no se afirma que compila.

Verificación en vivo (plan en README-FASE2.md §43): pill activable; carpeta Infinite Smells sembrada; añadir/borrar carpeta; chat con chips; lectura de la tienda; Crear propuesta → tarjeta sola → Ejecutar directo en el principal (verificar con `git status`/`git diff`); Revertir limpia; cambio de carpeta sin mezclar historiales; regresión: chat general, pill propia, propuestas en rama, "Oye JESLY".

## Sesión 13 — La respuesta en vuelo ya no cae en el agente nuevo (2026-11-30, sin pushear, sin compilar)

Reporte de JC (2026-11-30): al cambiar de agente, el chat muestra los mensajes del otro agente, en AMBOS sentidos y acumulándose.

Causa (verificada por lectura): el cambio de agente estaba bien (`setActiveCustomAgent` guarda el saliente y carga el entrante). La fuga era la respuesta EN VUELO: el `Task` de `sendMessage` (`ClaudeService.chat` → `chatJesly` / investigación / nativo) completaba con `chatHistory.append(...)` + `saveActiveAgentHistory()` sin comprobar si el agente activo seguía siendo el que preguntó. Con Ollama ~17 s y la voz 46-50 s, JC cambia de agente mientras carga y la respuesta aterriza en el chat visible del nuevo y se guarda bajo él.

Diseño v1 (solo fork, sin servidor): captura al ENVIAR + enrutado al completar. `sendMessage` captura agente/carpeta en el mismo turno que el mensaje del usuario y los pasa a `chat()`, que los hila a sus 5 ramas; la voz captura al parar de grabar. Cápsula única `AppState.appendChatReply(_:fromAgent:folder:)` (espejo `removeChatReply` para el marcador de streaming): mismo agente/carpeta → visible + guardar como hoy; otro → su historial GUARDADO (aparece al reabrirlo); preguntó el general y ahora hay agente → `stashedGeneralHistory`. Los errores también se enrutan igual; el error de crear propuesta va con LA carpeta de la propuesta. Stores con `appendHistory` (carga, append, guarda, tope 100) y `removeHistoryMessage`; el mensaje guardado lleva su `id` (opcional con default: los historiales viejos decodifican igual) para que la final del stream sustituya al marcador guardado sin duplicar. Streaming: marcador solo si el contexto no cambió, parciales solo si sigue siendo el que preguntó, final por id en su historial, y en error el marcador se quita de donde preguntó. Sin cambio de agente, el caso normal queda idéntico.

Archivos (5 tocados): `App/AppState.swift` (`appendChatReply`, `removeChatReply`), `App/ClaudeService.swift` (parámetros `askedAgent`/`askedFolder` en `chat` y las 5 hojas; enrutado en suscripción, JESLY, investigación, stream, no-streaming y `handleChatResult`), `App/IslandViewContent.swift` (captura en `sendMessage`, voz, error de crear propuesta), `JeslyIsland/JeslyCustomAgentsStore.swift` y `JeslyIsland/JeslyCodeFoldersStore.swift` (`id` en el mensaje guardado, `appendHistory`, `removeHistoryMessage`). NO tocado: `setActiveCustomAgent`, `setActiveCodeFolder`, catálogo, pills, `saveActiveAgentHistory`, `conversationMessages`, `DemoEngine`, servidor.

Verificación en local: balance 0 Swift-aware en los 5 archivos (controles: 2 no tocados también en 0); grep: 1 definición de cada helper; 0 llamadas internas sin los parámetros nuevos; único caller de `chat(` es `sendMessage` con captura; los `chatHistory.append` que quedan son síncronos (mensaje del usuario, avisos de apagado) y el marcador con guarda. Sin compilar: no se afirma que compila.

Verificación en vivo (plan en README-FASE2.md §44): mensaje en A, cambio a B antes de la respuesta → la respuesta de A no aparece en B y sí al volver a A; repetir al revés; lo mismo con voz si es simple; con Jesly Code, entre carpetas; regresión: chat normal (texto, investigación, voz) idéntico, general sin agente igual, propuestas se abren solas.

## Sesión 14 — la pill JESLY sale del agente (2026-11-30, sin compilar)

Reporte JC: dijo «hola» en el chat del agente Revisor Infinite Smells, entró al chat de JESLY y apareció la misma conversación. Causa: la pill JESLY y el botón «Chat with JESLY» solo cambiaban el proveedor (`switchChatProvider`), sin salir del agente activo — el general nunca se abría. Arreglo (2 líneas en `App/IslandViewContent.swift`): `setActiveCustomAgent(nil)` antes de `switchChatProvider(.jesly)` en los dos sitios (pill en `openAgentTarget` y botón de la tarjeta). Eso guarda el historial del agente/carpeta y restaura el general.

Verificación en local: balance 0 Swift-aware; grep: 3 sitios `setActiveCustomAgent(nil)` (pill JESLY, botón, X del chip); los caminos de agente siguen con su id. Sin compilar: no se afirma que compila.

Verificación en vivo (plan en README-FASE2.md §45): «hola» en el agente → pill JESLY → el general no lo muestra; volver al agente → sigue ahí; lo mismo con el botón; regresión: entrar/salir varias veces sin mezclar, sesión 13 igual.

**Resultado en vivo 2026-11-30 (JC): VERIFICADO.** «Los chats quedan limpios cuando escribo en el del otro».

## Fix build Fase 8: `JeslyCustomAgent` Sendable (2026-11-30, sin compilar)

El build en la Mac falló con `static property 'jeslyCode' is not concurrency-safe because non-'Sendable' type 'JeslyCustomAgent' may have shared mutable state` (Swift 6 del target; el `swiftc -typecheck` suelto no lo ve porque compila en modo Swift 5). Causa: la pill añadió `static let jeslyCode` y el struct tiene solo `var` (no Sendable). Arreglo: `public struct JeslyCustomAgent: Codable, Identifiable, Equatable, Sendable` — todos sus campos (String, Bool, Date) ya son Sendable, así que la conformidad es correcta. No hay otros `static let` de tipos propios en los archivos nuevos (el store solo tiene Strings y el `shared` con @MainActor).

## Fix build sesión 13: init explícito de `ChatMessage` con `id` (2026-11-30, sin compilar)

El build en la Mac falló con `extra argument 'id' in call` en `JeslyCustomAgentsStore.swift:152` y `JeslyCodeFoldersStore.swift:171` (y lo mismo en `ClaudeService.swift:826`, el final del stream). Causa: la sesión 13 reconstruye el mensaje con su id guardado (`ChatMessage(id: ...)`), pero el init por miembros no acepta `id` (`let id = UUID()` con default). Arreglo: init explícito en `ChatMessage` (`AppState.swift`) con los 7 labels que usan todos los sitios (`id` con default `UUID()`, resto igual). Verificado por grep: todos los `ChatMessage(...)` del target usan solo esos labels.

## Sesión 15: el chat general de JESLY persiste su historial (2026-11-30, sin compilar)

Reporte JC: el general salía en blanco en cada relanzamiento mientras el agente Revisor mostraba su historial viejo (ese era el comportamiento correcto). Causa: el general nunca se guardaba en UserDefaults (`stashedGeneralHistory` es solo memoria). Arreglo: clave `com.jesly.island.generalChatHistory` + `saveGeneralHistory`/`generalHistory`/`clearGeneralHistory` en `JeslyCustomAgentsStore` (reutiliza `SavedChatMessage`, tope 100); `AppState` persiste el general al apartarlo en `setActiveCustomAgent` (y al volver con el stash vacío —relanzamiento con agente activo— lo carga de lo guardado), en `saveActiveAgentHistory` sin agente, lo restaura en el `init` si no hay agente activo, y lo persiste en `appendChatReply`/`removeChatReply` en vuelo (la final sustituye al marcador por id, como en los agentes); Cmd+K sin agente borra también el general guardado. Sin tocar: swap, `setActiveCodeFolder`, catálogo, pills, `conversationMessages`, historiales de agentes/carpetas.

Verificación en local: balance 0 Swift-aware en los 3 archivos; grep: `saveGeneralHistory`/`generalHistory` en los 4 sitios (stash, saveActiveAgentHistory, init, en vuelo); ningún otro `chatHistory =` sin cubrir para el general. Sin compilar: no se afirma que compila.

Verificación en vivo (plan en README-FASE2.md §46): general → relanzar → sigue; agente ↔ general sin mezclar; en vuelo al general sin duplicar; Cmd+K en general y relanzar → en blanco; regresión sesiones 13 y 14.

**Resultado parcial en vivo 2026-11-30 (JC):** punto 2 VERIFICADO («los chats quedan limpios cuando escribo en el del otro»). Pendientes: relanzar, en vuelo al general sin duplicar, Cmd+K.

## Sesión 16: punto rojo/verde en «Oye JESLY» y menú en el chip del agente (2026-11-30, sin compilar)

Pedido JC (con captura): quitar el texto «Escucha en pausa» del chip «Oye JESLY» (el estado solo con el punto: verde cuando escucha, rojo cuando no) y que el chip del agente sea un menú como el de proveedores/carpeta para cambiar de agente desde ahí. Arreglo (solo `App/IslandViewContent.swift`): fuera el `Text(voice.wakeStatus.displayText)`; punto verde `#34C759` / rojo `#FF3B30`; chip del agente convertido en `Menu` (propios de `customAgents.agents` + `JeslyCustomAgent.jeslyCode`, cada opción `setActiveCustomAgent(id)`); la X sigue volviendo al general pero va FUERA del `Menu` (un botón dentro de la etiqueta no recibiría el toque). Sin tocar: `displayText` en `JeslyModels.swift`, banner de Accesibilidad, chip de proveedor/carpeta, `setActiveCustomAgent`, stores, `conversationMessages`.

Verificación en local: balance 0 Swift-aware; grep: 0 `displayText` en `IslandViewContent.swift`; `Menu` con `setActiveCustomAgent` en las opciones y X intacta; hex nuevos. Sin compilar: no se afirma que compila.

Verificación en vivo (plan en README-FASE2.md §47): «Oye JESLY» → punto verde, en pausa → rojo, sin texto; chip del agente → menú → elegir otro → su chat; X → general; regresión: proveedor, carpeta, propuestas, sesiones 13/14/15.

## Sesión 17: el punto de «Oye JESLY» nunca se ponía verde (2026-11-30, sin compilar)

Reporte JC: el demonio responde por voz pero el punto del chip se queda rojo (sesión 16 lo hizo visible). Causa: `WakeStatus.uptimeSeconds` era `Int?` y el demonio/API devuelven segundos con decimales (`282.7`); el `JSONDecoder` estándar rechaza un decimal en un `Int`, así que cada sondeo (cada 5 s) caía en el `catch` que deja `wakeStatus = .down`. Arreglo: `uptimeSeconds: Double?` en `JeslyModels.swift`. Verificación en local: balance 0; único otro uso es el `.down` (nil). Verificación en vivo (plan en README-FASE2.md §48): demonio arriba → verde en ≤5 s; decir «Oye JESLY» → sigue verde; parar el demonio → rojo.

## Sesión 18: animaciones de Coucou para la nube de JESLY, todo junto (2026-11-30, sin compilar)

Pedido JC: agregarle a las nubes las animaciones que tenía Coucou; eligió «Todo junto en una tanda». Lo que se perdió en la Fase 2, sesión 3 (`BotEngine`: 11 estados, 8 emotes, baile 112 BPM, squash/vuelta, morph a buzón, partículas) vuelve a la nube, que sigue BLANCA: el estado se ve en ojos + halo teñido + insignia, nunca en el cuerpo. Matemática pura en `SmokeCharacter` (tipos `SmokeEyeShape`/`SmokeMouth`/`SmokeParticleKind`/`SmokeParticleFrame`/`SmokeDanceFrame`/`SmokeMorphFrame`, todos valores `Sendable`; sin `BotState` para poder probarlo solo), tabla estado → ojos/halo/insignia en `SmokeCloudView` (parámetros nuevos todos con default: `state`, `emote`, `emoteSince`, `isDancing`, `morph`). Cableado: isla `state.effectiveState` + `morph: fileDragOver ? 1 : 0` + toque en la nube expandida que cicla guiño → feliz → enamorada → orgullosa → sorprendida → nada; minis `task.state` + `isDancing`; flotante `isSleeping ? .sleeping : effectiveState` + feliz al terminar y sorprendida al saltar una alerta (dos `@Published` nuevos en `DesktopBotViewState`, puestos por los sinks que ya disparaban el emote en el engine); Flow Hub pasa su `state` (ya existía y se ignoraba). Tests nuevos `tests/SmokeCharacterTests.swift` + `scripts/test-smoke-character.sh` (patrón `DesktopMochiTests`; valores verificados con Python; en la VM no hay toolchain Swift, corre en la Mac).

Verificación en local: balance 0 Swift-aware en los 6 archivos Swift; grep: 4 llamadores de `SmokeCloudView` válidos, 11 casos `BotState` + 8 `BotEmote` exactos en la tabla, sin colisiones de identificadores nuevos. Sin compilar: no se afirma que compila.

Pendiente explícito: el morph en la secuencia clásica de subida — con el chat JESLY el arrastre hace morph porque la nube sigue visible, pero en la ruta clásica `UploadCanvasView` toma el control y oculta la nube (el morph solo se ve en el fundido de 0,25 s); llevarlo al canvas de subida es trabajo aparte. Tampoco hay disparador en vivo para `yawn`/`annoyed` (tabla y render listos, sin botón) ni para `love`/`proud` fuera del toque de prueba. La notificación `.botMorphTo` sigue sin observadores. Verificación en vivo (plan en README-FASE2.md §49): estados en la isla (pensando/trabajando/terminado/aprobación/error), emotes por toque, baile en minis con música, morph arrastrando un archivo sobre el chat JESLY, dormida con Z, flotante al terminar y al alertar, regresión 11–17 y CPU en reposo.

Fix de build 2026-11-30 (tras BUILD FAILED en la Mac de JC, 4 errores): `public var state`/`emote` e `init` público en `SmokeCloudView` no pueden exponer los tipos internos `BotState`/`BotEmote` — pasaron a internos (todos los llamadores están en el mismo módulo); y en `MiniBotCanvasView` el argumento `compact` iba después de `state` y Swift exige el orden de la declaración. Segundo BUILD FAILED con 1 error: `makeFrame` pide `size: CGSize` pero el `body` le pasaba el `CGFloat` de la vista — el compilador lo reportó como «generic parameter Content could not be inferred» en la línea del `TimelineView`; arreglo: `CGSize(width: size, height: size)` (la nube es cuadrada). Lección: el balance de llaves no detecta errores de acceso, de orden de argumentos ni de tipos; solo el build de la Mac los ve, y Swift los reporta por tandas (arreglar unos destapa los siguientes).

## Sesión 19: aplicar el modelo aprobado de animaciones (2026-12-03, sin compilar)

Pedido JC: modelar en videos cómo se verían las animaciones y luego aplicarlas; aprobó la variante Propuesta del modelo interactivo (la Actual se reemplaza, sin toggle en la app). Pidió además que Trabajando, Pensando y Buscando fueran mucho más notorios, y luego que Pregunta y Buscando mejoraran aún más. Mapeo modelo → código: hop × 1,6 y squash factor 1,5 y tilt × 1,5 en `makeFrame`; Trabajando rebota con bounce 4 pt + halo que respira (`haloPulse` 0,75 ± 0,25 / 0,9 s) + puntos que saltan (`dotBob`); Pensando se reclina −0,10 + halo lento (`haloPulse` 0,8 ± 0,2 / 2,4 s) + 3 burbujas (`thoughtDot`/`SmokeThoughtDot`); Buscando balancea toda la nube (`searchSway` ±0,20) + inclinación (`searchTilt` ±0,12) + mirada que salta (`searchLookX`, `lookOffset` delega al escanear) + radar índigo giratorio (`radarSweepAngle`); Pregunta con ojos anchos sin emote + `questionTilt` (0,25 + 0,08·sin) + "?" flotante (insignia `.question`). Baile: la nube grande recibe `isDancing` en `BotCanvasView` con la fuente combinada `musicPlaying || Spotify.isPlaying || NowPlaying.isPlaying`; las minis suman el Now Playing a su fuente. YouTube: nuevo `App/NowPlayingController.swift` — MediaRemote por `dlopen` (sin enlazarlo), nil-checks en todo, `isPlaying` `@Published`; si no carga o no hay nada sonando, queda en `false` sin crash. No toca `MusicController.trackTitle`. Tests: 8 grupos nuevos en `tests/SmokeCharacterTests.swift` (valores verificados con Python). Verificación en local: balance 0 en los 7 Swift; 4 llamadores de `SmokeCloudView` válidos; `state`/`emote`/`init` siguen internos. Sin compilar: no se afirma que compila. Verificación en vivo (plan en README-FASE2.md §50): estados notorios, baile en la nube grande, baile con YouTube en Safari, tests en la Mac, regresión 11–18.

## Sesión 20: morph de subida + emotes que faltan (2026-12-03, sin compilar)

Pedido JC: el morph de subida y los emotes sin botón. Morph clásico (cierra el pendiente de §49): la nube de JESLY ES el Mochi de la subida — `UploadCanvasView` pone un overlay `SmokeCloudView` en la posición del motor (posición, giro, aplastar, tamaño `f.d`, `compact: true`, `state: .idle`) con el morph del motor (0→1 buzón al entrar, 1→0 bola en la barra, 0→1 buzón al elegir), sin hit-testing; `drawMochi`/`drawEyeShape`/`usBodyPath` eliminados (120 + 20 líneas); el archivo sigue entrando por `f.mouthRect` y la barra, el texto y el elegir no se tocan; la ranura va sobre la boca del motor con un shift de 0,20·d·morph (verificado con Python). Hallazgo: los posts de `.botMorphTo` espejan `state.fileDragOver` en cada sitio (misma información), pero se cablea igual en `BotCanvasView` (`morphTo` con `withAnimation`, morph = 1 si cualquiera lo pide). Hallazgo: nadie observaba `.triggerEmote` — ahora `BotCanvasView` lo observa (`liveEmote`, manda 1,8 s sobre el de prueba; el toque lo despeja con una línea en `cycleDemoEmote`, sin tocar el ciclo) y reviven el feliz al terminar, la sorprendida al alertar, el orgulloso al investigar y el enamorado al hover/arrastrar. Bostezo y molesto por `onChange` de `effectiveState` (una vez por transición): `.error` sí llega (`showError` pone `stateOverride = .error`), pero `.sleeping` no lo pone nada en la isla hoy — el bostezo queda cableado sin disparador vivo. Enamorada: la palabra «gracias» en `sendMessage` (por palabras, «desgracias» no dispara; el long-press se descartó porque el toque ya cicla emotes y un gesto oculto no se descubre). Orgullosa: sin tocar — `ClaudeService:1139` (`handleResult`, al mostrar resultados de investigación) ya la dispara y el cable la lleva a la nube.

Verificación en local: balance 0 Swift-aware en los 3 Swift; grep: 0 `drawMochi`/`drawEyeShape`/`usBodyPath` fuera de comentarios y de sus otros archivos; `SmokeCloudView` con labels en orden; observadores solo en `BotCanvasView`; «gracias» solo en `sendMessage`; todos los posters son @MainActor. Sin compilar: no se afirma que compila. Verificación en vivo (plan en README-FASE2.md §51): arrastre clásico → buzón, bola en la barra, buzón al elegir; «gracias» → enamorada; lupa → orgullosa; error → molesto; hover 1,9 s → enamorada; bostezo no verificable hoy; regresión (toque, baile, estados, arrastre JESLY, sin Mochi gris).

## Sesión 21: Pausado y borrado de agentes (2026-12-03, auditoría, sin código nuevo)

Pedido JC: cerrar los pendientes de la sesión 10 (toggle Pausado, borrado del agente, historial al reabrir, regresión del chat general). Auditoría completa de `JeslyCustomAgentsStore.swift`, `JeslyCustomAgentsViews.swift`, `JeslyCustomAgent.swift` y las regiones de `AppState`/`IslandViewContent`/`ClaudeService`/`PillCatalog`/`AppDelegate`: los tres pendientes YA existían y funcionan de punta a punta, así que no se escribió ni una línea Swift. Pausado: interruptores rápidos «Mostrar»/«Funciona» en cada fila de Mis agentes (y en el editor), persisten por `store.update` → `didSet` → UserDefaults; el chip dice «· Pausado» en vivo (la vista observa el store), la pill dice «Pausado», el chat se bloquea en `chatJesly` (`ClaudeService:473`) y la voz en `jeslyMicTapped` (`IslandViewContent:1918`), ambos con el aviso y sin llamar a la API. Borrado: botón «Borrar» con alerta de confirmación → `store.remove` (desactiva si era el activo y vuelve al general, borra agente + historial, `loadIntegrationTasks` sanea y la principal cae a `integration_claude`); el catálogo fusionado lee UserDefaults en vivo, así que la pill desaparece; Jesly Code no está en la lista y no se puede borrar; `focusTask` cae a la primera tarea si el foco era la pill borrada, sin force-unwraps. Historial al reabrir: init restaura el id activo, `setupIsland` llama `store.start()`, `restoreActiveAgentHistory()` carga el historial (y limpia el id fantasma si se borró), y se guarda tras cada intercambio (tope 100). Regresión del general: no se tocó `setActiveCustomAgent` ni el swap ni la persistencia del general.

Verificación en local: balance 0 Swift-aware en los archivos auditados (sin cambios); greps: 0 force-unwraps de `focusId`/`focusTask`; `store.remove` + alerta existen; `start()` se llama desde `setupIsland`; `funciona` se lee en chip, fila, chat y voz. Sin compilar: no se afirma que compila (no hay código nuevo). Verificación en vivo (plan en README-FASE2.md §52): pausar → chip + bloqueo en texto y voz; reanudar → vuelve; borrar → confirmación, vuelve al general, pill e historial fuera; borrar la principal → cae a VS Code; historial del agente al relanzar; general intacto; Jesly Code no borrable.

## Sesión 22: bloquear el botón Ejecutar mientras trabaja (2026-12-03, sin compilar)

Pedido JC: que un doble toque a Ejecutar no lance dos runs (tarea 5944b960: #2 503 por doble toque, el segundo run borra la rama del primero). Guarda por tarea en el store: `executingTaskIds: Set<String>` (`@Published`) + `isExecuting(taskId:)` en `JeslyProposalStore` (`@MainActor`); `act` (embudo único, normal y directo) devuelve `Bool` (`@discardableResult`) e ignora cualquier acción sobre una tarea en ejecución, con el id quitado en `defer` (éxito, error o timeout; solo en memoria, al relanzar está vacío). Las dos tarjetas (`JeslyProposalView`, `JeslySessionView`) bloquean la fila entera de SU tarea mientras ejecuta, el botón dice «Ejecutando…», el `run` pre-chequea y respeta el `false` del store, y el spinner vive por el store. Verificar/Publicar no se tocan (solo en aplicadas) ni el Ejecutar de workflows (otro endpoint).

Verificación en local: balance 0 Swift-aware en los 3 Swift; greps: `act` solo la llaman los dos `run` y `answerPermission` (interno); `executingTaskIds`/`isExecuting` solo en los 3 archivos; workflows aparte. Sin compilar: no se afirma que compila. Verificación en vivo (plan en README-FASE2.md §53): doble toque → un solo run en el log; fila bloqueada y «Ejecutando…» durante el run; otra tarea sigue ejecutable; al fallar o agotar el tiempo el botón vuelve solo; directo igual; regresión de Aprobar/Descartar/Aplicar/Revertir y Verificar/Publicar.

## Sesión 23: bostezo con disparador vivo — la isla se duerme sola (2026-12-03, sin compilar)

Pedido JC: que el bostezo tenga disparador vivo (sesión 20 lo cableó al entrar a `.sleeping`, pero nada llevaba a la isla a dormir). Diseño: la isla se duerme tras 5 min sin interacción (el flotante usa 2 min + ratón lejos; la isla espera más porque es la superficie principal). `AppState.noteInteraction()` central (actualiza `lastInteractionAt`, despierta solo si el override es `.sleeping`); temporizador de 30 s desde `init` (`[weak self]`, tolerancia 5 s, modo `.common`) que llama a `checkSleep()`: override nil (regla de oro: nunca pisa `.error` ni otro override), plegada, sin voz, sin aprobación ni pregunta pendiente, ninguna tarea en working/thinking/searching, la enfocada no en error, y 5 min desde la última interacción. Al dormirse, `stateOverride = .sleeping` → el `onChange` de la sesión 20 dispara el bostezo y luego la dormida de la sesión 18. Puntos de interacción: `didSet` de `mode` (a expandida), `voiceActive`, `pendingApproval` y `pendingQuestion`; `sendMessage`; `syncPill` en `HookServer` (embudo vivo de la actividad de tarea por hooks — `addTask`/`updateTask` de `AppState` no tienen llamadores); propuesta pendiente nueva en el poller. NO se enganchan el sondeo del ratón ni `lastActivity` (su `resetActivity()` no lo llama nadie). El flotante, el Flow Hub y el render de dormida no se tocan.

Verificación en local: balance 0 Swift-aware en los 4 Swift; greps: `noteInteraction` solo en los puntos listados; `syncPill` es `@MainActor`; `updateTask`/`addTask` y `resetActivity()` sin llamadores. Sin compilar: no se afirma que compila. Verificación en vivo (plan en README-FASE2.md §54): plegada 5 min → bostezo y luego Z; tocarla o escribirle dormida → despierta al instante; no se duerme trabajando ni abierta; un error encima no se lo come el sueño; regresión (estados, emotes, baile).

## Sesión 24: Mensajeros por API (2026-12-04, sin compilar)

Decisión JC: en vez de permisos sueltos o sesiones de login en la isla, cada web habilita SU propia API y el mensajero la llama; LOS PERMISOS VIVEN EN LA API. Un mensajero es un perfil guardado: nombre, web (nombre + `apiBase`, URL completa del endpoint), encargo y esquema de acciones. Pestaña «Mensajeros» en la barra superior (icono avión de papel, junto a casita/chat/+), vista alta y flexible como el chat; CRUD en Ajustes → JESLY → Mensajeros (patrón Mis agentes: crear/editar/pausar/borrar con confirmación). La clave API va en el llavero (`ApiKeyStore`, cuenta `messenger-api-key-<id>`), nunca en UserDefaults, código, docs ni chat; el editor usa SecureField vacío (vacío = no cambiarla) y solo muestra «Clave guardada»/«Sin clave». Run v1: pedido en palabras → chat JESLY con system = encargo + esquema (responder SOLO con `{"accion", "parametros"}` cuando esté completo; si falta un dato, preguntar en texto) → `POST {apiBase}` con Bearer → recibo o error. Sin API en la web, mensaje claro + el JSON que habría enviado; sin clave, el paso para pegarla; en pausa, bloqueo con aviso; un run por mensajero. Piloto sembrado una vez: «Ventas Smells» (Infinite Smells, `https://infinite-smells-gmss.vercel.app/api/mensajeros`, acción `registrar_venta`). Contrato API v1 completo en README-FASE2 §55. La API de Infinite Smells NO se construye aquí: vive en la tienda, encima del modelo remediado de la auditoría. Regla de seguridad (lección C-01): nunca clave maestra ni clave que salte el tenant. Fix de build 2026-12-04: `action.parameters` (`[String: Any]`, no Sendable) no puede cruzar el `await` en Swift 6 (error `SendingRisksDataRace` en `JeslyMessengersStore.swift:291`) — el cuerpo JSON se serializa a `Data` (Sendable) antes del `await` y el cliente recibe el `Data` ya hecho.

Verificación en local: balance 0 Swift-aware en los 9 Swift; greps: claves por mensajero solo por llavero (0 `print` de claves, 0 claves en UserDefaults/docs); `.messengers` en tab, `isTall`, despacho y layout; los 3 switches sobre `IslandView` con `default` no se rompen con el caso nuevo. Sin compilar: no se afirma que compila. Verificación en vivo (plan en README-FASE2.md §55): pestaña con Ventas Smells sembrado; clave en Ajustes (no se ve en ningún sitio); run sin API → mensaje claro + JSON; pausar/borrar (borra historial + clave); historial por mensajero al relanzar; end-to-end PENDIENTE de que la tienda construya su API; regresión (pestañas, chat general, agentes).

## Sesión 25: Voz integrada de Coucou, adaptada a JESLY (2026-12-04, sin compilar)
Decisión JC: el demonio de wake-word (Vosk, puerto 3004) y el STT/TTS del servidor se jubilan en favor de la voz integrada de Coucou (`Sources/App/Voice/`, ~7.000 líneas, viva en el fork); solo se modifica, no se reescribe. Puente nuevo `JeslyIsland/Voice/JeslyVoiceBridge.swift` (limpieza de markdown porte de `strip-markdown.ts`, máquina de confirmación + clasificador sí/no, `askJesly`, contexto del micrófono, espejo del motor para el punto; refs a `VoiceEngine`/`VoiceSpeaker` bajo `#if !APPSTORE`). Cambios: `WakePhrase` «oye jesly» + variantes Vosk (jesse/jess/jessica/jessie/jesli/yesly, largas primero); `VoiceSettings` idioma «es» (default, es-ES) y escucha «es»; `VoiceEngine.suitableLocale` es-ES/es-MX; `TurnEndPolicy` frases de fin en español; seam en `IslandWindowController` (intercepción de confirmación al inicio de `handleVoiceCommand`, puerta de Claude cerrada con JESLY, rama JESLY en lo desconocido con confirmación en turno fresco, `handleWithJesly` espejo de `handleWithClaude`, `speakThenListen`, gancho de silencio en `.voiceFinished`, `clearMicTurn` en `closeVoiceTurn`); `IslandViewContent` chip con `engineListening` y micrófono con escucha directa del motor (fuera `talker`, `jeslyAnswering` y el sondeo `voice`); `SettingsView` muestra en español, título «Oye JESLY», pickers con Español, recarga del reconocedor al cambiar la escucha. NO se tocan: el demonio (sigue en pie hasta la verificación en vivo), rutas `/v1/voice/*` del servidor, `ClaudeVoiceBrain`, `VoiceBrain`, `IntentParser`, `VoiceActionRunner`, `ParakeetEngine`, `ElevenLabsTTS`. Detalle y plan de verificación en README-FASE2 §56 (activar en Ajustes → Voice, probar con el demonio APAGADO, confirmación sí/no, dos «no» → aviso final, sin «asterisco», micrófono manual, acciones por voz, regresión). Fix de build 2026-12-04: `stripMarkdown` vivía solo en `JeslySpeechText` pero el controlador llamaba `JeslyVoiceBridge.stripMarkdown` (2 errores) — atajo estático en el puente. Limpieza 2026-12-04 (JC: apagar el sondeo porque ya no se usa): quitada la línea `JeslyVoiceStore.shared.start()` de `AppDelegate` — el sondeo cada 5 s a la ruta muerta `/v1/voice/wake/status` ya no corre; `JeslyVoiceStore.swift`/`VoiceTalker.swift`/`JeslyChatView.swift` quedan como código muerto (la vista separada se retiró en Fase 7 sesión 6 y nada vivo los usa), sin borrar por ahora. Fix de voz 2026-12-04: JC lo llama «oye Leslie» y el reconocedor lo transcribe así — «leslie»/«lesly» añadidas como variantes de «jesly» en `WakePhrase` (patrones + normalización); sin eso el spotter ignoraba su llamada. Fix 2 (mismo día): más grafías («lesley», «lesli», «leslee»). Fix 3 (mismo día, bug real): `normWord` usaba `replacingOccurrences` por subcadena — «jessy» se convertía en «jeslyy» y «jessi» en «jeslyi», sin casar con nada; y «coco»/«coucou» no estaban aceptados (el log 18:14:57 mostró `coucou-like=yes` sin wake: JC dijo algo con «coco» y el matcher lo rechazó). Ahora la normalización es por palabra exacta (diccionario) y vale «ok» como introductor: «oye Coco» y «OK Coucou» vuelven a despertar.

Verificación en local: balance 0 Swift-aware en los 10 Swift; greps: todas las llamadas al puente resuelven (16 usos); 0 refs restantes a `talker`/`jeslyAnswering`/sondeo en `IslandViewContent`; `appendChatReply` (`fromAgent:`/`folder:`) y `ChatMessage(role:content:)` confirmados; `IslandWindowController` es `@MainActor` en clase. Sin compilar: no se afirma que compila. Riesgos de build: sinks de Combine sobre `VoiceEngine` y el `Task { @MainActor in }` dentro; `case .confirm, .reask` en una rama; que es-ES tenga `supportsOnDeviceRecognition` en la Mac de JC (si no, `recognizerUnavailable` y la voz no arranca).
