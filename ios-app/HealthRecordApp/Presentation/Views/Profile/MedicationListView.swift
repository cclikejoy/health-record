import SwiftUI

struct MedicationListView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = MedicationListViewModel()
    @State private var showAddSheet = false
    @State private var appear = false
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    if viewModel.medications.isEmpty && !viewModel.isLoading {
                        // Empty state
                        VStack(spacing: 20) {
                            ZStack {
                                Circle()
                                    .fill(AppColors.secondaryBackground)
                                    .frame(width: 100, height: 100)
                                Image(systemName: "pills.fill")
                                    .font(.system(size: 40, weight: .light))
                                    .foregroundStyle(AppColors.calmGradient)
                            }
                            Text("还没有添加药物哦")
                                .font(AppFonts.subtitle(20))
                                .foregroundColor(AppColors.textSecondary)
                            Text("点击下方按钮添加常用药物")
                                .font(AppFonts.body(15))
                                .foregroundColor(AppColors.textTertiary)
                        }
                        .padding(.top, 60)
                        .opacity(appear ? 1 : 0)
                    }
                    
                    ForEach(Array(viewModel.medications.enumerated()), id: \.element.id) { index, med in
                        MedicationCard(medication: med)
                            .opacity(appear ? 1 : 0)
                            .offset(y: appear ? 0 : 10)
                            .animation(
                                .spring(response: 0.4, dampingFraction: 0.8)
                                    .delay(Double(index) * 0.06),
                                value: appear
                            )
                    }
                    
                    LargeButton(
                        title: "添加药物",
                        icon: "plus.circle.fill",
                        color: AppColors.success
                    ) {
                        showAddSheet = true
                    }
                    .padding(.top, 8)
                    
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
            }
            .background(AppColors.background)
            .navigationTitle("药物管理")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成") { dismiss() }
                        .font(AppFonts.body(18))
                        .fontWeight(.semibold)
                        .foregroundColor(AppColors.primary)
                }
            }
            .sheet(isPresented: $showAddSheet) {
                AddMedicationView {
                    Task { await viewModel.loadMedications() }
                }
            }
        }
        .task {
            await viewModel.loadMedications()
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1)) {
                appear = true
            }
        }
    }
}

struct MedicationCard: View {
    let medication: Medication
    @State private var isPressed = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(medication.name)
                        .font(AppFonts.subtitle(20))
                        .foregroundColor(AppColors.textPrimary)
                    Text(medication.dosage)
                        .font(AppFonts.body(16))
                        .foregroundColor(AppColors.textSecondary)
                }
                
                Spacer()
                
                Text(medication.frequencyText)
                    .font(AppFonts.caption(13))
                    .fontWeight(.medium)
                    .foregroundColor(AppColors.primary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(
                        Capsule().fill(AppColors.primary.opacity(0.1))
                    )
            }
            
            if !medication.reminders.isEmpty {
                HStack(spacing: 8) {
                    Image(systemName: "bell.fill")
                        .font(.system(size: 12))
                        .foregroundColor(AppColors.warning)
                    
                    Text(medication.reminders.map { $0.reminderTime }.joined(separator: "、"))
                        .font(AppFonts.caption(14))
                        .foregroundColor(AppColors.textTertiary)
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(AppColors.warningLight.opacity(0.5))
                )
            }
            
            if let notes = medication.notes, !notes.isEmpty {
                Text(notes)
                    .font(AppFonts.caption(14))
                    .foregroundColor(AppColors.textTertiary)
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(AppColors.cardBackground)
                .shadow(color: AppColors.softCardShadow, radius: 10, x: 0, y: 3)
        )
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.spring(response: 0.25), value: isPressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}

@MainActor
class MedicationListViewModel: ObservableObject {
    @Published var medications: [Medication] = []
    @Published var isLoading = false
    
    func loadMedications() async {
        isLoading = true
        do {
            medications = try await APIClient.shared.request(endpoint: "/medications")
        } catch {
            // Handle error silently
        }
        isLoading = false
    }
}
