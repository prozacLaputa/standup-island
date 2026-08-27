import AppKit
import Foundation
import StandUpIslandCore

@MainActor
final class ReminderManager: ObservableObject {
    let settings: AppSettings

    @Published private(set) var nextReminder: Date?
    @Published private(set) var lastReminder: Date?
    @Published private(set) var currentMessage = ReminderMessage.next(after: nil)

    private let island = IslandPanelController()
    private let settingsWindow = SettingsWindowController()
    private let recoveryPolicy = ReminderRecoveryPolicy()
    private var timer: Timer?
    private var snoozedReminder: Date?
    private var workspaceObservers: [NSObjectProtocol] = []
    private var unavailableReasons: Set<UnavailableReason> = []

    private enum UnavailableReason: Hashable {
        case screen
        case system
        case session
    }

    init(settings: AppSettings) {
        self.settings = settings
        settings.onChange = { [weak self] in
            self?.reschedule()
        }
        observeUserAvailability()
        startTimer()
        reschedule()
    }

    var nextReminderText: String {
        guard settings.isEnabled else { return "提醒已暂停" }
        guard let nextReminder else { return "暂无可用提醒时段" }
        if let snoozedReminder {
            return "已延后至 \(Self.timeFormatter.string(from: snoozedReminder)) · 准点仍是 \(Self.timeFormatter.string(from: nextReminder))"
        }
        return "下次准点：\(Self.dateFormatter.string(from: nextReminder))"
    }

    func triggerNow() {
        showIsland(updateSchedule: false, isPreview: true)
    }

    func triggerCatchUpPreview() {
        showIsland(updateSchedule: false, isPreview: true, message: .catchUp)
    }

    func openSettings() {
        settingsWindow.show(manager: self)
    }

    func reschedule(from date: Date = .now) {
        guard settings.isEnabled else {
            nextReminder = nil
            snoozedReminder = nil
            return
        }
        nextReminder = settings.schedule.nextReminder(after: date)
    }

    private func startTimer() {
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    private func tick(now: Date = .now, isReturning: Bool = false) {
        guard settings.isEnabled else { return }
        guard unavailableReasons.isEmpty else { return }

        if let snoozedReminder {
            let decision = recoveryPolicy.decision(
                scheduledAt: snoozedReminder,
                now: now,
                isUserAvailable: true,
                isReturning: isReturning
            )
            switch decision {
            case .remindNow, .catchUp:
                self.snoozedReminder = nil
                advanceRegularScheduleIfOverdue(now: now)
                showIsland(
                    updateSchedule: false,
                    message: decision == .catchUp ? .catchUp : nil,
                    now: now
                )
                return
            case .skip:
                self.snoozedReminder = nil
            case .wait, .deferUntilReturn:
                break
            }
        }

        guard settings.schedule.isActive(at: now) else {
            reschedule(from: now)
            return
        }
        guard let nextReminder else {
            reschedule(from: now)
            return
        }
        let decision = recoveryPolicy.decision(
            scheduledAt: nextReminder,
            now: now,
            isUserAvailable: true,
            isReturning: isReturning
        )
        switch decision {
        case .remindNow:
            showIsland(updateSchedule: true, now: now)
        case .catchUp:
            showIsland(updateSchedule: true, message: .catchUp, now: now)
        case .skip:
            reschedule(from: now)
        case .wait, .deferUntilReturn:
            return
        }
    }

    private func showIsland(
        updateSchedule: Bool,
        isPreview: Bool = false,
        message: ReminderMessage? = nil,
        now: Date = .now
    ) {
        if !isPreview {
            lastReminder = now
        }
        currentMessage = message ?? ReminderMessage.next(after: currentMessage.id)
        if updateSchedule {
            nextReminder = settings.schedule.nextReminder(after: now)
        }

        island.present(
            message: currentMessage,
            appearance: settings.appearance,
            isPreview: isPreview,
            autoDismissAfter: settings.displayPolicy.autoDismissDelay,
            onComplete: {},
            onSnooze: { [weak self] in
                guard !isPreview else { return }
                self?.snoozedReminder = Date().addingTimeInterval(10 * 60)
                self?.objectWillChange.send()
            }
        )
    }

    private func advanceRegularScheduleIfOverdue(now: Date) {
        guard let nextReminder, nextReminder <= now else { return }
        self.nextReminder = settings.schedule.nextReminder(after: now)
    }

    private func observeUserAvailability() {
        let center = NSWorkspace.shared.notificationCenter
        observe(center, name: NSWorkspace.screensDidSleepNotification) { manager in
            manager.markUnavailable(.screen)
        }
        observe(center, name: NSWorkspace.willSleepNotification) { manager in
            manager.markUnavailable(.system)
        }
        observe(center, name: NSWorkspace.sessionDidResignActiveNotification) { manager in
            manager.markUnavailable(.session)
        }
        observe(center, name: NSWorkspace.screensDidWakeNotification) { manager in
            manager.markAvailable(.screen)
        }
        observe(center, name: NSWorkspace.didWakeNotification) { manager in
            manager.markAvailable(.system)
        }
        observe(center, name: NSWorkspace.sessionDidBecomeActiveNotification) { manager in
            manager.markAvailable(.session)
        }
    }

    private func observe(
        _ center: NotificationCenter,
        name: Notification.Name,
        action: @escaping @MainActor (ReminderManager) -> Void
    ) {
        let token = center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                action(self)
            }
        }
        workspaceObservers.append(token)
    }

    private func markUnavailable(_ reason: UnavailableReason) {
        unavailableReasons.insert(reason)
    }

    private func markAvailable(_ reason: UnavailableReason, now: Date = .now) {
        let wasUnavailable = !unavailableReasons.isEmpty
        unavailableReasons.remove(reason)
        guard wasUnavailable, unavailableReasons.isEmpty else { return }
        tick(now: now, isReturning: true)
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "EEE HH:mm"
        return formatter
    }()

    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "HH:mm"
        return formatter
    }()
}
