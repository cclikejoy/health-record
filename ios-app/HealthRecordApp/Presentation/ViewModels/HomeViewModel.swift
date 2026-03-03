import Foundation

@MainActor
class HomeViewModel: ObservableObject {
    @Published var latestRecord: BloodPressureRecord?
    @Published var todayRecords: [BloodPressureRecord] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    func loadTodayData() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let today = Date()
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            let todayStr = formatter.string(from: today)
            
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
            
            let response: RecordListResponse = try await APIClient.shared.request(
                endpoint: "/records",
                queryItems: [
                    URLQueryItem(name: "start_date", value: todayStr),
                    URLQueryItem(name: "end_date", value: todayStr),
                    URLQueryItem(name: "page_size", value: "50"),
                ]
            )
            
            todayRecords = response.records
            latestRecord = response.records.first
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
}
