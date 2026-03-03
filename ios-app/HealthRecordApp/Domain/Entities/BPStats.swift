import Foundation

struct BPStats: Codable {
    let periodStart: String
    let periodEnd: String
    let totalRecords: Int
    let avgSystolic: Double
    let avgDiastolic: Double
    let avgHeartRate: Double
    let maxSystolic: Int
    let minSystolic: Int
    let maxDiastolic: Int
    let minDiastolic: Int
    let maxHeartRate: Int
    let minHeartRate: Int
    let trend: String
    let recommendation: String
    
    enum CodingKeys: String, CodingKey {
        case trend, recommendation
        case periodStart = "period_start"
        case periodEnd = "period_end"
        case totalRecords = "total_records"
        case avgSystolic = "avg_systolic"
        case avgDiastolic = "avg_diastolic"
        case avgHeartRate = "avg_heart_rate"
        case maxSystolic = "max_systolic"
        case minSystolic = "min_systolic"
        case maxDiastolic = "max_diastolic"
        case minDiastolic = "min_diastolic"
        case maxHeartRate = "max_heart_rate"
        case minHeartRate = "min_heart_rate"
    }
}
