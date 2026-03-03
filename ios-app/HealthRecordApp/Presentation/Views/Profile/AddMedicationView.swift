import SwiftUI

struct AddMedicationView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var dosage = ""
    @State private var frequency = "daily"
    @State private var notes = ""
    @State private var reminderTimes: [Date] = [
        Calendar.current.date(from: DateComponents(hour: 8, minute: 0)) ?? Date()
    ]
    @State private var isSaving = false
    @State private var errorMessage: String?
    @State private var appear = false
    
    let onSaved: () -> Void
    
    let frequencies = [
        ("daily", "每天"),
        ("alternate", "隔天"),
        ("weekly", "每周"),
    ]
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Header illustration
                    ZStack {
                        Circle()
                            .fill(AppColors.successLight)
                            .frame(width: 64, height: 64)
                        Image(systemName: "pills.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(AppColors.calmGradient)
                    }
                    .opacity(appear ? 1 : 0)
                    .scaleEffect(appear ? 1 : 0.8)
                    
                    // Name
                    FormInputField(title: "药物名称", placeholder: "如：氨氯地平", text: $name, icon: "pills")
                        .opacity(appear ? 1 : 0)
                        .offset(y: appear ? 0 : 10)
                    
                    // Dosage
                    FormInputField(title: "剂量", placeholder: "如：5mg", text: $dosage, icon: "scalemass")
                        .opacity(appear ? 1 : 0)
                        .offset(y: appear ? 0 : 10)
                    
                    // Frequency
                    VStack(alignment: .leading, spacing: 10) {
                        Text("服用频次")
                            .font(AppFonts.body(18))
                            .foregroundColor(AppColors.textSecondary)
                        
                        HStack(spacing: 10) {
                            ForEach(frequencies, id: \.0) { freq in
                                Button(action: {
                                    withAnimation(.spring(response: 0.3)) { frequency = freq.0 }
                                }) {
                                    Text(freq.1)
                                        .font(AppFonts.body(17))
                                        .fontWeight(frequency == freq.0 ? .semibold : .regular)
                                        .foregroundColor(frequency == freq.0 ? .white : AppColors.textSecondary)
                                        .padding(.horizontal, 20)
                                        .padding(.vertical, 14)
                                        .background(
                                            RoundedRectangle(cornerRadius: 14)
                                                .fill(frequency == freq.0 ? AppColors.primary : AppColors.cardBackground)
                                                .shadow(
                                                    color: frequency == freq.0 ? AppColors.primary.opacity(0.3) : AppColors.softCardShadow,
                                                    radius: 6, x: 0, y: 3
                                                )
                                        )
                                }
                                .frame(maxWidth: .infinity)
                            }
                        }
                    }
                    .opacity(appear ? 1 : 0)
                    
                    // Reminder times
                    VStack(alignment: .leading, spacing: 14) {
                        Text("提醒时间")
                            .font(AppFonts.body(18))
                            .foregroundColor(AppColors.textSecondary)
                        
                        ForEach(reminderTimes.indices, id: \.self) { index in
                            HStack {
                                Image(systemName: "bell.fill")
                                    .font(.system(size: 16))
                                    .foregroundColor(AppColors.warning)
                                    .padding(.leading, 4)
                                
                                DatePicker("", selection: $reminderTimes[index], displayedComponents: .hourAndMinute)
                                    .labelsHidden()
                                    .scaleEffect(1.05, anchor: .leading)
                                
                                Spacer()
                                
                                if reminderTimes.count > 1 {
                                    Button(action: {
                                        withAnimation { reminderTimes.remove(at: index) }
                                    }) {
                                        Image(systemName: "minus.circle.fill")
                                            .font(.system(size: 24))
                                            .foregroundColor(AppColors.danger.opacity(0.7))
                                    }
                                }
                            }
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(AppColors.cardBackground)
                                    .shadow(color: AppColors.softCardShadow, radius: 6, x: 0, y: 2)
                            )
                        }
                        
                        Button(action: {
                            withAnimation { reminderTimes.append(Date()) }
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: "plus.circle.fill")
                                Text("添加提醒时间")
                            }
                            .font(AppFonts.body(16))
                            .foregroundColor(AppColors.primary)
                            .padding(.vertical, 4)
                        }
                    }
                    .opacity(appear ? 1 : 0)
                    
                    // Notes
                    FormInputField(title: "备注（选填）", placeholder: "如：饭后服用", text: $notes, icon: "note.text")
                        .opacity(appear ? 1 : 0)
                    
                    if let error = errorMessage {
                        HStack(spacing: 8) {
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
                    
                    LargeButton(
                        title: "保存药物",
                        icon: "checkmark.circle.fill",
                        color: AppColors.success,
                        isLoading: isSaving
                    ) {
                        Task { await save() }
                    }
                    .disabled(name.isEmpty || dosage.isEmpty)
                    .opacity(name.isEmpty || dosage.isEmpty ? 0.45 : 1)
                    
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)
            }
            .background(AppColors.background)
            .navigationTitle("添加药物")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") { dismiss() }
                        .font(AppFonts.body(18))
                        .foregroundColor(AppColors.textSecondary)
                }
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1)) {
                appear = true
            }
        }
    }
    
    private func save() async {
        isSaving = true
        errorMessage = nil
        
        struct ReminderInput: Encodable {
            let reminder_time: String
            let is_enabled: Bool
        }
        
        struct MedRequest: Encodable {
            let name: String
            let dosage: String
            let frequency: String
            let notes: String?
            let reminders: [ReminderInput]
        }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        
        let reminders = reminderTimes.map { time in
            ReminderInput(reminder_time: formatter.string(from: time), is_enabled: true)
        }
        
        let request = MedRequest(
            name: name,
            dosage: dosage,
            frequency: frequency,
            notes: notes.isEmpty ? nil : notes,
            reminders: reminders
        )
        
        do {
            let _: Medication = try await APIClient.shared.request(
                endpoint: "/medications",
                method: "POST",
                body: request
            )
            
            for time in reminderTimes {
                let hour = Calendar.current.component(.hour, from: time)
                let minute = Calendar.current.component(.minute, from: time)
                NotificationManager.shared.scheduleMedicationReminder(
                    hour: hour,
                    minute: minute,
                    medicationName: name,
                    dosage: dosage,
                    identifier: "med_\(name)_\(hour)_\(minute)"
                )
            }
            
            onSaved()
            dismiss()
        } catch {
            withAnimation { errorMessage = error.localizedDescription }
        }
        
        isSaving = false
    }
}

// Reusable form input field with icon
struct FormInputField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    var icon: String = ""
    var keyboardType: UIKeyboardType = .default
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(AppFonts.body(18))
                .foregroundColor(AppColors.textSecondary)
            
            HStack(spacing: 12) {
                if !icon.isEmpty {
                    Image(systemName: icon)
                        .font(.system(size: 17))
                        .foregroundColor(AppColors.textTertiary)
                }
                TextField(placeholder, text: $text)
                    .font(AppFonts.body(20))
                    .keyboardType(keyboardType)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(AppColors.cardBackground)
                    .shadow(color: AppColors.softCardShadow, radius: 8, x: 0, y: 2)
            )
        }
    }
}
