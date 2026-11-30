import Combine
import Foundation

/// Estado de los agentes propios de JC (Fase 7, sesión 10).
///
/// CRUD completo de `JeslyCustomAgent` en UserDefaults (JSON Codable,
/// clave `com.jesly.island.customAgents`, mismo patrón que
/// `AlwaysRule`) + el historial guardado POR AGENTE (clave
/// `com.jesly.island.customAgentHistories`).
///
/// "Guardan todo": mientras un agente está activo, los mensajes del
/// chat nativo se guardan bajo su id y se restauran al reabrirlo;
/// cambiar de agente cambia el historial visible. El chat general
/// (sin agente) mantiene el historial compartido de hoy (decisión 4
/// de la Fase 7: historial compartido entre proveedores — eso no se
/// toca; el eje nuevo es por agente, no por proveedor). Al borrar
/// un agente se borra su historial guardado. Cmd+K con un agente
/// activo borra también su historial guardado (si no, al reabrirlo
/// volvería lo borrado).
///
/// El store es el único que toca estas dos claves. `PillCatalog`
/// las lee para fusionar las pills propias al catálogo, pero no
/// escribe: el punto de fusión es de lectura.
@MainActor
final class JeslyCustomAgentsStore: ObservableObject {
    static let shared = JeslyCustomAgentsStore()

    /// Agentes creados por JC, en orden de creación.
    @Published var agents: [JeslyCustomAgent] = [] {
        didSet { saveAgents() }
    }

    private var started = false

    private init() {
        if let data = UserDefaults.standard.data(forKey: JeslyCustomAgent.agentsKey),
           let decoded = try? JSONDecoder().decode([JeslyCustomAgent].self, from: data) {
            self.agents = decoded
        }
    }

    private func saveAgents() {
        if let data = try? JSONEncoder().encode(agents) {
            UserDefaults.standard.set(data, forKey: JeslyCustomAgent.agentsKey)
        }
    }

    /// Arranca una vez desde `AppDelegate.setupIsland`, junto a los
    /// demás stores de JESLY. Recarga las pills en la isla (el
    /// catálogo fusionado las lee de UserDefaults) y restaura el
    /// historial del agente activo, si quedó uno guardado al
    /// relanzar (su id persiste en `com.jesly.island.activeCustomAgent`).
    func start() {
        guard !started else { return }
        started = true
        AppState.shared.loadIntegrationTasks()
        restoreActiveAgentHistory()
    }

    /// Restaura el historial del agente activo en el chat visible.
    /// Sin agente activo no hace nada; con un id guardado cuyo
    /// agente ya no existe (borrado), limpia el id para no dejar
    /// un activo fantasma.
    func restoreActiveAgentHistory() {
        guard let id = AppState.shared.activeCustomAgentId else { return }
        guard agent(id: id) != nil else {
            AppState.shared.setActiveCustomAgent(nil)
            return
        }
        // Fase 8: Jesly Code restaura el historial de SU carpeta
        // activa, no el del agente (que es compartido y no se usa).
        if id == JeslyCustomAgent.jeslyCodeId {
            AppState.shared.chatHistory = JeslyCodeFoldersStore.shared.history(forFolder: AppState.shared.activeCodeFolderId)
            return
        }
        AppState.shared.chatHistory = history(for: id)
    }

    func agent(id: String) -> JeslyCustomAgent? {
        // Fase 8: Jesly Code es un agente integrado, no vive en la
        // lista persistida: se resuelve aquí para que `activeCustomAgent`,
        // el chip, la voz y la restauración lo vean como un agente más.
        if id == JeslyCustomAgent.jeslyCodeId { return JeslyCustomAgent.jeslyCode }
        return agents.first { $0.id == id }
    }

    func add(_ agent: JeslyCustomAgent) {
        agents.append(agent)
        AppState.shared.loadIntegrationTasks()
    }

