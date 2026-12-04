import Combine
import Foundation

/// Un mensajero de JC (sesión 24): un perfil guardado que ejecuta
/// encargos dentro de una web A TRAVÉS DE SU API — la web expone su
/// API y el mensajero la llama; los permisos viven en la API (la web
/// decide qué puede hacer cada clave), nunca en la isla.
///
/// Perfil: nombre, web (nombre + `apiBase`, la URL completa del
/// endpoint de mensajeros), encargo (instrucciones en palabras de
/// JC: qué puede pedirle y qué debe preguntar antes de ejecutar) y
/// esquema (texto con las acciones del sitio y sus campos). La clave
/// API NO vive aquí: va en el llavero (`ApiKeyStore`, cuenta
/// `messenger-api-key-<id>`), nunca en UserDefaults, en código, en
/// docs ni en el chat. La isla no valida el alcance (lo hace la API);
/// solo guarda la clave y la manda como Bearer.
///
/// REGLA DE SEGURIDAD (lección C-01 de la auditoría de Infinite
/// Smells del 2026-12-04, donde una clave maestra en el código
/// permitía borrar todo): nunca clave maestra ni clave que salte el
/// tenant; cada clave tiene alcance (p. ej. solo registrar ventas en
/// el negocio de JC, nunca borrar, nunca leer otros negocios).
struct JeslyMessenger: Codable, Identifiable, Equatable, Sendable {
    var id: String
    var name: String
    var siteName: String
    /// URL completa del endpoint de mensajeros de la web (la web
    /// elige el path; el piloto propone `/api/mensajeros`). La isla
    /// hace `POST {apiBase}` con Bearer y `{accion, parametros}`.
    var apiBase: String
    /// Instrucciones del mensajero en palabras de JC: qué encargos
    /// acepta y qué debe preguntar antes de ejecutar.
    var encargo: String
    /// Esquema de acciones del sitio (texto): cada acción con sus
    /// campos y su alcance. El modelo lo usa para traducir el pedido
    /// a una acción JSON; la API es la autoridad del alcance.
    var esquema: String
    /// Aparece en la pestaña Mensajeros de la isla.
    var mostrar: Bool
    /// En pausa: la lista lo marca y el run se bloquea con aviso,
    /// sin llamar a JESLY ni a la API (mismo patrón que los agentes).
    var funciona: Bool
    var createdAt: Date

    init(
        id: String = UUID().uuidString,
        name: String,
        siteName: String,
        apiBase: String,
        encargo: String,
        esquema: String,
        mostrar: Bool = true,
        funciona: Bool = true,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.siteName = siteName
        self.apiBase = apiBase
        self.encargo = encargo
        self.esquema = esquema
        self.mostrar = mostrar
        self.funciona = funciona
        self.createdAt = createdAt
    }

    /// Clave UserDefaults de la lista de mensajeros (JSON Codable),
    /// mismo patrón que `JeslyCustomAgent.agentsKey`.
    static let messengersKey = "com.jesly.island.messengers"
    /// Clave UserDefaults de los historiales de runs por mensajero
    /// (JSON: id del mensajero → mensajes guardados, tope 100).
    static let historiesKey = "com.jesly.island.messengerHistories"
    /// Marca de siembra: el piloto (Ventas Smells) solo se pre-carga
    /// una vez; si JC borra todos, no vuelve solo.
    static let seededKey = "com.jesly.island.messengersSeeded"

    /// Acción que JESLY devuelve para el pedido: el modelo responde
    /// SOLO con este JSON cuando el pedido está completo; si falta
    /// un dato, responde en texto normal (pregunta) y no hay acción.
    struct Action {
        var name: String
        var parameters: [String: Any]
    }
}

/// Estado de los mensajeros de JC (sesión 24).
///
/// CRUD completo de `JeslyMessenger` en UserDefaults (JSON Codable)
/// + el historial de runs guardado POR MENSAJERO (patrón de las
/// carpetas de Jesly Code) + el run v1: pedido en palabras →
/// JESLY lo traduce a una acción JSON con el encargo + esquema como
/// system → la isla hace `POST {apiBase}` con Bearer y muestra el
/// recibo o el error. Sin API en la web, el run termina con un
/// mensaje claro y la acción JSON que habría enviado, para depurar
/// el encargo sin ejecutar nada.
@MainActor
final class JeslyMessengersStore: ObservableObject {
    static let shared = JeslyMessengersStore()

