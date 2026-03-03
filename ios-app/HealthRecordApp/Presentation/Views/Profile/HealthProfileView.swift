import SwiftUI

struct HealthProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var nickname = ""
    @State private var age = ""
    @State private var gender = "男"
    @State private var height = ""
    @State private var weight = ""
    @State private var diseases: Set<String> = []
    @State private var allergies = ""
    @State private var isSaving = false
    @State private var showSuccess = false
    @State private var appear = false
    
    let diseaseOptions = ["高血压", "糖尿病", "冠心病", "高血脂", "脑血管疾病", "肾病", "其他"]
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Header illustration
                    ZStack {
                        Circle()
                            .fill(AppColors.dangerLight)
                            .frame(width: 64, height: 64)
                        Image(systemName: "heart.text.square.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [AppColors.danger.opacity(0.8), AppColors.danger],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
                    .opacity(appear ? 1 : 0)
                    .scaleEffect(appear ? 1 : 0.8)
                    
                    // Nickname
                    FormInputField(title: "昵称", placeholder: "请输入昵称", text: $nickname, icon: "person.fill")
                        .opacity(appear ? 1 : 0)
                        .offset(y: appear ? 0 : 10)
                    
                    // Age & Gender
                    HStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("年龄")
                                .font(AppFonts.body(18))
                                .foregroundColor(AppColors.textSecondary)
                            
                            HStack(spacing: 10) {
                                Image(systemName: "calendar")
                                    .font(.system(size: 17))
                                    .foregroundColor(AppColors.textTertiary)
                                TextField("", text: $age)
                                    .font(AppFonts.body(20))
                                    .keyboardType(.numberPad)
                            }
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 18)
                                    .fill(AppColors.cardBackground)
                                    .shadow(color: AppColors.softCardShadow, radius: 8, x: 0, y: 2)
                            )
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("性别")
                                .font(AppFonts.body(18))
                                .foregroundColor(AppColors.textSecondary)
                            
                            HStack(spacing: 8) {
                                ForEach(["男", "女"], id: \.self) { g in
                                    Button(action: {
                                        withAnimation(.spring(response: 0.3)) { gender = g }
                                    }) {
                                        Text(g)
                                            .font(AppFonts.body(18))
                                            .fontWeight(gender == g ? .semibold : .regular)
                                            .foregroundColor(gender == g ? .white : AppColors.textSecondary)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 16)
                                            .background(
                                                RoundedRectangle(cornerRadius: 14)
                                                    .fill(gender == g ? AppColors.primary : AppColors.cardBackground)
                                                    .shadow(
                                                        color: gender == g ? AppColors.primary.opacity(0.25) : AppColors.softCardShadow,
                                                        radius: 6, x: 0, y: 2
                                                    )
                                            )
                                    }
                                }
                            }
                        }
                    }
                    .opacity(appear ? 1 : 0)
                    .offset(y: appear ? 0 : 10)
                    
                    // Height & Weight
                    HStack(spacing: 16) {
                        FormInputField(title: "身高 (cm)", placeholder: "160", text: $height, icon: "ruler", keyboardType: .decimalPad)
                        FormInputField(title: "体重 (kg)", placeholder: "60", text: $weight, icon: "scalemass", keyboardType: .decimalPad)
                    }
                    .opacity(appear ? 1 : 0)
                    .offset(y: appear ? 0 : 10)
                    
                    // Diseases — chip style
                    VStack(alignment: .leading, spacing: 14) {
                        Text("基础疾病（多选）")
                            .font(AppFonts.body(18))
                            .foregroundColor(AppColors.textSecondary)
                        
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            ForEach(diseaseOptions, id: \.self) { disease in
                                Button(action: {
                                    withAnimation(.spring(response: 0.3)) {
                                        if diseases.contains(disease) {
                                            diseases.remove(disease)
                                        } else {
                                            diseases.insert(disease)
                                        }
                                    }
                                }) {
                                    HStack(spacing: 6) {
                                        if diseases.contains(disease) {
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 12, weight: .bold))
                                        }
                                        Text(disease)
                                            .font(AppFonts.body(15))
                                    }
                                    .foregroundColor(diseases.contains(disease) ? .white : AppColors.textSecondary)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(
                                        RoundedRectangle(cornerRadius: 14)
                                            .fill(diseases.contains(disease) ? AppColors.primary : AppColors.cardBackground)
                                            .shadow(
                                                color: diseases.contains(disease) ? AppColors.primary.opacity(0.25) : AppColors.softCardShadow,
                                                radius: 6, x: 0, y: 2
                                            )
                                    )
                                }
                            }
                        }
                    }
                    .opacity(appear ? 1 : 0)
                    
                    // Allergies
                    FormInputField(title: "过敏史（选填）", placeholder: "如有药物过敏请填写", text: $allergies, icon: "exclamationmark.shield")
                        .opacity(appear ? 1 : 0)
                    
                    LargeButton(
                        title: "保存",
                        icon: "checkmark.circle.fill",
                        isLoading: isSaving
                    ) {
                        Task { await save() }
                    }
                    
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)
            }
            .background(AppColors.background)
            .navigationTitle("健康档案")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") { dismiss() }
                        .font(AppFonts.body(18))
                        .foregroundColor(AppColors.textSecondary)
                }
            }
        }
        .task { await loadProfile() }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1)) {
                appear = true
            }
        }
        .overlay {
            if showSuccess {
                SuccessOverlay()
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                            dismiss()
                        }
                    }
            }
        }
    }
    
    private func loadProfile() async {
        do {
            let profile: UserProfile = try await APIClient.shared.request(endpoint: "/auth/profile")
            nickname = profile.nickname ?? ""
            age = profile.age.map(String.init) ?? ""
            gender = profile.gender ?? "男"
            height = profile.height.map { String(format: "%.0f", $0) } ?? ""
            weight = profile.weight.map { String(format: "%.0f", $0) } ?? ""
            if let d = profile.diseases {
                diseases = Set(d.split(separator: ",").map(String.init))
            }
            allergies = profile.allergies ?? ""
        } catch {
            // Use defaults
        }
    }
    
    private func save() async {
        isSaving = true
        
        struct ProfileUpdate: Encodable {
            let nickname: String?
            let age: Int?
            let gender: String?
            let height: Double?
            let weight: Double?
            let diseases: String?
            let allergies: String?
        }
        
        let update = ProfileUpdate(
            nickname: nickname.isEmpty ? nil : nickname,
            age: Int(age),
            gender: gender,
            height: Double(height),
            weight: Double(weight),
            diseases: diseases.isEmpty ? nil : diseases.joined(separator: ","),
            allergies: allergies.isEmpty ? nil : allergies
        )
        
        do {
            let _: UserProfile = try await APIClient.shared.request(
                endpoint: "/auth/profile",
                method: "PUT",
                body: update
            )
            showSuccess = true
        } catch {
            // Handle error
        }
        
        isSaving = false
    }
}
