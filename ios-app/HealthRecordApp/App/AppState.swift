import SwiftUI

class AppState: ObservableObject {
    @Published var isLoggedIn: Bool = false
    @Published var currentUser: UserProfile?
    @Published var accessToken: String?
    
    init() {
        if let token = KeychainHelper.shared.read(key: "access_token") {
            self.accessToken = String(data: token, encoding: .utf8)
            self.isLoggedIn = true
        }
    }
    
    func login(token: String, refreshToken: String) {
        self.accessToken = token
        self.isLoggedIn = true
        KeychainHelper.shared.save(Data(token.utf8), key: "access_token")
        KeychainHelper.shared.save(Data(refreshToken.utf8), key: "refresh_token")
    }
    
    func logout() {
        self.accessToken = nil
        self.currentUser = nil
        self.isLoggedIn = false
        KeychainHelper.shared.delete(key: "access_token")
        KeychainHelper.shared.delete(key: "refresh_token")
    }
}
