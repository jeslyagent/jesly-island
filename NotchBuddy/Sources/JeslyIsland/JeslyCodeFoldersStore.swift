import Combine
import Foundation

/// Una carpeta enlazada para Jesly Code (Fase 8).
///
/// Cada carpeta es un repo aparte con su propio historial de chat:
/// se trabaja por separado, sin mezclar temas ni contextos. El
/// `path` absoluto es el `repo` que se manda al execute-direct del
/// servidor (que acepta nombre o ruta absoluta; la ruta es
/// inequívoca). El servidor SOLO acepta carpetas dentro de
/// JESLY_ALLOWED_DIRS: una fuera de la lista da 400 en el
/// execute-direct y la isla muestra ese error tal cual (la isla no
/// conoce la lista, así que no la valida en local).
public struct JeslyCodeFolder: Codable, Identifiable, Equatable {
    public var id: String
    public var name: String
    /// Ruta absoluta en la Mac de JC.
    public var path: String
    public var createdAt: Date

    public init(
        id: String = UUID().uuidString,
        name: String,
        path: String,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.path = path
        self.createdAt = createdAt
    }

    /// Clave UserDefaults de la lista de carpetas (JSON Codable),
    /// mismo patrón que `JeslyCustomAgent.agentsKey`.
    public static let foldersKey = "com.jesly.island.codeFolders"
    /// Clave UserDefaults de la carpeta activa en el chat de código.
    public static let activeFolderKey = "com.jesly.island.activeCodeFolder"
    /// Clave UserDefaults de los historiales por carpeta (JSON:
    /// id de la carpeta → mensajes guardados, tope 100).
    public static let historiesKey = "com.jesly.island.codeFolderHistories"
    /// Marca de siembra: la primera carpeta (Infinite Smells) solo
    /// se pre-carga una vez; si JC borra todas, no vuelve sola.
    static let seededKey = "com.jesly.island.codeFoldersSeeded"
}

/// Estado de las carpetas enlazadas de Jesly Code (Fase 8).
///
/// CRUD completo de `JeslyCodeFolder` en UserDefaults (JSON Codable,
/// clave `com.jesly.island.codeFolders`, mismo patrón que los
/// agentes propios de la sesión 10) + el historial guardado POR
/// CARPETA (clave `com.jesly.island.codeFolderHistories`).
///
/// "Sin mezclar": mientras Jesly Code está activo, los mensajes del
/// chat nativo se guardan bajo la carpeta activa y se restauran al
/// volver a ella; cambiar de carpeta cambia el historial visible.
/// Al salir de Jesly Code vuelve el chat general (eso lo maneja
/// `AppState.setActiveCustomAgent`, no este store). Al borrar una
/// carpeta se borra su historial guardado. Cmd+K con Jesly Code
/// activo borra también el historial guardado de la carpeta activa.
@MainActor
final class JeslyCodeFoldersStore: ObservableObject {
    static let shared = JeslyCodeFoldersStore()

    /// Carpetas enlazadas por JC, en orden de creación.
    @Published var folders: [JeslyCodeFolder] = [] {
        didSet { saveFolders() }
    }

    private var started = false

    private init() {
        if let data = UserDefaults.standard.data(forKey: JeslyCodeFolder.foldersKey),
           let decoded = try? JSONDecoder().decode([JeslyCodeFolder].self, from: data) {
            self.folders = decoded
        }
    }

    private func saveFolders() {
        if let data = try? JSONEncoder().encode(folders) {
            UserDefaults.standard.set(data, forKey: JeslyCodeFolder.foldersKey)
        }
    }

    /// Arranca una vez desde `AppDelegate.setupIsland`. Siembra la
    /// primera carpeta (Infinite Smells) solo si nunca se sembró.
    /// Si la carpeta activa guardada ya no existe (borrada), se
    /// limpia para no dejar una activa fantasma.
    func start() {
        guard !started else { return }
        started = true
        if !UserDefaults.standard.bool(forKey: JeslyCodeFolder.seededKey) {
            if folders.isEmpty {
                folders = [JeslyCodeFolder(
                    name: "Infinite Smells",
                    path: "/Users/jordanycastanosgenao/Downloads/infinite-smells"
                )]
            }
            UserDefaults.standard.set(true, forKey: JeslyCodeFolder.seededKey)
        }
        if let active = AppState.shared.activeCodeFolderId, folder(id: active) == nil {
            AppState.shared.activeCodeFolderId = nil
        }
    }

    func folder(id: String?) -> JeslyCodeFolder? {
        guard let id else { return nil }
        return folders.first { $0.id == id }
    }

    func add(_ folder: JeslyCodeFolder) {
        folders.append(folder)
    }

