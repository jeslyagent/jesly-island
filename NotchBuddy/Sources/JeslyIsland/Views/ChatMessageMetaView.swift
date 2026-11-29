import SwiftUI

/// Meta de una respuesta de JESLY, compartida entre el chat nativo
/// (`ChatBubble`, `IslandViewContent.swift`) y el chat separado
/// (retirado en la sesión 6) — Fase 7, sesión 4.
///
/// Sub-línea "proveedor · modelo", insignia "Vio:" y bloque de
/// investigación con las fuentes como enlaces. Solo renderiza lo
/// que el mensaje trae (todo opcional): los demás proveedores dejan
/// los campos en nil y la vista queda vacía — el llamador la
/// incluye solo cuando `hasJeslyMeta` es true. Pinta igual que la
/// vista separada (11 pt gris #8E939C, enlaces #8AB4F8); el bloque
/// de investigación es el porte verbatim de la vista separada
/// (Fase 5, sesión 2): cabecera "Investigación · fuente · resumen
/// · día", fuentes con su fecha y si se verificaron, y las páginas
/// que no se pudieron leer.
struct ChatMessageMetaView: View {
    var provider: String?
    var model: String?
    var visionBadge: String?
    var research: JeslyResearchResult?

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            // Modelo REAL de la respuesta, solo si la API lo devolvió.
            if let model, !model.isEmpty {
                let provider = provider ?? ""
                Text(provider.isEmpty ? model : "\(provider) · \(model)")
                    .font(.system(size: 11))
                    .foregroundStyle(Color(hex: "#8E939C"))
            }
            // Insignia de visión, solo cuando la respuesta trae
            // `vision` (ojos).
            if let badge = visionBadge, !badge.isEmpty {
                Text(badge)
                    .font(.system(size: 11))
                    .foregroundStyle(Color(hex: "#8E939C"))
            }
            // Fuentes de la investigación profunda: la respuesta ya
            // trae el informe en formato fijo; aquí las fuentes son
            // enlaces que se pueden abrir, con su fecha y si se
            // verificó o no.
            if let research {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Investigación · \(research.fuente) · \(research.sourcesSummary) · \(research.consultationDay)")
                        .font(.system(size: 11))
                        .foregroundStyle(Color(hex: "#8E939C"))
                    ForEach(Array(research.fuentes.enumerated()), id: \.offset) { _, source in
                        if let url = URL(string: source.url) {
                            Link(destination: url) {
                                HStack(spacing: 4) {
                                    Image(systemName: source.verificada ? "checkmark.circle" : "exclamationmark.circle")
                                        .font(.system(size: 10))
                                    Text("\(source.titulo) — \(source.fecha)")
                                        .font(.system(size: 11))
                                }
                                .foregroundStyle(Color(hex: "#8AB4F8"))
                            }
                        }
                    }
                    if !research.paginasFallidas.isEmpty {
                        Text("\(research.paginasFallidas.count) página\(research.paginasFallidas.count == 1 ? "" : "s") no se \(research.paginasFallidas.count == 1 ? "pudo leer" : "pudieron leer") y \(research.paginasFallidas.count == 1 ? "quedó" : "quedaron") sin verificar.")
                            .font(.system(size: 11))
                            .foregroundStyle(Color(hex: "#8E939C"))
                    }
                }
            }
        }
    }
}
