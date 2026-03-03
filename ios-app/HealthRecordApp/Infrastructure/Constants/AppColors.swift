import SwiftUI

enum AppColors {
    // Primary — warm coral orange
    static let primary = Color(hex: "FF6B35")
    static let primaryLight = Color(hex: "FFB299")
    static let primaryDark = Color(hex: "E55A2B")
    
    // Secondary accent — soft sage green for contrast
    static let accent = Color(hex: "7EC8A8")
    static let accentLight = Color(hex: "C2E8D6")
    
    // Background — warm cream tones
    static let background = Color(hex: "FFF9F5")
    static let cardBackground = Color.white
    static let secondaryBackground = Color(hex: "FFF0E8")
    static let tertiaryBackground = Color(hex: "F8F4F0")
    
    // Text — warm grays (not pure gray)
    static let textPrimary = Color(hex: "2D2A26")
    static let textSecondary = Color(hex: "6B6560")
    static let textTertiary = Color(hex: "A39E98")
    
    // Functional — refined, not harsh
    static let success = Color(hex: "5CB85C")
    static let successLight = Color(hex: "E8F5E8")
    static let warning = Color(hex: "F5A623")
    static let warningLight = Color(hex: "FFF3E0")
    static let danger = Color(hex: "E74C3C")
    static let dangerLight = Color(hex: "FDECEB")
    static let info = Color(hex: "3498DB")
    static let infoLight = Color(hex: "EBF5FB")
    
    // Decorative gradients
    static let warmGradient = LinearGradient(
        colors: [Color(hex: "FF6B35"), Color(hex: "FF8F65")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let sunriseGradient = LinearGradient(
        colors: [Color(hex: "FFB299"), Color(hex: "FF6B35")],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let calmGradient = LinearGradient(
        colors: [Color(hex: "7EC8A8"), Color(hex: "5CB85C")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let softCardShadow = Color.black.opacity(0.06)
    static let elevatedCardShadow = Color(hex: "FF6B35").opacity(0.12)
    
    // Blood pressure level colors
    static func bpLevelColor(_ level: BPLevel) -> Color {
        switch level {
        case .normal: return success
        case .elevated: return warning
        case .high: return danger
        case .low: return info
        }
    }
    
    static func bpLevelLightColor(_ level: BPLevel) -> Color {
        switch level {
        case .normal: return successLight
        case .elevated: return warningLight
        case .high: return dangerLight
        case .low: return infoLight
        }
    }
    
    static func bpLevelGradient(_ level: BPLevel) -> LinearGradient {
        let base = bpLevelColor(level)
        return LinearGradient(
            colors: [base, base.opacity(0.75)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
