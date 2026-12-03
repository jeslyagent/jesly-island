import SwiftUI

/// La nube de humo blanca de JESLY, dibujada en `Canvas` +
/// `TimelineView` a 60 fps — como Coucou dibuja a Mochi, pero con
/// el personaje propio de JESLY: sin imágenes, sin Rive, sin Lottie.
///
/// Referencia visual: la maqueta aprobada de la esfera de humo
/// (artifact maqueta-esfera-jarvis v8). Paleta neutra: blanco sobre
/// fondo oscuro, con hueso #E8E0D0 como acento.
///
/// Animación (la matemática vive en `SmokeCharacter`, probada):
/// - respiración en espera, parpadeos, ojos que siguen el cursor,
/// - saltito de alegría cuando `joySince` tiene valor (un agente
///   acaba de terminar).
///
/// Sesión 18: lo que tenía Coucou y se perdió en la Fase 2, sesión 3
/// (estados, emotes, baile, morph, partículas) vuelve a la nube.
/// La nube sigue BLANCA: el estado se ve en los ojos, el halo y la
/// insignia, nunca tiñendo el cuerpo como hacía Coucou. La tabla
/// estado → ojos/halo/insignia vive en `cloudStyle` en este archivo;
/// toda la matemática de tiempo vive en `SmokeCharacter`.
///
/// `compact` (Fase 2, sesión 4): modo plegado — la isla cerrada y las
/// minis corren a 30 fps, como Mochi (`MochiFrameClock.miniFPS` y
/// `fps(open:)`); abierta corre a 60 fps. Sin `compact` el TimelineView
/// corría a 60 fps siempre, también invisible, y eso dejaba la app en
/// ~45 % de CPU en reposo en la Mac de JC.
public struct SmokeCloudView: View {
    /// Tamaño de la nube en puntos (120 en el compañero flotante).
    public var size: CGFloat = 120
    /// Instante en que terminó el último agente (para el saltito).
    public var joySince: Date? = nil
    /// Estado de ánimo: la nube se inclina un poco al escuchar.
    public var listening: Bool = false
    /// Plegada (isla cerrada o mini): 30 fps en vez de 60.
    public var compact: Bool = false
    /// Estado de trabajo (sesión 18): ojos + halo + insignia.
    /// Sin `public`: `BotState` es interno y un miembro público no
    /// puede exponer un tipo interno (error del build 2026-11-30).
    var state: BotState = .idle
    /// Emote en curso (dura 1,8 s) o nil. Igual que `state`: interno.
    var emote: BotEmote? = nil
    /// Instante en que empezó el emote.
    public var emoteSince: Date? = nil
    /// Baila a 112 BPM con la música (sesión 18).
    public var isDancing: Bool = false
    /// Morph hacia buzón 0...1 (sesión 18): 1 mientras se arrastra
    /// un archivo encima de la isla.
    public var morph: CGFloat = 0

    @State private var cursor: CGPoint = .zero
    @State private var stateSince: Date = Date()
    @State private var morphSmooth: CGFloat = 0

    // Sin `public`: los parámetros `state`/`emote` usan los tipos
    // internos `BotState`/`BotEmote` (error del build 2026-11-30).
    // Todos los llamadores están en este mismo módulo.
    init(size: CGFloat = 120, joySince: Date? = nil, listening: Bool = false, compact: Bool = false, state: BotState = .idle, emote: BotEmote? = nil, emoteSince: Date? = nil, isDancing: Bool = false, morph: CGFloat = 0) {
        self.size = size
        self.joySince = joySince
        self.listening = listening
        self.compact = compact
        self.state = state
        self.emote = emote
        self.emoteSince = emoteSince
        self.isDancing = isDancing
        self.morph = morph
    }

    public var body: some View {
        // Intervalo 10 % corto, como MochiFrameClock.interval: un
        // intervalo exacto de 1/30 s se salta un frame de cada dos.
        TimelineView(.animation(minimumInterval: compact ? 0.9 / 30.0 : 0.9 / 60.0)) { timeline in
            let now = timeline.date.timeIntervalSinceReferenceDate
            let frame = SmokeCloudView.makeFrame(
                now: now, size: CGSize(width: size, height: size), state: state, stateSince: stateSince,
                emote: emote, emoteSince: emoteSince, listening: listening,
                joySince: joySince, isDancing: isDancing, morph: morphSmooth,
                cursor: cursor
            )
            Canvas { context, _ in
                drawCloud(in: &context, frame: frame)
            }
            .frame(width: size, height: size)
            .onContinuousHover { phase in
                if case .active(let location) = phase {
                    cursor = location
                }
            }
        }
        .onChange(of: state) { _, _ in stateSince = Date() }
        .onChange(of: morph) { _, newValue in
            withAnimation(.easeInOut(duration: 0.25)) { morphSmooth = newValue }
        }
    }

