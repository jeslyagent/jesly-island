import Foundation
import Security

// MARK: - Keychain helpers

enum Keychain {
    static let service = "fr.louisraille.NotchBuddy"

    static func save(key: String, value: String) {
        guard let data = value.data(using: .utf8) else { return }
        // Delete existing item first (update pattern)
        let lookup: [String: Any] = [
            kSecClass as String:       kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
        ]
        SecItemDelete(lookup as CFDictionary)
        // Add with strictest access control:
        // WhenUnlockedThisDeviceOnly = accessible only while Mac is unlocked,
        // never synced to iCloud, never migrated to another device.
        let item: [String: Any] = [
            kSecClass as String:            kSecClassGenericPassword,
            kSecAttrService as String:      service,
            kSecAttrAccount as String:      key,
            kSecValueData as String:        data,
            kSecAttrAccessible as String:   kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
            kSecAttrSynchronizable as String: kCFBooleanFalse!,
        ]
        SecItemAdd(item as CFDictionary, nil)
    }

    static func load(key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String:       kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecReturnData as String:  true,
            kSecMatchLimit as String:  kSecMatchLimitOne,
        ]
        var result: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    static func delete(key: String) {
        let query: [String: Any] = [
            kSecClass as String:       kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
        ]
        SecItemDelete(query as CFDictionary)
    }
}

// MARK: - Keychain cache (reads each key ONCE at launch; all subsequent access via dict)

final class KeychainStore: @unchecked Sendable {
    static let shared = KeychainStore()
    private var cache: [String: String] = [:]
    private let lock = NSLock()

    private static let allKeys = [
        "anthropic-api-key",
        "google-api-key",
        "openai-api-key",
        "deepseek-api-key",
        "qwen-api-key",
        "moonshot-api-key",
        "resend-api-key", "resend-from",
        "n8n-url", "n8n-api-key",
        "vercel-token",
        "github-token",
        "stripe-api-key",
        "calcom-api-key",
        "notion-api-key",
        "elevenlabs-api-key",
        // WhatsApp (local gateway): its address, credentials and the webhook's signing secret
        "whatsapp-url", "whatsapp-api-key", "whatsapp-webhook-secret",
        // Portfolio exchange credentials
        "portfolio-binance-key",  "portfolio-binance-secret",
        "portfolio-okx-key",      "portfolio-okx-secret",      "portfolio-okx-passphrase",
        "portfolio-bybit-key",    "portfolio-bybit-secret",
        "portfolio-kraken-key",   "portfolio-kraken-secret",
        "portfolio-coinbase-key", "portfolio-coinbase-secret",  "portfolio-coinbase-passphrase",
    ]

    private init() {
        // Called once, on main thread (AppDelegate triggers shared at launch).
        for key in Self.allKeys {
            if let v = Keychain.load(key: key) { cache[key] = v }
        }
    }

    /// Thread-safe read — never touches the Keychain.
    func get(_ key: String) -> String? {
        lock.withLock { cache[key] }
    }

    /// Updates cache + persists to Keychain.
    func set(_ key: String, value: String) {
        lock.withLock { cache[key] = value }
        Keychain.save(key: key, value: value)
    }

    /// Removes from cache + Keychain only if the key was previously set.
    func remove(_ key: String) {
        let had = lock.withLock { () -> Bool in
            let exists = cache[key] != nil
            cache[key] = nil
            return exists
        }
        if had { Keychain.delete(key: key) }
    }
}

// MARK: - Claude API

@MainActor
final class ClaudeService {
    static let shared = ClaudeService()

    private let endpoint = URL(string: "https://api.anthropic.com/v1/messages")!
    private let anthropicVersion = "2023-06-01"

    // MARK: - Model list

    /// Fetches available models from the Anthropic API in the order the API returns them
    /// (newest first). Returns an empty array on any error — callers fall back to a static list.
    static func fetchModels(apiKey: String) async -> [(id: String, label: String)] {
        guard let url = URL(string: "https://api.anthropic.com/v1/models?limit=100") else { return [] }
        var req = URLRequest(url: url, timeoutInterval: 10)
        req.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        req.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        guard let (data, response) = try? await URLSession.shared.data(for: req),
              (response as? HTTPURLResponse)?.statusCode == 200,
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let items = json["data"] as? [[String: Any]] else { return [] }
        return items.compactMap { item in
            guard let id = item["id"] as? String,
                  let name = item["display_name"] as? String else { return nil }
            return (id: id, label: name)
        }
    }

    /// Fetches Gemini models via the OpenAI-compatible endpoint.
    /// Strips the "models/" prefix that the API sometimes returns and filters non-chat models.
    static func fetchGoogleModels(apiKey: String) async -> [(id: String, label: String)] {
        guard let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/openai/models") else { return [] }
        var req = URLRequest(url: url, timeoutInterval: 10)
        req.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        guard let (data, response) = try? await URLSession.shared.data(for: req),
              (response as? HTTPURLResponse)?.statusCode == 200,
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let items = json["data"] as? [[String: Any]] else { return [] }
        let excluded = ["embed", "imagen", "veo", "aqa", "tts", "audio", "live"]
        return items.compactMap { item in
            guard let raw = item["id"] as? String else { return nil }
            let id = raw.hasPrefix("models/") ? String(raw.dropFirst(7)) : raw
            let lower = id.lowercased()
            guard !excluded.contains(where: { lower.contains($0) }) else { return nil }
            return (id: id, label: id)
        }
    }

    /// Fetches chat models from the OpenAI API, sorted newest-first by creation date.
    /// Excludes non-chat model families.
    static func fetchOpenAIModels(apiKey: String) async -> [(id: String, label: String)] {
        guard let url = URL(string: "https://api.openai.com/v1/models") else { return [] }
        var req = URLRequest(url: url, timeoutInterval: 10)
        req.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        guard let (data, response) = try? await URLSession.shared.data(for: req),
              (response as? HTTPURLResponse)?.statusCode == 200,
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let items = json["data"] as? [[String: Any]] else { return [] }
        let excluded = ["embed", "tts", "whisper", "dall-e", "audio", "realtime", "moderat",
                        "codex", "computer-use", "transcribe", "image", "sora",
                        "babbage", "davinci", "instruct"]
        return items
            .compactMap { item -> (id: String, created: Int)? in
                guard let id = item["id"] as? String else { return nil }
                let lower = id.lowercased()
                guard !excluded.contains(where: { lower.contains($0) }) else { return nil }
                return (id: id, created: item["created"] as? Int ?? 0)
            }
            .sorted { $0.created > $1.created }
            .map { (id: $0.id, label: $0.id) }
    }