    func update(_ agent: JeslyCustomAgent) {
        guard let idx = agents.firstIndex(where: { $0.id == agent.id }) else { return }
        agents[idx] = agent
        AppState.shared.loadIntegrationTasks()
    }

    /// Borra el agente, su pill y su historial guardado. Si era el
    /// activo, se desactiva primero (su historial visible se guarda
    /// y luego se borra con él: no queda nada del agente).
    func remove(_ agent: JeslyCustomAgent) {
        if AppState.shared.activeCustomAgentId == agent.id {
            AppState.shared.setActiveCustomAgent(nil)
        }
        agents.removeAll { $0.id == agent.id }
        deleteHistory(for: agent.id)
        AppState.shared.loadIntegrationTasks()
    }

    // MARK: - Historial por agente

    /// Clave del historial del chat GENERAL de JESLY (sesión 15).
    /// El general no se guardaba en ningún sitio: `stashedGeneralHistory`
    /// es solo memoria y se perdía en cada relanzamiento, mientras los
    /// agentes y las carpetas sí persistían.
    static let generalHistoryKey = "com.jesly.island.generalChatHistory"

    /// Un mensaje guardado: lo mínimo de `ChatMessage` para
    /// reconstruirlo al reabrir el agente. `ChatMessage` no es
    /// Codable (su `id` es un UUID nuevo por construcción), así que
    /// el historial se guarda con esta forma propia. `research`
    /// (investigación, sesión 4) sí es Codable y se guarda también:
    /// al reabrir el agente, el bloque de fuentes vuelve a verse.
    struct SavedChatMessage: Codable, Equatable {
        /// Sesión 13: id del `ChatMessage` original. Sin él, el
        /// marcador de streaming guardado al cambiar de agente no se
        /// podría sustituir por la respuesta final (llegaría
        /// duplicada: parcial + final). Opcional con default: los
        /// historiales guardados antes de esta sesión decodifican
        /// igual (id nil → id nuevo al reconstruir).
        var id: String? = nil
        var role: String  // "user" | "assistant"
        var content: String
        var provider: String?
        var model: String?
        var visionBadge: String?
        var research: JeslyResearchResult?
    }

    /// Un `ChatMessage` en su forma guardada (con id, sesión 13).
    private func savedMessage(_ message: ChatMessage) -> SavedChatMessage {
        SavedChatMessage(
            id: message.id.uuidString,
            role: message.role == .assistant ? "assistant" : "user",
            content: message.content,
            provider: message.provider,
            model: message.model,
            visionBadge: message.visionBadge,
            research: message.research
        )
    }

    /// Historial guardado de un agente (vacío si no tiene nada).
    func history(for agentId: String) -> [ChatMessage] {
        guard let saved = allHistories()[agentId] else { return [] }
        return saved.map {
            ChatMessage(
                id: $0.id.flatMap(UUID.init(uuidString:)) ?? UUID(),
                role: $0.role == "assistant" ? .assistant : .user,
                content: $0.content,
                provider: $0.provider,
                model: $0.model,
                visionBadge: $0.visionBadge,
                research: $0.research
            )
        }
    }

    /// Guarda el historial visible bajo el agente. No-op para un
    /// id sin agente (borrado): nunca se guarda historia huérfana.
    /// Tope de 100 mensajes (los últimos): el historial general no
    /// tiene tope en memoria, pero el guardado vive en UserDefaults
    /// y no debe crecer sin límite.
    func saveHistory(_ messages: [ChatMessage], for agentId: String) {
        guard agent(id: agentId) != nil else { return }
        var all = allHistories()
        all[agentId] = Array(messages.suffix(100)).map { savedMessage($0) }
        saveHistories(all)
    }

