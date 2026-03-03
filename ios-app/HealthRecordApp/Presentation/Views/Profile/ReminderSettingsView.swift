import SwiftUI

struct ReminderSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("bp_morning_enabled") private var morningEnabled = true
    @AppStorage("bp_morning_hour") private var morningHour = 7
    @AppStorage("bp_morning_minute") private var morningMinute = 0
    @AppStorage("bp_evening_enabled") private var eveningEnabled = true
    @AppStorage("bp_evening_hour") private var eveningHour = 19
    @AppStorage("bp_evening_minute") private var eveningMinute = 0
    @State private var notificationGranted = false
    @State private var appear = false
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Permission warning
                    if !notificationGranted {
                        HStack(spacing: 14) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(AppColors.warningLight)
                                    .frame(width: 40, height: 40)
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundColor(AppColors.warning)
                            }
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text("通知权限未开启")
                                    .font(AppFonts.body(16))
                                    .foregroundColor(AppColors.textPrimary)
                                Text("请在系统设置中开启通知权限")
                                    .font(AppFonts.caption(14))
                                    .foregroundColor(AppColors.textTertiary)
                            }
                            Spacer()
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(AppColors.warningLight.opacity(0.5))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 18)
                                        .stroke(AppColors.warning.opacity(0.2), lineWidth: 1)
                                )
                        )
                        .transition(.move(edge: .top).combined(with: .opacity))
                    }
                    
                    // Blood pressure reminders
                    VStack(alignment: .leading, spacing: 18) {
                        HStack(spacing: 10) {
                            Image(systemName: "heart.circle.fill")
                                .font(.system(size: 22))
                                .foregroundColor(AppColors.primary)
                            Text("血压记录提醒")
                                .font(AppFonts.subtitle(20))
                                .foregroundColor(AppColors.textPrimary)
                        }
                        
                        ReminderTimeRow(
                            title: "早晨提醒",
                            icon: "sun.max.fill",
                            color: AppColors.warning,
                            isEnabled: $morningEnabled,
                            hour: $morningHour,
                            minute: $morningMinute,
                            onChange: updateMorningReminder
                        )
                        .opacity(appear ? 1 : 0)
                        .offset(y: appear ? 0 : 10)
                        
                        ReminderTimeRow(
                            title: "晚间提醒",
                            icon: "moon.stars.fill",
                            color: AppColors.info,
                            isEnabled: $eveningEnabled,
                            hour: $eveningHour,
                            minute: $eveningMinute,
                            onChange: updateEveningReminder
                        )
                        .opacity(appear ? 1 : 0)
                        .offset(y: appear ? 0 : 10)
                    }
                    
                    // Helpful tip
                    HStack(spacing: 12) {
                        Image(systemName: "lightbulb.fill")
                            .foregroundColor(AppColors.warning)
                        Text("建议早晚各测量一次血压，保持规律的测量习惯有助于更好地了解血压变化趋势。")
                            .font(AppFonts.caption(14))
                            .foregroundColor(AppColors.textTertiary)
                            .lineSpacing(3)
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(AppColors.tertiaryBackground)
                    )
                    .opacity(appear ? 1 : 0)
                    
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
            }
            .background(AppColors.background)
            .navigationTitle("提醒设置")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") { dismiss() }
                        .font(AppFonts.body(18))
                        .fontWeight(.semibold)
                        .foregroundColor(AppColors.primary)
                }
            }
        }
        .task {
            notificationGranted = await NotificationManager.shared.requestAuthorization()
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.15)) {
                appear = true
            }
        }
    }
    
    private func updateMorningReminder() {
        if morningEnabled {
            NotificationManager.shared.scheduleBPReminder(
                hour: morningHour,
                minute: morningMinute,
                identifier: "bp_morning",
                title: "早上好 ☀️",
                body: "该量血压啦，记得测量血压哦！"
            )
        } else {
            NotificationManager.shared.removeReminder(identifier: "bp_morning")
        }
    }
    
    private func updateEveningReminder() {
        if eveningEnabled {
            NotificationManager.shared.scheduleBPReminder(
                hour: eveningHour,
                minute: eveningMinute,
                identifier: "bp_evening",
                title: "晚上好 🌙",
                body: "该量血压啦，别忘了晚间测量！"
            )
        } else {
            NotificationManager.shared.removeReminder(identifier: "bp_evening")
        }
    }
}

struct ReminderTimeRow: View {
    let title: String
    let icon: String
    let color: Color
    @Binding var isEnabled: Bool
    @Binding var hour: Int
    @Binding var minute: Int
    let onChange: () -> Void
    
    @State private var selectedTime: Date = Date()
    
    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(color.opacity(0.12))
                        .frame(width: 44, height: 44)
                    Image(systemName: icon)
                        .font(.system(size: 19))
                        .foregroundColor(color)
                }
                
                Text(title)
                    .font(AppFonts.body(18))
                    .foregroundColor(AppColors.textPrimary)
                
                Spacer()
                
                Toggle("", isOn: $isEnabled)
                    .tint(AppColors.primary)
                    .onChange(of: isEnabled) { _ in onChange() }
            }
            
            if isEnabled {
                DatePicker("", selection: $selectedTime, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .frame(height: 100)
                    .onChange(of: selectedTime) { newValue in
                        hour = Calendar.current.component(.hour, from: newValue)
                        minute = Calendar.current.component(.minute, from: newValue)
                        onChange()
                    }
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(AppColors.cardBackground)
                .shadow(color: AppColors.softCardShadow, radius: 10, x: 0, y: 3)
        )
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: isEnabled)
        .onAppear {
            var components = DateComponents()
            components.hour = hour
            components.minute = minute
            selectedTime = Calendar.current.date(from: components) ?? Date()
        }
    }
}