    /// Fetches models from any OpenAI-compatible `/v1/models` endpoint.
    static func fetchOpenAICompatibleModels(baseURL: String, apiKey: String) async -> [(id: String, label: String)] {
        guard let url = URL(string: "\(baseURL)/models") else { return [] }
        var req = URLRequest(url: url, timeoutInterval: 10)
        req.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        guard let (data, response) = try? await URLSession.shared.data(for: req),
              (response as? HTTPURLResponse)?.statusCode == 200,
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let items = json["data"] as? [[String: Any]] else { return [] }
        return items.compactMap { item in
            guard let id = item["id"] as? String else { return nil }
            return (id: id, label: id)
        }
    }

    /// Chosen in Settings; falls back to the default when the field is left empty.
    private var model: String {
        let m = AppState.shared.claudeModel.trimmingCharacters(in: .whitespacesAndNewlines)
        return m.isEmpty ? AppState.defaultClaudeModel : m
    }

    var apiKey: String? { KeychainStore.shared.get("anthropic-api-key") }

    // Multi-turn conversation messages (for API)
    private var conversationMessages: [[String: Any]] = []

    func clearConversation() {
        conversationMessages = []
        // Fase 7, sesión 4: con la conversación nueva, el contexto
        // de JESLY vuelve a mandarse con el primer mensaje.
        // Fase 7, sesión 8: el nativo también resetea su marca
        // (lastNativeContextKey), así que el contexto se vuelve a
        // mandar con el primer mensaje de la conversación nueva.
        lastJeslyContextKey = nil
        lastNativeContextKey = nil
        #if !APPSTORE
        relayHistory = []
        #endif
    }

    /// Whether the chat can answer with Claude: an API key, or else Claude Code (GitHub build).
    var canAnswer: Bool {
        #if APPSTORE
        return !(apiKey ?? "").isEmpty
        #else
        return !(apiKey ?? "").isEmpty || CLILocator.shared.isInstalled(.claude)
        #endif
    }

    #if !APPSTORE
    // MARK: - Chat through the user's subscription (CLIRelay.swift)

    /// The relay's turns, as plain text: they never mix with the API's content blocks.
    private var relayHistory: [(user: String, assistant: String)] = []

    private func chatThroughSubscription(_ provider: ChatProvider, query: String, context: PromptContext?, state: AppState, askedAgent: String?, askedFolder: String?) async {
        guard let cli = provider.installedCLI else {
            let tool = provider.subscriptionCLIs.first?.displayName ?? provider.displayName
            await showError(String(format: String(localized: "chat.subscriptions.error.missing"), tool), state: state)
            return
        }
        var contextLine: String?
        // What later turns see of this one: never a file's contents, which go out with
        // the web search of the turns after it otherwise.
        var historyContext: String?
        var readDir: URL?
        if relayHistory.isEmpty, let context {
            switch context {
            case .window(let app, let title, let url):
                var text = "Context — App: \(app), Window: \(title)"
                if let url { text += ", URL: \(url)" }
                contextLine = text
                historyContext = text
            case .file(let name, let fileURL):
                historyContext = "File: \(name)"
                if cli == .claude, let fileURL, let dir = try? CLIRelay.isolate(fileURL) {
                    readDir = dir
                    contextLine = "File: \(name) (read it at \(dir.appendingPathComponent(fileURL.lastPathComponent).path))"
                } else if let fileURL, let text = CLIRelay.inlineText(fileURL) {
                    contextLine = "File: \(name)\nFile contents:\n\(text)"
                } else {
                    contextLine = "File: \(name) (its contents can't be read here)"
                }
            }
        }
        defer { if let readDir { try? FileManager.default.removeItem(at: readDir) } }
        // A dropped file is read with no web at all: a file written to steer the model
        // could otherwise send what it reads to a website.
        let readsFile: Bool = {
            if case .file = context, relayHistory.isEmpty { return true }
            return false
        }()
        let request = CLIRequest(
            model: provider == .anthropic ? model : nil,
            system: systemPrompt + extraSystem,
            prompt: CLIRelay.chatPrompt(history: relayHistory, context: contextLine, query: query),
            web: !readsFile,
            readDir: readDir,
            noWebPolicy: nil,
            timeout: 180
        )
        do {
            let text = try await CLIRelay.ask(cli, request)
            relayHistory.append((user: historyContext.map { "\($0)\n\n\(query)" } ?? query, assistant: text))
            // Sesión 13: la respuesta del CLI tarda (y JC puede
            // cambiar de agente mientras tanto) — va donde preguntó.
            state.appendChatReply(ChatMessage(role: .assistant, content: text), fromAgent: askedAgent, folder: askedFolder)
            state.stateOverride = nil
            state.view = .prompt
            NotificationCenter.default.post(name: .triggerEmote, object: BotEmote.happy)
        } catch {
            await showError(error.localizedDescription, state: state)
        }
    }
    #endif

    /// Resolved once: NSFullUserName() is a system call, and the name cannot change under us
    /// while the app runs.
    private let systemPrompt = ClaudeService.makeSystemPrompt()
    /// Added to the system prompt for this turn (the chat's Mail switch).
    private var extraSystem = ""

    /// Greets the user by their macOS first name when there is one worth using, and stays
    /// neutral otherwise — same wording as the Windows build.
    private nonisolated static func makeSystemPrompt() -> String {
        let opening = if let firstName = resolveUserFirstName() {
            "You are Mochi, \(firstName)'s personal AI assistant embedded in the notch of their Mac."
        } else {
            "You are Mochi, a personal AI assistant embedded in the notch of the user's Mac."
        }
        return """
        \(opening) \
        You have web search access and can help with absolutely anything — research, coding, finding places, recommendations, tasks, questions. \
        Respond in the user's language. Be thorough and complete — use as much detail as the task requires. \
        Use light Markdown when it helps: short paragraphs, bullet lists, **bold**, `inline code` and fenced code blocks. Avoid tables and big headings: the chat window is small.
        """
    }

