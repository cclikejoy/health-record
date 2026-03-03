import SwiftUI

struct BPStatusCard: View {
    let record: BloodPressureRecord?
    @State private var appear = false
    
    var body: some View {
        VStack(spacing: 0) {
            if let record = record {
                // Header row
                HStack {
                    Text("今日血压")
                        .font(AppFonts.subtitle(18))
                        .foregroundColor(.white.opacity(0.85))
                    Spacer()
                    HStack(spacing: 6) {
                        Circle()
                            .fill(.white)
                            .frame(width: 6, height: 6)
                        Text(record.bpLevel.displayText)
                            .font(AppFonts.body(14))
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(Capsule().fill(.white.opacity(0.2)))
                    .foregroundColor(.white)
                }
                .padding(.bottom, 20)
                
                // Large BP numbers
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text("\(record.systolic)")
                        .font(AppFonts.largeNumber(60))
                    Text("/")
                        .font(AppFonts.title(28))
                        .opacity(0.5)
                        .padding(.horizontal, 2)
                    Text("\(record.diastolic)")
                        .font(AppFonts.largeNumber(60))
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("mmHg")
                            .font(AppFonts.caption(12))
                            .opacity(0.6)
                    }
                    .padding(.leading, 6)
                    .padding(.bottom, 8)
                }
                .foregroundColor(.white)
                .padding(.bottom, 16)
                
                // Divider
                Rectangle()
                    .fill(.white.opacity(0.15))
                    .frame(height: 1)
                    .padding(.bottom, 16)
                
                // Bottom info row
                HStack(spacing: 28) {
                    HStack(spacing: 8) {
                        Image(systemName: "heart.fill")
                            .font(.system(size: 15))
                            .symbolEffect(.pulse, options: .repeating, value: appear)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("心率")
                                .font(AppFonts.caption(11))
                                .opacity(0.6)
                            Text("\(record.heartRate) 次/分")
                                .font(AppFonts.body(15))
                        }
                    }
                    
                    HStack(spacing: 8) {
                        Image(systemName: "clock.fill")
                            .font(.system(size: 15))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("测量时间")
                                .font(AppFonts.caption(11))
                                .opacity(0.6)
                            Text(record.formattedTime)
                                .font(AppFonts.body(15))
                        }
                    }
                    
                    Spacer()
                }
                .foregroundColor(.white.opacity(0.85))
            } else {
                // Empty state
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(.white.opacity(0.1))
                            .frame(width: 72, height: 72)
                        Image(systemName: "heart.text.square")
                            .font(.system(size: 32, weight: .light))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    
                    Text("今天还没有测量哦")
                        .font(AppFonts.subtitle(20))
                        .foregroundColor(.white.opacity(0.9))
                    
                    Text("点击下方按钮开始记录吧")
                        .font(AppFonts.caption(15))
                        .foregroundColor(.white.opacity(0.5))
                }
                .padding(.vertical, 12)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 28)
                    .fill(cardGradient)
                
                // Decorative circle overlays
                Circle()
                    .fill(.white.opacity(0.06))
                    .frame(width: 120, height: 120)
                    .offset(x: 100, y: -40)
                
                Circle()
                    .fill(.white.opacity(0.04))
                    .frame(width: 80, height: 80)
                    .offset(x: -110, y: 50)
            }
            .clipShape(RoundedRectangle(cornerRadius: 28))
            .shadow(color: cardShadowColor.opacity(0.35), radius: 20, x: 0, y: 10)
        )
        .onAppear { appear = true }
    }
    
    private var cardGradient: LinearGradient {
        AppColors.bpLevelGradient(record?.bpLevel ?? .normal)
    }
    
    private var cardShadowColor: Color {
        AppColors.bpLevelColor(record?.bpLevel ?? .normal)
    }
}
