import SwiftUI
import Charts

struct AnalysisView: View {
    @StateObject private var viewModel = AnalysisViewModel()
    @State private var appear = false
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Period selector — pill style
                    HStack(spacing: 6) {
                        ForEach(TimePeriod.allCases, id: \.self) { period in
                            if period != .custom {
                                PeriodButton(
                                    title: period.rawValue,
                                    isSelected: viewModel.selectedPeriod == period
                                ) {
                                    withAnimation(.spring(response: 0.3)) {
                                        viewModel.selectedPeriod = period
                                    }
                                    Task { await viewModel.loadData() }
                                }
                            }
                        }
                    }
                    .padding(4)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(AppColors.tertiaryBackground)
                    )
                    .opacity(appear ? 1 : 0)
                    
                    // Trend chart card
                    if !viewModel.records.isEmpty {
                        VStack(alignment: .leading, spacing: 18) {
                            HStack {
                                Text("血压趋势")
                                    .font(AppFonts.subtitle(20))
                                    .foregroundColor(AppColors.textPrimary)
                                
                                Spacer()
                                
                                // Legend
                                HStack(spacing: 16) {
                                    LegendDot(color: AppColors.primary, label: "高压")
                                    LegendDot(color: AppColors.primaryLight, label: "低压")
                                }
                            }
                            
                            BPTrendChart(records: viewModel.records)
                                .frame(height: 220)
                        }
                        .padding(22)
                        .background(
                            RoundedRectangle(cornerRadius: 24)
                                .fill(AppColors.cardBackground)
                                .shadow(color: AppColors.softCardShadow, radius: 16, x: 0, y: 6)
                        )
                        .opacity(appear ? 1 : 0)
                        .offset(y: appear ? 0 : 20)
                    } else if !viewModel.isLoading {
                        // Empty state — warm illustration
                        VStack(spacing: 20) {
                            ZStack {
                                Circle()
                                    .fill(AppColors.secondaryBackground)
                                    .frame(width: 100, height: 100)
                                Image(systemName: "chart.line.uptrend.xyaxis")
                                    .font(.system(size: 40, weight: .light))
                                    .foregroundStyle(AppColors.warmGradient)
                            }
                            Text("暂无数据")
                                .font(AppFonts.subtitle(20))
                                .foregroundColor(AppColors.textSecondary)
                            Text("开始记录血压后这里会显示趋势图")
                                .font(AppFonts.body(15))
                                .foregroundColor(AppColors.textTertiary)
                        }
                        .padding(.vertical, 48)
                        .opacity(appear ? 1 : 0)
                    }
                    
                    // Statistics grid
                    if let stats = viewModel.stats, stats.totalRecords > 0 {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("统计概览")
                                .font(AppFonts.subtitle(20))
                                .foregroundColor(AppColors.textPrimary)
                            
                            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                                StatCard(
                                    title: "平均血压",
                                    value: "\(Int(stats.avgSystolic))/\(Int(stats.avgDiastolic))",
                                    unit: "mmHg",
                                    icon: "waveform.path.ecg",
                                    color: AppColors.primary
                                )
                                
                                StatCard(
                                    title: "平均心率",
                                    value: "\(Int(stats.avgHeartRate))",
                                    unit: "次/分",
                                    icon: "heart.fill",
                                    color: AppColors.danger
                                )
                                
                                StatCard(
                                    title: "最高收缩压",
                                    value: "\(stats.maxSystolic)",
                                    unit: "mmHg",
                                    icon: "arrow.up",
                                    color: AppColors.warning
                                )
                                
                                StatCard(
                                    title: "最低收缩压",
                                    value: "\(stats.minSystolic)",
                                    unit: "mmHg",
                                    icon: "arrow.down",
                                    color: AppColors.info
                                )
                            }
                        }
                        .opacity(appear ? 1 : 0)
                        .offset(y: appear ? 0 : 15)
                        
                        // Trend & recommendation card
                        VStack(alignment: .leading, spacing: 14) {
                            HStack(spacing: 10) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(trendColor(stats.trend).opacity(0.12))
                                        .frame(width: 36, height: 36)
                                    Image(systemName: trendIcon(stats.trend))
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(trendColor(stats.trend))
                                }
                                
                                Text("趋势：\(stats.trend)")
                                    .font(AppFonts.subtitle(18))
                                    .foregroundColor(AppColors.textPrimary)
                            }
                            
                            Text(stats.recommendation)
                                .font(AppFonts.body(17))
                                .foregroundColor(AppColors.textSecondary)
                                .lineSpacing(4)
                        }
                        .padding(20)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(AppColors.secondaryBackground)
                        )
                        .opacity(appear ? 1 : 0)
                        
                        // Record count tag
                        HStack {
                            Spacer()
                            Text("共 \(stats.totalRecords) 条记录")
                                .font(AppFonts.caption(13))
                                .foregroundColor(AppColors.textTertiary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(
                                    Capsule().fill(AppColors.tertiaryBackground)
                                )
                        }
                    }
                    
                    Spacer(minLength: 110)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
            }
            .background(AppColors.background)
            .navigationTitle("数据分析")
        }
        .task {
            await viewModel.loadData()
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1)) {
                appear = true
            }
        }
    }
    
    private func trendIcon(_ trend: String) -> String {
        switch trend {
        case "上升趋势": return "arrow.up.right"
        case "下降趋势": return "arrow.down.right"
        case "保持平稳": return "arrow.right"
        default: return "minus"
        }
    }
    
    private func trendColor(_ trend: String) -> Color {
        switch trend {
        case "上升趋势": return AppColors.danger
        case "下降趋势": return AppColors.success
        case "保持平稳": return AppColors.info
        default: return AppColors.textTertiary
        }
    }
}

