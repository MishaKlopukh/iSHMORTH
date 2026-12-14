import Foundation
import Shmorth
import UserNotifications

@MainActor
final class ShmorthNotificationManager: NSObject, UNUserNotificationCenterDelegate {
    static let shared = ShmorthNotificationManager()

    private override init() {
        super.init()
    }

    func configure() {
        UNUserNotificationCenter.current().delegate = self
    }

    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    func schedule(title: String, body: String, delaySeconds: TimeInterval?) {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            let send = {
                let content = UNMutableNotificationContent()
                content.title = title
                content.body = body
                content.sound = .default

                let trigger: UNNotificationTrigger?
                if let delaySeconds, delaySeconds > 0 {
                    trigger = UNTimeIntervalNotificationTrigger(
                        timeInterval: max(0.1, delaySeconds),
                        repeats: false
                    )
                } else {
                    trigger = nil
                }

                let request = UNNotificationRequest(
                    identifier: UUID().uuidString,
                    content: content,
                    trigger: trigger
                )
                center.add(request)
            }

            switch settings.authorizationStatus {
            case .authorized, .provisional, .ephemeral:
                send()
            case .notDetermined:
                center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
                    if granted {
                        send()
                    }
                }
            case .denied:
                break
            @unknown default:
                break
            }
        }
    }

    func cancelAll() {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        center.removeAllDeliveredNotifications()
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound, .list])
    }
}

@MainActor
func registerShmorthNotificationPrimitives(on vm: ShmorthVM) {
    let savedCurrent = vm.rawContext.pointee.current
    vm.rawContext.pointee.current = nil
    let vocabVoc = vm.vocab(named: "VOCABULARY")
    vm.rawContext.pointee.current = vocabVoc?.raw ?? savedCurrent
    let notifyOpt = vm.vocab(named: "NOTIFY")
    if let head = vocabVoc?.raw.pointee.head, head.pointee.doc == nil {
        head.pointee.doc = UnsafePointer(strdup("( -- ) Local notification primitives"))
    }
    vm.rawContext.pointee.current = savedCurrent
    guard let notify = notifyOpt else { return }

    let manager = ShmorthNotificationManager.shared

    vm.define("AUTH", doc: "( -- ) Request notification permission", in: notify) { _ in
        MainActor.assumeIsolated {
            manager.requestAuthorization()
        }
    }

    vm.define("SEND", doc: "( title body -- ) Send a local notification immediately", in: notify) { vm in
        let body = try vm.popString()
        let title = try vm.popString()
        MainActor.assumeIsolated {
            manager.schedule(title: title, body: body, delaySeconds: nil)
        }
    }

    vm.define("AFTER", doc: "( title body fsec -- ) Schedule a local notification after fsec seconds", in: notify) { vm in
        let seconds = try vm.popReal()
        let body = try vm.popString()
        let title = try vm.popString()
        MainActor.assumeIsolated {
            manager.schedule(title: title, body: body, delaySeconds: seconds)
        }
    }

    vm.define("CANCEL-ALL", doc: "( -- ) Remove all pending and delivered notifications", in: notify) { _ in
        MainActor.assumeIsolated {
            manager.cancelAll()
        }
    }
}
