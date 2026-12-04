import Foundation

/// Cliente mínimo para la API de mensajeros de una web (sesión 24).
///
/// Contrato v1 (ver README-FASE2 §55): `POST {apiBase}` con
/// `Authorization: Bearer <clave>` y cuerpo
/// `{"accion": "<nombre>", "parametros": {...}}`. Respuesta 200
/// `{"ok": true, "recibo": ...}` o `{"ok": false, "error": "..."}`.
///
/// La API es la autoridad del alcance: la isla no valida permisos
/// ni el nombre de la acción — si la clave no puede hacer algo, la
/// API responde `ok: false` y la isla muestra ese error tal cual.
/// La clave nunca se registra en logs.
enum JeslyMessengerClient {
    enum MessengerError: LocalizedError {
        case badURL(String)
        case httpStatus(Int, String)
        case apiError(String)
        case nonJSON

        var errorDescription: String? {
            switch self {
            case .badURL(let url): return "URL de API inválida: \(url)"
            case .httpStatus(let code, let body): return "HTTP \(code)" + (body.isEmpty ? "" : ": \(body)")
            case .apiError(let message): return message
            case .nonJSON: return "la API no devolvió JSON"
            }
        }
    }

    /// Llama a la API de mensajeros de la web. Recibe el cuerpo JSON
    /// ya serializado (`Data`, Sendable): el diccionario
    /// `[String: Any]` de la acción no puede cruzar el `await`
    /// (Swift 6, fix de build 2026-12-04). Devuelve el `recibo`
    /// tal cual (`ok: true`); con `ok: false` o HTTP no-2xx lanza.
    static func post(apiBase: String, key: String, body: Data) async throws -> Any {
        guard let url = URL(string: apiBase) else {
            throw MessengerError.badURL(apiBase)
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 60
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        request.httpBody = body
        let (data, response) = try await URLSession.shared.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            if (200..<300).contains(status) { throw MessengerError.nonJSON }
            throw MessengerError.httpStatus(status, String(data: data, encoding: .utf8) ?? "")
        }
        guard (200..<300).contains(status) else {
            throw MessengerError.httpStatus(status, (json["error"] as? String) ?? "")
        }
        if json["ok"] as? Bool == true {
            return json["recibo"] ?? true
        }
        throw MessengerError.apiError((json["error"] as? String) ?? "la API respondió ok: false sin mensaje")
    }
}
