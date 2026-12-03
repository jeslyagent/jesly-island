import CoreGraphics
import Foundation

/// Tests de la matemática pura de `SmokeCharacter` (sesión 18).
/// Mismo patrón que `DesktopMochiTests`: `@main` con `precondition`,
/// sin XCTest. Se corre con `scripts/test-smoke-character.sh`
/// (en la Mac: `swiftc` con el SDK; en esta VM no hay toolchain Swift).
@main
enum SmokeCharacterTests {
    static func main() {
        testBreath()
        testBlink()
        testPupil()
        testJoyHop()
        testEyeOpennessForShape()
        testLookOffset()
        testBounceAndShake()
        testSpin()
        testDance()
        testMorph()
        testSquash()
        testEmoteActive()
        testParticleFrame()
        testAmbientParticle()
        testSweat()
        testBadgeDots()
        testHaloPulse()
        testThoughtDot()
        testSearch()
        testQuestionTilt()
        testRadar()
        testDotBob()
        testSquashFactor()
        print("SmokeCharacter: all cases passed")
    }

    private static func check(_ value: Double, _ expected: Double, _ message: String) {
        precondition(abs(value - expected) < 0.001, "\(message): got \(value), expected \(expected)")
    }

    // MARK: - Respiración

    static func testBreath() {
        check(SmokeCharacter.breathScale(at: 0), 1.0, "breath at 0")
        check(SmokeCharacter.breathScale(at: 0.75), 1.03, "breath peak at 0.75s")
        check(SmokeCharacter.breathScale(at: 2.25), 0.97, "breath trough at 2.25s")
        check(SmokeCharacter.breathScale(at: 1.25, slow: true), 1.05, "slow breath peak at 1.25s")
        check(SmokeCharacter.breathScale(at: 3.75, slow: true), 0.95, "slow breath trough at 3.75s")
    }

    // MARK: - Parpadeo

    static func testBlink() {
        check(SmokeCharacter.eyeOpenness(at: 2.0), 1.0, "eyes open mid-cycle")
        check(SmokeCharacter.eyeOpenness(at: 0.06), 0.0, "eyes shut at blink middle")
        check(SmokeCharacter.eyeOpenness(at: 4.06), 0.0, "blink repeats every 4s")
        check(SmokeCharacter.eyeOpenness(at: 0.09), 0.5, "blink reopening halfway")
    }

    // MARK: - Pupila

    static func testPupil() {
        let centered = SmokeCharacter.pupilOffset(cursor: CGPoint(x: 50, y: 50), size: CGSize(width: 100, height: 100))
        check(Double(centered.dx), 0, "pupil centered")
        check(Double(centered.dy), 0, "pupil centered y")
        let right = SmokeCharacter.pupilOffset(cursor: CGPoint(x: 100, y: 50), size: CGSize(width: 100, height: 100))
        check(Double(right.dx), 4.0, "pupil clamped to 4pt right")
        check(Double(right.dy), 0, "pupil no vertical drift")
        let empty = SmokeCharacter.pupilOffset(cursor: .zero, size: .zero)
        check(Double(empty.dx), 0, "pupil with zero size")
    }

    // MARK: - Saltito

    static func testJoyHop() {
        check(SmokeCharacter.joyHopHeight(elapsed: 0.3), 10.0, "hop peak is 10pt")
        check(SmokeCharacter.joyHopHeight(elapsed: -1), 0, "no hop before start")
        check(SmokeCharacter.joyHopHeight(elapsed: 0.7), 0, "no hop after 0.6s")
        precondition(!SmokeCharacter.isHopping(elapsed: nil), "nil elapsed is not hopping")
        precondition(SmokeCharacter.isHopping(elapsed: 0.3), "0.3s is hopping")
    }

    // MARK: - Apertura por forma de ojo

    static func testEyeOpennessForShape() {
        let pill = SmokeCharacter.eyeOpenness(for: .pill, blink: 0.5)
        check(pill.left, 0.5, "pill follows blink")
        check(pill.right, 0.5, "pill follows blink right")
        let wink = SmokeCharacter.eyeOpenness(for: .wink, blink: 1.0)
        check(wink.left, 1.0, "wink keeps left open")
        check(wink.right, 0.08, "wink shuts right")
        let closed = SmokeCharacter.eyeOpenness(for: .closed, blink: 1.0)
        check(closed.left, 0.08, "closed stays shut")
        let tired = SmokeCharacter.eyeOpenness(for: .tired, blink: 1.0)
        check(tired.left, 0.35, "tired is half open")
        let happy = SmokeCharacter.eyeOpenness(for: .happy, blink: 0.0)
        check(happy.left, 1.0, "happy ignores blink")
    }