    /// Mensajeros creados por JC, en orden de creación.
    @Published var messengers: [JeslyMessenger] = [] {
        didSet { saveMessengers() }
    }

    /// Mensajero abierto en la pestaña (nil = lista).
    @Published var selectedId: String? = nil
    /// Historial visible del mensajero abierto (sus runs).
    @Published var activeHistory: [ChatMessage] = []
    /// Mensajeros con un run en vuelo (el envío se bloquea).
    @Published var runningIds: Set<String> = []

    private var started = false

    private init() {
        if let data = UserDefaults.standard.data(forKey: JeslyMessenger.messengersKey),
           let decoded = try? JSONDecoder().decode([JeslyMessenger].self, from: data) {
            self.messengers = decoded
        }
    }

    private func saveMessengers() {
        if let data = try? JSONEncoder().encode(messengers) {
            UserDefaults.standard.set(data, forKey: JeslyMessenger.messengersKey)
        }
    }

    /// Arranca una vez desde `AppDelegate.setupIsland`. Siembra el
    /// piloto (Ventas Smells) solo si nunca se sembró.
    func start() {
        guard !started else { return }
        started = true
        if !UserDefaults.standard.bool(forKey: JeslyMessenger.seededKey) {
            if messengers.isEmpty {
                messengers = [JeslyMessenger(
                    name: "Ventas Smells",
                    siteName: "Infinite Smells",
                    apiBase: "https://infinite-smells-gmss.vercel.app/api/mensajeros",
                    encargo: "Registra ventas en Infinite Smells con cliente, productos, cantidad y precio. Pregunta lo que falte antes de ejecutar. Confirma cada venta con su recibo.",
                    esquema: """
                    registrar_venta — Registra una venta en Infinite Smells.
                      Campos: cliente (texto, nombre del cliente), productos (lista de {nombre, cantidad, precio}), total (número, RD$), pago (texto: efectivo, transferencia o tarjeta).
                      Alcance: solo registrar ventas en el negocio de JC. Nunca borrar ni modificar ventas, nunca leer otros negocios.
                    """
                )]
            }
            UserDefaults.standard.set(true, forKey: JeslyMessenger.seededKey)
        }
    }

    func messenger(id: String?) -> JeslyMessenger? {
        guard let id else { return nil }
        return messengers.first { $0.id == id }
    }

    var selectedMessenger: JeslyMessenger? { messenger(id: selectedId) }

