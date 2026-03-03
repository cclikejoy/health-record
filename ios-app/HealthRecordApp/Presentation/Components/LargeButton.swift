import SwiftUI

struct LargeButton: View {
    let title: String
    let icon: String?
    let color: Color
    let action: () -> Void
    let isLoading: Bool
    
    @State private var isPressed = false
    
    init(
        title: String,
        icon: String? = nil,
        color: Color = AppColors.primary,
        isLoading: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.color = color
        self.isLoading = isLoading
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(1.1)
                } else {
                    if let icon = icon {
                        Image(systemName: icon)
                            .font(.system(size: 22, weight: .semibold))
                    }
                    Text(title)
                        .font(AppFonts.subtitle(22))
                }
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 18)
                        .fill(
                            LinearGradient(
                                colors: [color, color.opacity(0.85)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    RoundedRectangle(cornerRadius: 18)
                        .fill(.white.opacity(0.15))
                        .padding(1)
                        .mask(
                            VStack {
                                Rectangle().frame(height: 30)
                                Spacer()
                            }
                        )
                }
            )
            .shadow(color: color.opacity(0.35), radius: 12, x: 0, y: 6)
        }
        .disabled(isLoading)
        .scaleEffect(isPressed ? 0.96 : 1.0)
        .animation(.spring(response: 0.25, dampingFraction: 0.7), value: isPressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}
