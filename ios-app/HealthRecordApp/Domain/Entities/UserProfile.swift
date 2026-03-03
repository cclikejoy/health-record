import Foundation

struct UserProfile: Codable, Identifiable {
    let id: UUID
    let phone: String
    var nickname: String?
    var age: Int?
    var gender: String?
    var height: Double?
    var weight: Double?
    var diseases: String?
    var allergies: String?
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id, phone, nickname, age, gender, height, weight, diseases, allergies
        case createdAt = "created_at"
    }
}

struct TokenResponse: Codable {
    let accessToken: String
    let refreshToken: String
    let tokenType: String
    
    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
        case tokenType = "token_type"
    }
}
