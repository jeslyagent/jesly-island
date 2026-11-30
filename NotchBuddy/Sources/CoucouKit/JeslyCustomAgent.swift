import Foundation

/// Un agente propio de JC: una pill para un trabajo específico,
/// creada en Ajustes → JESLY → Mis agentes (Fase 7, sesión 10).
///
/// Cada agente guarda su propio historial (el store lo persiste por
/// id) y responde por el chat nativo con proveedor JESLY, con su
/// `trabajo` como system de `POST /v1/chat` (ver `JeslyAPIClient`).
///
/// Vive en CoucouKit (no en JeslyIsland) a propósito: `PillCatalog`
/// también vive aquí y los targets de iPhone compilan CoucouKit sin
/// JeslyIsland — el modelo no puede depender de nada de la isla.
/// Solo datos Codable: sin AppState, sin store, sin cliente.
public struct JeslyCustomAgent: Codable, Identifiable, Equatable, Sendable {
    public var id: String
    public var name: String
    /// Hex de la paleta fija (`palette`): sin picker libre.
    public var color: String
    /// Instrucciones del agente: qué trabajo hace. Va como system
    /// en cada envío con el agente activo (ver `JeslyAPIClient.chat`).
    /// Vacío = el cliente manda el `message` de siempre, sin system:
    /// el agente responde como JESLY general, solo con su nombre
    /// en el chip.
    public var trabajo: String
    /// La pill aparece en la isla / Active pills.
    public var mostrar: Bool
    /// Habilitada: apagada = la pill se ve pausada y al tocarla (o
    /// al enviar) explica que está apagada, sin llamar a la API.
    public var funciona: Bool
    public var createdAt: Date

    public init(
        id: String = UUID().uuidString,
        name: String,
        color: String,
        trabajo: String,
        mostrar: Bool = true,
        funciona: Bool = true,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.color = color
        self.trabajo = trabajo
        self.mostrar = mostrar
        self.funciona = funciona
        self.createdAt = createdAt
    }

    /// Paleta fija de 6 colores hueso/neutros (decisión JC: la nube
    /// de JESLY es blanca sobre negro y la isla usa hueso; sin
    /// picker libre para que las pills propias no desentonen).
    public static let palette: [String] = [
        "#E8E0D0", // hueso JESLY
        "#D9CEBC", // arena
        "#C4B49A", // camel
        "#B0A48C", // piedra
        "#8C8578", // topo
        "#6B655A", // grafito suave
    ]

    /// Prefijo del id de la pill en el catálogo.
    public static let pillIdPrefix = "custom_"

    /// Id de la pill de este agente en `PillCatalog`.
    public var pillId: String { Self.pillIdPrefix + id }

    public static func isCustomPillId(_ id: String) -> Bool {
        id.hasPrefix(pillIdPrefix)
    }

    /// El id del agente detrás de una pill `custom_*` (nil si no lo es).
    public static func agentId(fromPillId pillId: String) -> String? {
        guard pillId.hasPrefix(pillIdPrefix) else { return nil }
        let agentId = String(pillId.dropFirst(pillIdPrefix.count))
        return agentId.isEmpty ? nil : agentId
    }

    /// Clave UserDefaults de la lista de agentes (JSON Codable).
    /// La lee el store (CRUD) y `PillCatalog` (fusión al catálogo):
    /// el mismo patrón que `AlwaysRule` (`com.jesly.island.alwaysRules`).
    public static let agentsKey = "com.jesly.island.customAgents"
    /// Clave UserDefaults de los historiales por agente (JSON:
    /// id del agente → mensajes guardados).
    public static let historiesKey = "com.jesly.island.customAgentHistories"
    /// Clave UserDefaults del agente activo en el chat nativo
    /// (id del agente, sin el prefijo `custom_`).
    public static let activeAgentKey = "com.jesly.island.activeCustomAgent"

    // MARK: - Jesly Code (Fase 8, agente integrado)

    /// Id del agente integrado Jesly Code (NO es un agente propio:
    /// no se crea ni se borra en Ajustes → Mis agentes). Su pill es
    /// `jesly_code` (estática en `PillCatalog`); el id del agente
    /// NO lleva el prefijo `custom_`.
    public static let jeslyCodeId = "jesly-code"
    /// Id de la pill de Jesly Code en el catálogo.
    public static let jeslyCodePillId = "jesly_code"

    /// El agente integrado Jesly Code: siempre funciona, siempre se
    /// muestra (su pill es estática) y su `trabajo` base es fijo —
    /// la carpeta activa se añade en `jeslyCodeSystemPrompt`.
    /// `createdAt` fijo: nunca se ordena con los propios.
    public static let jeslyCode = JeslyCustomAgent(
        id: jeslyCodeId,
        name: "Jesly Code",
        color: "#E8E0D0",
        trabajo: "Eres Jesly Code, el agente de código de JC. Trabajas SOLO en la carpeta enlazada que te indico: lees su código, propones el cambio y NUNCA escribes sin que JC lo apruebe en la tarjeta de permiso. Los cambios aprobados van directo al principal de esa carpeta y quedan sin commitear para que JC los revise con git diff. Nunca toques otra carpeta ni mezcles temas de otras carpetas.",
        mostrar: true,
        funciona: true,
        createdAt: Date(timeIntervalSince1970: 0)
    )

    /// System prompt de Jesly Code para la carpeta activa. Sin
    /// carpeta enlazada, el modelo explica cómo enlazar una en
    /// Ajustes → JESLY → Carpetas enlazadas y no propone cambios.
    public static func jeslyCodeSystemPrompt(folderName: String?, folderPath: String?) -> String {
        guard let folderName, let folderPath, !folderName.isEmpty, !folderPath.isEmpty else {
            return jeslyCode.trabajo + " No hay ninguna carpeta enlazada todavía. Explícale a JC cómo enlazar una: Ajustes → JESLY → Carpetas enlazadas → Examinar, elige la carpeta y toca Añadir. No propongas cambios hasta que haya una carpeta enlazada."
        }
        return jeslyCode.trabajo + " Carpeta activa: \(folderName) (\(folderPath)). Todo lo que leas y propongas es de esa carpeta."
    }
}
