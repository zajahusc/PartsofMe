import SwiftUI
import SwiftData

// MARK: - Relationship Types
// Models how parts relate to each other in the internal system.
// Grounded in IFS dynamics: protectors guard exiles, polarized parts
// oppose each other, blended parts merge with Self.

enum RelationshipType: String, Codable, CaseIterable {
    case protects = "Protects"
    case triggers = "Triggers"
    case soothes = "Soothes"
    case conflictsWith = "Conflicts With"
    case polarizedWith = "Polarized With"
    case blendsWith = "Blends With"
    case exiles = "Exiles"
    case allies = "Allied With"
    case custom = "Custom"

    var description: String {
        switch self {
        case .protects: return "This part acts as a guardian for the other, shielding it from pain or exposure."
        case .triggers: return "When this part activates, it causes the other to react — a cascade effect."
        case .soothes: return "This part calms or comforts the other, reducing its distress."
        case .conflictsWith: return "These parts are in tension — their goals or methods clash."
        case .polarizedWith: return "These parts are locked in opposition, each pushing harder when the other activates (IFS polarization)."
        case .blendsWith: return "This part merges with Self or another part, making it hard to distinguish where one ends and the other begins."
        case .exiles: return "This part pushes the other out of awareness to avoid feeling its pain."
        case .allies: return "These parts work together cooperatively toward a shared goal."
        case .custom: return "A relationship you define in your own terms."
        }
    }

    var color: Color {
        switch self {
        case .protects: return .green
        case .triggers: return .red
        case .soothes: return .cyan
        case .conflictsWith: return .orange
        case .polarizedWith: return .purple
        case .blendsWith: return .yellow
        case .exiles: return .gray
        case .allies: return .blue
        case .custom: return .secondary
        }
    }

    var icon: String {
        switch self {
        case .protects: return "shield.lefthalf.filled"
        case .triggers: return "bolt.fill"
        case .soothes: return "leaf.fill"
        case .conflictsWith: return "arrow.left.arrow.right"
        case .polarizedWith: return "arrow.up.arrow.down"
        case .blendsWith: return "circle.and.line.horizontal.fill"
        case .exiles: return "eye.slash.fill"
        case .allies: return "person.2.fill"
        case .custom: return "link"
        }
    }
}

// MARK: - Part Connection Model

@Model
final class PartConnection {
    var id: UUID
    var fromPartID: UUID
    var toPartID: UUID
    var relationshipRaw: String
    var notes: String
    var strength: Double // 0.0–1.0, visual thickness of the connection line

    var relationship: RelationshipType {
        get { RelationshipType(rawValue: relationshipRaw) ?? .custom }
        set { relationshipRaw = newValue.rawValue }
    }

    init(
        fromPartID: UUID,
        toPartID: UUID,
        relationship: RelationshipType = .custom,
        notes: String = "",
        strength: Double = 0.5
    ) {
        self.id = UUID()
        self.fromPartID = fromPartID
        self.toPartID = toPartID
        self.relationshipRaw = relationship.rawValue
        self.notes = notes
        self.strength = strength
    }
}
