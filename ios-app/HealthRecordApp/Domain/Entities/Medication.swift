import Foundation

struct Medication: Identifiable, Codable {
    let id: UUID
    let name: String
    let dosage: String
    let frequency: String
    let notes: String?
    let isActive: Bool
    let reminders: [MedicationReminder]
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id, name, dosage, frequency, notes, reminders
        case isActive = "is_active"
        case createdAt = "created_at"
    }
    
    var frequencyText: String {
        switch frequency {
        case "daily": return "每天"
        case "alternate": return "隔天"
        case "weekly": return "每周"
        default: return frequency
        }
    }
}

struct MedicationReminder: Identifiable, Codable {
    let id: UUID
    let reminderTime: String
    let isEnabled: Bool
    let lastTakenAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case reminderTime = "reminder_time"
        case isEnabled = "is_enabled"
        case lastTakenAt = "last_taken_at"
    }
}