    /// Borra la carpeta y su historial guardado. Si era la activa,
    /// se pasa a la primera que queda (o a ninguna) ANTES de borrar
    /// su historial: `setActiveCodeFolder` guarda el historial
    /// visible bajo la carpeta saliente, y el borrado lo quita.
    /// Fuera del modo código no hay historial visible que guardar:
    /// se reasigna el id directamente.
    func remove(_ folder: JeslyCodeFolder) {
        if AppState.shared.activeCodeFolderId == folder.id {
            let next = folders.first { $0.id != folder.id }?.id
            if AppState.shared.activeCustomAgentId == JeslyCustomAgent.jeslyCodeId {
                AppState.shared.setActiveCodeFolder(next)
            } else {
                AppState.shared.activeCodeFolderId = next
            }
        }
        folders.removeAll { $0.id == folder.id }
        deleteHistory(forFolder: folder.id)
    }

    // MARK: - Historial por carpeta

    /// Un mensaje guardado: lo mínimo de `ChatMessage` para
    /// reconstruirlo al volver a la carpeta. Misma forma que
    /// `JeslyCustomAgentsStore.SavedChatMessage` (sesión 10), sin
    /// compartir el tipo: cada store es dueño de su clave.
    struct SavedCodeMessage: Codable, Equatable {
        /// Sesión 13: id del `ChatMessage` original (mismo motivo
        /// que en `SavedChatMessage`: sustituir el marcador de
        /// streaming por la respuesta final, sin duplicar). Opcional
        /// con default: los historiales viejos decodifican igual.
        var id: String? = nil
        var role: String  // "user" | "assistant"
        var content: String
        var provider: String?
        var model: String?
        var visionBadge: String?
        var research: JeslyResearchResult?
    }

    /// Un `ChatMessage` en su forma guardada (con id, sesión 13).
    private func savedMessage(_ message: ChatMessage) -> SavedCodeMessage {
        SavedCodeMessage(
            id: message.id.uuidString,
            role: message.role == .assistant ? "assistant" : "user",
            content: message.content,
            provider: message.provider,
            model: message.model,
            visionBadge: message.visionBadge,
            research: message.research
        )
    }

    /// Historial guardado de una carpeta (vacío si no tiene nada).
    func history(forFolder folderId: String?) -> [ChatMessage] {
        guard let folderId, let saved = allHistories()[folderId] else { return [] }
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

    /// Guarda el historial visible bajo la carpeta. No-op para un
    /// id sin carpeta (borrada o nil): nunca se guarda historia
    /// huérfana. Tope de 100 mensajes (los últimos).
    func saveHistory(_ messages: [ChatMessage], forFolder folderId: String?) {
        guard let folderId, folder(id: folderId) != nil else { return }
        var all = allHistories()
        all[folderId] = Array(messages.suffix(100)).map { savedMessage($0) }
        saveHistories(all)
    }

    /// Sesión 13: añade UN mensaje al historial guardado de la
    /// carpeta — la respuesta en vuelo que preguntó esa carpeta pero
    /// terminó con otra activa (ver `AppState.appendChatReply`). Si
    /// el mensaje ya existe (mismo id — el marcador de streaming),
    /// lo sustituye en su sitio en vez de duplicarlo. Tope de 100.
    /// No-op para un id sin carpeta (borrada o nil).
    func appendHistory(_ message: ChatMessage, forFolder folderId: String?) {
        guard let folderId, folder(id: folderId) != nil else { return }
        var all = allHistories()
        var saved = all[folderId] ?? []
        let entry = savedMessage(message)
        if let idx = saved.firstIndex(where: { $0.id == message.id.uuidString }) {
            saved[idx] = entry
        } else {
            saved.append(entry)
        }
        all[folderId] = Array(saved.suffix(100))
        saveHistories(all)
    }

    /// Sesión 13: quita UN mensaje del historial guardado (el
    /// marcador de streaming que quedó guardado al cambiar de
    /// carpeta y cuyo stream falló después). No-op si no existe.
    func removeHistoryMessage(_ id: UUID, forFolder folderId: String?) {
        guard let folderId else { return }
        var all = allHistories()
        guard var saved = all[folderId] else { return }
        saved.removeAll { $0.id == id.uuidString }
        all[folderId] = saved
        saveHistories(all)
    }

    /// Borra el historial guardado de una carpeta (Cmd+K con
    /// Jesly Code activo, o al borrar la carpeta). No toca el
    /// historial visible: el llamador lo limpia aparte.
    func clearHistory(forFolder folderId: String?) {
        guard let folderId else { return }
        var all = allHistories()
        all.removeValue(forKey: folderId)
        saveHistories(all)
    }

    /// Borra el historial guardado (alias de `clearHistory`, para
    /// el borrado de la carpeta: el nombre dice que no vuelve).
    func deleteHistory(forFolder folderId: String?) {
        clearHistory(forFolder: folderId)
    }

    private func allHistories() -> [String: [SavedCodeMessage]] {
        guard let data = UserDefaults.standard.data(forKey: JeslyCodeFolder.historiesKey),
              let decoded = try? JSONDecoder().decode([String: [SavedCodeMessage]].self, from: data) else {
            return [:]
        }
        return decoded
    }

    private func saveHistories(_ all: [String: [SavedCodeMessage]]) {
        if let data = try? JSONEncoder().encode(all) {
            UserDefaults.standard.set(data, forKey: JeslyCodeFolder.historiesKey)
        }
    }
}
