import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = ProfileViewModel()
    @State private var showReminderSettings = false
    @State private var showMedicationList = false
    @State private var showHealthProfile = false
    @State private var showLogoutAlert = false
    @State private var appear = false
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // User avatar & name — elegant header
                    VStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(AppColors.primaryLight.opacity(0.2))
                                .frame(width: 96, height: 96)
                            
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [AppColors.primaryLight, AppColors.primary],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 84, height: 84)
                                .shadow(color: AppColors.primary.opacity(0.25), radius: 12, x: 0, y: 6)
                            
                            Text(viewModel.userInitial)
                                .font(AppFonts.title(34))
                                .foregroundColor(.white)
                        }
                        .opacity(appear ? 1 : 0)
                        .scaleEffect(appear ? 1 : 0.85)
                        
                        Text(viewModel.nickname)
                            .font(AppFonts.subtitle(22))
                            .foregroundColor(AppColors.textPrimary)
                            .opacity(appear ? 1 : 0)
                    }
                    .padding(.top, 12)
                    
                    // Menu items — grouped sections
                    VStack(spacing: 2) {
                        ProfileMenuItem(
                            icon: "heart.text.square.fill",
                            title: "健康档案",
                            subtitle: "管理您的健康信息",
                            color: AppColors.danger
                        ) {
                            showHealthProfile = true
                        }
                        
                        Divider().padding(.leading, 68)
                        
                        ProfileMenuItem(
                            icon: "pills.fill",
                            title: "药物管理",
                            subtitle: "添加和管理常用药物",
                            color: AppColors.success
                        ) {
                            showMedicationList = true
                        }
                        
                        Divider().padding(.leading, 68)
                        
                        ProfileMenuItem(
                            icon: "bell.badge.fill",
                            title: "提醒设置",
                            subtitle: "设置血压和吃药提醒",
                            color: AppColors.warning
                        ) {
                            showReminderSettings = true
                        }
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 22)
                            .fill(AppColors.cardBackground)
                            .shadow(color: AppColors.softCardShadow, radius: 12, x: 0, y: 4)
                    )
                    .opacity(appear ? 1 : 0)
                    .offset(y: appear ? 0 : 15)
                    
                    VStack(spacing: 2) {
                        ProfileMenuItem(
                            icon: "info.circle.fill",
                            title: "关于我们",
                            subtitle: "版本信息和使用说明",
                            color: AppColors.info
                        ) {
                            // About page
                        }
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 22)
                            .fill(AppColors.cardBackground)
                            .shadow(color: AppColors.softCardShadow, radius: 12, x: 0, y: 4)
                    )
                    .opacity(appear ? 1 : 0)
                    .offset(y: appear ? 0 : 15)
                    
                    // Logout button
                    Button(action: { showLogoutAlert = true }) {
                        Text("退出登录")
                            .font(AppFonts.body(17))
                            .foregroundColor(AppColors.danger)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 18)
                                    .fill(AppColors.cardBackground)
                                    .shadow(color: AppColors.softCardShadow, radius: 8, x: 0, y: 3)
                            )
                    }
                    .padding(.top, 4)
                    .opacity(appear ? 1 : 0)
                    
                    // Footer
                    VStack(spacing: 6) {
                        Text("健康伴侣 v1.0.0")
                            .font(AppFonts.caption(13))
                            .foregroundColor(AppColors.textTertiary)
                        
                        Text("血压评估仅供参考，不构成医疗建议")
                            .font(AppFonts.caption(12))
                            .foregroundColor(AppColors.textTertiary.opacity(0.7))
                    }
                    .padding(.top, 4)
                    
                    Spacer(minLength: 110)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
            }
            .background(AppColors.background)
            .navigationTitle("我的")
            .sheet(isPresented: $showReminderSettings) {
                ReminderSettingsView()
            }
            .sheet(isPresented: $showMedicationList) {
                MedicationListView()
            }
            .sheet(isPresented: $showHealthProfile) {
                HealthProfileView()
            }
            .alert("确定要退出登录吗？", isPresented: $showLogoutAlert) {
                Button("取消", role: .cancel) {}
                Button("退出", role: .destructive) {
                    appState.logout()
                }
            }
        }
        .task {
            await viewModel.loadProfile()
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1)) {
                appear = true
            }
        }
    }
}

struct ProfileMenuItem: View {
    let icon: String
    let title: String
    var subtitle: String = ""
    let color: Color
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(color.opacity(0.12))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: icon)
                        .font(.system(size: 19))
                        .foregroundColor(color)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(AppFonts.body(18))
                        .foregroundColor(AppColors.textPrimary)
                    
                    if !subtitle.isEmpty {
                        Text(subtitle)
                            .font(AppFonts.caption(13))
                            .foregroundColor(AppColors.textTertiary)
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(AppColors.textTertiary.opacity(0.5))
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 15)
        }
        .buttonStyle(.plain)
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.spring(response: 0.25), value: isPressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}
