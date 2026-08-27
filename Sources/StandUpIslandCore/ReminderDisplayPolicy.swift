import Foundation

public struct ReminderDisplayPolicy: Equatable, Sendable {
    public let durationSeconds: Int
    public let staysVisibleUntilAction: Bool

    public init(durationSeconds: Int, staysVisibleUntilAction: Bool) {
        self.durationSeconds = durationSeconds
        self.staysVisibleUntilAction = staysVisibleUntilAction
    }

    public var autoDismissDelay: TimeInterval? {
        guard !staysVisibleUntilAction else { return nil }
        return TimeInterval(min(max(durationSeconds, 15), 300))
    }
}
