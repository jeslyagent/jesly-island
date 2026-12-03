import CoreGraphics
import Foundation

/// Matemática del personaje de JESLY: una nube de humo blanca.
///
/// Lógica pura, sin AppKit ni SwiftUI: se prueba sin compilar la app
/// (`Tests/JeslyIslandTests/SmokeCharacterTests.swift`). La vista
/// (`SmokeCloudView`) solo dibuja lo que estas funciones calculan.
///
/// La maqueta aprobada de la esfera de humo (artifact
/// maqueta-esfera-jarvis v8) es la referencia visual. Nada de Mochi:
/// ni su forma, ni su nombre, ni sus sonidos, ni sus colores.
///
/// - Respiración en espera: la nube crece y encoge despacio.
/// - Parpadeos: cada pocos segundos, los ojos se cierran un instante.
/// - Ojos que siguen el cursor: las pupilas se mueven hacia el mouse.
/// - Saltito de alegría: al terminar un agente, la nube salta.
/// - Sesión 18: estados de trabajo, emotes, baile a 112 BPM, morph a
///   buzón y partículas — la nube sigue blanca; el estado se ve en los
///   ojos, el halo y la insignia, nunca tiñendo el cuerpo.
/// Forma de los ojos de la nube (sesión 18).
public enum SmokeEyeShape: Sendable {
    case pill, wide, dot, line, flat, happy, closed, spiral, tired, wink
}

/// Boca de la nube (sesión 18).
public enum SmokeMouth: Sendable {
    case none, smile, bigSmile, o, open, flat
}

/// Partícula de la nube (sesión 18), dibujada como path, sin imágenes.
public enum SmokeParticleKind: Sendable {
    case heart, star, spark, sweat, z
}

/// Un fotograma de partícula: desplazamiento en unidades de `baseRadius`
/// (Y negativa = sube), opacidad y escala. Todo valores, Sendable.
public struct SmokeParticleFrame: Sendable {
    public let offset: CGVector
    public let opacity: Double
    public let scale: Double
}

/// Baile a 112 BPM (sesión 18): desplazamiento en unidades de
/// `baseRadius` y giro en radianes.
public struct SmokeDanceFrame: Sendable {
    public let dx: Double
    public let dy: Double
    public let rotation: Double
}

/// Forma del morph 0...1 hacia buzón (sesión 18).
public struct SmokeMorphFrame: Sendable {
    public let widthScale: Double
    public let heightScale: Double
    public let cornerRadius: Double
    public let slotOpacity: Double
}

/// Una burbuja de pensamiento (sesión 19): desplazamiento en unidades
/// de `baseRadius` (Y negativa = sube), radio y opacidad.
public struct SmokeThoughtDot: Sendable {
    public let offset: CGVector
    public let radius: Double
    public let opacity: Double
}

public enum SmokeCharacter {
    /// Escala de la respiración en el instante `time` (segundos).
    /// Periodo 3 s, amplitud ±3%: despacio, como Coucou en espera.
    public static func breathScale(at time: TimeInterval) -> Double {
        1.0 + 0.03 * sin(2.0 * .pi * time / 3.0)
    }

    /// Apertura de los ojos (1 = abiertos, 0 = cerrados) en `time`.
    /// Parpadeo cada 4 s, dura 0,12 s. El parpadeo es una rampa de
    /// bajada y subida, no un corte seco.
    public static func eyeOpenness(at time: TimeInterval) -> Double {
        let cycle = time.truncatingRemainder(dividingBy: 4.0)
        let blinkDuration = 0.12
        guard cycle < blinkDuration else { return 1.0 }
        let half = blinkDuration / 2.0
        if cycle < half {
            return 1.0 - (cycle / half)
        }
        return (cycle - half) / half
    }

