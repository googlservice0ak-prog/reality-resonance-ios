import SwiftUI
import SwiftData

struct JournalView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \JournalEntry.date, order: .reverse) private var entries: [JournalEntry]
    @State private var showingComposer: Bool = false
    @State private var composingKind: JournalEntryKind = .intention

    var body: some View {
        NavigationStack {
            Group {
                if entries.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(entries) { entry in
                            EntryRow(entry: entry)
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                        }
                        .onDelete(perform: delete)
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Journal")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        ForEach(JournalEntryKind.allCases, id: \.self) { kind in
                            Button {
                                composingKind = kind
                                showingComposer = true
                            } label: {
                                Label(kind.label, systemImage: kind.symbol)
                            }
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 22))
                            .foregroundStyle(Theme.gold)
                    }
                }
            }
            .sheet(isPresented: $showingComposer) {
                ComposerSheet(kind: composingKind) { text in
                    let entry = JournalEntry(date: .now, kind: composingKind, bodyText: text)
                    modelContext.insert(entry)
                    try? modelContext.save()
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "book.closed")
                .font(.system(size: 60, weight: .ultraLight))
                .foregroundStyle(Theme.gold)
            Text("Aucune entrée.")
                .font(.system(size: 19, weight: .light, design: .serif))
                .foregroundStyle(Theme.starlight)
            Text("Tape sur + pour ajouter une intention,\nune synchronicité ou un insight.")
                .multilineTextAlignment(.center)
                .font(.system(size: 14, weight: .regular, design: .rounded))
                .foregroundStyle(Theme.dim)
            Spacer()
        }
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(entries[index])
        }
        try? modelContext.save()
    }
}

private struct EntryRow: View {
    let entry: JournalEntry

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: entry.kind.symbol)
                .foregroundStyle(Theme.gold)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.bodyText)
                    .font(.system(size: 16, weight: .regular, design: .serif))
                    .foregroundStyle(Theme.starlight)
                    .lineLimit(3)
                HStack(spacing: 6) {
                    Text(entry.kind.label.uppercased())
                        .font(.system(size: 10, weight: .medium, design: .rounded))
                        .foregroundStyle(Theme.gold)
                    Text("·").foregroundStyle(Theme.dim)
                    Text(entry.date.formatted(date: .abbreviated, time: .shortened))
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.dim)
                }
            }
            Spacer()
        }
        .padding(14)
        .liquidGlass(cornerRadius: 16)
    }
}

private struct ComposerSheet: View {
    let kind: JournalEntryKind
    let onSave: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var text: String = ""
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 14) {
                Text(prompt)
                    .font(Theme.sectionFont)
                    .foregroundStyle(Theme.dim)
                TextField("", text: $text, axis: .vertical)
                    .lineLimit(5...12)
                    .focused($focused)
                    .font(.system(size: 18, weight: .regular, design: .serif))
                    .foregroundStyle(Theme.starlight)
                Spacer()
            }
            .padding(24)
            .background(AmbientBackground().ignoresSafeArea())
            .navigationTitle(kind.label)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Annuler") { dismiss() }
                        .tint(Theme.dim)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Enregistrer") {
                        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !trimmed.isEmpty { onSave(trimmed) }
                        dismiss()
                    }
                    .tint(Theme.gold)
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear { focused = true }
        }
    }

    private var prompt: String {
        switch kind {
        case .intention: return "FORMULE TON INTENTION — PRÉSENT, JE, CONCRET"
        case .synchronicity: return "NOTE LA SYNCHRONICITÉ — CONTEXTE + RESSENTI"
        case .insight: return "PARTAGE TON INSIGHT"
        }
    }
}
