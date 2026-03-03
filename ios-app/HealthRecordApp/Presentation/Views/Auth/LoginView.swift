import SwiftUI

struct LoginView: View {
    @EnvironmentObject var appState: AppState
    @State private var phone = ""
    @State private var password = ""
    @State private var isLogin = true
    @State private var nickname = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var appear = false
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 36) {
                Spacer(minLength: 50)
                
                // Logo & welcome — warm, inviting
                VStack(spacing: 20) {
                    ZStack {
                        // Outer glow
                        Circle()
                            .fill(AppColors.primaryLight.opacity(0.3))
                            .frame(width: 130, height: 130)
                            .blur(radius: 10)
                        
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [AppColors.primaryLight, AppColors.primary],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 108, height: 108)
                            .shadow(color: AppColors.primary.opacity(0.35), radius: 20, x: 0, y: 10)
                        
                        Image(systemName: "heart.fill")
                            .font(.system(size: 48, weight: .medium))
                            .foregroundColor(.white)
                    }
                    .opacity(appear ? 1 : 0)
                    .scaleEffect(appear ? 1 : 0.7)
                    
                    VStack(spacing: 8) {
                        Text("健康伴侣")
                            .font(AppFonts.title(34))
                            .foregroundColor(AppColors.textPrimary)
                        
                        Text("记录血压，守护健康")
                            .font(AppFonts.body(17))
                            .foregroundColor(AppColors.textTertiary)
                    }
                    .opacity(appear ? 1 : 0)
                    .offset(y: appear ? 0 : 10)
                }
                
                // Input fields — clean, spacious
                VStack(spacing: 18) {
                    // Phone
                    VStack(alignment: .leading, spacing: 8) {
                        Text("手机号")
                            .font(AppFonts.body(16))
                            .foregroundColor(AppColors.textSecondary)
                        
                        HStack(spacing: 14) {
                            Image(systemName: "phone.fill")
                                .font(.system(size: 18))
                                .foregroundColor(AppColors.textTertiary)
                            TextField("请输入手机号", text: $phone)
                                .font(AppFonts.body(20))
                                .keyboardType(.phonePad)
                        }
                        .padding(18)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(AppColors.cardBackground)
                                .shadow(color: AppColors.softCardShadow, radius: 10, x: 0, y: 3)
                        )
                    }
                    
                    // Password
                    VStack(alignment: .leading, spacing: 8) {
                        Text("密码")
                            .font(AppFonts.body(16))
                            .foregroundColor(AppColors.textSecondary)
                        
                        HStack(spacing: 14) {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 18))
                                .foregroundColor(AppColors.textTertiary)
                            SecureField("请输入密码", text: $password)
                                .font(AppFonts.body(20))
                        }
                        .padding(18)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(AppColors.cardBackground)
                                .shadow(color: AppColors.softCardShadow, radius: 10, x: 0, y: 3)
                        )
                    }
                    
                    // Nickname (register only)
                    if !isLogin {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("昵称（选填）")
                                .font(AppFonts.body(16))
                                .foregroundColor(AppColors.textSecondary)
                            
                            HStack(spacing: 14) {
                                Image(systemName: "person.fill")
                                    .font(.system(size: 18))
                                    .foregroundColor(AppColors.textTertiary)
                                TextField("给自己取个名字", text: $nickname)
                                    .font(AppFonts.body(20))
                            }
                            .padding(18)
                            .background(
                                RoundedRectangle(cornerRadius: 18)
                                    .fill(AppColors.cardBackground)
                                    .shadow(color: AppColors.softCardShadow, radius: 10, x: 0, y: 3)
                            )
                        }
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .move(edge: .top)),
                            removal: .opacity
                        ))
                    }
                }
                .opacity(appear ? 1 : 0)
                .offset(y: appear ? 0 : 20)
                
                // Error message
                if let error = errorMessage {
                    HStack(spacing: 10) {
                        Image(systemName: "exclamationmark.circle.fill")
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
                
                // Submit button
                VStack(spacing: 20) {
                    LargeButton(
                        title: isLogin ? "登录" : "注册",
                        isLoading: isLoading
                    ) {
                        Task { await submit() }
                    }
                    .disabled(phone.count != 11 || password.count < 6)
                    .opacity(phone.count == 11 && password.count >= 6 ? 1 : 0.45)
                    
                    // Switch login/register
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            isLogin.toggle()
                            errorMessage = nil
                        }
                    }) {
                        Text(isLogin ? "没有账号？点击注册" : "已有账号？点击登录")
                            .font(AppFonts.body(16))
                            .foregroundColor(AppColors.primary)
                    }
                    .padding(.vertical, 4)
                }
                .opacity(appear ? 1 : 0)
                
                Spacer(minLength: 40)
                
                // Disclaimer
                Text("血压数据仅供参考，不构成医疗建议")
                    .font(AppFonts.caption(12))
                    .foregroundColor(AppColors.textTertiary)
                    .opacity(appear ? 0.6 : 0)
            }
            .padding(.horizontal, 30)
        }
        .background(
            ZStack {
                AppColors.background
                
                // Decorative gradient orbs
                Circle()
                    .fill(AppColors.primaryLight.opacity(0.12))
                    .frame(width: 300, height: 300)
                    .blur(radius: 60)
                    .offset(x: 120, y: -200)
                
                Circle()
                    .fill(AppColors.accentLight.opacity(0.1))
                    .frame(width: 200, height: 200)
                    .blur(radius: 50)
                    .offset(x: -100, y: 300)
            }
            .ignoresSafeArea()
        )
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.8).delay(0.15)) {
                appear = true
            }
        }
    }
    
    private func submit() async {
        isLoading = true
        errorMessage = nil
        
        let endpoint = isLogin ? "/auth/login" : "/auth/register"
        
        struct AuthRequest: Encodable {
            let phone: String
            let password: String
            let nickname: String?
        }
        
        let request = AuthRequest(
            phone: phone,
            password: password,
            nickname: isLogin ? nil : (nickname.isEmpty ? nil : nickname)
        )
        
        do {
            let response: TokenResponse = try await APIClient.shared.request(
                endpoint: endpoint,
                method: "POST",
                body: request,
                requiresAuth: false
            )
            
            appState.login(token: response.accessToken, refreshToken: response.refreshToken)
            
            if !isLogin {
                _ = await NotificationManager.shared.requestAuthorization()
                NotificationManager.shared.setupDefaultBPReminders()
            }
        } catch let error as APIError {
            withAnimation { errorMessage = error.errorDescription }
        } catch {
            withAnimation { errorMessage = "操作失败，请稍后重试" }
        }
        
        isLoading = false
    }
}