    /// Desplazamiento de la pupila hacia el cursor.
    /// `cursor` en coordenadas de la vista; `size` es el tamaño de la
    /// nube. El desplazamiento se limita a `maxOffset` puntos para que
    /// la pupila nunca salga del ojo.
    public static func pupilOffset(
        cursor: CGPoint,
        size: CGSize,
        maxOffset: CGFloat = 4.0
    ) -> CGVector {
        guard size.width > 0, size.height > 0 else { return CGVector.zero }
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let dx = cursor.x - center.x
        let dy = cursor.y - center.y
        let distance = sqrt(dx * dx + dy * dy)
        guard distance > 0.001 else { return CGVector.zero }
        let scale = min(maxOffset / distance, 1.0)
        // En la vista, Y crece hacia abajo; la pupila sigue al cursor.
        return CGVector(dx: dx * scale, dy: dy * scale)
    }

    /// Altura del saltito de alegría, en puntos.
    /// `elapsed` son los segundos desde que terminó el agente.
    /// Dura 0,6 s: sube y baja en parábola, con pico de 10 pt.
    public static func joyHopHeight(elapsed: TimeInterval) -> Double {
        let duration = 0.6
        guard elapsed >= 0, elapsed <= duration else { return 0 }
        let t = elapsed / duration
        return 10.0 * 4.0 * t * (1.0 - t)
    }

    /// ¿Está saltando de alegría en este instante?
    public static func isHopping(elapsed: TimeInterval?) -> Bool {
        guard let elapsed else { return false }
        return elapsed >= 0 && elapsed <= 0.6
    }

    // MARK: - Sesión 18: estados, emotes, baile, morph, partículas
    //
    // Todo puro y sin `BotState`/`BotEmote`: la vista traduce el estado
    // de Coucou a estos parámetros (la tabla vive en `SmokeCloudView`).
    // Se prueba sin compilar la app (`tests/SmokeCharacterTests.swift`).

    /// Respiración con periodo y amplitud: en espera 3 s ±3%; dormida
    /// (`slow`) 5 s ±5%, más lenta y profunda, como Coucou.
    public static func breathScale(at time: TimeInterval, slow: Bool) -> Double {
        if slow { return 1.0 + 0.05 * sin(2.0 * .pi * time / 5.0) }
        return breathScale(at: time)
    }

    /// Apertura de cada ojo (1 = abierto, 0 = cerrado) según la forma
    /// y el parpadeo en curso (`blink` = `eyeOpenness(at:)`).
    public static func eyeOpenness(
        for shape: SmokeEyeShape,
        blink: Double
    ) -> (left: Double, right: Double) {
        switch shape {
        case .pill, .wide, .dot, .spiral:
            return (blink, blink)
        case .happy:
            return (1, 1)
        case .closed, .line:
            return (0.08, 0.08)
        case .flat:
            return (0.12, 0.12)
        case .tired:
            return (0.35, 0.35)
        case .wink:
            return (blink, 0.08)
        }
    }

    /// Dirección de la mirada, en unidades normalizadas (-1...1):
    /// pensando mira arriba; buscando escanea de lado a lado
    /// (como `BotEngine` con `cfg.scans`); si no, cero.
    /// Sesión 19: al buscar, la mirada salta (`searchLookX`) en vez
    /// de deslizarse.
    public static func lookOffset(
        thinking: Bool,
        scanning: Bool,
        at time: TimeInterval
    ) -> CGVector {
        if thinking { return CGVector(dx: 0.35, dy: -0.55) }
        if scanning { return CGVector(dx: searchLookX(at: time), dy: -0.06) }
        return .zero
    }

    /// Rebote continuo (aprobación): 0...`amplitude`, periodo 0,9 s.
    public static func bounceHeight(at time: TimeInterval, amplitude: Double = 6.0) -> Double {
        amplitude * (0.5 - 0.5 * cos(2.0 * .pi * time / 0.9))
    }

    /// Sacudida horizontal (error): ±2 pt a 40 rad/s.
    public static func shakeOffset(at time: TimeInterval) -> Double {
        2.0 * sin(time * 40.0)
    }