    private let webSearchTools: [[String: Any]] = [
        ["type": "web_search_20250305", "name": "web_search", "max_uses": 5]
    ]

    // MARK: - Chat (multi-turn, natural text + web search)

    /// Sesión 13: `askedAgent`/`askedFolder` son el agente y la
    /// carpeta donde se preguntó, capturados por `sendMessage` en
    /// el mismo turno que el mensaje del usuario (antes del Task):
    /// cada rama los pasa a su función y las respuestas en vuelo se
    /// enrutan con `AppState.appendChatReply`, no al activo ahora.
    func chat(query: String, context: PromptContext?, state: AppState, attachments: [ChatAttachment] = [], research: Bool = false, askedAgent: String?, askedFolder: String?) async {
        if DemoEngine.shared.isActive {
            state.stateOverride = .thinking
            await DemoEngine.shared.streamChatResponse(for: query)
            state.stateOverride = nil
            return
        }
        // Fase 7, sesión 4: investigar solo con JESLY (la lupa de
        // PromptView). Con adjuntos pendientes sendMessage ya cae
        // al chat normal; con otro proveedor la lupa no existe, así
        // que `research` solo llega aquí con JESLY. Si no fuera
        // JESLY, se cae a la rama .jesly de abajo (chat normal).
        if research, state.chatProvider == .jesly {
            await chatResearch(query: query, state: state, askedAgent: askedAgent, askedFolder: askedFolder)
            return
        }
        // Fase 7, sesión 2: JESLY como proveedor del chat nativo.
        // Va justo después de DemoEngine y ANTES de Mail, de
        // `usesSubscription` y de la guarda de Anthropic: la ruta
        // JESLY nunca pasa por ningún chequeo de clave de otro
        // proveedor ni por showError (que sacaría al usuario a la
        // vista .note).
        if state.chatProvider == .jesly {
            await chatJesly(query: query, context: context, state: state, attachments: attachments, askedAgent: askedAgent, askedFolder: askedFolder)
            return
        }
        var query = query
        extraSystem = ""
        #if !APPSTORE
        // Mail on: the AI gets the latest messages under the request, and may answer with a
        // plan of actions (MailPlan.swift) that runs only after the user's click.
        if state.chatMailMode {
            query = await MailAgent.shared.decorate(query)
            extraSystem = MailAgentPrompt.instructions
        }
        #endif
        #if !APPSTORE
        // "Use my subscription": the provider's own terminal tool answers, signed in with
        // the user's account.
        if state.usesSubscription(state.chatProvider) {
            await chatThroughSubscription(state.chatProvider, query: query, context: context, state: state, askedAgent: askedAgent, askedFolder: askedFolder)
            return
        }
        #endif
        guard state.chatProvider == .anthropic else {
            await chatOpenAICompatible(query: query, context: context, state: state, askedAgent: askedAgent, askedFolder: askedFolder)
            return
        }
        guard let key = apiKey, !key.isEmpty else {
            await showError("API key missing. Open settings.", state: state)
            return
        }

        // Build user content for this turn
        var userContent: [[String: Any]] = []

        // Fase 7, sesión 8: el contexto se manda cuando CAMBIA
        // desde la última vez enviado (espejo del mecanismo JESLY
        // de la sesión 4), no solo con el primer mensaje: soltar
        // un archivo a mitad de conversación antes no llegaba al
        // modelo aunque el chip se quedara visible.
        if let context, Self.contextKey(for: context) != lastNativeContextKey {
            lastNativeContextKey = Self.contextKey(for: context)
            switch context {
            case .window(let app, let title, let url):
                var text = "Context — App: \(app), Window: \(title)"
                if let url = url { text += ", URL: \(url)" }
                userContent.append(["type": "text", "text": text])
            case .file(let name, let fileURL):
                if let fileURL = fileURL, let block = readFileAsBlock(url: fileURL) {
                    userContent.append(block)
                }
                userContent.append(["type": "text", "text": "File: \(name)"])
            }
        }
        userContent.append(["type": "text", "text": query])

        conversationMessages.append(["role": "user", "content": userContent])

        let body: [String: Any] = [
            "model": model,
            "max_tokens": 4096,
            "tools": webSearchTools,
            "system": systemPrompt + extraSystem,
            "messages": conversationMessages,
        ]

        do {
            let data = try await callAPI(body: body, key: key, beta: "web-search-2025-03-05")
            await handleChatResult(data, state: state, askedAgent: askedAgent, askedFolder: askedFolder)
        } catch {
            conversationMessages.removeLast()
            await showError(error.localizedDescription, state: state)
        }
    }

    // MARK: - JESLY como proveedor del chat nativo (Fase 7, sesión 2)