    // MARK: - Fotograma (todo lo que dibuja un instante)

    private struct SmokeFrame {
        let center: CGPoint
        let baseRadius: CGFloat
        let leftEye: SmokeEyeShape
        let rightEye: SmokeEyeShape
        let leftOpen: Double
        let rightOpen: Double
        let pupil: CGVector
        let mouth: SmokeMouth
        let blush: Double
        let haloRed: Double
        let haloGreen: Double
        let haloBlue: Double
        let haloOpacity: Double
        let badge: SmokeBadge
        let morph: SmokeMorphFrame
        let spin: Double
        let tilt: Double
        let squashX: Double
        let squashY: Double
        let danceRotation: Double
        let particles: [(SmokeParticleKind, SmokeParticleFrame)]
        /// Burbujas de pensamiento (sesión 19): vacías si no piensa.
        let thoughtDots: [SmokeThoughtDot]
        /// Ángulo del radar (sesión 19): nil si no busca.
        let radarAngle: Double?
        let now: TimeInterval
    }

    private enum SmokeBadge {
        case none, dots, bang, question
    }

    private struct CloudStyle {
        var eye: SmokeEyeShape = .pill
        var haloRed = 1.0
        var haloGreen = 1.0
        var haloBlue = 1.0
        var haloOpacity = 0.0
        var tilt = 0.0
        var mouth: SmokeMouth = .none
        var blush = 0.0
        var lookUp = false
        var scanning = false
        var slowBreath = false
        var badge: SmokeBadge = .none
        var spinTurns = 0.0
        var spinDuration = 1.0
        var bounce = false
        var shake = false
    }

    /// Tabla estado → ojos/halo/insignia (sesión 18). Colores tomados
    /// de `BotStates` y del halo que ya usa `BotPlacement` en la isla:
    /// la nube sigue blanca; solo el halo se tiñe. El emote manda
    /// sobre ojos, boca, rubor e inclinación; el halo, la insignia
    /// y la vuelta siguen siendo del estado.
    private static func cloudStyle(state: BotState, emote: BotEmote?) -> CloudStyle {
        var style = CloudStyle()
        switch state {
        case .idle:
            break
        case .working:
            style.haloRed = 0.231; style.haloGreen = 0.620; style.haloBlue = 1.0; style.haloOpacity = 0.30
            style.badge = .dots
        case .thinking:
            style.haloRed = 0.653; style.haloGreen = 0.545; style.haloBlue = 0.980; style.haloOpacity = 0.30
            style.lookUp = true
        case .searching:
            style.haloRed = 0.388; style.haloGreen = 0.396; style.haloBlue = 0.949; style.haloOpacity = 0.30
            style.scanning = true
        case .approval:
            style.eye = .wide
            style.haloRed = 0.961; style.haloGreen = 0.647; style.haloBlue = 0.141; style.haloOpacity = 0.35
            style.badge = .bang
            style.bounce = true
        case .question:
            // Sesión 19: ojos abiertos cuando no hay emote activo y
            // signo "?" flotando (insignia `.question`).
            if emote == nil { style.eye = .wide }
            style.haloRed = 0.133; style.haloGreen = 0.827; style.haloBlue = 0.933; style.haloOpacity = 0.30
            style.tilt = 0.17
            style.badge = .question
        case .error:
            style.eye = .flat
            style.haloRed = 0.957; style.haloGreen = 0.314; style.haloBlue = 0.369; style.haloOpacity = 0.35
            style.shake = true
        case .finished:
            style.eye = .happy
            style.haloRed = 0.204; style.haloGreen = 0.831; style.haloBlue = 0.600; style.haloOpacity = 0.35
            style.mouth = .bigSmile
            style.spinTurns = 1; style.spinDuration = 0.95
        case .ratelimit:
            style.eye = .tired
            style.haloRed = 0.984; style.haloGreen = 0.573; style.haloBlue = 0.235; style.haloOpacity = 0.30
        case .sleeping:
            style.eye = .closed
            style.haloOpacity = 0.10
            style.slowBreath = true
        case .dizzy:
            style.eye = .spiral
            style.haloRed = 0.957; style.haloGreen = 0.447; style.haloBlue = 0.714; style.haloOpacity = 0.30
            style.spinTurns = 2; style.spinDuration = 1.3
        }
        switch emote {
        case .love:
            style.eye = .happy; style.blush = 1.0; style.mouth = .bigSmile
        case .surprised:
            style.eye = .wide; style.mouth = .o; style.tilt = 0
        case .proud:
            style.eye = .happy; style.blush = 0.7; style.tilt = -0.14; style.mouth = .bigSmile
        case .wink:
            style.eye = .wink; style.tilt = 0.12; style.mouth = .smile
        case .yawn:
            style.eye = .closed; style.mouth = .open
        case .happy:
            style.eye = .happy; style.blush = 0.6; style.mouth = .bigSmile
        case .annoyed:
            style.eye = .line; style.mouth = .flat
        case .listening:
            style.eye = .wide; style.tilt = -0.07; style.mouth = .smile
        case nil:
            break
        }
        return style
    }

