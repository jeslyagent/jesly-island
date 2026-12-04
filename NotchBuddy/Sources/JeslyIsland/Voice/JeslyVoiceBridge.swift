import Combine
import Foundation

/// Limpieza de markdown para voz (sesión 25): lo que JESLY HABLA no
/// debe llevar marcas de formato — el speaker del sistema las leería
/// en voz alta («asterisco, asterisco, …»), lo mismo que JC sufrió
/// con el TTS del servidor. Solo afecta a la voz: el texto escrito
/// sigue igual.
///
/// Porte del servidor (`apps/api/src/voice/strip-markdown.ts`):
/// quita `*`/`_` /backticks, `#`/`>`/viñetas/`N. ` al inicio, líneas
/// de regla y vacías; `[texto](url)` pasa a `texto`; las URLs sueltas
/// se quitan enteras. Sin regex. La limpieza del servidor NO se toca
/// (sigue sirviendo a la PWA en la nube).
enum JeslySpeechText {

    static func stripMarkdown(_ text: String) -> String {
        let lines = text.components(separatedBy: "\n")
        var kept: [String] = []
        for raw in lines {
            let line = cleanLine(raw)
            if line.isEmpty || isRuleLine(line) { continue }
            kept.append(line)
        }
        return kept.joined(separator: "\n")
    }

    private static func cleanLine(_ raw: String) -> String {
        var line = raw.trimmingCharacters(in: .whitespaces)
        while line.hasPrefix("#") { line = String(line.dropFirst()) }
        line = line.trimmingCharacters(in: .whitespaces)
        while line.hasPrefix(">") { line = String(line.dropFirst()) }
        line = line.trimmingCharacters(in: .whitespaces)
        if line.hasPrefix("- ") || line.hasPrefix("* ") || line.hasPrefix("+ ") {
            line = String(line.dropFirst(2))
        }
        var digits = 0
        for ch in line {
            guard ch.isNumber else { break }
            digits += 1
        }
        if digits > 0 {
            let idx = line.index(line.startIndex, offsetBy: digits)
            if line[idx...].hasPrefix(". ") {
                line = String(line[line.index(idx, offsetBy: 2)...])
            }
        }
        line = line.replacingOccurrences(of: "`", with: "")
        line = line.replacingOccurrences(of: "*", with: "")
        line = line.replacingOccurrences(of: "_", with: "")
        line = stripLinks(line)
        line = stripBareUrls(line)
        return line.split(separator: " ").filter { !$0.isEmpty }.joined(separator: " ")
    }

    /// «[texto](url)» pasa a «texto»; «![alt](url)» pasa a «alt».
    private static func stripLinks(_ line: String) -> String {
        var out = ""
        var rest = line
        while true {
            guard let open = rest.firstIndex(of: "[") else { return out + rest }
            guard let close = rest.range(of: "](", range: open..<rest.endIndex) else { return out + rest }
            guard let end = rest[close.upperBound...].firstIndex(of: ")") else { return out + rest }
            out += rest[..<open]
            if out.hasSuffix("!") { out = String(out.dropLast()) }
            out += rest[rest.index(after: open)..<close.lowerBound]
            rest = String(rest[rest.index(after: end)...])
        }
    }

    /// Quita las palabras que son una URL suelta: no se dicen en voz alta.
    private static func stripBareUrls(_ line: String) -> String {
        line.split(separator: " ", omittingEmptySubsequences: false)
            .filter { !($0.hasPrefix("http://") || $0.hasPrefix("https://") || $0.hasPrefix("www.")) }
            .joined(separator: " ")
    }

    /// Línea que es solo una regla horizontal («---»).
    private static func isRuleLine(_ line: String) -> Bool {
        guard line.count >= 3 else { return false }
        return line.allSatisfy { $0 == "-" }
    }
}

/// Puente entre la voz integrada de Coucou y JESLY (sesión 25).
///
/// La voz integrada (`VoiceEngine`, `WakeSpotter`, `VoiceSpeaker`)
/// es de Coucou y NO se reescribe: este puente solo guarda el
/// estado que es de JESLY — la confirmación «¿Te entendí bien?»,
/// la llamada al chat JESLY y el contexto del micrófono manual — y
/// refleja el estado del motor para el punto «Oye JESLY». El turno
/// en sí (hablar, escuchar, cerrar) lo sigue llevando
/// `IslandWindowController`, que llama a este puente en el seam.
///
/// El demonio de wake-word (Vosk, puerto 3004) sigue instalado y
/// funcionando hasta que la voz nueva esté verificada en vivo; este
/// puente no lo toca ni lo sondea.
@MainActor
final class JeslyVoiceBridge: ObservableObject {
    static let shared = JeslyVoiceBridge()