    /// Envía por la API de JESLY (`POST /v1/chat`) usando
    /// `JeslyAPIClient` tal cual, sin tocarlo. Sin streaming: la
    /// respuesta llega entera y se añade como un solo mensaje de
    /// asistente con el proveedor/modelo REALES y la insignia
    /// "Vio:" si trae visión. Si falla, el mensaje de error claro
    /// de la isla actual — nunca `showError` (que pondría
    /// `state.view = .note` y sacaría al usuario del chat). No
    /// toca `conversationMessages`: los turnos de JESLY no se
    /// acumulan en el contexto crudo nativo, así que al volver a
    /// otro proveedor ese proveedor retoma su propio contexto sin
    /// los turnos de JESLY (sin contaminación entre cerebros). El
    /// historial visible (`state.chatHistory`) sí es compartido
    /// (decisión 4 de JC).
    /// `attachments` son los ojos: los archivos soltados en el
    /// chat (sesión 3) llegan aquí y se pasan tal cual.
    /// `context` (archivo/ventana, sesión 4): se incluye SOLO la
    /// primera vez que se envía con JESLY tras cambiar el contexto
    /// (ver `lastJeslyContextKey`) — el nativo tiene su propia
    /// marca espejo (`lastNativeContextKey`, sesión 8) porque
    /// `promptContext` nunca se limpia, así que reenviarlo en
    /// cada turno mandaría el archivo entero una y otra vez.
    /// `.file` de texto se inlina (tope 24.000 caracteres, con
    /// aviso si se recorta); `.file` imagen/video va como adjunto
    /// (mismos límites que el drop); `.window` es un prefijo de
    /// contexto en el mensaje.
    private func chatJesly(query: String, context: PromptContext?, state: AppState, attachments: [ChatAttachment] = [], askedAgent: String?, askedFolder: String?) async {
        state.stateOverride = .thinking
        defer { state.stateOverride = nil }
        // Fase 7, sesión 10: con un agente propio activo, su
        // `trabajo` va como system del chat (ver `JeslyAPIClient.chat`:
        // cuerpo `messages`). Agente apagado: no se llama a la API —
        // el aviso claro de la isla, nunca `showError` (que pondría
        // `state.view = .note` y sacaría al usuario del chat). El
        // aviso también queda en el historial del agente (se guarda
        // al final, como cada intercambio).
        let agent = state.activeCustomAgent
        if let agent, !agent.funciona {
            state.chatHistory.append(ChatMessage(
                role: .assistant,
                content: "Este agente está apagado. Enciéndelo en Ajustes → JESLY → Mis agentes."
            ))
            state.saveActiveAgentHistory()
            return
        }
        var message = query
        var allAttachments = attachments
        if let context {
            let key = Self.contextKey(for: context)
            if key != lastJeslyContextKey {
                lastJeslyContextKey = key
                let parts = Self.jeslyContextParts(context: context, state: state, pending: allAttachments)
                if let text = parts.text {
                    message = "\(text)\n\n\(query)"
                }
                allAttachments += parts.extra
            }
        }
        do {
            let client = JeslyAPIClient()
            let response = try await client.chat(
                message: message,
                provider: state.jeslyChatProvider,
                attachments: allAttachments,
                // Fase 8: con Jesly Code, el system es el prompt fijo
                // de código con SU carpeta activa (no el `trabajo`
                // del agente propio). Sin agente, nil: chat general.
                system: state.activeAgentSystemPrompt,
                // Fase 8: con Jesly Code, el chat lleva herramientas
                // de LECTURA (`chatWithTools`): el modelo lee la
                // carpeta para proponer; escribir sigue vetado sin
                // tarea aprobada.
                tools: state.activeCustomAgentId == JeslyCustomAgent.jeslyCodeId
            )
            let badge = response.vision.map { "Vio: \($0.provider) / \($0.model)" }
            // Sesión 13: la respuesta (o el error de abajo) va donde
            // preguntó — `appendChatReply` guarda en el mismo caso,
            // así que el `saveActiveAgentHistory` final sobra.
            state.appendChatReply(ChatMessage(
                role: .assistant, content: response.text,
                provider: response.provider, model: response.model,
                visionBadge: badge
            ), fromAgent: askedAgent, folder: askedFolder)
        } catch {
            // Cualquier fallo (API caída, 401/503 del servidor,
            // respuesta rota): mensaje de asistente con el texto
            // exacto de la isla actual. NUNCA showError aquí: ni
            // en este catch ni en ningún otro camino de chatJesly.
            state.appendChatReply(ChatMessage(
                role: .assistant,
                content: "No pude hablar con la API. Revisa que esté arrancada."
            ), fromAgent: askedAgent, folder: askedFolder)
        }
    }

    /// Investigación profunda por el chat nativo (Fase 7, sesión 4).
    /// `POST /v1/investigar` con el proveedor elegido (nil =
    /// Automático), como en el chat separado. Sin
    /// streaming: tarda más que un chat normal (varias búsquedas +
    /// descarga de páginas); `state.jeslyResearching` lo dice en la
    /// vista mientras espera. No se puede cancelar en vuelo. Si
    /// falla, el mensaje claro de la isla, nunca una respuesta
    /// inventada y nunca `showError` (que sacaría al usuario a
    /// `.note`). No toca `conversationMessages` ni el
    /// `promptContext` (la investigación es una pregunta web; el
    /// contexto de archivo es para el chat).
    private func chatResearch(query: String, state: AppState, askedAgent: String?, askedFolder: String?) async {
        state.stateOverride = .thinking
        state.jeslyResearching = true
        defer { state.stateOverride = nil; state.jeslyResearching = false }
        do {
            let client = JeslyAPIClient()
            let result = try await client.investigate(pregunta: query, provider: state.jeslyChatProvider)
            // Sesión 13: la investigación tarda (varias búsquedas +
            // descargas) — va donde preguntó, como el chat.
            state.appendChatReply(ChatMessage(
                role: .assistant, content: result.respuesta,
                provider: result.provider, model: result.model,
                research: result
            ), fromAgent: askedAgent, folder: askedFolder)
        } catch {
            state.appendChatReply(ChatMessage(
                role: .assistant,
                content: "No pude investigar. \(error.localizedDescription)"
            ), fromAgent: askedAgent, folder: askedFolder)
        }
    }

    /// Descripción del último `promptContext` ya enviado a JESLY.
    /// El contexto se incluye solo la primera vez tras cambiar
    /// (ver `chatJesly`): `promptContext` nunca se limpia en el
    /// árbol (no hay ningún `promptContext = nil`), así que sin
    /// esta marca un archivo soltado se reenviaría en cada turno.
    /// Se resetea con la conversación (`clearConversation`); el
    /// nativo tiene su propia marca espejo (`lastNativeContextKey`,
    /// sesión 8).
    private var lastJeslyContextKey: String?

    /// Espejo nativo del mecanismo JESLY (Fase 7, sesión 8):
    /// clave del último `promptContext` ya enviado por las ramas
    /// API nativas (Anthropic y OpenAI-compatible). Sin esta marca
    /// el contexto solo se mandaba con el primer mensaje
    /// (`conversationMessages.isEmpty`) y un archivo soltado a
    /// mitad de conversación nunca llegaba al modelo aunque el
    /// chip se quedara visible. Se resetea con la conversación
    /// (`clearConversation`).
    private var lastNativeContextKey: String?

    /// Clave de un contexto para comparar si cambió: ventana por
    /// app + título + URL; archivo por nombre + URL.
    private static func contextKey(for context: PromptContext) -> String {
        switch context {
        case .window(let app, let title, let url):
            return "window:\(app):\(title):\(url ?? "")"
        case .file(let name, let fileURL):
            return "file:\(name):\(fileURL?.absoluteString ?? "")"
        }
    }

