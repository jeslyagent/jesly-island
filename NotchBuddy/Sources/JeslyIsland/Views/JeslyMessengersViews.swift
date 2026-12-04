import SwiftUI

// MARK: - Isla: pestaña Mensajeros (sesión 24)

/// Lista de mensajeros + chat de run del abierto. El CRUD vive en
/// Ajustes → JESLY → Mensajeros (mismo patrón que Mis agentes):
/// aquí solo se elige un mensajero y se le escribe el pedido.
/// El run va por `JeslyMessengersStore.run`: JESLY traduce el pedido
/// a una acción JSON y la isla hace `POST {apiBase}` con Bearer.
struct JeslyMessengersView: View {
    @ObservedObject private var store = JeslyMessengersStore.shared
    @State private var input = ""

    private var visible: [JeslyMessenger] {
        store.messengers.filter { $0.mostrar }
    }

    var body: some View {
        if let messenger = store.selectedMessenger {
            runChat(messenger)
        } else {
            messengerList
        }
    }

    private var messengerList: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Mensajeros: encargos dentro de una web por su API. Cada uno guarda su historial de runs.")
                .font(.system(size: 11))
                .foregroundColor(.secondary)
            if visible.isEmpty {
                Text("Sin mensajeros: créalos en Ajustes → JESLY → Mensajeros.")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            } else {
                ForEach(visible) { messenger in
                    Button { store.select(id: messenger.id) } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "paperplane.fill")
                                .font(.system(size: 12))
                                .foregroundColor(Color(hex: "#E8E0D0"))
                            VStack(alignment: .leading, spacing: 1) {
                                Text(messenger.name)
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(Color(hex: "#F5F6F8"))
                                Text(messenger.siteName)
                                    .font(.system(size: 11))
                                    .foregroundColor(Color(hex: "#8E939C"))
                            }
                            Spacer()
                            badges(messenger)
                        }
                        .padding(.vertical, 4)
                    }
                    .buttonStyle(.plain)
                    if messenger != visible.last { Divider() }
                }
            }
            Spacer()
            Text("Crear y editar en Ajustes → JESLY → Mensajeros.")
                .font(.system(size: 11))
                .foregroundColor(.secondary)
        }
        .padding(8)
    }

    private func badges(_ messenger: JeslyMessenger) -> some View {
        HStack(spacing: 6) {
            if !messenger.funciona {
                Text("Pausado")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(Color(hex: "#F5A524"))
            } else if !store.hasApi(messenger) {
                Text("Sin API")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(Color(hex: "#8E939C"))
            } else if !store.hasKey(messenger) {
                Text("Sin clave")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(Color(hex: "#F5A524"))
            }
        }
    }

    private func runChat(_ messenger: JeslyMessenger) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Button { store.select(id: nil) } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color(hex: "#8E939C"))
                }
                .buttonStyle(.plain)
                Text(messenger.name)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Color(hex: "#F5F6F8"))
                Text(messenger.siteName)
                    .font(.system(size: 11))
                    .foregroundColor(Color(hex: "#8E939C"))
                Spacer()
                if !messenger.funciona {
                    Text("Pausado")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(Color(hex: "#F5A524"))
                }
            }
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 6) {
                        if store.activeHistory.isEmpty {
                            Text("Escríbele el pedido en palabras (p. ej. «registra una venta de 2 perfumes a María por RD$3,500 en efectivo»). Si falta un dato, te pregunta antes de ejecutar.")
                                .font(.system(size: 11))
                                .foregroundColor(.secondary)
                        }
                        ForEach(store.activeHistory) { message in
                            runRow(message)
                                .id(message.id)
                        }
                        if store.runningIds.contains(messenger.id) {
                            HStack(spacing: 6) {
                                ProgressView().controlSize(.small)
                                Text("Ejecutando…")
                                    .font(.system(size: 11))
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .onChange(of: store.activeHistory.count) { _, _ in
                    if let last = store.activeHistory.last {
                        withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                    }
                }
            }
            HStack(spacing: 6) {
                TextField("Pedido para \(messenger.name)…", text: $input)
                    .textFieldStyle(.roundedBorder)
                    .font(.system(size: 12))
                    .disabled(!messenger.funciona || store.runningIds.contains(messenger.id))
                    .onSubmit { send(messenger) }
                Button("Enviar") { send(messenger) }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                    .disabled(!messenger.funciona || store.runningIds.contains(messenger.id) || input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding(8)
    }

    private func runRow(_ message: ChatMessage) -> some View {
        HStack {
            if message.role == .user { Spacer(minLength: 24) }
            Text(message.content)
                .font(.system(size: 12))
                .foregroundColor(Color(hex: "#F5F6F8"))
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(message.role == .user ? Color(hex: "#2A2D33") : Color(hex: "#1D1F23"))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            if message.role != .user { Spacer(minLength: 24) }
        }
    }

    private func send(_ messenger: JeslyMessenger) {
        let pedido = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !pedido.isEmpty, messenger.funciona, !store.runningIds.contains(messenger.id) else { return }
        input = ""
        Task { await store.run(messenger: messenger, pedido: pedido) }
    }
}

// MARK: - Ajustes: lista de mensajeros (sesión 24)

/// Lista de mensajeros en Ajustes → JESLY → Mensajeros (mismo
/// patrón que Mis agentes): crear, editar y borrar; por mensajero,
/// dos toggles ("Mostrar" y "Funciona") y el estado de su API
/// (Sin API / Sin clave). La clave API nunca se muestra: solo
/// "Clave guardada" o "Sin clave".
struct JeslyMessengersSettingsView: View {
    @ObservedObject var store: JeslyMessengersStore
    @State private var creating = false
    @State private var editing: JeslyMessenger? = nil
    @State private var pendingDelete: JeslyMessenger? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Cada mensajero ejecuta encargos dentro de una web por su API: la web decide qué puede hacer cada clave. La clave va en el llavero, nunca se muestra.")
                .font(.system(size: 11))
                .foregroundColor(.secondary)
            if store.messengers.isEmpty {
                Text("Sin mensajeros: crea el primero para un encargo que repitas.")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            } else {
                ForEach(store.messengers) { messenger in
                    messengerRow(messenger)
                    if messenger != store.messengers.last { Divider() }
                }
            }
            Button("Crear mensajero") { creating = true }
                .buttonStyle(.bordered)
        }
        .padding(6)
        .sheet(isPresented: $creating) {
            JeslyMessengerEditorView(messenger: nil) { draft in
                store.add(draft)
            }
        }
        .sheet(item: $editing) { messenger in
            JeslyMessengerEditorView(messenger: messenger) { draft in
                store.update(draft)
            }
        }
        .alert(
            "Borrar mensajero",
            isPresented: Binding(
                get: { pendingDelete != nil },
                set: { open in if !open { pendingDelete = nil } }
            )
        ) {
            Button("Borrar", role: .destructive) {
                if let messenger = pendingDelete { store.remove(messenger) }
                pendingDelete = nil
            }
            Button("Cancelar", role: .cancel) { pendingDelete = nil }
        } message: {
            Text("Se borra el mensajero, su historial de runs y su clave API guardada. No se puede deshacer.")
        }
    }

    private func messengerRow(_ messenger: JeslyMessenger) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: "paperplane.fill")
                    .font(.system(size: 11))
                    .foregroundColor(Color(hex: "#E8E0D0"))
                Text(messenger.name)
                    .font(.system(size: 12, weight: .semibold))
                Text(messenger.siteName)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                Spacer()
                Button("Editar") { editing = messenger }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                Button("Borrar", role: .destructive) { pendingDelete = messenger }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
            }
            if !messenger.apiBase.isEmpty {
                Text(messenger.apiBase)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            HStack(spacing: 12) {
                Toggle("Mostrar", isOn: Binding(
                    get: { messenger.mostrar },
                    set: { newValue in
                        var draft = messenger
                        draft.mostrar = newValue
                        store.update(draft)
                    }
                ))
                Toggle("Funciona", isOn: Binding(
                    get: { messenger.funciona },
                    set: { newValue in
                        var draft = messenger
                        draft.funciona = newValue
                        store.update(draft)
                    }
                ))
                if !messenger.funciona {
                    Text("Pausado").font(.system(size: 11)).foregroundColor(Color(hex: "#F5A524"))
                } else if !store.hasApi(messenger) {
                    Text("Sin API").font(.system(size: 11)).foregroundColor(.secondary)
                } else if store.hasKey(messenger) {
                    Text("Clave guardada").font(.system(size: 11)).foregroundColor(.green)
                } else {
                    Text("Sin clave").font(.system(size: 11)).foregroundColor(Color(hex: "#F5A524"))
                }
            }
            .font(.system(size: 11))
            .controlSize(.small)
        }
    }
}