    // MARK: - Mirada

    static func testLookOffset() {
        let thinking = SmokeCharacter.lookOffset(thinking: true, scanning: false, at: 0)
        check(Double(thinking.dx), 0.35, "thinking looks right")
        check(Double(thinking.dy), -0.55, "thinking looks up")
        let searching = SmokeCharacter.lookOffset(thinking: false, scanning: true, at: 0)
        check(Double(searching.dx), 0, "scanning starts centered")
        check(Double(searching.dy), -0.06, "scanning slightly up")
        let idle = SmokeCharacter.lookOffset(thinking: false, scanning: false, at: 0)
        check(Double(idle.dx), 0, "idle has no fixed look")
    }

    // MARK: - Rebote y sacudida

    static func testBounceAndShake() {
        check(SmokeCharacter.bounceHeight(at: 0), 0, "bounce starts at 0")
        check(SmokeCharacter.bounceHeight(at: 0.45), 6.0, "bounce peak at 0.45s")
        check(SmokeCharacter.bounceHeight(at: 0.9), 0, "bounce back at 0.9s")
        check(SmokeCharacter.shakeOffset(at: 0), 0, "shake starts at 0")
        check(SmokeCharacter.shakeOffset(at: Double.pi / 80), 2.0, "shake peak is 2pt")
    }

    // MARK: - Vuelta

    static func testSpin() {
        check(SmokeCharacter.spinAngle(elapsed: 0, turns: 1, duration: 0.95), 0, "spin starts at 0")
        check(SmokeCharacter.spinAngle(elapsed: 0.475, turns: 1, duration: 0.95), Double.pi, "spin halfway at 0.475s")
        check(SmokeCharacter.spinAngle(elapsed: 0.95, turns: 1, duration: 0.95), 2 * Double.pi, "spin ends at 2pi")
        check(SmokeCharacter.spinAngle(elapsed: 2.0, turns: 1, duration: 0.95), 2 * Double.pi, "spin stays at 2pi")
        check(SmokeCharacter.spinAngle(elapsed: 0.65, turns: 2, duration: 1.3), 2 * Double.pi, "dizzy halfway is one turn")
    }

    // MARK: - Baile 112 BPM

    static func testDance() {
        let rest = SmokeCharacter.danceFrame(at: 0)
        check(rest.dx, 0, "dance starts centered")
        check(rest.dy, 0, "dance starts on the ground")
        check(rest.rotation, 0, "dance starts straight")
        let beat = SmokeCharacter.danceFrame(at: 30.0 / 112.0)
        check(beat.dx, 0.08, "dance sways right on the beat")
        check(beat.dy, -0.20, "dance hops on the beat")
        check(beat.rotation, 0.10, "dance tilts on the beat")
    }

    // MARK: - Morph

    static func testMorph() {
        let flat = SmokeCharacter.morphFrame(morph: 0)
        check(flat.widthScale, 1.0, "no morph is full width")
        check(flat.heightScale, 1.0, "no morph is full height")
        check(flat.cornerRadius, 1.0, "no morph is round")
        check(flat.slotOpacity, 0, "no morph has no slot")
        let half = SmokeCharacter.morphFrame(morph: 0.5)
        check(half.widthScale, 1.175, "half morph widens")
        check(half.heightScale, 0.875, "half morph flattens")
        check(half.cornerRadius, 0.65, "half morph corners")
        check(half.slotOpacity, 0.5, "half morph slot")
        let full = SmokeCharacter.morphFrame(morph: 1)
        check(full.widthScale, 1.35, "full morph widest")
        check(full.heightScale, 0.75, "full morph flattest")
        check(full.cornerRadius, 0.30, "full morph corners")
        check(full.slotOpacity, 1.0, "full morph slot")
        let clamped = SmokeCharacter.morphFrame(morph: 2)
        check(clamped.slotOpacity, 1.0, "morph clamps at 1")
    }

    // MARK: - Aplastar y estirar

    static func testSquash() {
        let rest = SmokeCharacter.squashScale(hopHeight: 0)
        check(rest.x, 1.0, "no hop is not squashed")
        check(rest.y, 1.0, "no hop is not stretched")
        let peak = SmokeCharacter.squashScale(hopHeight: 10)
        check(peak.x, 0.875, "hop squashes x")
        check(peak.y, 1.0 + 10.0 / 60.0, "hop stretches y")
    }

    // MARK: - Emote activo