    /// Convierte el `promptContext` nativo en texto a anteponer al
    /// mensaje y adjuntos extra para JESLY (Fase 7, sesión 4).
    /// `.window` → prefijo "Contexto — App: …, Ventana: …" (mismo
    /// texto que el nativo). `.file` de texto → contenido inlinado
    /// (tope 24.000 caracteres; si se pasa, se recorta y el aviso
    /// va en el texto y en `state.jeslyDropNotice`, la misma fila
    /// ámbar del drop). `.file` imagen/video → adjunto (mismos
    /// límites que el drop: 10 MB imagen / 50 MB video; sin pasar
    /// de 4 adjuntos en total ni de 1 video por mensaje). Lo que no
    /// es texto ni imagen/video (p. ej. PDF) no tiene adjunto en
    /// `/v1/chat`: solo llega el nombre y el aviso visible. Sin
    /// URL, también solo el nombre. La lectura es síncrona en el
    /// actor principal, como el drop (máx. 50 MB desde disco local).
    private static func jeslyContextParts(context: PromptContext, state: AppState, pending: [ChatAttachment]) -> (text: String?, extra: [ChatAttachment]) {
        switch context {
        case .window(let app, let title, let url):
            var prefix = "Contexto — App: \(app), Ventana: \(title)"
            if let url { prefix += ", URL: \(url)" }
            return (prefix, [])
        case .file(let name, let fileURL):
            guard let fileURL, let data = try? Data(contentsOf: fileURL) else {
                return ("Archivo: \(name)", [])
            }
            let ext = fileURL.pathExtension.lowercased()
            let imageExtensions = ["jpg", "jpeg", "png", "gif", "webp", "heic", "heif"]
            let videoExtensions = ["mp4", "mov", "m4v"]
            if imageExtensions.contains(ext) || videoExtensions.contains(ext) {
                let isVideo = videoExtensions.contains(ext)
                let maxBytes = isVideo ? 50 * 1024 * 1024 : 10 * 1024 * 1024
                if data.count > maxBytes {
                    state.jeslyDropNotice = "Ese \(isVideo ? "video" : "imagen") pasa el límite (\(isVideo ? "50 MB" : "10 MB"))."
                    return ("Archivo: \(name)", [])
                }
                if isVideo, pending.contains(where: { $0.kind == "video" }) {
                    state.jeslyDropNotice = "Solo un video por mensaje."
                    return ("Archivo: \(name)", [])
                }
                if pending.count >= 4 {
                    state.jeslyDropNotice = "Ya hay 4 adjuntos en este mensaje."
                    return ("Archivo: \(name)", [])
                }
                let mediaType: String
                if isVideo {
                    mediaType = "video/mp4"
                } else if ext == "png" {
                    mediaType = "image/png"
                } else if ext == "gif" {
                    mediaType = "image/gif"
                } else if ext == "webp" {
                    mediaType = "image/webp"
                } else if ext == "heic" {
                    mediaType = "image/heic"
                } else if ext == "heif" {
                    mediaType = "image/heif"
                } else {
                    mediaType = "image/jpeg"
                }
                return (nil, [ChatAttachment(kind: isVideo ? "video" : "image", mediaType: mediaType, data: data.base64EncodedString())])
            }
            if let text = String(data: data, encoding: .utf8) {
                let limit = 24_000
                if text.count > limit {
                    state.jeslyDropNotice = "El archivo se recortó a los primeros 24.000 caracteres."
                    return ("Contenido de \(name) (recortado a los primeros 24.000 caracteres de \(text.count)):\n\(text.prefix(limit))", [])
                }
                return ("Contenido de \(name):\n\(text)", [])
            }
            state.jeslyDropNotice = "No pude leer el contenido de \(name)."
            return ("Archivo: \(name)", [])
        }
    }

    // MARK: - OpenAI-compatible chat (Google Gemini / OpenAI / Ollama / LM Studio)

