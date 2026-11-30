import AppKit
import SwiftUI

/// Lista de carpetas enlazadas de Jesly Code (Fase 8, Ajustes → JESLY).
///
/// Añadir: ruta (campo de texto o Examinar con NSOpenPanel, solo
/// carpetas) + nombre (por defecto, el último componente de la
/// ruta). Borrar: por fila; si era la activa, se pasa a la primera
/// que queda (o a ninguna). El servidor valida que la carpeta esté
/// en JESLY_ALLOWED_DIRS: fuera de la lista, el execute-direct da
/// 400 y la isla muestra ese error tal cual — aquí no se valida
/// nada en local, porque la isla no conoce esa lista.
struct JeslyCodeFoldersView: View {
    @ObservedObject var store: JeslyCodeFoldersStore
    @State private var newPath: String = ""
    @State private var newName: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if store.folders.isEmpty {
                Text("Sin carpetas enlazadas. Enlaza una para que Jesly Code pueda leer su código y proponer cambios.")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
            ForEach(store.folders) { folder in
                HStack(spacing: 8) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(folder.name)
                            .font(.system(size: 12, weight: .medium))
                        Text(folder.path)
                            .font(.system(size: 10.5))
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                    Spacer()
                    Button("Borrar") { store.remove(folder) }
                        .font(.system(size: 11))
                        .foregroundColor(.red)
                        .buttonStyle(.plain)
                }
                if folder != store.folders.last { Divider() }
            }
            Divider()
            TextField("Ruta de la carpeta", text: $newPath)
                .textFieldStyle(.roundedBorder)
                .font(.system(size: 11))
            HStack(spacing: 8) {
                TextField("Nombre (opcional)", text: $newName)
                    .textFieldStyle(.roundedBorder)
                    .font(.system(size: 11))
                Button("Examinar…") { browse() }
                    .font(.system(size: 11))
                Button("Añadir") { add() }
                    .font(.system(size: 11, weight: .medium))
                    .disabled(newPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            Text("Solo carpetas dentro de JESLY_ALLOWED_DIRS: fuera de la lista, el servidor rechaza el cambio con 400.")
                .font(.system(size: 11))
                .foregroundColor(.secondary)
        }
    }

    private func add() {
        let path = newPath.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !path.isEmpty else { return }
        let name = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        let resolvedName = name.isEmpty ? URL(fileURLWithPath: path).lastPathComponent : name
        guard !resolvedName.isEmpty else { return }
        store.add(JeslyCodeFolder(name: resolvedName, path: path))
        newPath = ""
        newName = ""
    }

    private func browse() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.prompt = "Enlazar"
        panel.begin { response in
            guard response == .OK, let url = panel.url else { return }
            newPath = url.path
            if newName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                newName = url.lastPathComponent
            }
        }
    }
}
