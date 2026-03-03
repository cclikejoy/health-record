import Foundation

struct BloodPressureRecord: Identifiable, Codable {
    let id: UUID
    let systolic: Int
    let diastolic: Int
    let heartRate: Int
    let measuredAt: Date
    let notes: String?
    let level: String
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id, systolic, diastolic, notes, level
        case heartRate = "heart_rate"
        case measuredAt = "measured_at"
        case createdAt = "created_at"
    }
    
    var bpLevel: BPLevel {
        BPLevel.from(systolic: systolic, diastolic: diastolic)
    }
    
    var formattedBP: String {
        "\(systolic)/\(diastolic)"
    }
    
    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: measuredAt)
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM月dd日"
        return formatter.string(from: measuredAt)
    }
}

enum BPLevel: String, Codable {
    case normal = "正常"
    case elevated = "正常偏高"
    case high = "高血压"
    case low = "偏低"
    
    static func from(systolic: Int, diastolic: Int) -> BPLevel {
        if systolic < 90 || diastolic < 60 {
            return .low
        } else if systolic < 120 && diastolic < 80 {
            return .normal
        } else if systolic < 140 && diastolic < 90 {
            return .elevated
        } else {
            return .high
        }
    }
    
    var displayText: String {
        rawValue
    }
    
    var emoji: String {
        switch self {
        case .normal: return "😊"
        case .elevated: return "😐"
        case .high: return "😟"
        case .low: return "😰"
        }
    }
}
