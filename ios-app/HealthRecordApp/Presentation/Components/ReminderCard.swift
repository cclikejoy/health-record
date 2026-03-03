import SwiftUI

struct ReminderCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let isCompleted: Bool
    let color: Color
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(
                            isCompleted
                                ? AppColors.successLight
                                : color.opacity(0.1)
                        )
                        .frame(width: 52, height: 52)
                    
                    Image(systemName: isCompleted ? "checkmark.circle.fill" : icon)
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(isCompleted ? AppColors.success : color)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(AppFonts.body(18))
                        .foregroundColor(isCompleted ? AppColors.textTertiary : AppColors.textPrimary)
                        .strikethrough(isCompleted, color: AppColors.textTertiary)
                    
                    Text(subtitle)
                        .font(AppFonts.caption(14))
                        .foregroundColor(AppColors.textTertiary)
                }
                
                Spacer()
                
                if !isCompleted {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(AppColors.textTertiary.opacity(0.6))
                }
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(AppColors.cardBackground)
                    .shadow(color: AppColors.softCardShadow, radius: 10, x: 0, y: 3)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(isCompleted ? AppColors.success.opacity(0.15) : Color.clear, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .scaleEffect(isPressed ? 0.97 : 1.0)
        .animation(.spring(response: 0.25, dampingFraction: 0.7), value: isPressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}
