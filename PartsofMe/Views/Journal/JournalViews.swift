import SwiftUI
import SwiftData

// MARK: - Journal Compose Sheet
// Quick compose view for writing a journal entry, optionally tied to a specific part.

struct JournalComposeSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query(sort: \Part.name) private var parts: [Part]

    let partID: UUID?

    @State private var title = ""
    @State private var content = ""
    @State private var mood = ""
    @State private var selectedPartID: UUID?

    init(partID: UUID? = nil) {
        self.partID = partID
        _selectedPartID = State(initialValue: partID)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Entry") {
                    TextField("Title (optional)", text: $title)
                    TextEditor(text: $content)
                        .frame(minHeight: 150)
                        .overlay(alignment: .topLeading) {
                            if content.isEmpty {
                                Text("What are you noticing right now? What does this part want to say?")
                                    .foregroundStyle(.tertiary)
                                    .padding(.top, 8)
                                    .allowsHitTesting(false)
                            }
                        }
                }

                Section("Mood") {
                    TextField("How are you feeling? (e.g. heavy, restless, calm)", text: $mood)
                }

                Section("Link to Part") {
                    Picker("Part", selection: $selectedPartID) {
                        Text("None (System-wide)").tag(UUID?.none)
                        ForEach(parts) { part in
                            HStack {
                                Text(part.emoji)
                                Text(part.name)
                            }
                            .tag(Optional(part.id))
                        }
                    }
                }

                // MARK: Prompts
                Section("Reflection Prompts") {
                    VStack(alignment: .leading, spacing: 8) {
                        promptButton("How is this part feeling right now?")
                        promptButton("What does this part need from me?")
                        promptButton("When did I first notice this part?")
                        promptButton("What is this part trying to protect me from?")
                        promptButton("If this part could speak freely, what would it say?")
                    }
                    .font(.caption)
                }
            }
            .navigationTitle("New Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let entry = JournalEntry(
                            title: title,
                            content: content,
                            partID: selectedPartID,
                            mood: mood
                        )
                        modelContext.insert(entry)
                        dismiss()
                    }
                    .disabled(content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private func promptButton(_ text: String) -> some View {
        Button {
            if !content.isEmpty { content += "\n\n" }
            content += text + "\n"
        } label: {
            HStack {
                Image(systemName: "text.bubble")
                    .foregroundStyle(.secondary)
                Text(text)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
            }
        }
    }
}

// MARK: - Journal List View
// Browse all journal entries across the system.

struct JournalListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \JournalEntry.createdAt, order: .reverse) private var entries: [JournalEntry]
    @Query(sort: \Part.name) private var parts: [Part]

    @State private var showCompose = false
    @State private var filterPartID: UUID?

    private var filteredEntries: [JournalEntry] {
        if let id = filterPartID {
            return entries.filter { $0.partID == id }
        }
        return entries
    }

    var body: some View {
        NavigationStack {
            Group {
                if entries.isEmpty {
                    ContentUnavailableView(
                        "No Journal Entries",
                        systemImage: "book.closed",
                        description: Text("Journaling helps you listen to your parts. Tap + to begin.")
                    )
                } else {
                    List {
                        // Part filter
                        if !parts.isEmpty {
                            Section {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        filterChip("All", id: nil)
                                        ForEach(parts) { part in
                                            filterChip("\(part.emoji) \(part.name)", id: part.id)
                                        }
                                    }
                                }
                                .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
                            }
                        }

                        ForEach(filteredEntries) { entry in
                            NavigationLink {
                                JournalEntryDetailView(entry: entry, parts: parts)
                            } label: {
                                journalRow(entry)
                            }
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                modelContext.delete(filteredEntries[index])
                            }
                        }
                    }
                }
            }
            .navigationTitle("Journal")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showCompose = true } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showCompose) {
                JournalComposeSheet()
            }
        }
    }

    private func journalRow(_ entry: JournalEntry) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                if let partID = entry.partID, let part = parts.first(where: { $0.id == partID }) {
                    Text(part.emoji)
                }
                Text(entry.title.isEmpty ? "Untitled" : entry.title)
                    .font(.subheadline.bold())
                Spacer()
                Text(entry.createdAt, style: .date)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            Text(entry.content)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
            if !entry.mood.isEmpty {
                Text(entry.mood)
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(.secondary.opacity(0.1), in: Capsule())
            }
        }
    }

    private func filterChip(_ label: String, id: UUID?) -> some View {
        Button {
            withAnimation { filterPartID = id }
        } label: {
            Text(label)
                .font(.caption.bold())
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(filterPartID == id ? Color.accentColor.opacity(0.15) : Color.secondary.opacity(0.08), in: Capsule())
                .foregroundStyle(filterPartID == id ? .primary : .secondary)
        }
    }
}

// MARK: - Journal Entry Detail

struct JournalEntryDetailView: View {
    @Bindable var entry: JournalEntry
    let parts: [Part]

    var linkedPart: Part? {
        parts.first { $0.id == entry.partID }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let part = linkedPart {
                    HStack {
                        Text(part.emoji)
                            .font(.title2)
                        Text(part.name)
                            .font(.subheadline.bold())
                            .foregroundStyle(part.displayColor)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(part.displayColor.opacity(0.1), in: Capsule())
                }

                if !entry.mood.isEmpty {
                    Label(entry.mood, systemImage: "cloud.sun")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Text(entry.createdAt, style: .date)
                    .font(.caption)
                    .foregroundStyle(.tertiary)

                Divider()

                Text(entry.content)
                    .font(.body)
                    .textSelection(.enabled)
            }
            .padding()
        }
        .navigationTitle(entry.title.isEmpty ? "Untitled" : entry.title)
    }
}