    /// ¿La web tiene API configurada (apiBase no vacío)?
    func hasApi(_ messenger: JeslyMessenger) -> Bool {
        !messenger.apiBase.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// ¿Hay clave API guardada en el llavero para este mensajero?
    /// Solo dice si existe: la clave nunca se muestra ni se registra.
    func hasKey(_ messenger: JeslyMessenger) -> Bool {
        ApiKeyStore.messengerKey(id: messenger.id) != nil
    }

    func add(_ messenger: JeslyMessenger) {
        messengers.append(messenger)
    }

    func update(_ messenger: JeslyMessenger) {
        guard let idx = messengers.firstIndex(where: { $0.id == messenger.id }) else { return }
        messengers[idx] = messenger
    }

    /// Borra el mensajero, su historial de runs y su clave API del
    /// llavero. Si era el abierto, vuelve a la lista.
    func remove(_ messenger: JeslyMessenger) {
        if selectedId == messenger.id {
            selectedId = nil
            activeHistory = []
        }
        messengers.removeAll { $0.id == messenger.id }
        clearHistory(for: messenger.id)
        ApiKeyStore.deleteMessengerKey(id: messenger.id)
    }

    // MARK: - Selección e historial por mensajero

    func select(id: String?) {
        selectedId = id
        activeHistory = history(for: id)
    }

    /// Historial guardado de un mensajero (vacío si no tiene nada).
    func history(for messengerId: String?) -> [ChatMessage] {
        guard let messengerId, let saved = allHistories()[messengerId] else { return [] }
        return saved.map {
            ChatMessage(
                id: $0.id.flatMap(UUID.init(uuidString:)) ?? UUID(),
                role: $0.role == "assistant" ? .assistant : .user,
                content: $0.content
            )
        }
    }

    /// Añade UN mensaje al historial guardado del mensajero y, si
    /// es el abierto, al visible. Tope de 100 mensajes (los últimos).
    func appendHistory(_ message: ChatMessage, for messengerId: String) {
        guard messenger(id: messengerId) != nil else { return }
        var all = allHistories()
        var saved = all[messengerId] ?? []
        saved.append(SavedMessengerMessage(id: message.id.uuidString, role: message.role == .assistant ? "assistant" : "user", content: message.content))
        all[messengerId] = Array(saved.suffix(100))
        saveHistories(all)
        if selectedId == messengerId {
            activeHistory.append(message)
        }
    }

    /// Borra el historial guardado de un mensajero (al borrarlo).
    /// No toca el visible: el llamador lo limpia aparte.
    func clearHistory(for messengerId: String) {
        var all = allHistories()
        all.removeValue(forKey: messengerId)
        saveHistories(all)
    }

    /// Un mensaje guardado: lo mínimo de `ChatMessage` para
    /// reconstruirlo al reabrir el mensajero.
    private struct SavedMessengerMessage: Codable {
        var id: String?
        var role: String  // "user" | "assistant"
        var content: String
    }

    private func allHistories() -> [String: [SavedMessengerMessage]] {
        guard let data = UserDefaults.standard.data(forKey: JeslyMessenger.historiesKey),
              let decoded = try? JSONDecoder().decode([String: [SavedMessengerMessage]].self, from: data) else {
            return [:]
        }
        return decoded
    }

    private func saveHistories(_ all: [String: [SavedMessengerMessage]]) {
        if let data = try? JSONEncoder().encode(all) {
            UserDefaults.standard.set(data, forKey: JeslyMessenger.historiesKey)
        }
    }

    // MARK: - Run v1: pedido → acción JSON → POST a la API → recibo

    /// Ejecuta un pedido en palabras sobre el mensajero. Un run por
    /// mensajero a la vez: un segundo envío mientras corre se ignora.
    func run(messenger: JeslyMessenger, pedido: String) async {
        let pedido = pedido.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !pedido.isEmpty else { return }
        guard !runningIds.contains(messenger.id) else { return }
        appendHistory(ChatMessage(role: .user, content: pedido), for: messenger.id)
        guard messenger.funciona else {
            appendHistory(ChatMessage(role: .assistant, content: "Este mensajero está en pausa. Actívalo en Ajustes → Mensajeros para usarlo."), for: messenger.id)
            return
        }
        runningIds.insert(messenger.id)
        defer { runningIds.remove(messenger.id) }
        let system = Self.systemPrompt(for: messenger)
        let reply: String
        do {
            reply = try await JeslyAPIClient().chat(message: pedido, system: system).text
        } catch {
            appendHistory(ChatMessage(role: .assistant, content: "JESLY no respondió: \(error.localizedDescription)"), for: messenger.id)
            return
        }
        guard let action = Self.parseAction(from: reply) else {
            // Sin JSON: JESLY pregunta o responde en texto normal
            // (falta un dato, o el pedido no era una acción).
            appendHistory(ChatMessage(role: .assistant, content: reply), for: messenger.id)
            return
        }
        let actionJSON = Self.actionJSON(action)
        guard hasApi(messenger) else {
            appendHistory(ChatMessage(role: .assistant, content: "Esta web todavía no tiene su API de mensajeros. La acción que habría enviado es:\n\(actionJSON)"), for: messenger.id)
            return
        }
        guard let key = ApiKeyStore.messengerKey(id: messenger.id) else {
            appendHistory(ChatMessage(role: .assistant, content: "Falta la clave API de este mensajero. Pégala en Ajustes → Mensajeros → \(messenger.name) → Clave API. La acción que habría enviado es:\n\(actionJSON)"), for: messenger.id)
            return
        }
        do {
            // El cuerpo se serializa aquí (síncrono): `Data` sí es
            // Sendable y puede cruzar el `await`; el diccionario
            // `[String: Any]` no (Swift 6, fix de build 2026-12-04).
            let body = try JSONSerialization.data(
                withJSONObject: ["accion": action.name, "parametros": action.parameters]
            )
            let receipt = try await JeslyMessengerClient.post(apiBase: messenger.apiBase, key: key, body: body)
            appendHistory(ChatMessage(role: .assistant, content: "Acción «\(action.name)» ejecutada. Recibo:\n\(Self.renderReceipt(receipt))"), for: messenger.id)
        } catch {
            appendHistory(ChatMessage(role: .assistant, content: "La API respondió con un error: \(error.localizedDescription)"), for: messenger.id)
        }
    }

    /// System prompt del run: encargo + esquema + reglas del
    /// contrato. El modelo solo devuelve JSON cuando el pedido está
    /// completo; si falta un dato, pregunta en texto normal.
    static func systemPrompt(for messenger: JeslyMessenger) -> String {
        """
        Eres el mensajero «\(messenger.name)» de JC. Trabajas para la web \(messenger.siteName).
        Encargo: \(messenger.encargo)
        Acciones disponibles (esquema):
        \(messenger.esquema)
        Reglas:
        - Cuando el pedido de JC esté completo (tengas todos los datos), responde SOLO con un JSON {"accion": "<nombre>", "parametros": {...}} sin nada más, sin bloques de código.
        - Si falta algún dato, pregunta en texto normal (sin JSON) qué falta. Nunca inventes datos.
        - Usa solo las acciones del esquema. Nunca pidas claves ni contraseñas.
        """
    }

    /// Extrae la acción JSON de la respuesta del modelo. Quita
    /// cercas ```json si las trae; si no es JSON con `accion`, nil
    /// (la respuesta es texto normal: pregunta o respuesta).
    static func parseAction(from text: String) -> JeslyMessenger.Action? {
        var cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleaned.hasPrefix("```") {
            cleaned = String(cleaned.dropFirst(3))
            if cleaned.hasPrefix("json") { cleaned = String(cleaned.dropFirst(4)) }
            if cleaned.hasSuffix("```") { cleaned = String(cleaned.dropLast(3)) }
            cleaned = cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        guard let data = cleaned.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let name = json["accion"] as? String, !name.isEmpty else {
            return nil
        }
        let parameters = json["parametros"] as? [String: Any] ?? [:]
        return JeslyMessenger.Action(name: name, parameters: parameters)
    }

    /// La acción como JSON legible (para mostrarla cuando el run no
    /// ejecuta: sin API o sin clave).
    static func actionJSON(_ action: JeslyMessenger.Action) -> String {
        let object: [String: Any] = ["accion": action.name, "parametros": action.parameters]
        guard let data = try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys]),
              let text = String(data: data, encoding: .utf8) else {
            return "{\"accion\": \"\(action.name)\"}"
        }
        return text
    }

    /// Un recibo como texto legible: diccionario → líneas
    /// `clave: valor`; resto → tal cual.
    static func renderReceipt(_ receipt: Any) -> String {
        if let dict = receipt as? [String: Any] {
            return dict.sorted(by: { $0.key < $1.key })
                .map { "\($0.key): \(stringify($0.value))" }
                .joined(separator: "\n")
        }
        if let array = receipt as? [Any] {
            return array.map { stringify($0) }.joined(separator: "\n")
        }
        return stringify(receipt)
    }

    private static func stringify(_ value: Any) -> String {
        if let text = value as? String { return text }
        if let number = value as? NSNumber { return number.stringValue }
        if value is [String: Any] || value is [Any],
           let data = try? JSONSerialization.data(withJSONObject: value, options: [.sortedKeys]),
           let text = String(data: data, encoding: .utf8) {
            return text
        }
        return String(describing: value)
    }
}
