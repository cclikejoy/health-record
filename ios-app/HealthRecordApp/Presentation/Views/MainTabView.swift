import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    @State private var showRecordSheet = false
    @State private var recordButtonScale: CGFloat = 1.0
    
    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                HomeView(showRecordSheet: $showRecordSheet)
                    .tag(0)
                
                HistoryView()
                    .tag(1)
                
                Color.clear
                    .tag(2)
                
                AnalysisView()
                    .tag(3)
                
                ProfileView()
                    .tag(4)
            }
            
            // Custom floating tab bar
            HStack(spacing: 0) {
                TabBarItem(icon: "house.fill", title: "首页", isSelected: selectedTab == 0)
                    .onTapGesture {
                        withAnimation(.spring(response: 0.3)) { selectedTab = 0 }
                    }
                
                TabBarItem(icon: "list.bullet.clipboard", title: "记录", isSelected: selectedTab == 1)
                    .onTapGesture {
                        withAnimation(.spring(response: 0.3)) { selectedTab = 1 }
                    }
                
                // Center record button — floating elevated design
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        recordButtonScale = 0.85
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                            recordButtonScale = 1.0
                        }
                        showRecordSheet = true
                    }
                }) {
                    ZStack {
                        // Outer glow ring
                        Circle()
                            .fill(AppColors.primary.opacity(0.15))
                            .frame(width: 76, height: 76)
                        
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [AppColors.primary, AppColors.primaryDark],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 64, height: 64)
                            .shadow(color: AppColors.primary.opacity(0.45), radius: 14, x: 0, y: 6)
                        
                        // Inner highlight
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [.white.opacity(0.3), .clear],
                                    startPoint: .top,
                                    endPoint: .center
                                )
                            )
                            .frame(width: 60, height: 60)
                        
                        Image(systemName: "plus")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .scaleEffect(recordButtonScale)
                    .offset(y: -24)
                }
                
                TabBarItem(icon: "chart.line.uptrend.xyaxis", title: "分析", isSelected: selectedTab == 3)
                    .onTapGesture {
                        withAnimation(.spring(response: 0.3)) { selectedTab = 3 }
                    }
                
                TabBarItem(icon: "person.fill", title: "我的", isSelected: selectedTab == 4)
                    .onTapGesture {
                        withAnimation(.spring(response: 0.3)) { selectedTab = 4 }
                    }
            }
            .padding(.horizontal, 12)
            .padding(.top, 14)
            .padding(.bottom, 22)
            .background(
                ZStack {
                    // Frosted glass effect
                    RoundedRectangle(cornerRadius: 28)
                        .fill(.ultraThinMaterial)
                    
                    RoundedRectangle(cornerRadius: 28)
                        .fill(AppColors.cardBackground.opacity(0.85))
                }
                .shadow(color: Color.black.opacity(0.08), radius: 20, x: 0, y: -6)
                .ignoresSafeArea(edges: .bottom)
            )
        }
        .sheet(isPresented: $showRecordSheet) {
            RecordView()
        }
    }
}

struct TabBarItem: View {
    let icon: String
    let title: String
    let isSelected: Bool
    
    var body: some View {
        VStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 21, weight: isSelected ? .semibold : .regular))
                .foregroundColor(isSelected ? AppColors.primary : AppColors.textTertiary)
                .scaleEffect(isSelected ? 1.1 : 1.0)
            
            Text(title)
                .font(AppFonts.caption(11))
                .foregroundColor(isSelected ? AppColors.primary : AppColors.textTertiary)
                .fontWeight(isSelected ? .medium : .regular)
        }
        .frame(maxWidth: .infinity)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}