    private static func makeFrame(
        now: TimeInterval, size: CGSize, state: BotState, stateSince: Date,
        emote: BotEmote?, emoteSince: Date?, listening: Bool,
        joySince: Date?, isDancing: Bool, morph: CGFloat, cursor: CGPoint
    ) -> SmokeFrame {
        let stateElapsed = now - stateSince.timeIntervalSinceReferenceDate
        let emoteElapsed = emoteSince.map { now - $0.timeIntervalSinceReferenceDate } ?? .infinity
        // El emote explícito dura 1,8 s; al terminar, un estado
        // .finished recién entrado sonríe solo (ojos felices + chispas).
        let activeEmote: BotEmote?
        if let emote, SmokeCharacter.isEmoteActive(elapsed: emoteElapsed) {
            activeEmote = emote
        } else if state == .finished, stateElapsed <= 1.8 {
            activeEmote = .happy
        } else {
            activeEmote = nil
        }
        let effectiveEmote = activeEmote ?? (listening ? .listening : nil)
        let style = cloudStyle(state: state, emote: effectiveEmote)
        let breath = SmokeCharacter.breathScale(at: now, slow: style.slowBreath)
        let baseRadius = min(size.width, size.height) * 0.36 * CGFloat(breath)
        let blink = SmokeCharacter.eyeOpenness(at: now)
        let (leftOpen, rightOpen) = SmokeCharacter.eyeOpenness(for: style.eye, blink: blink)
        let look = SmokeCharacter.lookOffset(thinking: style.lookUp, scanning: style.scanning, at: now)
        let pupil: CGVector
        if style.lookUp || style.scanning {
            pupil = CGVector(dx: look.dx * 4.0, dy: look.dy * 4.0)
        } else {
            pupil = SmokeCharacter.pupilOffset(cursor: cursor, size: size)
        }
        let dance = isDancing ? SmokeCharacter.danceFrame(at: now) : SmokeDanceFrame(dx: 0, dy: 0, rotation: 0)
        // Sesión 19 (modelo aprobado): todo hop × 1,6; trabajando
        // rebota rítmico con bounce de 4 pt.
        let hop = (SmokeCharacter.joyHopHeight(
            elapsed: joySince.map { Date().timeIntervalSince($0) } ?? -1
        ) + (style.bounce ? SmokeCharacter.bounceHeight(at: now) : 0)
            + (state == .working ? SmokeCharacter.bounceHeight(at: now, amplitude: 4.0) : 0)) * 1.6
        let shake = style.shake ? SmokeCharacter.shakeOffset(at: now) : 0
        let spin = style.spinTurns > 0
            ? SmokeCharacter.spinAngle(elapsed: stateElapsed, turns: style.spinTurns, duration: style.spinDuration)
            : 0
        // Sesión 19: la inclinación de un estado se multiplica por 1,5;
        // pregunta tiene su propio balanceo curioso; pensando se reclina
        // y buscando se inclina con el balanceo.
        var tilt = style.tilt + (state == .dizzy ? 0.10 * sin(now * 9.0) : 0)
        if state == .question {
            tilt = SmokeCharacter.questionTilt(at: now)
        } else if style.tilt != 0 {
            tilt = style.tilt * 1.5
        }
        if state == .thinking { tilt += -0.10 }
        if state == .searching { tilt += SmokeCharacter.searchTilt(at: now) }
        let squash = SmokeCharacter.squashScale(hopHeight: hop, factor: 1.5)
        let center = CGPoint(
            x: size.width / 2 + CGFloat(shake) + CGFloat(dance.dx) * baseRadius
                + (state == .searching ? CGFloat(SmokeCharacter.searchSway(at: now)) * baseRadius : 0),
            y: size.height / 2 - CGFloat(hop) + CGFloat(dance.dy) * baseRadius
        )
        let leftEye: SmokeEyeShape = style.eye == .wink ? .pill : style.eye
        let rightEye: SmokeEyeShape = style.eye == .wink ? .line : style.eye

        var particles: [(SmokeParticleKind, SmokeParticleFrame)] = []
        if let emote = activeEmote {
            switch emote {
            case .love:
                for seed in 0..<4 {
                    if let f = SmokeCharacter.particleFrame(seed: seed, elapsed: emoteElapsed, life: 1.3, rise: 1.1, drift: 0.35) {
                        particles.append((.heart, f))
                    }
                }
            case .proud:
                for seed in 0..<5 {
                    if let f = SmokeCharacter.particleFrame(seed: seed, elapsed: emoteElapsed, life: 1.2, rise: 1.0, drift: 0.4) {
                        particles.append((.star, f))
                    }
                }
            case .yawn:
                for seed in 0..<2 {
                    if let f = SmokeCharacter.particleFrame(seed: seed, elapsed: emoteElapsed, life: 1.4, rise: 0.9, drift: 0.2) {
                        particles.append((.z, f))
                    }
                }
            default:
                break
            }
        }
        if state == .finished {
            for seed in 0..<5 {
                if let f = SmokeCharacter.particleFrame(seed: seed, elapsed: stateElapsed, life: 1.0, rise: 1.0, drift: 0.45) {
                    particles.append((.spark, f))
                }
            }
        }
        if state == .sleeping {
            for seed in 0..<3 {
                if let f = SmokeCharacter.ambientParticle(seed: seed, time: now, period: 1.6, life: 1.3, rise: 0.9, drift: 0.2) {
                    particles.append((.z, f))
                }
            }
        }
        if state == .ratelimit, let f = SmokeCharacter.sweatFrame(at: now) {
            particles.append((.sweat, f))
        }

        // Sesión 19: el halo respira — trabajando 0,75 ± 0,25 cada
        // 0,9 s; pensando 0,8 ± 0,2 cada 2,4 s.
        var haloOpacity = style.haloOpacity
        if state == .working {
            haloOpacity *= SmokeCharacter.haloPulse(at: now, period: 0.9)
        } else if state == .thinking {
            haloOpacity *= SmokeCharacter.haloPulse(at: now, period: 2.4, base: 0.8, amplitude: 0.2)
        }

        return SmokeFrame(
            center: center, baseRadius: baseRadius,
            leftEye: leftEye, rightEye: rightEye,
            leftOpen: leftOpen, rightOpen: rightOpen,
            pupil: pupil, mouth: style.mouth, blush: style.blush,
            haloRed: style.haloRed, haloGreen: style.haloGreen,
            haloBlue: style.haloBlue, haloOpacity: haloOpacity,
            badge: style.badge, morph: SmokeCharacter.morphFrame(morph: morph),
            spin: spin, tilt: tilt,
            squashX: squash.x, squashY: squash.y,
            danceRotation: dance.rotation,
            particles: particles,
            thoughtDots: state == .thinking ? (0..<3).map { SmokeCharacter.thoughtDot(index: $0, at: now) } : [],
            radarAngle: state == .searching ? SmokeCharacter.radarSweepAngle(at: now) : nil,
            now: now
        )
    }

