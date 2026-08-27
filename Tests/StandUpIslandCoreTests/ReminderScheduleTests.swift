import XCTest
@testable import StandUpIslandCore

final class ReminderScheduleTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }

    func testDefaultScheduleIsActiveOnWeekdaysOnlyDuringNineToNine() throws {
        let schedule = ReminderSchedule.default

        XCTAssertTrue(schedule.isActive(at: date(2026, 8, 27, 10, 0), calendar: calendar))
        XCTAssertFalse(schedule.isActive(at: date(2026, 8, 27, 8, 59), calendar: calendar))
        XCTAssertFalse(schedule.isActive(at: date(2026, 8, 27, 21, 0), calendar: calendar))
        XCTAssertFalse(schedule.isActive(at: date(2026, 8, 29, 10, 0), calendar: calendar))
    }

    func testNextReminderStaysAnchoredToTheConfiguredTimeSlots() throws {
        let schedule = ReminderSchedule.default
        let now = date(2026, 8, 27, 10, 20)

        let nextReminder = try XCTUnwrap(schedule.nextReminder(after: now, calendar: calendar))

        XCTAssertEqual(nextReminder, date(2026, 8, 27, 11, 0))
    }

    func testNextReminderMovesToTheNextActiveStartAndSkipsTheWeekend() throws {
        let schedule = ReminderSchedule.default
        let fridayEvening = date(2026, 8, 28, 20, 30)

        let nextReminder = try XCTUnwrap(
            schedule.nextReminder(after: fridayEvening, calendar: calendar)
        )

        XCTAssertEqual(nextReminder, date(2026, 8, 31, 9, 0))
    }

    func testReminderMessageMovesToANewPromptInsteadOfRepeating() throws {
        let current = try XCTUnwrap(ReminderMessage.all.first)

        let next = ReminderMessage.next(after: current.id)

        XCTAssertNotEqual(next.id, current.id)
        XCTAssertNotEqual(next.title, current.title)
    }

    func testDueReminderWaitsWhenTheUserCannotSeeTheScreen() {
        let policy = ReminderRecoveryPolicy()
        let scheduled = date(2026, 8, 27, 10, 0)

        let decision = policy.decision(
            scheduledAt: scheduled,
            now: scheduled,
            isUserAvailable: false,
            isReturning: false
        )

        XCTAssertEqual(decision, .deferUntilReturn)
    }

    func testReturningWithinThirtyMinutesGetsOneCatchUpReminder() {
        let policy = ReminderRecoveryPolicy()
        let scheduled = date(2026, 8, 27, 10, 0)

        let decision = policy.decision(
            scheduledAt: scheduled,
            now: date(2026, 8, 27, 10, 20),
            isUserAvailable: true,
            isReturning: true
        )

        XCTAssertEqual(decision, .catchUp)
    }

    func testReturningAfterThirtyMinutesSkipsTheStaleReminder() {
        let policy = ReminderRecoveryPolicy()
        let scheduled = date(2026, 8, 27, 10, 0)

        let decision = policy.decision(
            scheduledAt: scheduled,
            now: date(2026, 8, 27, 10, 31),
            isUserAvailable: true,
            isReturning: true
        )

        XCTAssertEqual(decision, .skip)
    }

    func testReminderCanStayVisibleUntilTheUserActs() {
        let policy = ReminderDisplayPolicy(
            durationSeconds: 60,
            staysVisibleUntilAction: true
        )

        XCTAssertNil(policy.autoDismissDelay)
    }

    func testReminderDisplayDurationIsKeptWithinTheSupportedRange() {
        let tooShort = ReminderDisplayPolicy(
            durationSeconds: 0,
            staysVisibleUntilAction: false
        )
        let tooLong = ReminderDisplayPolicy(
            durationSeconds: 600,
            staysVisibleUntilAction: false
        )

        XCTAssertEqual(tooShort.autoDismissDelay, 15)
        XCTAssertEqual(tooLong.autoDismissDelay, 300)
    }

    private func date(
        _ year: Int,
        _ month: Int,
        _ day: Int,
        _ hour: Int,
        _ minute: Int
    ) -> Date {
        calendar.date(from: DateComponents(
            year: year,
            month: month,
            day: day,
            hour: hour,
            minute: minute
        ))!
    }
}