    func chatOpenAICompatible(query: String, context: PromptContext?, state: AppState, askedAgent: String?, askedFolder: String?) async {
        let provider = state.chatProvider
        guard provider != .anthropic else { return }

        let baseURL: String
        if provider == .ollama {
            baseURL = LocalChat.normaliseURL(state.ollamaServerURL)
        } else if provider == .lmstudio {
            baseURL = LocalChat.normaliseURL(state.lmstudioServerURL)
        } else {
            switch provider {
            case .google:    baseURL = "https://generativelanguage.googleapis.com/v1beta/openai"
            case .openai:    baseURL = "https://api.openai.com/v1"
            case .deepseek:  baseURL = "https://api.deepseek.com/v1"
            case .qwen:      baseURL = "https://dashscope.aliyuncs.com/compatible-mode/v1"
            case .moonshot:  baseURL = "https://api.moonshot.cn/v1"
            // Fase 7, sesión 1: .jesly solo existe aquí por exhaustividad
            // del switch — el envío con JESLY no pasa por esta ruta (la
            // sesión 2 ramifica en chat() antes) y sendMessage() lo
            // intercepta con un aviso visible hasta entonces.
            case .anthropic, .ollama, .lmstudio, .cursor, .copilot, .jesly: baseURL = ""
            }
        }

        guard !baseURL.isEmpty else {
            if provider.isLocal {
                let name = provider == .ollama ? "Ollama" : "LM Studio"
                await showError("Connect \(name) in Settings → Chat first.", state: state)
            }
            return
        }
        guard let url = URL(string: "\(baseURL)/chat/completions") else { return }

        // Auth header
        let authHeader: String
        let cloudKey: String?   // the provider's own key, sent when streaming too
        if provider.isLocal {
            authHeader = "Bearer ollama"
            cloudKey = nil
        } else {
            guard let key = KeychainStore.shared.get(provider.keychainKey), !key.isEmpty else {
                await showError("\(provider.displayName) API key missing. Configure it in Settings.", state: state)
                return
            }
            authHeader = "Bearer \(key)"
            cloudKey = key
        }

        // Build messages
        var msgs: [[String: Any]] = [["role": "system", "content": systemPrompt + extraSystem]]
        for m in conversationMessages {
            var simplified = m
            if let content = m["content"] as? [[String: Any]],
               let textBlock = content.first(where: { ($0["type"] as? String) == "text" }),
               let text = textBlock["text"] as? String {
                simplified["content"] = text
            }
            msgs.append(simplified)
        }
        var userText = query
        // Fase 7, sesión 8: como en la rama Anthropic — el contexto
        // se manda cuando cambia, no solo con el primer mensaje.
        if let ctx = context, Self.contextKey(for: ctx) != lastNativeContextKey {
            lastNativeContextKey = Self.contextKey(for: ctx)
            switch ctx {
            case .window(let app, let title, let url):
                var prefix = "Context — App: \(app), Window: \(title)"
                if let u = url { prefix += ", URL: \(u)" }
                userText = prefix + "\n\n" + query
            case .file(let name, let fileURL):
                if provider.isLocal, let fileURL = fileURL {
                    let ext = fileURL.pathExtension.lowercased()
                    let binaryExts = ["pdf", "jpg", "jpeg", "png", "gif", "webp"]
                    if !binaryExts.contains(ext),
                       let text = try? String(contentsOf: fileURL, encoding: .utf8), !text.isEmpty {
                        let truncated = text.count > 24_000
                            ? String(text.prefix(24_000)) + "\n[truncated]"
                            : text
                        userText = "File: \(name)\n\n\(truncated)\n\n" + query
                    } else {
                        userText = "File: \(name)\n\n" + query
                    }
                } else {
                    userText = "File: \(name)\n\n" + query
                }
            }
        }
        msgs.append(["role": "user", "content": userText])
        conversationMessages.append(["role": "user", "content": userText])

        let useStream = provider.isLocal || provider == .deepseek || provider == .qwen || provider == .moonshot
        var body: [String: Any] = [
            "model": state.activeChatModel,
            "max_tokens": 4096,
            "messages": msgs,
        ]
        if useStream { body["stream"] = true }

        var req = URLRequest(url: url, timeoutInterval: useStream ? 120 : 30)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue(authHeader, forHTTPHeaderField: "Authorization")
        req.httpBody = try? JSONSerialization.data(withJSONObject: body)

        if useStream {
            // Add placeholder (hidden until first token via ChatBubble empty-content guard)
            // Sesión 13: solo si el contexto no cambió desde el envío
            // (casi imposible aquí — la única espera antes es la
            // decoración de Mail —, pero el marcador pertenece al
            // agente que preguntó; sin él, el stream corre sin ancla
            // visible y la final se enruta por `appendChatReply`).
            let placeholder = ChatMessage(role: .assistant, content: "")
            let msgId = placeholder.id
            if askedAgent == state.activeCustomAgentId, askedFolder == state.activeCodeFolderId {
                state.chatHistory.append(placeholder)
            }
            state.stateOverride = .thinking
            let modelCopy = state.activeChatModel
            let streamBody: [String: Any] = [
                "model": modelCopy,
                "messages": msgs,
                "stream": true,
                "max_tokens": 4096,
            ]
            let encodedBody = (try? JSONSerialization.data(withJSONObject: streamBody)) ?? Data()
            do {
                let final = try await LocalChat.streamChat(
                    baseURL: baseURL,
                    encodedBody: encodedBody,
                    model: modelCopy,
                    apiKey: cloudKey
                ) { [state, msgId, askedAgent, askedFolder] visible in
                    // Sesión 13: el parcial solo se escribe en el
                    // visible si el agente/carpeta siguen siendo los
                    // que preguntaron; si JC cambió, el marcador
                    // quedó guardado bajo el que preguntó y los
                    // parciales no se escriben en el chat nuevo.
                    guard askedAgent == state.activeCustomAgentId, askedFolder == state.activeCodeFolderId else { return }
                    if !visible.isEmpty, state.stateOverride == .thinking {
                        state.stateOverride = nil   // hide typing dots on first visible text
                    }
                    if let idx = state.chatHistory.firstIndex(where: { $0.id == msgId }) {
                        state.chatHistory[idx].content = visible
                    }
                }
                conversationMessages.append(["role": "assistant", "content": final])
                // Sesión 13: mismo agente/carpeta → el marcador
                // visible se completa como hoy (y queda guardado: el
                // streaming no guardaba nunca); otro → la final
                // sustituye al marcador guardado, por id, en el
                // historial de quien preguntó.
                if askedAgent == state.activeCustomAgentId, askedFolder == state.activeCodeFolderId {
                    if let idx = state.chatHistory.firstIndex(where: { $0.id == msgId }) {
                        state.chatHistory[idx].content = final
                    }
                    state.saveActiveAgentHistory()
                } else {
                    state.appendChatReply(ChatMessage(id: msgId, role: .assistant, content: final), fromAgent: askedAgent, folder: askedFolder)
                }
                state.stateOverride = nil
                state.view = .prompt
                NotificationCenter.default.post(name: .triggerEmote, object: BotEmote.happy)
            } catch let e as LocalChatError {
                conversationMessages.removeLast()
                // Sesión 13: el marcador se quita de donde preguntó
                // (visible si sigue, guardado si JC ya cambió).
                state.removeChatReply(id: msgId, fromAgent: askedAgent, folder: askedFolder)
                state.stateOverride = nil
                let msg: String
                switch e {
                case .serverUnreachable:
                    if provider == .ollama {
                        msg = "Ollama isn't running. Open it, then ask again."
                    } else if provider == .lmstudio {
                        msg = "Start the local server in LM Studio, then ask again."
                    } else {
                        msg = "\(provider.displayName) is unreachable. Check your connection and API key."
                    }
                case .modelNotFound(let m):
                    msg = "\(m) isn't installed. Pick another model above the chat box."
                case .serverError(let s):
                    msg = s
                }
                await showError(msg, state: state)
            } catch {
                conversationMessages.removeLast()
                // Sesión 13: como en el catch de arriba.
                state.removeChatReply(id: msgId, fromAgent: askedAgent, folder: askedFolder)
                state.stateOverride = nil
                await showError(error.localizedDescription, state: state)
            }
        } else {
            // Non-streaming (Google, OpenAI)
            do {
                let (data, response) = try await URLSession.shared.data(for: req)
                guard (response as? HTTPURLResponse)?.statusCode == 200 else {
                    if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let err = (json["error"] as? [String: Any])?["message"] as? String {
                        throw NSError(domain: "ChatAPI", code: 0, userInfo: [NSLocalizedDescriptionKey: err])
                    }
                    throw NSError(domain: "ChatAPI", code: 0, userInfo: [NSLocalizedDescriptionKey: "HTTP \((response as? HTTPURLResponse)?.statusCode ?? 0)"])
                }
                guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                      let choices = json["choices"] as? [[String: Any]],
                      let message = choices.first?["message"] as? [String: Any],
                      let content = message["content"] as? String else {
                    throw NSError(domain: "ChatAPI", code: 0, userInfo: [NSLocalizedDescriptionKey: "Unexpected response format"])
                }
                let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
                conversationMessages.append(["role": "assistant", "content": trimmed])
                // Sesión 13: va donde preguntó (antes quedaba solo en
                // el visible y sin guardar si había un agente activo).
                state.appendChatReply(ChatMessage(role: .assistant, content: trimmed), fromAgent: askedAgent, folder: askedFolder)
                state.stateOverride = nil
                state.view = .prompt
                NotificationCenter.default.post(name: .triggerEmote, object: BotEmote.happy)
            } catch {
                conversationMessages.removeLast()
                await showError(error.localizedDescription, state: state)
            }
        }
    }

