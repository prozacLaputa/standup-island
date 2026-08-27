import Foundation
import StandUpIslandCore

@MainActor
final class AppSettings: ObservableObject {
    private enum Key {
        static let isEnabled = "isEnabled"
        static let intervalMinutes = "intervalMinutes"
        static let activeWeekdays = "activeWeekdays"
        static let startMinuteOfDay = "startMinuteOfDay"
        static let endMinuteOfDay = "endMinuteOfDay"
        static let appearance = "appearance"
    }

    private let defaults: UserDefaults
    var onChange: (() -> Void)?
    var onAppearanceChange: ((AppAppearance) -> Void)?

    @Published var isEnabled: Bool {
        didSet { saveAndNotify() }
    }

    @Published var intervalMinutes: Int {
        didSet {
            intervalMinutes = min(max(intervalMinutes, 5), 240)
            saveAndNotify()
        }
    }

    @Published var activeWeekdays: Set<Int> {
        didSet { saveAndNotify() }
    }

    @Published var startMinuteOfDay: Int {
        didSet {
            startMinuteOfDay = min(max(startMinuteOfDay, 0), 23 * 60 + 50)
            if endMinuteOfDay <= startMinuteOfDay {
                endMinuteOfDay = min(startMinuteOfDay + 60, 23 * 60 + 55)
            }
            saveAndNotify()
        }
    }

    @Published var endMinuteOfDay: Int {
        didSet {
            endMinuteOfDay = min(max(endMinuteOfDay, 5), 23 * 60 + 55)
            if endMinuteOfDay <= startMinuteOfDay {
                startMinuteOfDay = max(endMinuteOfDay - 60, 0)
            }
            saveAndNotify()
        }
    }

    @Published var appearance: AppAppearance {
        didSet {
            saveAndNotify()
            onAppearanceChange?(appearance)
        }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        if defaults.object(forKey: Key.isEnabled) == nil {
            isEnabled = true
            intervalMinutes = ReminderSchedule.default.intervalMinutes
            activeWeekdays = ReminderSchedule.default.activeWeekdays
            startMinuteOfDay = ReminderSchedule.default.startMinuteOfDay
            endMinuteOfDay = ReminderSchedule.default.endMinuteOfDay
            appearance = .system
        } else {
            isEnabled = defaults.bool(forKey: Key.isEnabled)
            intervalMinutes = max(defaults.integer(forKey: Key.intervalMinutes), 5)
            let storedDays = defaults.array(forKey: Key.activeWeekdays) as? [Int] ?? []
            activeWeekdays = storedDays.isEmpty
                ? ReminderSchedule.default.activeWeekdays
                : Set(storedDays)
            startMinuteOfDay = defaults.integer(forKey: Key.startMinuteOfDay)
            endMinuteOfDay = defaults.integer(forKey: Key.endMinuteOfDay)
            appearance = AppAppearance(
                rawValue: defaults.string(forKey: Key.appearance) ?? "system"
            ) ?? .system
        }
    }

    var schedule: ReminderSchedule {
        ReminderSchedule(
            intervalMinutes: intervalMinutes,
            activeWeekdays: activeWeekdays,
            startMinuteOfDay: startMinuteOfDay,
            endMinuteOfDay: endMinuteOfDay
        )
    }

    func toggleWeekday(_ weekday: Int) {
        if activeWeekdays.contains(weekday) {
            guard activeWeekdays.count > 1 else { return }
            activeWeekdays.remove(weekday)
        } else {
            activeWeekdays.insert(weekday)
        }
    }

    private func saveAndNotify() {
        defaults.set(isEnabled, forKey: Key.isEnabled)
        defaults.set(intervalMinutes, forKey: Key.intervalMinutes)
        defaults.set(activeWeekdays.sorted(), forKey: Key.activeWeekdays)
        defaults.set(startMinuteOfDay, forKey: Key.startMinuteOfDay)
        defaults.set(endMinuteOfDay, forKey: Key.endMinuteOfDay)
        defaults.set(appearance.rawValue, forKey: Key.appearance)
        onChange?()
    }
}