    /// Ángulo de vuelta (terminado: 1 vuelta en 0,95 s; mareada: 2 en
    /// 1,3 s, como `BotEngine.doRoll`): arranque y frenada suaves.
    /// Pasada la duración vale 2π × vueltas, o sea, identidad.
    public static func spinAngle(elapsed: TimeInterval, turns: Double, duration: Double) -> Double {
        guard duration > 0 else { return 0 }
        let t = min(1.0, max(0.0, elapsed / duration))
        let eased = t < 0.5 ? 4 * t * t * t : 1 - pow(-2 * t + 2, 3) / 2
        return 2.0 * .pi * turns * eased
    }

    /// Baile a 112 BPM, como `BotEngine.applyDance`: rebote, balanceo
    /// y giro, en unidades de `baseRadius` (dx/dy) y radianes.
    public static func danceFrame(at time: TimeInterval) -> SmokeDanceFrame {
        let beat = time * 112.0 / 60.0
        let wave = sin(.pi * beat)
        let hop = abs(wave)
        return SmokeDanceFrame(dx: 0.08 * wave, dy: -0.20 * hop, rotation: 0.10 * wave)
    }

    /// Forma del morph 0...1 (hacia buzón): la nube se ensancha, se
    /// achata, las esquinas se cierran y aparece la ranura.
    public static func morphFrame(morph: Double) -> SmokeMorphFrame {
        let m = min(1.0, max(0.0, morph))
        return SmokeMorphFrame(
            widthScale: 1.0 + 0.35 * m,
            heightScale: 1.0 - 0.25 * m,
            cornerRadius: 1.0 - 0.70 * m,
            slotOpacity: m
        )
    }

    /// Aplastar y estirar al saltar: con `hopHeight` 10 pt, x 0,875 / y 1,167.
    /// Sesión 19: `factor` 1,5 (el modelo aprobado amplifica todo hop).
    public static func squashScale(hopHeight: Double, factor: Double = 1.0) -> (x: Double, y: Double) {
        let h = hopHeight * factor
        return (x: max(0.85, 1.0 - h / 80.0), y: min(1.2, 1.0 + h / 60.0))
    }

    /// ¿Sigue activo un emote que empezó hace `elapsed` segundos?
    /// Dura 1,8 s, como `BotEngine.triggerEmote`.
    public static func isEmoteActive(elapsed: TimeInterval, duration: Double = 1.8) -> Bool {
        elapsed >= 0 && elapsed <= duration
    }

    /// Un fotograma de partícula emitida: `seed` escalona el nacimiento
    /// (0,14 s por semilla), sube `rise` y se desvanece en `life`.
    /// Nil antes de nacer o tras morir.
    public static func particleFrame(
        seed: Int,
        elapsed: TimeInterval,
        life: Double,
        rise: Double,
        drift: Double
    ) -> SmokeParticleFrame? {
        let age = elapsed - Double(seed) * 0.14
        guard age >= 0, age <= life, life > 0 else { return nil }
        return particleFrameAt(age: age, seed: seed, life: life, rise: rise, drift: drift)
    }

    /// Partícula ambiental en ciclo continuo (Z al dormir): nace cada
    /// `period` segundos, escalonada por `seed`. Nil fuera de su vida.
    public static func ambientParticle(
        seed: Int,
        time: TimeInterval,
        period: Double,
        life: Double,
        rise: Double,
        drift: Double
    ) -> SmokeParticleFrame? {
        guard period > 0 else { return nil }
        let age = (time + Double(seed) * period / 3.0).truncatingRemainder(dividingBy: period)
        guard age <= life else { return nil }
        return particleFrameAt(age: age, seed: seed, life: life, rise: rise, drift: drift)
    }

    /// Gota de sudor (límite de ritmo): baja por el lado derecho en un
    /// ciclo de 2 s y vuelve a empezar.
    public static func sweatFrame(at time: TimeInterval) -> SmokeParticleFrame? {
        let age = time.truncatingRemainder(dividingBy: 2.0)
        let p = age / 2.0
        return SmokeParticleFrame(
            offset: CGVector(dx: 0.55, dy: -0.5 + 0.9 * p),
            opacity: age < 1.6 ? 1.0 : 1.0 - (age - 1.6) / 0.4,
            scale: 1.0
        )
    }