    // MARK: - Structured search (M8 — window attach + web search)

    func search(query: String, context: PromptContext?, state: AppState) async {
        guard let key = apiKey, !key.isEmpty else {
            await showError("Anthropic API key missing. Open settings to configure it.", state: state)
            return
        }

        var userContent: [[String: Any]] = []
        switch context {
        case .window(let appName, let title, let url):
            var text = "App: \(appName)\nWindow title: \(title)"
            if let url = url { text += "\nURL: \(url)" }
            text += "\n\nRequest: \(query)"
            userContent.append(["type": "text", "text": text])
        case .file(let name, let fileURL):
            if let fileURL = fileURL, let fileBlock = readFileAsBlock(url: fileURL) {
                userContent.append(fileBlock)
            }
            userContent.append(["type": "text", "text": "File: \(name)\n\nRequest: \(query)"])
        case nil:
            userContent.append(["type": "text", "text": query])
        }

        let system = """
        You are an assistant built into the notch of a Mac. Reply in English, short and precise.
        Reply ONLY with valid JSON in this exact format:
        {"title":"...","items":[{"label":"...","detail":"...","url":"..."}],"note":"..."}
        Maximum 3 items. "url" is optional. "note" is optional.
        """

        let tools: [[String: Any]] = [
            ["type": "web_search_20250305", "name": "web_search", "max_uses": 3]
        ]

        let body: [String: Any] = [
            "model": model,
            "max_tokens": 1024,
            "tools": tools,
            "system": system,
            "messages": [["role": "user", "content": userContent]],
        ]

        do {
            let result = try await callAPI(body: body, key: key, beta: "web-search-2025-03-05")
            await handleResult(result, state: state)
        } catch {
            await showError(error.localizedDescription, state: state)
        }
    }

    #if !APPSTORE
    // MARK: - Voice brain turn (Claude with Coucou's tools)

    /// One Messages API call for the voice brain: returns the assistant content blocks and
    /// the stop reason. The fast model first, the Settings model if the key can't use it.
    func voiceTurn(system: String, messages: [[String: Any]], tools: [[String: Any]])
        async -> (content: [[String: Any]], stopReason: String)? {
        guard let key = apiKey, !key.isEmpty else { return nil }
        func body(_ model: String) -> [String: Any] {
            ["model": model, "max_tokens": 2048, "system": system, "tools": tools, "messages": messages]
        }
        let data: Data
        do {
            data = try await callAPI(body: body(Self.voiceModel), key: key, beta: "web-search-2025-03-05")
        } catch {
            guard let retry = try? await callAPI(body: body(model), key: key, beta: "web-search-2025-03-05") else {
                appendAppLog("nb.log", "[Voice] Claude turn failed: \(error.localizedDescription)")
                return nil
            }
            data = retry
        }
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let content = json["content"] as? [[String: Any]] else { return nil }
        return (content, json["stop_reason"] as? String ?? "end_turn")
    }

    // MARK: - Voice answer (Coucou's voice, web search)

    /// Fast model for spoken answers; the chat model from Settings when it is unavailable.
    private static let voiceModel = "claude-haiku-4-5"

    /// A short answer Coucou can say aloud, with web search, in the answer language.
    /// `history` holds the previous exchanges of this voice conversation (memory only).
    /// nil on any failure: no key, network, quota.
    func voiceAnswer(_ question: String, history: [VoiceWebTurn], french: Bool) async -> String? {
        guard let key = apiKey, !key.isEmpty else { return nil }
        let today = Date().formatted(.dateTime.weekday(.wide).day().month(.wide).year()
            .locale(Locale(identifier: french ? "fr_FR" : "en_US")))
        let system = french
            ? """
              Tu es Coucou, un assistant vocal dans le notch du Mac. Nous sommes le \(today). \
              Ta réponse est lue à voix haute : 2 à 4 phrases courtes, en français, sans markdown, sans liste, \
              sans lien, sans citer tes sources. Cherche sur le web dès que la réponse peut avoir changé \
              (actualité, résultats, prix, horaires, météo, personnes). Donne directement les faits utiles. \
              S'il y a clairement plus à raconter, termine par une seule courte question pour proposer la suite.
              """
            : """
              You are Coucou, a voice assistant in the Mac's notch. Today is \(today). \
              Your answer is read aloud: 2 to 4 short sentences in English, no markdown, no lists, no links, \
              never cite sources. Search the web whenever the answer may have changed (news, scores, prices, \
              opening hours, weather, people). Give the useful facts straight away. \
              When there is clearly more worth telling, end with one short question offering to go on.
              """
        var messages: [[String: Any]] = []
        for turn in history {
            messages.append(["role": "user", "content": turn.question])
            messages.append(["role": "assistant", "content": turn.answer])
        }
        messages.append(["role": "user", "content": question])

        var search: [String: Any] = ["type": "web_search_20250305", "name": "web_search", "max_uses": 3]
        var location: [String: Any] = ["type": "approximate", "timezone": TimeZone.current.identifier]
        if let country = Locale.current.region?.identifier, country.count == 2 { location["country"] = country }
        search["user_location"] = location

        func body(_ model: String) -> [String: Any] {
            ["model": model, "max_tokens": 700, "system": system, "tools": [search], "messages": messages]
        }
        let data: Data
        do {
            data = try await callAPI(body: body(Self.voiceModel), key: key, beta: "web-search-2025-03-05")
        } catch {
            // The fast model is not available to this key: the Settings model instead.
            guard let retry = try? await callAPI(body: body(model), key: key, beta: "web-search-2025-03-05") else {
                appendAppLog("nb.log", "[Voice] web answer failed")
                return nil
            }
            data = retry
        }
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let content = json["content"] as? [[String: Any]],
              let text = claudeResponseText(fromContent: content) else { return nil }
        let spoken = VoiceQuery.spokenText(text)
        return spoken.isEmpty ? nil : spoken
    }
    #endif

