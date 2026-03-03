import Foundation
import UserNotifications

class NotificationManager {
    static let shared = NotificationManager()
    private init() {}
    
    func requestAuthorization() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])
            return granted
        } catch {
            return false
        }
    }
    
    func scheduleBPReminder(hour: Int, minute: Int, identifier: String, title: String = "该量血压啦", body: String = "记得测量血压，保持健康好习惯！") {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.categoryIdentifier = "BP_REMINDER"
        
        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request)
    }
    
    func scheduleMedicationReminder(hour: Int, minute: Int, medicationName: String, dosage: String, identifier: String) {
        let content = UNMutableNotificationContent()
        content.title = "该吃药啦"
        content.body = "\(medicationName) \(dosage) — 记得按时服药哦！"
        content.sound = .default
        content.categoryIdentifier = "MEDICATION_REMINDER"
        
        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request)
    }
    
    func removeReminder(identifier: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }
    
    func removeAllReminders() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
    
    func setupDefaultBPReminders() {
        scheduleBPReminder(hour: 7, minute: 0, identifier: "bp_morning", title: "早上好 ☀️", body: "该量血压啦，记得测量血压哦！")
        scheduleBPReminder(hour: 19, minute: 0, identifier: "bp_evening", title: "晚上好 🌙", body: "该量血压啦，别忘了晚间测量！")
    }
}
