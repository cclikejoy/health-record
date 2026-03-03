import Foundation

@MainActor
class HistoryViewModel: ObservableObject {
    @Published var records: [BloodPressureRecord] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var currentPage = 1
    private var totalRecords = 0
    private let pageSize = 20
    
    var hasMore: Bool {
        records.count < totalRecords
    }
    
    func loadRecords() async {
        guard !isLoading else { return }
        isLoading = true
        
        do {
            let response: RecordListResponse = try await APIClient.shared.request(
                endpoint: "/records",
                queryItems: [
                    URLQueryItem(name: "page", value: "1"),
                    URLQueryItem(name: "page_size", value: "\(pageSize)"),
                ]
            )
            records = response.records
            totalRecords = response.total
            currentPage = 1
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func loadMore() async {
        guard !isLoading, hasMore else { return }
        isLoading = true
        currentPage += 1
        
        do {
            let response: RecordListResponse = try await APIClient.shared.request(
                endpoint: "/records",
                queryItems: [
                    URLQueryItem(name: "page", value: "\(currentPage)"),
                    URLQueryItem(name: "page_size", value: "\(pageSize)"),
                ]
            )
            records.append(contentsOf: response.records)
            totalRecords = response.total
        } catch {
            errorMessage = error.localizedDescription
            currentPage -= 1
        }
        
        isLoading = false
    }
    
    func refresh() async {
        currentPage = 1
        await loadRecords()
    }
}

private struct RecordListResponse: Codable {
    let records: [BloodPressureRecord]
    let total: Int
    let page: Int
    let pageSize: Int
    
    enum CodingKeys: String, CodingKey {
        case records, total, page
        case pageSize = "page_size"
    }
}