    static func testEmoteActive() {
        precondition(SmokeCharacter.isEmoteActive(elapsed: 0), "emote active at 0")
        precondition(SmokeCharacter.isEmoteActive(elapsed: 1.8), "emote active at 1.8s")
        precondition(!SmokeCharacter.isEmoteActive(elapsed: 1.81), "emote over after 1.8s")
        precondition(!SmokeCharacter.isEmoteActive(elapsed: -0.5), "emote not active before start")
    }

    // MARK: - Partículas emitidas

    static func testParticleFrame() {
        precondition(SmokeCharacter.particleFrame(seed: 0, elapsed: -0.1, life: 1.3, rise: 1.1, drift: 0.35) == nil, "particle nil before birth")
        precondition(SmokeCharacter.particleFrame(seed: 1, elapsed: 0.13, life: 1.3, rise: 1.1, drift: 0.35) == nil, "seed 1 not born at 0.13s")
        let born = SmokeCharacter.particleFrame(seed: 1, elapsed: 0.14, life: 1.3, rise: 1.1, drift: 0.35)
        precondition(born != nil, "seed 1 born at 0.14s")
        check(born?.opacity ?? -1, 0, "particle starts transparent")
        check(born?.scale ?? -1, 0.7, "particle starts small")
        precondition(SmokeCharacter.particleFrame(seed: 0, elapsed: 1.4, life: 1.3, rise: 1.1, drift: 0.35) == nil, "particle dead after life")
        let mid = SmokeCharacter.particleFrame(seed: 0, elapsed: 0.65, life: 1.3, rise: 1.1, drift: 0.35)
        check(Double(mid?.offset.dy ?? 0), -0.55, "particle halfway up at half life")
        check(mid?.opacity ?? -1, 1.0 - 0.4 / 0.9, "particle fading at half life")
        check(mid?.scale ?? -1, 0.85, "particle grown at half life")
        precondition(abs(Double(mid?.offset.dx ?? 99)) <= 0.35, "particle drift bounded")
    }

    // MARK: - Partículas ambientales

    static func testAmbientParticle() {
        let born = SmokeCharacter.ambientParticle(seed: 0, time: 0, period: 1.6, life: 1.3, rise: 0.9, drift: 0.2)
        precondition(born != nil, "ambient particle alive at 0")
        check(born?.opacity ?? -1, 0, "ambient particle starts transparent")
        precondition(SmokeCharacter.ambientParticle(seed: 0, time: 1.5, period: 1.6, life: 1.3, rise: 0.9, drift: 0.2) == nil, "ambient particle dead past life")
        let next = SmokeCharacter.ambientParticle(seed: 0, time: 1.6, period: 1.6, life: 1.3, rise: 0.9, drift: 0.2)
        precondition(next != nil, "ambient particle reborn each period")
    }

    // MARK: - Sudor

    static func testSweat() {
        let start = SmokeCharacter.sweatFrame(at: 0)
        check(Double(start?.offset.dx ?? 0), 0.55, "sweat on the right side")
        check(Double(start?.offset.dy ?? 0), -0.5, "sweat starts at the top")
        check(start?.opacity ?? -1, 1.0, "sweat starts opaque")
        let late = SmokeCharacter.sweatFrame(at: 1.9)
        check(Double(late?.offset.dy ?? 0), 0.355, "sweat slides down")
        check(late?.opacity ?? -1, 0.25, "sweat fades at the end")
        let looped = SmokeCharacter.sweatFrame(at: 2.0)
        check(Double(looped?.offset.dy ?? 0), -0.5, "sweat loops every 2s")
    }

    // MARK: - Insignia de trabajo

    static func testBadgeDots() {
        check(SmokeCharacter.badgeDotOpacity(index: 0, time: 0), 0.35, "first dot dim at 0")
        let first = SmokeCharacter.badgeDotOpacity(index: 0, time: 0)
        let second = SmokeCharacter.badgeDotOpacity(index: 1, time: 0)
        precondition(abs(first - second) > 0.1, "dots are out of phase")
        for index in 0..<3 {
            let value = SmokeCharacter.badgeDotOpacity(index: index, time: 1.23)
            precondition(value >= 0.35 && value <= 1.0, "dot opacity in range")
        }
    }

    // MARK: - Sesión 19: halo que respira

    static func testHaloPulse() {
        check(SmokeCharacter.haloPulse(at: 0, period: 0.9), 0.75, "working halo dim at 0")
        check(SmokeCharacter.haloPulse(at: 0.225, period: 0.9), 1.0, "working halo full at quarter period")
        check(SmokeCharacter.haloPulse(at: 0.45, period: 0.9), 0.75, "working halo back at half period")
        check(SmokeCharacter.haloPulse(at: 0, period: 2.4, base: 0.8, amplitude: 0.2), 0.8, "thinking halo dim at 0")
        check(SmokeCharacter.haloPulse(at: 0.6, period: 2.4, base: 0.8, amplitude: 0.2), 1.0, "thinking halo full at quarter period")
    }

