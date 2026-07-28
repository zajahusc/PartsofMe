import SwiftData
import Foundation

// MARK: - Journal Entry
// Journaling is a core practice in parts work — it helps externalize
// inner dialogue, track blending/unblending, and observe patterns.

@Model
final class JournalEntry {
    var id: UUID
    var title: String
    var content: String
    var partID: UUID?       // Optional — can be about a specific part or the system overall
    var mood: String        // Freeform mood label
    var createdAt: Date

    init(
        title: String = "",
        content: String = "",
        partID: UUID? = nil,
        mood: String = ""
    ) {
        self.id = UUID()
        self.title = title
        self.content = content
        self.partID = partID
        self.mood = mood
        self.createdAt = Date()
    }
}

// MARK: - Check-In Snapshot
// Records a point-in-time snapshot of all part percentages.
// Enables tracking how the internal system shifts over days/weeks.

@Model
final class CheckInSnapshot {
    var id: UUID
    var date: Date
    var partPercentages: String // JSON-encoded [UUID: Double] mapping
    var notes: String

    init(partPercentages: [UUID: Double] = [:], notes: String = "") {
        self.id = UUID()
        self.date = Date()
        self.notes = notes
        // Encode the dictionary as JSON string for SwiftData storage
        let stringKeyed = Dictionary(uniqueKeysWithValues: partPercentages.map { ($0.key.uuidString, $0.value) })
        self.partPercentages = (try? JSONEncoder().encode(stringKeyed))
            .flatMap { String(data: $0, encoding: .utf8) } ?? "{}"
    }

    func decodedPercentages() -> [UUID: Double] {
        guard let data = partPercentages.data(using: .utf8),
              let dict = try? JSONDecoder().decode([String: Double].self, from: data) else {
            return [:]
        }
        return Dictionary(uniqueKeysWithValues: dict.compactMap { key, value in
            UUID(uuidString: key).map { ($0, value) }
        })
    }
}
