import SwiftUI
import SwiftData

// MARK: - IFS Part Role
// Based on Richard Schwartz's Internal Family Systems model:
// - Self: The core, compassionate, curious, calm center of a person
// - Exile: Wounded parts carrying pain, shame, fear from past experiences
// - Manager: Proactive protectors that control, plan, and prevent vulnerability
// - Firefighter: Reactive protectors that distract/numb when Exiles are activated
// - Custom: For frameworks beyond IFS (ego states, schema modes, subpersonalities)

enum PartRole: String, Codable, CaseIterable {
    case selfEnergy = "Self"
    case exile = "Exile"
    case manager = "Manager"
    case firefighter = "Firefighter"
    case custom = "Custom"

    var description: String {
        switch self {
        case .selfEnergy:
            return "Your core Self — the seat of compassion, curiosity, clarity, calm, confidence, courage, creativity, and connectedness (the 8 C's of IFS)."
        case .exile:
            return "A wounded part carrying burdens from the past — pain, shame, fear, loneliness. Often young and vulnerable, pushed out of awareness by protectors."
        case .manager:
            return "A proactive protector that works to prevent pain by controlling, planning, criticizing, or people-pleasing. Keeps Exiles locked away."
        case .firefighter:
            return "A reactive protector that activates when Exiles break through — may use distraction, numbing, rage, or impulsive behavior to put out emotional fires."
        case .custom:
            return "A part defined outside the standard IFS categories. Use this for ego states, schema modes, subpersonalities, or any label that fits your experience."
        }
    }

    var color: Color {
        switch self {
        case .selfEnergy: return Color(red: 0.95, green: 0.78, blue: 0.25)   // warm gold
        case .exile: return Color(red: 0.55, green: 0.48, blue: 0.78)         // soft purple
        case .manager: return Color(red: 0.35, green: 0.70, blue: 0.65)       // teal
        case .firefighter: return Color(red: 0.90, green: 0.45, blue: 0.35)   // warm red-orange
        case .custom: return Color(red: 0.55, green: 0.65, blue: 0.80)        // slate blue
        }
    }

    var icon: String {
        switch self {
        case .selfEnergy: return "sun.max.fill"
        case .exile: return "heart.fill"
        case .manager: return "shield.fill"
        case .firefighter: return "flame.fill"
        case .custom: return "sparkle"
        }
    }

    var emoji: String {
        switch self {
        case .selfEnergy: return "☀️"
        case .exile: return "💜"
        case .manager: return "🛡️"
        case .firefighter: return "🔥"
        case .custom: return "✨"
        }
    }
}

// MARK: - Part Model

@Model
final class Part {
    var id: UUID
    var name: String
    var emoji: String
    var roleRaw: String
    var percentage: Double // 0–100, how much of "me" this part occupies right now
    var positionX: Double  // Canvas X coordinate
    var positionY: Double  // Canvas Y coordinate
    var imageData: Data?
    var notes: String
    var triggers: String        // Comma-separated or freeform
    var needs: String           // What this part needs
    var beliefs: String         // Core beliefs this part holds
    var emotions: String        // Primary emotions
    var bodyLocation: String    // Where you feel this part in your body
    var age: String             // Perceived age of this part (e.g. "5", "teenager", "ageless")
    var colorHex: String        // Custom color override
    var isActive: Bool          // Whether this part is currently activated
    var createdAt: Date
    var updatedAt: Date

    var role: PartRole {
        get { PartRole(rawValue: roleRaw) ?? .custom }
        set { roleRaw = newValue.rawValue }
    }

    var displayColor: Color {
        if !colorHex.isEmpty, let custom = Color(hex: colorHex) {
            return custom
        }
        return role.color
    }

    init(
        name: String = "",
        emoji: String = "🫧",
        role: PartRole = .custom,
        percentage: Double = 10,
        positionX: Double = 200,
        positionY: Double = 300,
        notes: String = "",
        triggers: String = "",
        needs: String = "",
        beliefs: String = "",
        emotions: String = "",
        bodyLocation: String = "",
        age: String = "",
        colorHex: String = ""
    ) {
        self.id = UUID()
        self.name = name
        self.emoji = emoji
        self.roleRaw = role.rawValue
        self.percentage = percentage
        self.positionX = positionX
        self.positionY = positionY
        self.imageData = nil
        self.notes = notes
        self.triggers = triggers
        self.needs = needs
        self.beliefs = beliefs
        self.emotions = emotions
        self.bodyLocation = bodyLocation
        self.age = age
        self.colorHex = colorHex
        self.isActive = false
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

// MARK: - Color Hex Extension

extension Color {
    init?(hex: String) {
        let cleaned = hex.trimmingCharacters(in: .alphanumerics.inverted)
        guard cleaned.count == 6 else { return nil }
        var rgbValue: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&rgbValue)
        self.init(
            red: Double((rgbValue & 0xFF0000) >> 16) / 255.0,
            green: Double((rgbValue & 0x00FF00) >> 8) / 255.0,
            blue: Double(rgbValue & 0x0000FF) / 255.0
        )
    }

    func toHex() -> String {
        let uiColor = UIColor(self)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        uiColor.getRed(&r, green: &g, blue: &b, alpha: &a)
        return String(format: "%02X%02X%02X", Int(r * 255), Int(g * 255), Int(b * 255))
    }
}

// MARK: - Character Emoji Check

extension Character {
    var isEmoji: Bool {
        guard let scalar = unicodeScalars.first else { return false }
        return scalar.properties.isEmoji && (scalar.value > 0x238C || unicodeScalars.count > 1)
    }
}
