import SwiftUI
import SwiftData

// MARK: - Connection Editor Sheet
// Edit the relationship type, strength, and notes of a connection between parts.

struct ConnectionEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Bindable var connection: PartConnection
    let parts: [Part]

    var body: some View {
        NavigationStack {
            Form {
                // MARK: Parts Involved
                Section {
                    if let from = parts.first(where: { $0.id == connection.fromPartID }),
                       let to = parts.first(where: { $0.id == connection.toPartID }) {
                        HStack {
                            partBadge(from)
                            Image(systemName: "arrow.right")
                                .foregroundStyle(.secondary)
                            partBadge(to)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }

                // MARK: Relationship
                Section("Relationship") {
                    Picker("Type", selection: $connection.relationship) {
                        ForEach(RelationshipType.allCases, id: \.self) { type in
                            HStack {
                                Image(systemName: type.icon)
                                Text(type.rawValue)
                            }
                            .tag(type)
                        }
                    }

                    Text(connection.relationship.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                // MARK: Strength
                Section("Connection Strength") {
                    VStack(alignment: .leading) {
                        HStack {
                            Text("Strength")
                            Spacer()
                            Text(strengthLabel)
                                .foregroundStyle(connection.relationship.color)
                        }
                        Slider(value: $connection.strength, in: 0...1, step: 0.1)
                            .tint(connection.relationship.color)
                    }
                }

                // MARK: Notes
                Section("Notes") {
                    TextEditor(text: $connection.notes)
                        .frame(minHeight: 80)
                }

                // MARK: Delete
                Section {
                    Button("Delete Connection", role: .destructive) {
                        modelContext.delete(connection)
                        dismiss()
                    }
                }
            }
            .navigationTitle("Connection")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func partBadge(_ part: Part) -> some View {
        HStack(spacing: 4) {
            Text(part.emoji)
            Text(part.name)
                .font(.subheadline.bold())
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(part.displayColor.opacity(0.12), in: Capsule())
    }

    private var strengthLabel: String {
        switch connection.strength {
        case 0..<0.3: return "Faint"
        case 0.3..<0.6: return "Moderate"
        case 0.6..<0.9: return "Strong"
        default: return "Intense"
        }
    }
}
