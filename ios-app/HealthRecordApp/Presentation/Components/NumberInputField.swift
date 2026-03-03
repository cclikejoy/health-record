import SwiftUI

struct NumberInputField: View {
    let title: String
    let unit: String
    let hint: String
    @Binding var value: String
    let onSubmit: () -> Void
    @FocusState.Binding var isFocused: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(AppFonts.body(18))
                .foregroundColor(AppColors.textSecondary)
            
            HStack(spacing: 12) {
                TextField("", text: $value)
                    .font(AppFonts.largeNumber(42))
                    .foregroundColor(AppColors.textPrimary)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.center)
                    .focused($isFocused)
                    .onSubmit(onSubmit)
                    .frame(maxWidth: .infinity)
                
                Text(unit)
                    .font(AppFonts.body(16))
                    .foregroundColor(AppColors.textTertiary)
                    .padding(.trailing, 4)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(isFocused ? AppColors.secondaryBackground : AppColors.cardBackground)
                    
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            isFocused ? AppColors.primary : Color.clear,
                            lineWidth: 2
                        )
                }
                .shadow(
                    color: isFocused ? AppColors.elevatedCardShadow : AppColors.softCardShadow,
                    radius: isFocused ? 12 : 8,
                    x: 0,
                    y: isFocused ? 4 : 2
                )
            )
            .animation(.easeInOut(duration: 0.2), value: isFocused)
            
            Text(hint)
                .font(AppFonts.caption(14))
                .foregroundColor(AppColors.textTertiary)
                .padding(.leading, 4)
        }
    }
}
