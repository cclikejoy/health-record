import SwiftUI

struct HistoryView: View {
    @StateObject private var viewModel = HistoryViewModel()
    @State private var appear = false
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 12) {
                    if viewModel.isLoading && viewModel.records.isEmpty {
                        ForEach(0..<5, id: \.self) { index in
                            RoundedRectangle(cornerRadius: 18)
                                .fill(AppColors.cardBackground)
                                .frame(height: 80)
                                .shimmer()
                                .opacity(appear ? 1 : 0)
                                .animation(.easeOut.delay(Double(index) * 0.06), value: appear)
                        }
                    } else if viewModel.records.isEmpty {
                        // Empty state
                        VStack(spacing: 20) {
                            ZStack {
                                Circle()
                                    .fill(AppColors.secondaryBackground)
                                    .frame(width: 100, height: 100)
                                Image(systemName: "doc.text.magnifyingglass")
                                    .font(.system(size: 40, weight: .light))
                                    .foregroundStyle(AppColors.warmGradient)
                            }
                            Text("还没有血压记录哦")
                                .font(AppFonts.subtitle(20))
                                .foregroundColor(AppColors.textSecondary)
                            Text("点击中间的 + 按钮开始记录")
                                .font(AppFonts.body(15))
                                .foregroundColor(AppColors.textTertiary)
                        }
                        .padding(.top, 80)
                        .opacity(appear ? 1 : 0)
                    } else {
                        ForEach(Array(groupedRecords.enumerated()), id: \.element.key) { groupIndex, group in
                            Section {
                                ForEach(Array(group.value.enumerated()), id: \.element.id) { itemIndex, record in
                                    HistoryRecordRow(record: record)
                                        .opacity(appear ? 1 : 0)
                                        .offset(y: appear ? 0 : 10)
                                        .animation(
                                            .spring(response: 0.4, dampingFraction: 0.8)
                                                .delay(Double(groupIndex * 3 + itemIndex) * 0.04),
                                            value: appear
                                        )
                                }
                            } header: {
                                HStack {
                                    Text(group.key)
                                        .font(AppFonts.body(15))
                                        .foregroundColor(AppColors.textTertiary)
                                    
                                    Rectangle()
                                        .fill(AppColors.tertiaryBackground)
                                        .frame(height: 1)
                                }
                                .padding(.top, 12)
                                .padding(.bottom, 4)
                            }
                        }
                        
                        if viewModel.hasMore {
                            HStack {
                                ProgressView()
                                    .tint(AppColors.primary)
                                Text("加载更多...")
                                    .font(AppFonts.caption(14))
                                    .foregroundColor(AppColors.textTertiary)
                            }
                            .padding()
                            .onAppear {
                                Task { await viewModel.loadMore() }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 110)
            }
            .background(AppColors.background)
            .navigationTitle("历史记录")
            .refreshable {
                await viewModel.refresh()
            }
        }
        .task {
            await viewModel.loadRecords()
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1)) {
                appear = true
            }
        }
    }
    
    private var groupedRecords: [(key: String, value: [BloodPressureRecord])] {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM月dd日"
        formatter.locale = Locale(identifier: "zh_CN")
        
        let grouped = Dictionary(grouping: viewModel.records) { record in
            formatter.string(from: record.measuredAt)
        }
        
        return grouped.sorted { a, b in
            viewModel.records.first { formatter.string(from: $0.measuredAt) == a.key }?.measuredAt ?? Date() >
            viewModel.records.first { formatter.string(from: $0.measuredAt) == b.key }?.measuredAt ?? Date()
        }
    }
}

struct HistoryRecordRow: View {
    let record: BloodPressureRecord
    @State private var isPressed = false
    
    var body: some View {
        HStack(spacing: 16) {
            // Color indicator bar
            RoundedRectangle(cornerRadius: 2.5)
                .fill(AppColors.bpLevelColor(record.bpLevel))
                .frame(width: 4, height: 48)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(record.formattedTime)
                    .font(AppFonts.body(16))
                    .foregroundColor(AppColors.textSecondary)
                if let notes = record.notes, !notes.isEmpty {
                    Text(notes)
                        .font(AppFonts.caption(13))
                        .foregroundColor(AppColors.textTertiary)
                        .lineLimit(1)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(record.formattedBP)
                    .font(AppFonts.subtitle(22))
                    .fontWeight(.semibold)
                    .foregroundColor(AppColors.textPrimary)
                
                HStack(spacing: 5) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 10))
                    Text("\(record.heartRate) 次/分")
                        .font(AppFonts.caption(13))
                }
                .foregroundColor(AppColors.danger.opacity(0.6))
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(AppColors.cardBackground)
                .shadow(color: AppColors.softCardShadow, radius: 8, x: 0, y: 3)
        )
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.spring(response: 0.25, dampingFraction: 0.7), value: isPressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}

struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = -200
    
    func body(content: Content) -> some View {
        content
            .overlay(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.clear,
                        Color.white.opacity(0.5),
                        Color.clear,
                    ]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .offset(x: phase)
                .onAppear {
                    withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                        phase = 400
                    }
                }
            )
            .clipped()
    }
}

extension View {
    func shimmer() -> some View {
        modifier(ShimmerModifier())
    }
}
