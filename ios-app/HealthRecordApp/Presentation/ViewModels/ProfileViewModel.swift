import Foundation

@MainActor
class ProfileViewModel: ObservableObject {
    @Published var nickname: String = "用户"
    @Published var userInitial: String = "用"
    
    func loadProfile() async {
        do {
            let profile: UserProfile = try await APIClient.shared.request(endpoint: "/auth/profile")
            nickname = profile.nickname ?? "用户\(String(profile.phone.suffix(4)))"
            userInitial = String(nickname.prefix(1))
        } catch {
            // Use default values
        }
    }
}