/// Editor de un mensajero (crear o editar): nombre, web, apiBase,
/// encargo, esquema de acciones, clave API y los dos toggles. El
/// nombre es obligatorio para guardar. La clave se escribe en un
/// campo seguro que empieza vacío: dejarlo vacío no cambia la clave
/// guardada; "Borrar clave" la quita del llavero. La clave nunca se
/// muestra.
struct JeslyMessengerEditorView: View {
    let messenger: JeslyMessenger?
    let onSave: (JeslyMessenger) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @State private var siteName: String
    @State private var apiBase: String
    @State private var encargo: String
    @State private var esquema: String
    @State private var keyText: String = ""
    @State private var hasKey: Bool
    @State private var mostrar: Bool
    @State private var funciona: Bool
    private let draftId: String

    init(messenger: JeslyMessenger?, onSave: @escaping (JeslyMessenger) -> Void) {
        self.messenger = messenger
        self.onSave = onSave
        _name = State(initialValue: messenger?.name ?? "")
        _siteName = State(initialValue: messenger?.siteName ?? "")
        _apiBase = State(initialValue: messenger?.apiBase ?? "")
        _encargo = State(initialValue: messenger?.encargo ?? "")
        _esquema = State(initialValue: messenger?.esquema ?? "")
        _hasKey = State(initialValue: messenger.map { ApiKeyStore.messengerKey(id: $0.id) != nil } ?? false)
        _mostrar = State(initialValue: messenger?.mostrar ?? true)
        _funciona = State(initialValue: messenger?.funciona ?? true)
        draftId = messenger?.id ?? UUID().uuidString
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(messenger == nil ? "Crear mensajero" : "Editar mensajero")
                .font(.system(size: 14, weight: .semibold))
            TextField("Nombre (p. ej. Ventas Smells)", text: $name)
                .textFieldStyle(.roundedBorder)
            TextField("Web (p. ej. Infinite Smells)", text: $siteName)
                .textFieldStyle(.roundedBorder)
            TextField("API (URL completa del endpoint, p. ej. https://…/api/mensajeros)", text: $apiBase)
                .textFieldStyle(.roundedBorder)
            Text("Encargo: qué encargos acepta y qué debe preguntar antes de ejecutar.")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.secondary)
            TextEditor(text: $encargo)
                .frame(minHeight: 70)
                .font(.system(size: 12))
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.secondary.opacity(0.3)))
            Text("Esquema de acciones: cada acción con sus campos y su alcance (lo usa JESLY para traducir el pedido a JSON).")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.secondary)
            TextEditor(text: $esquema)
                .frame(minHeight: 70)
                .font(.system(size: 12))
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.secondary.opacity(0.3)))
            Text("Clave API (va al llavero, nunca se muestra)")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.secondary)
            SecureField("Pegar clave nueva (vacío = no cambiarla)", text: $keyText)
                .textFieldStyle(.roundedBorder)
            HStack(spacing: 8) {
                Text(hasKey ? "Clave guardada" : "Sin clave")
                    .font(.system(size: 11))
                    .foregroundColor(hasKey ? .green : .secondary)
                if hasKey {
                    Button("Borrar clave") {
                        ApiKeyStore.deleteMessengerKey(id: draftId)
                        hasKey = false
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
                Spacer()
            }
            Toggle("Mostrar (aparece en la pestaña Mensajeros)", isOn: $mostrar)
            Toggle("Funciona (en pausa = no ejecuta)", isOn: $funciona)
            HStack {
                Spacer()
                Button("Cancelar") { dismiss() }
                    .buttonStyle(.bordered)
                Button("Guardar") {
                    let draft = JeslyMessenger(
                        id: draftId,
                        name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                        siteName: siteName.trimmingCharacters(in: .whitespacesAndNewlines),
                        apiBase: apiBase.trimmingCharacters(in: .whitespacesAndNewlines),
                        encargo: encargo.trimmingCharacters(in: .whitespacesAndNewlines),
                        esquema: esquema.trimmingCharacters(in: .whitespacesAndNewlines),
                        mostrar: mostrar,
                        funciona: funciona,
                        createdAt: messenger?.createdAt ?? Date()
                    )
                    if !keyText.isEmpty {
                        _ = ApiKeyStore.saveMessengerKey(keyText, id: draftId)
                    }
                    onSave(draft)
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding(16)
        .frame(width: 420)
    }
}
