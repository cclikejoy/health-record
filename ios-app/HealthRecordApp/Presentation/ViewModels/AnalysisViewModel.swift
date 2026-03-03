import Foundation

enum TimePeriod: String, CaseIterable {
    case week = "7天"
    case halfMonth = "15天"
    case month = "30天"
    case custom = "自定义"
    
    var days: Int {
        switch self {
        case .week: return 7
        case .halfMonth: return 15
        case .month: return 30
        case .custom: return 0
        }
    }
}

@MainActor
class AnalysisViewModel: ObservableObject {
    @Published var selectedPeriod: TimePeriod = .week
    @Published var records: [BloodPressureRecord] = []
    @Published var stats: BPStats?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var customStartDate = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
    @Published var customEndDate = Date()
    
    func loadData() async {
        isLoading = true
        errorMessage = nil
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        
        let endDate = Date()
        let startDate: Date
        
        if selectedPeriod == .custom {
            startDate = customStartDate
        } else {
            startDate = Calendar.current.date(byAdding: .day, value: -(selectedPeriod.days - 1), to: endDate) ?? endDate
        }
        
        let startStr = formatter.string(from: startDate)
        let endStr = formatter.string(from: endDate)
        
        do {
            // Load records
            struct RecordListResponse: Codable {
                let records: [BloodPressureRecord]
                let total: Int
                let page: Int
                let pageSize: Int
                enum CodingKeys: String, CodingKey {
                    case records, total, page
                    case pageSize = "page_size"
                }
            }
            
            async let recordsTask: RecordListResponse = APIClient.shared.request(
                endpoint: "/records",
                queryItems: [
                    URLQueryItem(name: "start_date", value: startStr),
                    URLQueryItem(name: "end_date", value: endStr),
                    URLQueryItem(name: "page_size", value: "100"),
                ]
            )
            
            async let statsTask: BPStats = APIClient.shared.request(
                endpoint: "/records/stats",
                queryItems: [
                    URLQueryItem(name: "start_date", value: startStr),
                    URLQueryItem(name: "end_date", value: endStr),
                ]
            )
            
            let (recordsResponse, statsResponse) = try await (recordsTask, statsTask)
            records = recordsResponse.records.reversed()
            stats = statsResponse
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
}