    /// Opacidad de un punto de la insignia de trabajo (3 puntos que laten).
    public static func badgeDotOpacity(index: Int, time: TimeInterval) -> Double {
        0.35 + 0.65 * (0.5 - 0.5 * cos(2.0 * .pi * (time * 1.5 + Double(index) * 0.33)))
    }

    // MARK: - Sesión 19: modelo aprobado (Propuesta)
    //
    // El modelo interactivo aprobado por JC (variante Propuesta) es
    // ahora el comportamiento real: la variante Actual se reemplaza,
    // no hay toggle en la app.

    /// Pulso del halo: factor que multiplica su opacidad base.
    /// Trabajando: 0,75 ± 0,25 con periodo 0,9 s; pensando: 0,8 ± 0,2
    /// con periodo 2,4 s.
    public static func haloPulse(at time: TimeInterval, period: Double, base: Double = 0.75, amplitude: Double = 0.25) -> Double {
        guard period > 0 else { return base }
        return base + amplitude * sin(2.0 * .pi * time / period)
    }

    /// Burbuja de pensamiento `index` (0, 1, 2) en el instante `time`:
    /// sube en bucle (ciclo de 2 s) y se desvanece.
    public static func thoughtDot(index: Int, at time: TimeInterval) -> SmokeThoughtDot {
        let cycle = (time * 0.5 + Double(index) / 3.0).truncatingRemainder(dividingBy: 1.0)
        return SmokeThoughtDot(
            offset: CGVector(dx: 0.35 + Double(index) * 0.12, dy: -(1.15 + cycle * 0.55)),
            radius: 0.05 + 0.05 * cycle,
            opacity: (1.0 - cycle) * 0.9
        )
    }

    /// Balanceo de toda la nube al buscar, en unidades de `baseRadius`:
    /// ±0,20 a 2,6 rad/s, siguiendo la mirada.
    public static func searchSway(at time: TimeInterval) -> Double {
        0.20 * sin(time * 2.6)
    }

    /// Inclinación al buscar: ±0,12 a 2,6 rad/s, con el balanceo.
    public static func searchTilt(at time: TimeInterval) -> Double {
        0.12 * sin(time * 2.6)
    }

    /// Mirada al buscar: salta de lado a lado en vez de deslizarse —
    /// se queda en cada extremo y cruza rápido por el centro.
    public static func searchLookX(at time: TimeInterval) -> Double {
        let s = sin(time * 2.6)
        if s > 0.5 { return 0.6 }
        if s < -0.5 { return -0.6 }
        return s * 1.2
    }

    /// Inclinación curiosa (pregunta, sesión 19): 0,25 de base con
    /// balanceo ±0,08 a 1,5 rad/s; sustituye la inclinación fija 0,17
    /// (0,17 × 1,5 ≈ 0,25).
    public static func questionTilt(at time: TimeInterval) -> Double {
        0.25 + 0.08 * sin(time * 1.5)
    }

    /// Ángulo del radar al buscar (sesión 19): gira a 1,2 rad/s.
    public static func radarSweepAngle(at time: TimeInterval) -> Double {
        time * 1.2
    }

    /// Cuánto baja un punto de la insignia de trabajo (sesión 19):
    /// rebote de 4 pt, escalonado 0,3 s por punto.
    public static func dotBob(at time: TimeInterval, index: Int, amplitude: Double = 4.0) -> Double {
        bounceHeight(at: time + Double(index) * 0.3, amplitude: amplitude)
    }

    private static func particleFrameAt(
        age: Double, seed: Int, life: Double, rise: Double, drift: Double
    ) -> SmokeParticleFrame {
        let p = age / life
        let opacity = p < 0.1 ? p / 0.1 : 1.0 - (p - 0.1) / 0.9
        return SmokeParticleFrame(
            offset: CGVector(dx: drift * sin(age * 2.0 + Double(seed)), dy: -rise * p),
            opacity: opacity,
            scale: 0.7 + 0.3 * p
        )
    }
}
