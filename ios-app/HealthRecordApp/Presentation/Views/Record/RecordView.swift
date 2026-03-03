import SwiftUI

struct RecordView: View {
    @StateObject private var viewModel = RecordViewModel()
    @Environment(\.dismiss) private var dismiss
    @FocusState private var focusedField: Field?
    @State private var appear = false
    
    enum Field: Hashable {
        case systolic, diastolic, heartRate
    }
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    // Illustration header
                    VStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .fill(AppColors.secondaryBackground)
                                .frame(width: 72, height: 72)
                            Image(systemName: "heart.text.square.fill")
                                .font(.system(size: 32))
                                .foregroundStyle(AppColors.warmGradient)
                        }
                        .opacity(appear ? 1 : 0)
                        .scaleEffect(appear ? 1 : 0.8)
                        
                        Text("记录这一刻的健康数据")
                            .font(AppFonts.body(15))
                            .foregroundColor(AppColors.textTertiary)
                            .opacity(appear ? 1 : 0)
                    }
                    .padding(.top, 4)
                    
                    // Date time picker
                    VStack(alignment: .leading, spacing: 8) {
                        Text("测量时间")
                            .font(AppFonts.body(18))
                            .foregroundColor(AppColors.textSecondary)
                        
                        HStack {
                            Image(systemName: "calendar")
                                .foregroundColor(AppColors.primary)
                            DatePicker("", selection: $viewModel.measuredAt, in: ...Date(), displayedComponents: [.date, .hourAndMinute])
                                .datePickerStyle(.compact)
                                .labelsHidden()
                                .scaleEffect(1.05, anchor: .leading)
                        }
                        .padding(14)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(AppColors.cardBackground)
                                .shadow(color: AppColors.softCardShadow, radius: 8, x: 0, y: 2)
                        )
                    }
                    .opacity(appear ? 1 : 0)
                    .offset(y: appear ? 0 : 10)
                    
                    // Input fields with stagger animation
                    VStack(spacing: 24) {
                        NumberInputField(
                            title: "收缩压（高压）",
                            unit: "mmHg",
                            hint: "正常范围：90 - 120",
                            value: $viewModel.systolic,
                            onSubmit: { focusedField = .diastolic },
                            isFocused: $focusedField.equals(.systolic)
                        )
                        .opacity(appear ? 1 : 0)
                        .offset(y: appear ? 0 : 15)
                        
                        NumberInputField(
                            title: "舒张压（低压）",
                            unit: "mmHg",
                            hint: "正常范围：60 - 80",
                            value: $viewModel.diastolic,
                            onSubmit: { focusedField = .heartRate },
                            isFocused: $focusedField.equals(.diastolic)
                        )
                        .opacity(appear ? 1 : 0)
                        .offset(y: appear ? 0 : 15)
                        
                        NumberInputField(
                            title: "心率",
                            unit: "次/分",
                            hint: "正常范围：60 - 100",
                            value: $viewModel.heartRate,
                            onSubmit: { focusedField = nil },
                            isFocused: $focusedField.equals(.heartRate)
                        )
                        .opacity(appear ? 1 : 0)
                        .offset(y: appear ? 0 : 15)
                    }
                    
                    // Notes
                    VStack(alignment: .leading, spacing: 8) {
                        Text("备注（选填）")
                            .font(AppFonts.body(18))
                            .foregroundColor(AppColors.textSecondary)
                        
                        HStack(spacing: 10) {
                            Image(systemName: "note.text")
                                .foregroundColor(AppColors.textTertiary)
                            TextField("如：饭后测量、运动后...", text: $viewModel.notes)
                                .font(AppFonts.body(18))
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(AppColors.cardBackground)
                                .shadow(color: AppColors.softCardShadow, radius: 8, x: 0, y: 2)
                        )
                    }
                    .opacity(appear ? 1 : 0)
                    
                    // Validation message
                    if let msg = viewModel.validationMessage {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                            Text(msg)
                        }
                        .font(AppFonts.caption(15))
                        .foregroundColor(AppColors.warning)
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(AppColors.warningLight)
                        )
                        .transition(.move(edge: .top).combined(with: .opacity))
                    }
                    
                    // Error message
                    if let error = viewModel.errorMessage {
                        HStack(spacing: 8) {
                            Image(systemName: "xmark.circle.fill")
                            Text(error)
                        }
                        .font(AppFonts.caption(15))
                        .foregroundColor(AppColors.danger)
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(AppColors.dangerLight)
                        )
                        .transition(.move(edge: .top).combined(with: .opacity))
                    }
                    
                    // Save button
                    LargeButton(
                        title: "保存记录",
                        icon: "checkmark.circle.fill",
                        isLoading: viewModel.isSaving
                    ) {
                        Task {
                            await viewModel.save()
                        }
                    }
                    .disabled(!viewModel.isValid)
                    .opacity(viewModel.isValid ? 1 : 0.45)
                    .animation(.easeInOut(duration: 0.2), value: viewModel.isValid)
                    
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)
            }
            .background(AppColors.background)
            .navigationTitle("记录血压")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                    .font(AppFonts.body(18))
                    .foregroundColor(AppColors.textSecondary)
                }
            }
        }
        .onAppear {
            focusedField = .systolic
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1)) {
                appear = true
            }
        }
        .onChange(of: viewModel.showSuccess) { success in
            if success {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                    dismiss()
                }
            }
        }
        .overlay {
            if viewModel.showSuccess {
                SuccessOverlay()
            }
        }
    }
}

struct SuccessOverlay: View {
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    @State private var checkScale: CGFloat = 0
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.25)
                .ignoresSafeArea()
                .transition(.opacity)
            
            VStack(spacing: 20) {
                ZStack {
                    Circle()
                        .fill(AppColors.successLight)
                        .frame(width: 88, height: 88)
                    
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 52))
                        .foregroundColor(AppColors.success)
                        .scaleEffect(checkScale)
                }
                
                Text("记录成功！")
                    .font(AppFonts.title(24))
                    .foregroundColor(AppColors.textPrimary)
                
                Text("继续保持好习惯")
                    .font(AppFonts.body(15))
                    .foregroundColor(AppColors.textTertiary)
            }
            .padding(44)
            .background(
                RoundedRectangle(cornerRadius: 28)
                    .fill(AppColors.cardBackground)
                    .shadow(color: Color.black.opacity(0.12), radius: 30)
            )
            .scaleEffect(scale)
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.65)) {
                scale = 1.0
                opacity = 1.0
            }
            withAnimation(.spring(response: 0.4, dampingFraction: 0.5).delay(0.2)) {
                checkScale = 1.0
            }
        }
    }
}

extension FocusState where Value == RecordView.Field? {
    func equals(_ field: RecordView.Field) -> Binding<Bool> {
        Binding(
            get: { self.wrappedValue == field },
            set: { newValue in
                if newValue {
                    self.wrappedValue = field
                } else if self.wrappedValue == field {
                    self.wrappedValue = nil
                }
            }
        )
    }
}