    // MARK: - Dibujo

    private func drawCloud(
        in context: inout GraphicsContext,
        frame: SmokeFrame
    ) {
        let center = frame.center
        let baseRadius = frame.baseRadius
        // Halo de estado detrás de la nube (la nube sigue blanca).
        if frame.haloOpacity > 0.01 {
            let haloColor = Color(red: frame.haloRed, green: frame.haloGreen, blue: frame.haloBlue)
            let haloPath = Path(ellipseIn: CGRect(
                x: center.x - baseRadius * 1.3, y: center.y - baseRadius * 1.3,
                width: baseRadius * 2.6, height: baseRadius * 2.6
            ))
            context.fill(haloPath, with: .color(haloColor.opacity(frame.haloOpacity)))
        }
        // Vuelta + inclinación + aplastar alrededor del centro; la
        // insignia y las partículas no giran con la nube.
        var transform = CGAffineTransform(translationX: center.x, y: center.y)
        transform = transform.rotated(by: CGFloat(frame.spin + frame.tilt + frame.danceRotation))
        transform = transform.scaledBy(x: CGFloat(frame.squashX), y: CGFloat(frame.squashY))
        transform = transform.translatedBy(x: -center.x, y: -center.y)
        context.concatenate(transform)
        drawCloudBody(in: &context, frame: frame)
        context.concatenate(transform.inverted())
        drawBadge(in: &context, frame: frame)
        drawRadar(in: &context, frame: frame)
        drawThoughtDots(in: &context, frame: frame)
        drawParticles(in: &context, frame: frame)
    }

