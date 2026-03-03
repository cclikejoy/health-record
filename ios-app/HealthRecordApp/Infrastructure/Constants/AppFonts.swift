import SwiftUI

enum AppFonts {
    static func title(_ size: CGFloat = 32) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }
    
    static func subtitle(_ size: CGFloat = 24) -> Font {
        .system(size: size, weight: .semibold, design: .rounded)
    }
    
    static func body(_ size: CGFloat = 20) -> Font {
        .system(size: size, weight: .regular, design: .rounded)
    }
    
    static func caption(_ size: CGFloat = 16) -> Font {
        .system(size: size, weight: .regular, design: .rounded)
    }
    
    static func largeNumber(_ size: CGFloat = 48) -> Font {
        .system(size: size, weight: .heavy, design: .rounded)
    }
    
    static func metric(_ size: CGFloat = 36) -> Font {
        .system(size: size, weight: .bold, design: .monospaced)
    }
}