// Legend dot component
struct LegendDot: View {
    let color: Color
    let label: String
    
    var body: some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label)
                .font(AppFonts.caption(12))
                .foregroundColor(AppColors.textTertiary)
        }
    }
}

// Period selector pill button
struct PeriodButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(AppFonts.body(16))
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundColor(isSelected ? .white : AppColors.textSecondary)
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isSelected ? AppColors.primary : Color.clear)
                        .shadow(
                            color: isSelected ? AppColors.primary.opacity(0.3) : .clear,
                            radius: 6, x: 0, y: 3
                        )
                )
        }
        .frame(maxWidth: .infinity)
        .animation(.spring(response: 0.3), value: isSelected)
    }
}

// Enhanced stat card
struct StatCard: View {
    let title: String
    let value: String
    let unit: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(title)
                    .font(AppFonts.caption(13))
                    .foregroundColor(AppColors.textTertiary)
                Spacer()
                Image(systemName: icon)
                    .font(.system(size: 13))
                    .foregroundColor(color.opacity(0.6))
            }
            
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(value)
                    .font(AppFonts.subtitle(24))
                    .fontWeight(.bold)
                    .foregroundColor(AppColors.textPrimary)
                
                Text(unit)
                    .font(AppFonts.caption(11))
                    .foregroundColor(AppColors.textTertiary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 18)
                    .fill(AppColors.cardBackground)
                
                // Subtle color accent at top
                VStack {
                    RoundedRectangle(cornerRadius: 18)
                        .fill(color.opacity(0.06))
                        .frame(height: 3)
                    Spacer()
                }
            }
            .shadow(color: AppColors.softCardShadow, radius: 8, x: 0, y: 3)
        )
    }
}

// Blood pressure trend chart
struct BPTrendChart: View {
    let records: [BloodPressureRecord]
    
    var body: some View {
        if #available(iOS 16.0, *) {
            Chart {
                // Normal range area
                RectangleMark(
                    yStart: .value("Min", 90),
                    yEnd: .value("Max", 120)
                )
                .foregroundStyle(AppColors.success.opacity(0.06))
                
                // Systolic line
                ForEach(records) { record in
                    LineMark(
                        x: .value("时间", record.measuredAt),
                        y: .value("收缩压", record.systolic)
                    )
                    .foregroundStyle(AppColors.primary)
                    .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round))
                    .interpolationMethod(.catmullRom)
                    .symbol {
                        Circle()
                            .fill(AppColors.primary)
                            .frame(width: 7, height: 7)
                            .shadow(color: AppColors.primary.opacity(0.3), radius: 3)
                    }
                }
                
                // Diastolic line
                ForEach(records) { record in
                    LineMark(
                        x: .value("时间", record.measuredAt),
                        y: .value("舒张压", record.diastolic)
                    )
                    .foregroundStyle(AppColors.primaryLight)
                    .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round))
                    .interpolationMethod(.catmullRom)
                    .symbol {
                        Circle()
                            .fill(AppColors.primaryLight)
                            .frame(width: 6, height: 6)
                    }
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading) { _ in
                    AxisValueLabel()
                        .font(AppFonts.caption(11))
                        .foregroundStyle(AppColors.textTertiary)
                    AxisGridLine()
                        .foregroundStyle(AppColors.tertiaryBackground)
                }
            }
            .chartXAxis {
                AxisMarks { _ in
                    AxisValueLabel(format: .dateTime.day().month())
                        .font(AppFonts.caption(10))
                        .foregroundStyle(AppColors.textTertiary)
                }
            }
            .chartPlotStyle { plotArea in
                plotArea
                    .background(Color.clear)
            }
        } else {
            Text("需要 iOS 16 以上版本查看图表")
                .font(AppFonts.body(16))
                .foregroundColor(AppColors.textTertiary)
        }
    }
}
