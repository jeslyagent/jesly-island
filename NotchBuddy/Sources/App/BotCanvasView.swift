import SwiftUI

/// La nube de puntos de JESLY en la isla del notch (Fase 2, sesión 3).
/// Reemplaza el dibujo de Mochi (`BotEngine`): la API se mantiene
/// (`state`, `particleOverhang`, `lookOriginOverride`, `paused`) para no
/// tocar a sus llamadores (`IslandRootView`, `IslandWindowController`,
/// `CornerIsland`). `BotEngine` sigue en el árbol pero ya no dibuja la isla.
/// Sesión 18: la nube sí anima los estados de Coucou — su estado viene
/// de `state.effectiveState` (la tarea enfocada o el `stateOverride`),
/// el morph del arrastre de archivo (`state.fileDragOver`) y los emotes
/// de prueba con un toque en la nube expandida.
struct BotCanvasView: View {
    @ObservedObject var state: AppState
    var particleOverhang: CGFloat = 0
    var lookOriginOverride: CGPoint? = nil
    var paused: Bool = false

    /// Emote de prueba (sesión 18): tocar la nube expandida cicla
    /// guiño → feliz → enamorada → orgullosa → sorprendida → nada.
    @State private var demoEmote: BotEmote? = nil
    @State private var demoEmoteSince: Date = Date()

    /// Emote en vivo (sesión 20): lo que llega por `.triggerEmote`
    /// (terminar, alertar, investigar, hover, «gracias»…). Manda
    /// sobre el de prueba mientras está fresco (1,8 s, como
    /// `SmokeCharacter.isEmoteActive`); el toque lo despeja.
    @State private var liveEmote: BotEmote? = nil
    @State private var liveEmoteSince: Date = Date()

    /// Morph por `.botMorphTo` (sesión 20): 1 mientras un archivo
    /// flota sobre la isla, 0 al soltar o salir. Espejo de
    /// `state.fileDragOver` (cada post va con el mismo cambio), pero
    /// cableado para que la notificación tenga observador.
    @State private var morphTo: CGFloat = 0

    /// El emote que se muestra: el vivo si llegó hace ≤ 1,8 s, si no
    /// el de prueba. `SmokeCloudView` también caduca el emote por
    /// `emoteSince`; esto solo decide cuál de los dos manda.
    private var shownEmote: BotEmote? {
        if liveEmote != nil, Date().timeIntervalSince(liveEmoteSince) <= 1.8 { return liveEmote }
        return demoEmote
    }
    private var shownEmoteSince: Date {
        if liveEmote != nil, Date().timeIntervalSince(liveEmoteSince) <= 1.8 { return liveEmoteSince }
        return demoEmoteSince
    }

    #if !APPSTORE
    @ObservedObject private var spotify = SpotifyController.shared
    @ObservedObject private var nowPlaying = NowPlayingController.shared

    /// ¿Suena música en algún lado? (sesión 19) Apple Music, Spotify o
    /// el Now Playing del sistema (Safari/YouTube, Chrome…): la misma
    /// fuente combinada que hace bailar a las minis.
    private var isDancing: Bool {
        state.musicPlaying || spotify.isPlaying || nowPlaying.isPlaying
    }
    #else
    private var isDancing: Bool { false }
    #endif

    var body: some View {
        // Oculta en el notch: BotPlacement ya la pone a opacidad 0, así
        // que no animar nada aquí (antes el TimelineView corría a 60 fps
        // invisible). Excepciones, que sí se ven: la baldosa en esquina
        // (ahí `hidden` muestra a Mochi solo, grande) y el fantasma de
        // arrastre (GhostBotView, `isDraggingBot`).
        if paused || (state.mode == .hidden && !state.islandPlacement.isCorner && !state.isDraggingBot) {
            Color.clear
        } else {
            GeometryReader { geo in
                SmokeCloudView(
                    size: min(geo.size.width, geo.size.height),
                    listening: state.voiceActive,
                    // Plegada: 30 fps como Mochi; abierta: 60 fps.
                    compact: state.mode != .expanded,
                    // Sesión 18: el estado es el de la tarea enfocada
                    // (`effectiveState`); el morph, el arrastre de
                    // archivo encima de la isla.
                    state: state.effectiveState,
                    emote: shownEmote,
                    emoteSince: shownEmoteSince,
                    isDancing: isDancing,
                    // Sesión 20: el morph es 1 si cualquiera de las
                    // dos fuentes lo pide (arrastre o `.botMorphTo`).
                    morph: max(state.fileDragOver ? CGFloat(1) : CGFloat(0), morphTo)
                )
                .onTapGesture {
                    guard state.mode == .expanded else { return }
                    cycleDemoEmote()
                }
                // Alineada ABAJO, no al centro: es la compensación que
                // BotEngine hacía a mano (cy = H/2 + overhang/2).
                // Centrada, la nube quedaba 20 pt demasiado alta y la
                // máscara de 32 pt de la isla plegada le cortaba los 2/3
                // de arriba (nube de y ≈ −18 a +7 en la isla, solo se
                // veía de 0 a ~7). Abajo, su centro cae en y = 16, el
                // centro exacto de la tira plegada (344×32), y la nube
                // (24,4 pt de alto) cabe entera con margen (2,4–26,8).
                // En expandida da lo mismo: el centro cae en cy igual
                // que el de Mochi, así que la vista abierta no cambia.
                .frame(width: geo.size.width, height: geo.size.height, alignment: .bottom)
            }
            // Sesión 20: `.triggerEmote` por fin tiene observador en
            // la isla — antes nadie la leía y los emotes en vivo
            // (terminar, alertar, investigar, hover…) no llegaban a
            // la nube. Todos los que la postean son @MainActor, así
            // que llega en el hilo principal.
            .onReceive(NotificationCenter.default.publisher(for: .triggerEmote)) { note in
                guard let emote = note.object as? BotEmote else { return }
                liveEmote = emote
                liveEmoteSince = Date()
            }
            // Sesión 20: `.botMorphTo` (1 al entrar el arrastre, 0
            // al salir o soltar) mueve el morph con animación.
            .onReceive(NotificationCenter.default.publisher(for: .botMorphTo)) { note in
                guard let value = note.object as? CGFloat else { return }
                withAnimation(.easeInOut(duration: 0.25)) { morphTo = value }
            }
            // Sesión 20: bostezo al dormir y molesto al fallar, una
            // sola vez por transición (`onChange` solo dispara al
            // cambiar el estado). Se reutiliza el canal
            // `.triggerEmote`: el observador de arriba lo muestra.
            .onChange(of: state.effectiveState) { _, newState in
                if newState == .sleeping {
                    NotificationCenter.default.post(name: .triggerEmote, object: BotEmote.yawn)
                } else if newState == .error {
                    NotificationCenter.default.post(name: .triggerEmote, object: BotEmote.annoyed)
                }
            }
        }
    }