    private func drawCloudBody(in context: inout GraphicsContext, frame: SmokeFrame) {
        let center = frame.center
        let baseRadius = frame.baseRadius
        let morph = frame.morph
        // Cuerpo: racimo de círculos blancos con borde suave.
        // Hueso #E8E0D0 como halo exterior, blanco como núcleo.
        let halo = Color(red: 0.91, green: 0.88, blue: 0.82)
        let white = Color.white
        let puffs: [(dx: CGFloat, dy: CGFloat, r: CGFloat)] = [
            (0, 0.10, 1.00),
            (-0.62, 0.22, 0.68),
            (0.62, 0.22, 0.68),
            (-0.34, -0.42, 0.62),
            (0.34, -0.42, 0.62),
            (0, -0.58, 0.55),
            (-0.85, -0.05, 0.45),
            (0.85, -0.05, 0.45),
        ]
        let radiusScale = CGFloat((morph.widthScale + morph.heightScale) / 2.0)
        for puff in puffs {
            let puffCenter = CGPoint(
                x: center.x + puff.dx * baseRadius * CGFloat(morph.widthScale),
                y: center.y + puff.dy * baseRadius * CGFloat(morph.heightScale)
            )
            let path = Path(ellipseIn: CGRect(
                x: puffCenter.x - puff.r * baseRadius * radiusScale,
                y: puffCenter.y - puff.r * baseRadius * radiusScale,
                width: puff.r * baseRadius * radiusScale * 2,
                height: puff.r * baseRadius * radiusScale * 2
            ))
            context.fill(path, with: .color(halo.opacity(0.55)))
        }
        for puff in puffs {
            let puffCenter = CGPoint(
                x: center.x + puff.dx * baseRadius * CGFloat(morph.widthScale),
                y: center.y + puff.dy * baseRadius * CGFloat(morph.heightScale)
            )
            let radius = puff.r * baseRadius * 0.88 * radiusScale
            let path = Path(ellipseIn: CGRect(
                x: puffCenter.x - radius,
                y: puffCenter.y - radius,
                width: radius * 2,
                height: radius * 2
            ))
            context.fill(path, with: .color(white.opacity(0.95)))
        }

        // Ranura de buzón al hacer morph.
        if morph.slotOpacity > 0.01 {
            let box = Path(roundedRect: CGRect(
                x: center.x - baseRadius * 1.5, y: center.y - baseRadius * 1.1,
                width: baseRadius * 3.0, height: baseRadius * 2.2
            ), cornerRadius: baseRadius * CGFloat(morph.cornerRadius) * 0.5)
            context.stroke(box, with: .color(Color.white.opacity(0.35 * morph.slotOpacity)), lineWidth: max(1.5, baseRadius * 0.04))
            var slot = Path()
            slot.move(to: CGPoint(x: center.x - baseRadius * 0.7, y: center.y - baseRadius * 0.55))
            slot.addLine(to: CGPoint(x: center.x + baseRadius * 0.7, y: center.y - baseRadius * 0.55))
            context.stroke(slot, with: .color(Color.black.opacity(0.5 * morph.slotOpacity)), lineWidth: max(1.5, baseRadius * 0.05))
        }

        // Ojos: siguen el cursor, con la forma y la apertura del estado.
        // Con morph bajan y se achatan, como en `BotEngine.drawEyes`.
        let eyeSpacing = baseRadius * 0.52
        let eyeY = center.y - baseRadius * 0.05 + baseRadius * 0.14 * CGFloat(morph.slotOpacity)
        let eyeWidth = baseRadius * 0.20
        let eyeHeight = baseRadius * 0.28 * CGFloat(1.0 - 0.5 * morph.slotOpacity)
        drawEye(
            in: &context,
            center: CGPoint(x: center.x - eyeSpacing + frame.pupil.dx, y: eyeY + frame.pupil.dy),
            width: eyeWidth, height: eyeHeight, shape: frame.leftEye, openness: frame.leftOpen
        )
        drawEye(
            in: &context,
            center: CGPoint(x: center.x + eyeSpacing + frame.pupil.dx, y: eyeY + frame.pupil.dy),
            width: eyeWidth, height: eyeHeight, shape: frame.rightEye, openness: frame.rightOpen
        )

        // Rubor (enamorada, orgullosa, feliz).
        if frame.blush > 0.01 {
            let blushColor = Color(red: 1.0, green: 0.6, blue: 0.65)
            for sign in [-1.0, 1.0] {
                let path = Path(ellipseIn: CGRect(
                    x: center.x + sign * baseRadius * 0.55 - baseRadius * 0.10,
                    y: center.y + baseRadius * 0.28 - baseRadius * 0.10,
                    width: baseRadius * 0.20, height: baseRadius * 0.20
                ))
                context.fill(path, with: .color(blushColor.opacity(0.45 * frame.blush)))
            }
        }

        drawMouth(in: &context, frame: frame)
    }