    /// Atajo al limpiador de markdown (`JeslySpeechText`): las dos
    /// llamadas del controlador usan este nombre (fix de build
    /// 2026-12-04: `stripMarkdown` vivía solo en `JeslySpeechText`).
    static func stripMarkdown(_ text: String) -> String {
        JeslySpeechText.stripMarkdown(text)
    }

    /// Respuesta a «¿Te entendí bien?» (porte de `cycle.py`).
    enum ConfirmationAnswer { case yes, no, unclear }

    /// Qué debe hacer el controlador tras un paso de confirmación.
    enum ConfirmationStep {
        /// «Sí»: responder esta pregunta con JESLY.
        case proceed(question: String)
        /// Pregunta nueva tras un «no»: confirmarla (hablar el prompt y escuchar).
        case confirm(prompt: String)
        /// «No» / no claro / silencio: re-preguntar y escuchar una pregunta nueva.
        case reask(prompt: String)
        /// Reintentos agotados: hablar el aviso final y cerrar el turno.
        case giveUp(message: String)
        /// No se estaba confirmando nada.
        case none
    }

    private enum ConfirmationState {
        case idle
        case awaitingAnswer(question: String, retries: Int)
        case awaitingQuestion(retries: Int)
    }

    /// true mientras el motor integrado está arriba esperando la
    /// frase («Oye JESLY») o en mitad de un comando. Es la fuente
    /// del punto verde/rojo del chip (sesión 25; antes era el sondeo
    /// al demonio cada 5 s).
    @Published private(set) var engineListening: Bool = false
    /// true mientras un turno empezado con el micrófono manual sigue
    /// en curso (escuchando o respondiendo). Lo limpia el cierre del
    /// turno (`clearMicTurn`, llamado desde `closeVoiceTurn`).
    @Published private(set) var micActive: Bool = false

    private var confirmationState: ConfirmationState = .idle
    private var micTapAgentId: String?
    private var micTapFolderId: String?
    private var micTapActive = false
    private var cancellables = Set<AnyCancellable>()

    var isConfirming: Bool {
        if case .idle = confirmationState { return false }
        return true
    }

    private init() {
        #if !APPSTORE
        // El punto refleja el motor real: se recalcula con cada
        // cambio publicado del motor (encendido, en comando,
        // reconocedor no disponible, error de audio).
        let engine = VoiceEngine.shared
        engine.$isEnabled.sink { [weak self] _ in
            Task { @MainActor in self?.refreshEngineListening() }
        }.store(in: &cancellables)
        engine.$isListeningForCommand.sink { [weak self] _ in
            Task { @MainActor in self?.refreshEngineListening() }
        }.store(in: &cancellables)
        engine.$recognizerUnavailable.sink { [weak self] _ in
            Task { @MainActor in self?.refreshEngineListening() }
        }.store(in: &cancellables)
        engine.$audioError.sink { [weak self] _ in
            Task { @MainActor in self?.refreshEngineListening() }
        }.store(in: &cancellables)
        refreshEngineListening()
        #endif
    }

    #if !APPSTORE
    private func refreshEngineListening() {
        let engine = VoiceEngine.shared
        engineListening = engine.isListeningForCommand
            || (engine.isEnabled && !engine.isPaused
                && !engine.recognizerUnavailable && engine.audioError == nil)
    }
    #endif

    // MARK: - Confirmación «¿Te entendí bien?»

    /// Empieza la confirmación para `transcript` (turno fresco tras
    /// «Oye JESLY»). Devuelve la frase a hablar.
    @discardableResult
    func beginConfirmation(for transcript: String, retries: Int = 0) -> String {
        confirmationState = .awaitingAnswer(question: transcript, retries: retries)
        return "Te entendí: \(transcript). ¿Es eso?"
    }

    func resetConfirmation() {
        confirmationState = .idle
    }

    /// Un paso de confirmación con la respuesta oída (`stepForSilence`
    /// para el silencio). Máx. 2 re-preguntas; al agotarlas, aviso final.
    func step(for reply: String) -> ConfirmationStep {
        switch confirmationState {
        case .idle:
            return .none
        case .awaitingAnswer(let question, let retries):
            switch Self.classifyConfirmation(reply) {
            case .yes:
                confirmationState = .idle
                return .proceed(question: question)
            case .no, .unclear:
                if retries < 2 {
                    confirmationState = .awaitingQuestion(retries: retries + 1)
                    return .reask(prompt: "Dímelo otra vez, por favor.")
                }
                confirmationState = .idle
                return .giveUp(message: "No te estoy entendiendo bien. Escríbeme en el chat y te ayudo.")
            }
        case .awaitingQuestion(let retries):
            // La respuesta ES la pregunta nueva: confirmarla.
            return .confirm(prompt: beginConfirmation(for: reply, retries: retries))
        }
    }

