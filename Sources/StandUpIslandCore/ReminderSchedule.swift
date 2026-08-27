import Foundation

public struct ReminderSchedule: Equatable, Sendable {
    public var intervalMinutes: Int
    public var activeWeekdays: Set<Int>
    public var startMinuteOfDay: Int
    public var endMinuteOfDay: Int

    public init(
        intervalMinutes: Int,
        activeWeekdays: Set<Int>,
        startMinuteOfDay: Int,
        endMinuteOfDay: Int
    ) {
        self.intervalMinutes = intervalMinutes
        self.activeWeekdays = activeWeekdays
        self.startMinuteOfDay = startMinuteOfDay
        self.endMinuteOfDay = endMinuteOfDay
    }

    public static let `default` = ReminderSchedule(
        intervalMinutes: 60,
        activeWeekdays: [2, 3, 4, 5, 6],
        startMinuteOfDay: 9 * 60,
        endMinuteOfDay: 21 * 60
    )

    public func isActive(at date: Date, calendar: Calendar = .current) -> Bool {
        let components = calendar.dateComponents([.weekday, .hour, .minute], from: date)
        guard
            let weekday = components.weekday,
            let hour = components.hour,
            let minute = components.minute,
            activeWeekdays.contains(weekday)
        else {
            return false
        }

        let minuteOfDay = hour * 60 + minute
        return minuteOfDay >= startMinuteOfDay && minuteOfDay < endMinuteOfDay
    }

    public func nextReminder(after date: Date, calendar: Calendar = .current) -> Date? {
        let interval = max(1, intervalMinutes)
        let currentDay = calendar.startOfDay(for: date)
        for dayOffset in 0...14 {
            guard
                let day = calendar.date(byAdding: .day, value: dayOffset, to: currentDay),
                let weekday = calendar.dateComponents([.weekday], from: day).weekday,
                activeWeekdays.contains(weekday),
                let start = calendar.date(
                    byAdding: .minute,
                    value: startMinuteOfDay,
                    to: day
                ),
                let end = calendar.date(
                    byAdding: .minute,
                    value: endMinuteOfDay,
                    to: day
                )
            else {
                continue
            }

            if date < start {
                return start
            }

            guard dayOffset == 0, date < end else { continue }

            let elapsedMinutes = max(
                0,
                calendar.dateComponents([.minute], from: start, to: date).minute ?? 0
            )
            let nextSlotOffset = (elapsedMinutes / interval + 1) * interval
            guard
                let candidate = calendar.date(
                    byAdding: .minute,
                    value: nextSlotOffset,
                    to: start
                ),
                candidate < end
            else {
                continue
            }

            return candidate
        }

        return nil
    }
}