    /// Cicla el emote de prueba (sesión 18). Solo en la isla expandida:
    /// en la plegada el toque abre la isla.
    private func cycleDemoEmote() {
        // Sesión 20: el toque manda sobre el emote en vivo — si no,
        // un `love` de hover (1,9 s sobre la nube) taparía el ciclo
        // hasta 1,8 s después. El orden y la lógica no cambian.
        liveEmote = nil
        let order: [BotEmote?] = [nil, .wink, .happy, .love, .proud, .surprised]
        let index = order.firstIndex(of: demoEmote) ?? 0
        demoEmote = order[(index + 1) % order.count]
        demoEmoteSince = Date()
    }
}

/// Mini nube para las pills de agente y la esquina (antes mini Mochi).
/// Mantiene la API (`task`, `isDancing`) para no tocar a sus llamadores;
/// el color de la tarea se ignora: la nube es blanca por diseño.
/// Compacta siempre: las minis de Mochi corrían a 30 fps
/// (`MochiFrameClock.miniFPS`); la nube corría a 60.
/// Sesión 18: la mini muestra el estado de su tarea y baila con la
/// música (`isDancing` ya llegaba de `IslandViewContent`/`SpotifyViews`
/// y se ignoraba).
struct MiniBotCanvasView: View {
    let task: AgentTask
    var isDancing: Bool = false

    var body: some View {
        GeometryReader { geo in
            SmokeCloudView(size: min(geo.size.width, geo.size.height), compact: true, state: task.state, isDancing: isDancing)
                .frame(width: geo.size.width, height: geo.size.height)
        }
    }
}

// MARK: - Frame clock (se mantiene: lo usan DesktopMochi, FlowHubMochis, FlowHubRoom, FlowPill, IslandViewContent)

/// Mochi's engine moves one `update(dt: 0.05)` per 60 Hz frame: his look, colour, springs and
/// particles are tuned to that. He is drawn at most 60 times a second (30 folded and for the
/// minis), so a 120 Hz screen no longer doubles his speed and his CPU cost (#1116), and a frame
/// drawn at 30 fps runs two steps. A fixed number of steps per drawn frame, not the measured
/// time between renders: that jitter froze him (0 steps) or made him jump (2+) several times
/// a second.
@MainActor
enum MochiFrameClock {
    /// The rate the engine is tuned to.
    static let engineFPS: Double = 60
    /// The mini Mochis (pills, compact island, corner).
    static let miniFPS: Double = 30

    /// The main Mochi: 60 while the island is open, 30 folded in the notch.
    static func fps(open: Bool) -> Double { open ? 60 : 30 }

    /// minimumInterval for a target rate, 10 % short: display frames come every 16.6 ms
    /// with jitter, and an interval of exactly 1/60 s skipped every other one (30 fps on a
    /// 60 Hz screen). 60 on a 60 Hz screen draws every frame; on ProMotion, one in two.
    static func interval(fps: Double) -> TimeInterval { 0.9 / fps }

    /// Engine steps for one frame drawn at `fps`: 1 at 60, 2 at 30.
    static func steps(fps: Double) -> Int { max(1, Int((engineFPS / fps).rounded())) }

    static func advance(_ engine: BotEngine, fps: Double = 60) {
        for _ in 0..<steps(fps: fps) { engine.update(dt: 0.05) }
    }
}