    /// Silencio respondiendo a la confirmación o tras «Dímelo otra
    /// vez»: cuenta como respuesta no clara (mismo tope de 2).
    func stepForSilence() -> ConfirmationStep {
        switch confirmationState {
        case .idle:
            return .none
        case .awaitingAnswer(_, let retries), .awaitingQuestion(let retries):
            if retries < 2 {
                confirmationState = .awaitingQuestion(retries: retries + 1)
                return .reask(prompt: "Dímelo otra vez, por favor.")
            }
            confirmationState = .idle
            return .giveUp(message: "No te estoy entendiendo bien. Escríbeme en el chat y te ayudo.")
        }
    }

    /// Porte de `is_confirmation_yes` (`cycle.py`): sí/si/correcto/
    /// exacto/eso es/así es/ajá/vale; no/no es/incorrecto/otra vez/
    /// repite/mal; sí Y no a la vez → no. Subcadenas con espacios
    /// alrededor, para que «siempre» no case con «sí».
    static func classifyConfirmation(_ reply: String) -> ConfirmationAnswer {
        let words = reply.lowercased()
            .components(separatedBy: CharacterSet.punctuationCharacters)
            .joined(separator: " ")
            .split(separator: " ").map(String.init)
        let padded = " " + words.joined(separator: " ") + " "
        let yesWords = ["sí", "si", "correcto", "exacto", "eso es", "así es", "ajá", "vale"]
        let noWords = ["no", "incorrecto", "no es", "otra vez", "repite", "mal"]
        let hasYes = yesWords.contains { padded.contains(" " + $0 + " ") }
        let hasNo = noWords.contains { padded.contains(" " + $0 + " ") }
        if hasNo { return .no }
        if hasYes { return .yes }
        return .unclear
    }

    // MARK: - Chat JESLY por voz

    /// Una pregunta de voz al chat JESLY (mismo camino que el chat
    /// escrito, sin herramientas). System corto en español. nil si
    /// el servidor no respondió.
    func askJesly(_ transcript: String) async -> String? {
        do {
            let reply = try await JeslyAPIClient().chat(
                message: transcript,
                system: "Eres JESLY, el asistente de JC. Responde en español, en 1 o 2 frases cortas. Si no sabes la respuesta, dilo y pregunta en vez de inventar datos."
            ).text
            return reply
        } catch {
            return nil
        }
    }

    // MARK: - Micrófono manual

    /// Empieza la escucha directa del motor para el micrófono manual
    /// (sesión 25; antes era el STT del servidor vía `VoiceTalker`).
    /// Guarda el contexto del chat (agente/carpeta) para que el
    /// intercambio vaya también al historial. false si el motor no
    /// está disponible (voz apagada o en pausa).
    @discardableResult
    func startMicListen(agentId: String?, folderId: String?) -> Bool {
        #if !APPSTORE
        guard VoiceEngine.shared.isEnabled, !VoiceEngine.shared.isPaused,
              !VoiceEngine.shared.isListeningForCommand else { return false }
        micTapAgentId = agentId
        micTapFolderId = folderId
        micTapActive = true
        micActive = true
        VoiceEngine.shared.startListeningDirectly(firstWordTimeout: 5.0)
        return VoiceEngine.shared.isListeningForCommand
        #else
        return false
        #endif
    }

    /// Corta la escucha y la respuesta hablada del turno manual.
    func stopMicListen() {
        micTapActive = false
        micTapAgentId = nil
        micTapFolderId = nil
        micActive = false
        #if !APPSTORE
        VoiceEngine.shared.cancelListening()
        VoiceSpeaker.shared.stop()
        #endif
    }

    /// El contexto del micrófono, una sola vez: el intercambio de un
    /// turno manual va también al historial del chat. nil si el turno
    /// no empezó con el micrófono.
    func takeMicTapContext() -> (agentId: String?, folderId: String?)? {
        guard micTapActive else { return nil }
        micTapActive = false
        let ctx = (micTapAgentId, micTapFolderId)
        micTapAgentId = nil
        micTapFolderId = nil
        return ctx
    }

    /// Limpieza al cerrar el turno (red de seguridad para los turnos
    /// manuales que no llegaron a `handleWithJesly`, p. ej. una acción
    /// local como la música). No toca la confirmación.
    func clearMicTurn() {
        micTapActive = false
        micTapAgentId = nil
        micTapFolderId = nil
        micActive = false
    }
}