    private func drawEye(
        in context: inout GraphicsContext,
        center: CGPoint,
        width: CGFloat,
        height: CGFloat,
        shape: SmokeEyeShape,
        openness: Double
    ) {
        let ink = Color.black.opacity(0.85)
        let lineWidth = max(1.5, width * 0.14)
        switch shape {
        case .pill, .wide:
            let h = max(1.0, height * CGFloat(openness) * (shape == .wide ? 1.25 : 1.0))
            let path = Path(ellipseIn: CGRect(
                x: center.x - width / 2, y: center.y - h / 2,
                width: width, height: h
            ))
            context.fill(path, with: .color(ink))
        case .dot:
            let d = width * 0.55
            let path = Path(ellipseIn: CGRect(
                x: center.x - d / 2, y: center.y - d / 2,
                width: d, height: d
            ))
            context.fill(path, with: .color(ink))
        case .line, .closed:
            let h = max(1.5, height * 0.08)
            let path = Path(roundedRect: CGRect(
                x: center.x - width / 2, y: center.y - h / 2,
                width: width, height: h
            ), cornerRadius: h / 2)
            context.fill(path, with: .color(ink))
        case .flat:
            let h = max(1.0, height * 0.18)
            let path = Path(ellipseIn: CGRect(
                x: center.x - width / 2, y: center.y - h / 2,
                width: width, height: h
            ))
            context.fill(path, with: .color(ink))
        case .tired:
            let h = max(1.0, height * 0.35)
            let path = Path(ellipseIn: CGRect(
                x: center.x - width / 2, y: center.y - h / 2 + height * 0.06,
                width: width, height: h
            ))
            context.fill(path, with: .color(ink))
        case .happy:
            var arc = Path()
            arc.move(to: CGPoint(x: center.x - width / 2, y: center.y + height * 0.15))
            arc.addQuadCurve(
                to: CGPoint(x: center.x + width / 2, y: center.y + height * 0.15),
                control: CGPoint(x: center.x, y: center.y - height * 0.45)
            )
            context.stroke(arc, with: .color(ink), lineWidth: lineWidth)
        case .spiral:
            var spiral = Path()
            let turns = 2.5
            let steps = 24
            for i in 0...steps {
                let a = CGFloat(i) / CGFloat(steps) * CGFloat(turns) * 2 * .pi
                let r = width * 0.5 * CGFloat(i) / CGFloat(steps)
                let p = CGPoint(x: center.x + r * cos(a), y: center.y + r * sin(a))
                if i == 0 { spiral.move(to: p) } else { spiral.addLine(to: p) }
            }
            context.stroke(spiral, with: .color(ink), lineWidth: lineWidth * 0.8)
        case .wink:
            // El guiño se resuelve por ojo antes de llegar aquí (un ojo
            // pill, el otro línea); si llega, se dibuja como ojo normal.
            let h = max(1.0, height * CGFloat(openness))
            let path = Path(ellipseIn: CGRect(
                x: center.x - width / 2, y: center.y - h / 2,
                width: width, height: h
            ))
            context.fill(path, with: .color(ink))
        }
    }

