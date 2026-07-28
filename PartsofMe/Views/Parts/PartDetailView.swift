import SwiftUI
import SwiftData

// MARK: - Part Detail View
// Full profile view of a single part with all its attributes, connections, and journal entries.

struct PartDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var part: Part
    @Query private var connections: [PartConnection]
    @Query(sort: \JournalEntry.createdAt, order: .reverse) private var journalEntries: [JournalEntry]
    let allParts: [Part]

    @State private var showEditor = false
    @State private var showJournalCompose = false

    var partConnections: [PartConnection] {
        connections.filter { $0.fromPartID == part.id || $0.toPartID == part.id }
    }

    var partJournals: [JournalEntry] {
        journalEntries.filter { $0.partID == part.id }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // MARK: Header
                profileHeader

                // MARK: Inner World Cards
                if !part.emotions.isEmpty || !part.triggers.isEmpty || !part.needs.isEmpty || !part.beliefs.isEmpty {
                    innerWorldSection
                }

                // MARK: Connections
                if !partConnections.isEmpty {
                    connectionsSection
                }

                // MARK: Notes
                if !part.notes.isEmpty {
                    notesSection
                }

                // MARK: Journal Entries
                journalSection
            }
            .padding()
        }
        .navigationTitle(part.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Edit") { showEditor = true }
            }
        }
        .sheet(isPresented: $showEditor) {
            PartEditorSheet(part: part)
        }
        .sheet(isPresented: $showJournalCompose) {
            JournalComposeSheet(partID: part.id)
        }
    }

    // MARK: - Profile Header

    private var profileHeader: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(part.displayColor.opacity(0.15))
                    .frame(width: 120, height: 120)
                    .overlay(
                        Circle().stroke(part.displayColor, lineWidth: 3)
                    )

                if let imageData = part.imageData, let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 110, height: 110)
                        .clipShape(Circle())
                } else {
                    Text(part.emoji)
                        .font(.system(size: 52))
                }

                // Percentage ring
                Circle()
                    .trim(from: 0, to: part.percentage / 100)
                    .stroke(part.displayColor, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .frame(width: 130, height: 130)
                    .rotationEffect(.degrees(-90))
            }

            Text(part.name)
                .font(.title.bold())

            HStack(spacing: 12) {
                Label(part.role.rawValue, systemImage: part.role.icon)
                    .font(.subheadline)
                    .foregroundStyle(part.displayColor)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(part.displayColor.opacity(0.12), in: Capsule())

                Text("\(Int(part.percentage))%")
                    .font(.title3.bold())
                    .foregroundStyle(part.displayColor)
            }

            if !part.age.isEmpty || !part.bodyLocation.isEmpty {
                HStack(spacing: 16) {
                    if !part.age.isEmpty {
                        Label(part.age, systemImage: "clock")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    if !part.bodyLocation.isEmpty {
                        Label(part.bodyLocation, systemImage: "figure.stand")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }

    // MARK: - Inner World Section

    private var innerWorldSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Inner World")
                .font(.headline)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                if !part.emotions.isEmpty {
                    infoCard(title: "Emotions", icon: "heart.fill", text: part.emotions, color: .pink)
                }
                if !part.triggers.isEmpty {
                    infoCard(title: "Triggers", icon: "bolt.fill", text: part.triggers, color: .orange)
                }
                if !part.needs.isEmpty {
                    infoCard(title: "Needs", icon: "hand.raised.fill", text: part.needs, color: .green)
                }
                if !part.beliefs.isEmpty {
                    infoCard(title: "Beliefs", icon: "thought.bubble.fill", text: part.beliefs, color: .purple)
                }
            }
        }
    }

    private func infoCard(title: String, icon: String, text: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: icon)
                .font(.caption.bold())
                .foregroundStyle(color)
            Text(text)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(color.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Connections Section

    private var connectionsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Connections")
                .font(.headline)

            ForEach(partConnections) { conn in
                let otherPartID = conn.fromPartID == part.id ? conn.toPartID : conn.fromPartID
                if let other = allParts.first(where: { $0.id == otherPartID }) {
                    HStack {
                        Text(other.emoji)
                        VStack(alignment: .leading) {
                            Text(other.name)
                                .font(.subheadline.bold())
                            HStack(spacing: 4) {
                                Image(systemName: conn.relationship.icon)
                                    .font(.caption2)
                                Text(conn.relationship.rawValue)
                                    .font(.caption)
                            }
                            .foregroundStyle(conn.relationship.color)
                        }
                        Spacer()
                        strengthDots(conn.strength)
                    }
                    .padding(10)
                    .background(.quaternary.opacity(0.3), in: RoundedRectangle(cornerRadius: 10))
                }
            }
        }
    }

    private func strengthDots(_ strength: Double) -> some View {
        HStack(spacing: 3) {
            ForEach(0..<5) { i in
                Circle()
                    .fill(Double(i) / 5.0 < strength ? Color.primary : Color.secondary.opacity(0.3))
                    .frame(width: 6, height: 6)
            }
        }
    }

    // MARK: - Notes Section

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Notes")
                .font(.headline)
            Text(part.notes)
                .font(.body)
                .foregroundStyle(.secondary)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.quaternary.opacity(0.3), in: RoundedRectangle(cornerRadius: 12))
        }
    }

    // MARK: - Journal Section

    private var journalSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Journal")
                    .font(.headline)
                Spacer()
                Button {
                    showJournalCompose = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                }
            }

            if partJournals.isEmpty {
                Text("No journal entries yet. Tap + to reflect on this part.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding()
            } else {
                ForEach(partJournals.prefix(3)) { entry in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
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
                    }
                    .padding(10)
                    .background(.quaternary.opacity(0.3), in: RoundedRectangle(cornerRadius: 10))
                }
            }
        }
    }
}
