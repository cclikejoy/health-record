import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @Binding var showRecordSheet: Bool
    @State private var appear = false
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    // Greeting header
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(greetingText)
                                .font(AppFonts.title(30))
                                .foregroundColor(AppColors.textPrimary)
                            Text(todayDateText)
                                .font(AppFonts.body(16))
                                .foregroundColor(AppColors.textTertiary)
                        }
                        Spacer()
                        
                        // Notification bell with badge feeling
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: "bell.fill")
                                .font(.system(size: 20))
                                .foregroundColor(AppColors.textSecondary)
                                .padding(14)
                                .background(
                                    Circle()
                                        .fill(AppColors.cardBackground)
                                        .shadow(color: AppColors.softCardShadow, radius: 10, x: 0, y: 3)
                                )
                        }
                    }
                    .padding(.horizontal, 4)
                    .opacity(appear ? 1 : 0)
                    .offset(y: appear ? 0 : 15)
                    
                    // BP Status Card — hero element
                    BPStatusCard(record: viewModel.latestRecord)
                        .opacity(appear ? 1 : 0)
                        .offset(y: appear ? 0 : 20)
                    
                    // Today's action items
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("今日待办")
                                .font(AppFonts.subtitle(20))
                                .foregroundColor(AppColors.textPrimary)
                            
                            Spacer()
                            
                            let completedCount = completedTasks
                            Text("\(completedCount)/2")
                                .font(AppFonts.body(14))
                                .foregroundColor(completedCount == 2 ? AppColors.success : AppColors.textTertiary)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule()
                                        .fill(completedCount == 2 ? AppColors.successLight : AppColors.tertiaryBackground)
                                )
                        }
                        
                        let morningRecorded = viewModel.todayRecords.contains { record in
                            Calendar.current.component(.hour, from: record.measuredAt) < 12
                        }
                        let eveningRecorded = viewModel.todayRecords.contains { record in
                            Calendar.current.component(.hour, from: record.measuredAt) >= 12
                        }
                        
                        ReminderCard(
                            icon: "sun.max.fill",
                            title: "早晨血压记录",
                            subtitle: morningRecorded ? "已完成" : "建议每天早晨测量",
                            isCompleted: morningRecorded,
                            color: AppColors.warning,
                            action: { if !morningRecorded { showRecordSheet = true } }
                        )
                        
                        ReminderCard(
                            icon: "moon.stars.fill",
                            title: "晚间血压记录",
                            subtitle: eveningRecorded ? "已完成" : "建议每天晚间测量",
                            isCompleted: eveningRecorded,
                            color: AppColors.info,
                            action: { if !eveningRecorded { showRecordSheet = true } }
                        )
                    }
                    .opacity(appear ? 1 : 0)
                    .offset(y: appear ? 0 : 25)
                    
                    // Today's records timeline
                    if !viewModel.todayRecords.isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("今日记录")
                                .font(AppFonts.subtitle(20))
                                .foregroundColor(AppColors.textPrimary)
                            
                            ForEach(Array(viewModel.todayRecords.enumerated()), id: \.element.id) { index, record in
                                TodayRecordRow(record: record)
                                    .opacity(appear ? 1 : 0)
                                    .offset(y: appear ? 0 : 15)
                                    .animation(
                                        .spring(response: 0.5, dampingFraction: 0.8)
                                            .delay(Double(index) * 0.08 + 0.4),
                                        value: appear
                                    )
                            }
                        }
                    }
                    
                    Spacer(minLength: 110)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
            }
            .background(AppColors.background)
            .refreshable {
                await viewModel.loadTodayData()
            }
        }
        .task {
            await viewModel.loadTodayData()
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1)) {
                appear = true
            }
        }
    }
    
    private var completedTasks: Int {
        var count = 0
        if viewModel.todayRecords.contains(where: { Calendar.current.component(.hour, from: $0.measuredAt) < 12 }) { count += 1 }
        if viewModel.todayRecords.contains(where: { Calendar.current.component(.hour, from: $0.measuredAt) >= 12 }) { count += 1 }
        return count
    }
    
    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 {
            return "早上好 ☀️"
        } else if hour < 18 {
            return "下午好 🌤"
        } else {
            return "晚上好 🌙"
        }
    }
    
    private var todayDateText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM月dd日 EEEE"
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: Date())
    }
}

// Today record row with color indicator
struct TodayRecordRow: View {
    let record: BloodPressureRecord
    
    var body: some View {
        HStack(spacing: 16) {
            // Color indicator bar
            RoundedRectangle(cornerRadius: 2)
                .fill(AppColors.bpLevelColor(record.bpLevel))
                .frame(width: 4, height: 44)
            
            VStack(alignment: .leading, spacing: 3) {
                Text(record.formattedTime)
                    .font(AppFonts.body(15))
                    .foregroundColor(AppColors.textSecondary)
                Text(record.bpLevel.displayText)
                    .font(AppFonts.caption(12))
                    .foregroundColor(AppColors.bpLevelColor(record.bpLevel))
            }
            
            Spacer()
            
            Text(record.formattedBP)
                .font(AppFonts.subtitle(22))
                .foregroundColor(AppColors.textPrimary)
            
            Text("mmHg")
                .font(AppFonts.caption(11))
                .foregroundColor(AppColors.textTertiary)
            
            // Heart rate pill
            HStack(spacing: 4) {
                Image(systemName: "heart.fill")
                    .font(.system(size: 10))
                Text("\(record.heartRate)")
                    .font(AppFonts.caption(13))
            }
            .foregroundColor(AppColors.danger.opacity(0.7))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                Capsule().fill(AppColors.dangerLight)
            )
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(AppColors.cardBackground)
                .shadow(color: AppColors.softCardShadow, radius: 8, x: 0, y: 3)
        )
    }
}