    private func drawMouth(in context: inout GraphicsContext, frame: SmokeFrame) {
        let center = frame.center
        let baseRadius = frame.baseRadius
        let ink = Color.black.opacity(0.7)
        let lineWidth = max(1.5, baseRadius * 0.05)
        switch frame.mouth {
        case .none:
            break
        case .smile:
            var smile = Path()
            smile.move(to: CGPoint(x: center.x - baseRadius * 0.22, y: center.y + baseRadius * 0.42))
            smile.addQuadCurve(
                to: CGPoint(x: center.x + baseRadius * 0.22, y: center.y + baseRadius * 0.42),
                control: CGPoint(x: center.x, y: center.y + baseRadius * 0.58)
            )
            context.stroke(smile, with: .color(ink), lineWidth: lineWidth)
        case .bigSmile:
            var smile = Path()
            smile.move(to: CGPoint(x: center.x - baseRadius * 0.32, y: center.y + baseRadius * 0.38))
            smile.addQuadCurve(
                to: CGPoint(x: center.x + baseRadius * 0.32, y: center.y + baseRadius * 0.38),
                control: CGPoint(x: center.x, y: center.y + baseRadius * 0.72)
            )
            context.stroke(smile, with: .color(ink), lineWidth: lineWidth)
        case .o:
            let d = baseRadius * 0.18
            let path = Path(ellipseIn: CGRect(
                x: center.x - d / 2, y: center.y + baseRadius * 0.42 - d / 2,
                width: d, height: d
            ))
            context.stroke(path, with: .color(ink), lineWidth: lineWidth)
        case .open:
            let path = Path(ellipseIn: CGRect(
                x: center.x - baseRadius * 0.12, y: center.y + baseRadius * 0.36,
                width: baseRadius * 0.24, height: baseRadius * 0.32
            ))
            context.fill(path, with: .color(ink))
        case .flat:
            var line = Path()
            line.move(to: CGPoint(x: center.x - baseRadius * 0.18, y: center.y + baseRadius * 0.44))
            line.addLine(to: CGPoint(x: center.x + baseRadius * 0.18, y: center.y + baseRadius * 0.44))
            context.stroke(line, with: .color(ink), lineWidth: lineWidth)
        }
    }

    private func drawBadge(in context: inout GraphicsContext, frame: SmokeFrame) {
        let center = frame.center
        let baseRadius = frame.baseRadius
        let color = Color(red: frame.haloRed, green: frame.haloGreen, blue: frame.haloBlue)
        switch frame.badge {
        case .none:
            break
        case .dots:
            for index in 0..<3 {
                let opacity = SmokeCharacter.badgeDotOpacity(index: index, time: frame.now)
                let x = center.x + CGFloat(index - 1) * baseRadius * 0.18
                // Sesión 19: los puntos saltan con rebote de 4 pt,
                // escalonados 0,3 s.
                let y = center.y - baseRadius * 1.02 - CGFloat(SmokeCharacter.dotBob(at: frame.now, index: index))
                let r = baseRadius * 0.055
                let path = Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
                context.fill(path, with: .color(color.opacity(opacity)))
            }
        case .bang:
            context.draw(
                Text("!").font(.system(size: baseRadius * 0.6, weight: .bold)).foregroundColor(color),
                at: CGPoint(x: center.x + baseRadius * 0.95, y: center.y - baseRadius * 0.95)
            )
        case .question:
            // Sesión 19: "?" flotando sobre la nube, sube y baja y late.
            let qy = center.y - baseRadius * 1.15 + sin(frame.now * 2) * baseRadius * 0.05
            let opacity = 0.7 + 0.3 * sin(frame.now * 2)
            context.draw(
                Text("?").font(.system(size: baseRadius * 0.7, weight: .bold)).foregroundColor(color.opacity(opacity)),
                at: CGPoint(x: center.x, y: qy)
            )
        }
    }

