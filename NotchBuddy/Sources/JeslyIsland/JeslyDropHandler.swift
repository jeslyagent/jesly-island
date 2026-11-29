import Foundation
import UniformTypeIdentifiers

// MARK: - Drop de archivos con JESLY en el chat nativo (Fase 7, sesión 3)
//
// Camino elegido: Plan B (§27, hallazgo de §26). El Plan A (`.onDrop`
// en PromptView) NO puede funcionar: `FileDropNSView` cubre toda la
// ventana y su `onDragEntered` (IslandWindowController) publica
// `.hookExpand` con `.upload`, así que el chat se desmonta ANTES de
// soltar y el `.onDrop` de la vista nunca dispara. Por eso el drop
// se resuelve aquí, en el nivel AppKit: la guarda de `onDragEntered`
// no cambia a `.upload` cuando la vista es `.prompt` con proveedor
// JESLY, y la rama de `onFilesDropped` llama a este handler en vez
// de a `FileDropHandler.handle` (que haría del archivo contexto del
// prompt nativo). Con otro proveedor, nada de esto se toca: el drop
// sigue el camino actual.
//
// Los límites son los mismos del servidor que en la vista
// separada, validados ANTES de añadir (nada se envía sin
// pasarlos): imagen 10 MB, video 50 MB, máx. 4 adjuntos,
// 1 video por mensaje. Los archivos que no son imagen ni video
// se ignoran con aviso. El `mediaType` se fija como en la vista
// separada ("image/png" / "video/mp4"): el servidor lo tolera
// igual que en el chat separado. La lectura es síncrona en el actor principal (máx.
// 50 MB desde disco local, un tirón breve en una acción del
// usuario) para mantener el orden de los límites; sin animación
// de subida, sin sonido y sin cambiar de vista: el chat se queda.

enum JeslyDropHandler {
    static let maxAttachments = 4
    static let maxImageBytes = 10 * 1024 * 1024
    static let maxVideoBytes = 50 * 1024 * 1024

    @MainActor
    static func handle(urls: [URL], state: AppState) {
        state.fileDragOver = false
        for url in urls {
            if state.jeslyPendingAttachments.count >= maxAttachments {
                state.jeslyDropNotice = "Máximo 4 archivos por mensaje."
                break
            }
            guard let kind = kind(of: url) else {
                state.jeslyDropNotice = "Solo imágenes y videos."
                continue
            }
            guard let data = try? Data(contentsOf: url) else { continue }
            let maxBytes = kind == "video" ? maxVideoBytes : maxImageBytes
            if data.count > maxBytes {
                state.jeslyDropNotice = "Ese \(kind == "video" ? "video" : "imagen") pasa el límite (\(kind == "video" ? "50 MB" : "10 MB"))."
                continue
            }
            if kind == "video", state.jeslyPendingAttachments.contains(where: { $0.kind == "video" }) {
                state.jeslyDropNotice = "Solo un video por mensaje."
                continue
            }
            state.jeslyPendingAttachments.append(JeslyDroppedFile(
                name: url.lastPathComponent,
                kind: kind,
                mediaType: kind == "video" ? "video/mp4" : "image/png",
                data: data
            ))
            state.jeslyDropNotice = nil
        }
    }

    /// "image" si el archivo es imagen, "video" si es video, nil si no es ninguno.
    private static func kind(of url: URL) -> String? {
        guard let type = UTType(filenameExtension: url.pathExtension) else { return nil }
        if type.conforms(to: .movie) { return "video" }
        if type.conforms(to: .image) { return "image" }
        return nil
    }
}

/// Archivo soltado en el chat, listo para enviar como adjunto.
/// Vivía en `JeslyChatView.swift`; se mueve aquí en la sesión 6
/// porque la vista separada se retira y `AppState` + este handler
/// siguen usando el tipo.
struct JeslyDroppedFile: Identifiable, Equatable {
    var id = UUID()
    var name: String
    var kind: String  // "image" | "video"
    var mediaType: String
    var data: Data
}