    // MARK: - Sesión 19: burbujas de pensamiento

    static func testThoughtDot() {
        let first = SmokeCharacter.thoughtDot(index: 0, at: 0)
        check(Double(first.offset.dx), 0.35, "first thought dot x")
        check(Double(first.offset.dy), -1.15, "first thought dot y")
        check(first.radius, 0.05, "first thought dot small")
        check(first.opacity, 0.9, "first thought dot opaque")
        let second = SmokeCharacter.thoughtDot(index: 1, at: 0)
        check(Double(second.offset.dx), 0.47, "second thought dot x")
        check(Double(second.offset.dy), -1.3333, "second thought dot y")
        check(second.radius, 0.0667, "second thought dot bigger")
        check(second.opacity, 0.6, "second thought dot fading")
        let third = SmokeCharacter.thoughtDot(index: 2, at: 0)
        check(Double(third.offset.dx), 0.59, "third thought dot x")
        check(third.opacity, 0.3, "third thought dot faintest")
        let looped = SmokeCharacter.thoughtDot(index: 0, at: 2.0)
        check(Double(looped.offset.dy), -1.15, "thought dot loops every 2s")
    }

    // MARK: - Sesión 19: buscando

    static func testSearch() {
        check(SmokeCharacter.searchSway(at: 0), 0, "sway starts centered")
        check(SmokeCharacter.searchSway(at: Double.pi / 5.2), 0.2, "sway peak is 0.2 baseRadius")
        check(SmokeCharacter.searchSway(at: Double.pi / 2.6), 0, "sway back after half cycle")
        check(SmokeCharacter.searchTilt(at: Double.pi / 5.2), 0.12, "search tilt peak")
        check(SmokeCharacter.searchLookX(at: 0), 0, "search look starts centered")
        check(SmokeCharacter.searchLookX(at: Double.pi / 5.2), 0.6, "search look holds right")
        check(SmokeCharacter.searchLookX(at: 3 * Double.pi / 5.2), -0.6, "search look holds left")
        check(SmokeCharacter.searchLookX(at: 0.1), 0.3085, "search look crosses center fast")
        let scanning = SmokeCharacter.lookOffset(thinking: false, scanning: true, at: Double.pi / 5.2)
        check(Double(scanning.dx), 0.6, "lookOffset scans with stepped look")
    }

    // MARK: - Sesión 19: pregunta

    static func testQuestionTilt() {
        check(SmokeCharacter.questionTilt(at: 0), 0.25, "question tilt starts at 0.25")
        check(SmokeCharacter.questionTilt(at: Double.pi / 3), 0.33, "question tilt peaks at 0.33")
        check(SmokeCharacter.questionTilt(at: Double.pi), 0.17, "question tilt bottoms at the old 0.17")
    }

    // MARK: - Sesión 19: radar

    static func testRadar() {
        check(SmokeCharacter.radarSweepAngle(at: 0), 0, "radar starts at 0")
        check(SmokeCharacter.radarSweepAngle(at: 1), 1.2, "radar turns 1.2 rad/s")
        check(SmokeCharacter.radarSweepAngle(at: 5), 6.0, "radar keeps turning")
    }

    // MARK: - Sesión 19: puntos de la insignia que saltan

    static func testDotBob() {
        check(SmokeCharacter.dotBob(at: 0, index: 0), 0, "dot starts on the ground")
        check(SmokeCharacter.dotBob(at: 0.45, index: 0), 4.0, "dot peak is 4pt")
        check(SmokeCharacter.dotBob(at: 0.15, index: 1), 4.0, "second dot peaks 0.3s later")
        check(SmokeCharacter.dotBob(at: 0.6, index: 1), 0, "second dot back at 0.6s")
    }

    // MARK: - Sesión 19: aplastar con factor

    static func testSquashFactor() {
        let base = SmokeCharacter.squashScale(hopHeight: 6)
        check(base.x, 0.925, "no factor squashes x")
        check(base.y, 1.1, "no factor stretches y")
        let boosted = SmokeCharacter.squashScale(hopHeight: 6, factor: 1.5)
        check(boosted.x, 0.8875, "factor 1.5 squashes x more")
        check(boosted.y, 1.15, "factor 1.5 stretches y more")
        let clamped = SmokeCharacter.squashScale(hopHeight: 10, factor: 1.5)
        check(clamped.x, 0.85, "squash x clamps at 0.85")
        check(clamped.y, 1.2, "squash y clamps at 1.2")
    }
}
