import SwiftUI

/// Lista de agentes propios en Ajustes → JESLY → Mis agentes
/// (Fase 7, sesión 10). Todo aquí, nada en la isla directamente:
/// crear, editar y borrar; por agente, dos toggles: "Mostrar" (la
/// pill aparece en la isla / Active pills) y "Funciona" (apagada =
/// la pill se ve pausada y al tocarla explica que está apagada).
/// Cada agente guarda su propio historial: al borrarlo se borra
/// también su historial guardado (el aviso lo dice).
struct JeslyCustomAgentsView: View {
    @ObservedObject var store: JeslyCustomAgentsStore
    @State private var creating = false
    @State private var editing: JeslyCustomAgent? = nil
    @State private var pendingDelete: JeslyCustomAgent? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Cada agente es una pill propia para un trabajo: guarda su propio historial y responde como JESLY con sus instrucciones. Se abre desde su pill.")
                .font(.system(size: 11))
                .foregroundColor(.secondary)
            if store.agents.isEmpty {
                Text("Sin agentes: crea el primero para un trabajo que repitas.")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            } else {
                ForEach(store.agents) { agent in
                    agentRow(agent)
                    if agent != store.agents.last { Divider() }
                }
            }
            Button("Crear agente") { creating = true }
                .buttonStyle(.bordered)
        }
        .padding(6)
        .sheet(isPresented: $creating) {
            JeslyCustomAgentEditorView(agent: nil) { draft in
                store.add(draft)
            }
        }
        .sheet(item: $editing) { agent in
            JeslyCustomAgentEditorView(agent: agent) { draft in
                store.update(draft)
            }
        }
        .alert(
            "Borrar agente",
            isPresented: Binding(
                get: { pendingDelete != nil },
                set: { open in if !open { pendingDelete = nil } }
            )
        ) {
            Button("Borrar", role: .destructive) {
                if let agent = pendingDelete { store.remove(agent) }
                pendingDelete = nil
            }
            Button("Cancelar", role: .cancel) { pendingDelete = nil }
        } message: {
            Text("Se borra la pill y su historial guardado. No se puede deshacer.")
        }
    }

    private func agentRow(_ agent: JeslyCustomAgent) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Circle()
                    .fill(Color(hex: agent.color))
                    .frame(width: 10, height: 10)
                Text(agent.name)
                    .font(.system(size: 12, weight: .semibold))
                Spacer()
                Button("Editar") { editing = agent }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                Button("Borrar", role: .destructive) { pendingDelete = agent }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
            }
            if !agent.trabajo.isEmpty {
                Text(agent.trabajo)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            HStack(spacing: 16) {
                Toggle("Mostrar", isOn: Binding(
                    get: { agent.mostrar },
                    set: { newValue in
                        var draft = agent
                        draft.mostrar = newValue
                        store.update(draft)
                    }
                ))
                Toggle("Funciona", isOn: Binding(
                    get: { agent.funciona },
                    set: { newValue in
                        var draft = agent
                        draft.funciona = newValue
                        store.update(draft)
                    }
                ))
            }
            .font(.system(size: 11))
            .controlSize(.small)
        }
    }
}

/// Editor de un agente propio (crear o editar): nombre, color de la
/// paleta fija de 6 hueso/neutros, trabajo (instrucciones) y los dos
/// toggles. El nombre es obligatorio para guardar.
struct JeslyCustomAgentEditorView: View {
    let agent: JeslyCustomAgent?
    let onSave: (JeslyCustomAgent) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @State private var color: String
    @State private var trabajo: String
    @State private var mostrar: Bool
    @State private var funciona: Bool

    init(agent: JeslyCustomAgent?, onSave: @escaping (JeslyCustomAgent) -> Void) {
        self.agent = agent
        self.onSave = onSave
        _name = State(initialValue: agent?.name ?? "")
        _color = State(initialValue: agent?.color ?? JeslyCustomAgent.palette[0])
        _trabajo = State(initialValue: agent?.trabajo ?? "")
        _mostrar = State(initialValue: agent?.mostrar ?? true)
        _funciona = State(initialValue: agent?.funciona ?? true)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(agent == nil ? "Crear agente" : "Editar agente")
                .font(.system(size: 14, weight: .semibold))
            TextField("Nombre (p. ej. Ventas)", text: $name)
                .textFieldStyle(.roundedBorder)
            Text("Color")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.secondary)
            HStack(spacing: 10) {
                ForEach(JeslyCustomAgent.palette, id: \.self) { hex in
                    Button {
                        color = hex
                    } label: {
                        Circle()
                            .fill(Color(hex: hex))
                            .frame(width: 22, height: 22)
                            .overlay(Circle().stroke(color == hex ? Color.primary : Color.clear, lineWidth: 2))
                    }
                    .buttonStyle(.plain)
                    .help(hex)
                }
            }
            Text("Trabajo: qué hace este agente (sus instrucciones).")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.secondary)
            TextEditor(text: $trabajo)
                .frame(minHeight: 90)
                .font(.system(size: 12))
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.secondary.opacity(0.3)))
            Toggle("Mostrar (la pill aparece en la isla)", isOn: $mostrar)
            Toggle("Funciona (apagada = la pill se ve pausada)", isOn: $funciona)
            HStack {
                Spacer()
                Button("Cancelar") { dismiss() }
                    .buttonStyle(.bordered)
                Button("Guardar") {
                    let draft = JeslyCustomAgent(
                        id: agent?.id ?? UUID().uuidString,
                        name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                        color: color,
                        trabajo: trabajo.trimmingCharacters(in: .whitespacesAndNewlines),
                        mostrar: mostrar,
                        funciona: funciona,
                        createdAt: agent?.createdAt ?? Date()
                    )
                    onSave(draft)
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding(16)
        .frame(width: 380)
    }
}