    /// Radar al buscar (sesión 19): arco índigo girando alrededor
    /// de la nube, con una estela tenue detrás.
    private func drawRadar(in context: inout GraphicsContext, frame: SmokeFrame) {
        guard let angle = frame.radarAngle else { return }
        let center = frame.center
        let baseRadius = frame.baseRadius
        let radius = baseRadius * 1.55
        let indigo = Color(red: 0.388, green: 0.396, blue: 0.949)
        let lineWidth = max(2, baseRadius * 0.06)
        var sweep = Path()
        sweep.addArc(center: center, radius: radius, startAngle: Angle(radians: angle), endAngle: Angle(radians: angle + 0.9), clockwise: false)
        context.stroke(sweep, with: .color(indigo.opacity(0.55)), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
        var trail = Path()
        trail.addArc(center: center, radius: radius, startAngle: Angle(radians: angle - 0.5), endAngle: Angle(radians: angle + 0.1), clockwise: false)
        context.stroke(trail, with: .color(indigo.opacity(0.25)), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
    }

    /// Burbujas de pensamiento (sesión 19): tres puntos blancos que
    /// suben en bucle sobre la nube al pensar.
    private func drawThoughtDots(in context: inout GraphicsContext, frame: SmokeFrame) {
        let center = frame.center
        let baseRadius = frame.baseRadius
        for dot in frame.thoughtDots {
            let pos = CGPoint(
                x: center.x + dot.offset.dx * baseRadius,
                y: center.y + dot.offset.dy * baseRadius
            )
            let r = CGFloat(dot.radius) * baseRadius
            let path = Path(ellipseIn: CGRect(x: pos.x - r, y: pos.y - r, width: r * 2, height: r * 2))
            context.fill(path, with: .color(Color.white.opacity(dot.opacity)))
        }
    }

    private func drawParticles(in context: inout GraphicsContext, frame: SmokeFrame) {
        let center = frame.center
        let baseRadius = frame.baseRadius
        for (kind, particle) in frame.particles {
            let pos = CGPoint(
                x: center.x + particle.offset.dx * baseRadius,
                y: center.y - baseRadius * 0.8 + particle.offset.dy * baseRadius
            )
            let pr = baseRadius * 0.18 * CGFloat(particle.scale)
            let rect = CGRect(x: pos.x - pr, y: pos.y - pr, width: pr * 2, height: pr * 2)
            switch kind {
            case .heart:
                context.fill(heartPath(in: rect), with: .color(Color(red: 1.0, green: 0.35, blue: 0.45).opacity(particle.opacity)))
            case .star:
                context.fill(starPath(in: rect), with: .color(Color(red: 1.0, green: 0.8, blue: 0.3).opacity(particle.opacity)))
            case .spark:
                context.fill(diamondPath(in: rect), with: .color(Color.white.opacity(particle.opacity)))
            case .sweat:
                context.fill(teardropPath(in: rect), with: .color(Color(red: 0.6, green: 0.85, blue: 1.0).opacity(particle.opacity)))
            case .z:
                context.draw(
                    Text("z").font(.system(size: baseRadius * 0.34 * CGFloat(particle.scale), weight: .bold)).foregroundColor(.white.opacity(particle.opacity)),
                    at: pos
                )
            }
        }
    }

    // MARK: - Paths de partículas (sin imágenes)

    private func heartPath(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addCurve(
            to: CGPoint(x: rect.minX, y: rect.minY + h * 0.35),
            control1: CGPoint(x: rect.minX + w * 0.1, y: rect.maxY - h * 0.25),
            control2: CGPoint(x: rect.minX, y: rect.minY + h * 0.65)
        )
        path.addArc(center: CGPoint(x: rect.minX + w * 0.25, y: rect.minY + h * 0.25), radius: w * 0.25, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: true)
        path.addArc(center: CGPoint(x: rect.maxX - w * 0.25, y: rect.minY + h * 0.25), radius: w * 0.25, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: true)
        path.addCurve(
            to: CGPoint(x: rect.midX, y: rect.maxY),
            control1: CGPoint(x: rect.maxX, y: rect.minY + h * 0.65),
            control2: CGPoint(x: rect.maxX - w * 0.1, y: rect.maxY - h * 0.25)
        )
        path.closeSubpath()
        return path
    }

    private func starPath(in rect: CGRect) -> Path {
        var path = Path()
        let cx = rect.midX
        let cy = rect.midY
        let outer = rect.width / 2
        let inner = outer * 0.45
        for i in 0..<10 {
            let angle = -CGFloat.pi / 2 + CGFloat(i) * CGFloat.pi / 5
            let r = i % 2 == 0 ? outer : inner
            let p = CGPoint(x: cx + r * cos(angle), y: cy + r * sin(angle))
            if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
        }
        path.closeSubpath()
        return path
    }

    private func diamondPath(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        path.closeSubpath()
        return path
    }

    private func teardropPath(in rect: CGRect) -> Path {
        var path = Path()
        let cx = rect.midX
        let r = rect.width * 0.38
        let cy = rect.midY + rect.height * 0.12
        path.move(to: CGPoint(x: cx, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: cx - r, y: cy),
            control: CGPoint(x: cx - r * 0.9, y: rect.minY + rect.height * 0.45)
        )
        path.addArc(center: CGPoint(x: cx, y: cy), radius: r, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
        path.addQuadCurve(
            to: CGPoint(x: cx, y: rect.minY),
            control: CGPoint(x: cx + r * 0.9, y: rect.minY + rect.height * 0.45)
        )
        path.closeSubpath()
        return path
    }
}
