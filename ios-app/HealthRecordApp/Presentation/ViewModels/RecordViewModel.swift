import Foundation

@MainActor
class RecordViewModel: ObservableObject {
    @Published var systolic: String = ""
    @Published var diastolic: String = ""
    @Published var heartRate: String = ""
    @Published var measuredAt: Date = Date()
    @Published var notes: String = ""
    @Published var isSaving = false
    @Published var showSuccess = false
    @Published var errorMessage: String?
    
    var isValid: Bool {
        guard let sys = Int(systolic), let dia = Int(diastolic), let hr = Int(heartRate) else {
            return false
        }
        return sys >= 60 && sys <= 260 &&
               dia >= 40 && dia <= 150 &&
               hr >= 30 && hr <= 200 &&
               sys > dia
    }
    
    var validationMessage: String? {
        guard let sys = Int(systolic), let dia = Int(diastolic) else { return nil }
        if sys <= dia {
            return "收缩压应该大于舒张压，请检查一下"
        }
        return nil
    }
    
    func save() async {
        guard isValid else { return }
        
        isSaving = true
        errorMessage = nil
        
        struct CreateRequest: Encodable {
            let systolic: Int
            let diastolic: Int
            let heart_rate: Int
            let measured_at: String
            let notes: String?
        }
        
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        
        let request = CreateRequest(
            systolic: Int(systolic)!,
            diastolic: Int(diastolic)!,
            heart_rate: Int(heartRate)!,
            measured_at: formatter.string(from: measuredAt),
            notes: notes.isEmpty ? nil : notes
        )
        
        do {
            let _: BloodPressureRecord = try await APIClient.shared.request(
                endpoint: "/records",
                method: "POST",
                body: request
            )
            showSuccess = true
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isSaving = false
    }
}