    /// Historial guardado del chat GENERAL (vacío si no hay nada).
    /// Sesión 15: el general pierde su historial en cada
    /// relanzamiento porque nunca se guardaba en UserDefaults.
    func generalHistory() -> [ChatMessage] {
        guard let data = UserDefaults.standard.data(forKey: Self.generalHistoryKey),
              let saved = try? JSONDecoder().decode([SavedChatMessage].self, from: data) else {
            return []
        }
        return saved.map {
            ChatMessage(
                id: $0.id.flatMap(UUID.init(uuidString:)) ?? UUID(),
                role: $0.role == "assistant" ? .assistant : .user,
                content: $0.content,
                provider: $0.provider,
                model: $0.model,
                visionBadge: $0.visionBadge,
                research: $0.research
            )
        }
    }

    /// Guarda el historial del chat general. Tope de 100 mensajes
    /// (los últimos), igual que los agentes.
    func saveGeneralHistory(_ messages: [ChatMessage]) {
        let saved = Array(messages.suffix(100)).map { savedMessage($0) }
        if let data = try? JSONEncoder().encode(saved) {
            UserDefaults.standard.set(data, forKey: Self.generalHistoryKey)
        }
    }

    /// Borra el historial guardado del general (Cmd+K sin agente:
    /// si no, al relanzar volvería lo borrado). No toca el visible:
    /// el llamador lo limpia aparte.
    func clearGeneralHistory() {
        UserDefaults.standard.removeObject(forKey: Self.generalHistoryKey)
    }

    /// Sesión 13: añade UN mensaje al historial guardado del
    /// agente — la respuesta en vuelo de un intercambio que preguntó
    /// ese agente pero terminó cuando ya estaba activo otro (ver
    /// `AppState.appendChatReply`). Si el mensaje ya existe (mismo
    /// id — el marcador de streaming), lo sustituye en su sitio en
    /// vez de duplicarlo. Tope de 100 mensajes (los últimos).
    /// No-op para un id sin agente (borrado).
    func appendHistory(_ message: ChatMessage, for agentId: String) {
        guard agent(id: agentId) != nil else { return }
        var all = allHistories()
        var saved = all[agentId] ?? []
        let entry = savedMessage(message)
        if let idx = saved.firstIndex(where: { $0.id == message.id.uuidString }) {
            saved[idx] = entry
        } else {
            saved.append(entry)
        }
        all[agentId] = Array(saved.suffix(100))
        saveHistories(all)
    }

    /// Sesión 13: quita UN mensaje del historial guardado (el
    /// marcador de streaming que quedó guardado al cambiar de
    /// agente y cuyo stream falló después). No-op si no existe.
    func removeHistoryMessage(_ id: UUID, for agentId: String) {
        guard agent(id: agentId) != nil else { return }
        var all = allHistories()
        guard var saved = all[agentId] else { return }
        saved.removeAll { $0.id == id.uuidString }
        all[agentId] = saved
        saveHistories(all)
    }

    /// Borra el historial guardado de un agente (Cmd+K con el
    /// agente activo, o al borrar el agente). No toca el historial
    /// visible: el llamador lo limpia aparte.
    func clearHistory(for agentId: String) {
        var all = allHistories()
        all.removeValue(forKey: agentId)
        saveHistories(all)
    }

    /// Borra el historial guardado (alias de `clearHistory`, para
    /// el borrado del agente: el nombre dice que no vuelve).
    func deleteHistory(for agentId: String) {
        clearHistory(for: agentId)
    }

    private func allHistories() -> [String: [SavedChatMessage]] {
        guard let data = UserDefaults.standard.data(forKey: JeslyCustomAgent.historiesKey),
              let decoded = try? JSONDecoder().decode([String: [SavedChatMessage]].self, from: data) else {
            return [:]
        }
        return decoded
    }

    private func saveHistories(_ all: [String: [SavedChatMessage]]) {
        if let data = try? JSONEncoder().encode(all) {
            UserDefaults.standard.set(data, forKey: JeslyCustomAgent.historiesKey)
        }
    }
}