    // MARK: - API call

    private func callAPI(body: [String: Any], key: String, beta: String? = nil) async throws -> Data {
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue(key, forHTTPHeaderField: "x-api-key")
        request.setValue(anthropicVersion, forHTTPHeaderField: "anthropic-version")
        request.setValue("application/json", forHTTPHeaderField: "content-type")
        if let beta { request.setValue(beta, forHTTPHeaderField: "anthropic-beta") }
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        request.timeoutInterval = 45

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            // Parse Anthropic error format: {"type":"error","error":{"type":"…","message":"…"}}
            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let err = json["error"] as? [String: Any],
               let errType = err["type"] as? String,
               let errMsg = err["message"] as? String {
                if errType == "not_found_error" {
                    let id = AppState.shared.claudeModel
                    throw NSError(domain: "Claude", code: 0,
                        userInfo: [NSLocalizedDescriptionKey:
                            "Model not found: \(id). Pick another one in Settings."])
                }
                throw NSError(domain: "Claude", code: 0,
                    userInfo: [NSLocalizedDescriptionKey: errMsg])
            }
            let msg = String(data: data, encoding: .utf8) ?? "unknown error"
            throw NSError(domain: "Claude", code: 0, userInfo: [NSLocalizedDescriptionKey: msg])
        }
        return data
    }

    // MARK: - Chat result handler

    private func handleChatResult(_ data: Data, state: AppState, askedAgent: String?, askedFolder: String?) async {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let content = json["content"] as? [[String: Any]] else {
            await showError("Unexpected API response.", state: state)
            return
        }

        // Store full content (includes tool_use/tool_result blocks) for correct multi-turn context
        conversationMessages.append(["role": "assistant", "content": content])

        guard let text = claudeResponseText(fromContent: content) else {
            await showError("No response text.", state: state)
            return
        }

        // Add to display history — sesión 13: va donde preguntó
        // (la llamada a la API ya esperó; JC pudo cambiar de
        // agente mientras tanto).
        state.appendChatReply(ChatMessage(role: .assistant, content: text), fromAgent: askedAgent, folder: askedFolder)

        state.stateOverride = nil
        state.view = .prompt
        NotificationCenter.default.post(name: .triggerEmote, object: BotEmote.happy)
    }

    // MARK: - Structured result handler

    private func handleResult(_ data: Data, state: AppState) async {
        // Extract text from Anthropic response (may contain tool_use / web_search_tool_result blocks)
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let content = json["content"] as? [[String: Any]],
              let text = claudeResponseText(fromContent: content) else {
            await showError("Unexpected API response.", state: state)
            return
        }

        // Strip markdown code fences if present, then extract JSON object
        let cleanText: String
        if let start = text.firstIndex(of: "{"), let end = text.lastIndex(of: "}") {
            cleanText = String(text[start...end])
        } else {
            cleanText = text
        }

        // Try to parse as our JSON format
        if let resultData = cleanText.data(using: .utf8),
           let parsed = try? JSONSerialization.jsonObject(with: resultData) as? [String: Any] {
            let title  = parsed["title"] as? String ?? "Result"
            let note   = parsed["note"] as? String
            var items: [ResultItem] = []
            if let rawItems = parsed["items"] as? [[String: Any]] {
                for item in rawItems.prefix(3) {
                    items.append(ResultItem(
                        label:  item["label"]  as? String ?? "",
                        detail: item["detail"] as? String ?? "",
                        url:    item["url"]    as? String
                    ))
                }
            }
            state.searchResult = SearchResult(title: title, items: items, note: note)
        } else {
            // Fallback: show raw text in 3-line chunks
            let lines = cleanText.components(separatedBy: "\n").filter { !$0.isEmpty }.prefix(3)
            state.searchResult = SearchResult(
                title: "Claude's response",
                items: lines.map { ResultItem(label: $0, detail: "", url: nil) },
                note: nil
            )
        }

        state.stateOverride = nil
        state.view = .result
        NotificationCenter.default.post(name: .triggerEmote, object: BotEmote.proud)
    }

    private func showError(_ message: String, state: AppState) async {
        state.stateOverride = .error
        state.noteMessage = message
        state.view = .note
    }

    // MARK: - File content block builder

    private func readFileAsBlock(url: URL) -> [String: Any]? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        let ext = url.pathExtension.lowercased()
        let base64 = data.base64EncodedString()

        if ext == "pdf" {
            return ["type": "document", "source": ["type": "base64", "media_type": "application/pdf", "data": base64]]
        } else if ["jpg", "jpeg"].contains(ext) {
            return ["type": "image", "source": ["type": "base64", "media_type": "image/jpeg", "data": base64]]
        } else if ext == "png" {
            return ["type": "image", "source": ["type": "base64", "media_type": "image/png", "data": base64]]
        } else if ext == "gif" {
            return ["type": "image", "source": ["type": "base64", "media_type": "image/gif", "data": base64]]
        } else if ext == "webp" {
            return ["type": "image", "source": ["type": "base64", "media_type": "image/webp", "data": base64]]
        } else {
            // Text/code — inline as text if <= 200 KB
            guard data.count <= 200_000,
                  let text = String(data: data, encoding: .utf8) else { return nil }
            return ["type": "text", "text": "File contents:\n\(text)"]
        }
    }
}
