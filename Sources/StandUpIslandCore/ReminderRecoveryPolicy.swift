import Foundation

public enum ReminderRecoveryDecision: Equatable, Sendable {
    case wait
    case deferUntilReturn
    case remindNow
    case catchUp
    case skip
}

public struct ReminderRecoveryPolicy: Equatable, Sendable {
    public var gracePeriod: TimeInterval

    public init(gracePeriod: TimeInterval = 30 * 60) {
        self.gracePeriod = gracePeriod
    }

    public func decision(
        scheduledAt: Date,
        now: Date,
        isUserAvailable: Bool,
        isReturning: Bool
    ) -> ReminderRecoveryDecision {
        guard now >= scheduledAt else { return .wait }
        guard isUserAvailable else { return .deferUntilReturn }
        if isReturning {
            return now.timeIntervalSince(scheduledAt) <= gracePeriod ? .catchUp : .skip
        }
        return .remindNow
    }
}
