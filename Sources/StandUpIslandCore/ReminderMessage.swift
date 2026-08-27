import Foundation

public struct ReminderMessage: Equatable, Identifiable, Sendable {
    public enum Kind: String, Sendable {
        case hydrate
        case move
        case relax
    }

    public let id: String
    public let kind: Kind
    public let title: String
    public let detail: String

    public init(id: String, kind: Kind, title: String, detail: String) {
        self.id = id
        self.kind = kind
        self.title = title
        self.detail = detail
    }

    public static let all: [ReminderMessage] = [
        .init(
            id: "hydrate-sip",
            kind: .hydrate,
            title: "小滴来送水啦",
            detail: "补点水，帮助身体维持正常运转"
        ),
        .init(
            id: "move-window",
            kind: .move,
            title: "去窗边走两步吧",
            detail: "轻活动 3–5 分钟，打断连续久坐"
        ),
        .init(
            id: "relax-shoulders",
            kind: .relax,
            title: "肩膀是不是又紧了？",
            detail: "换个姿势，让肩颈和腰背活动一下"
        ),
        .init(
            id: "hydrate-refill",
            kind: .hydrate,
            title: "水杯也想见见你",
            detail: "补充水分，也顺便让身体离开椅子"
        ),
        .init(
            id: "move-breathe",
            kind: .move,
            title: "暂停一下，走一小圈",
            detail: "走动几分钟，给久坐中的身体换个状态"
        ),
        .init(
            id: "relax-reset",
            kind: .relax,
            title: "给身体一次小重启",
            detail: "活动一下紧绷部位，再回到舒服的姿势"
        )
    ]

    public static let catchUp = ReminderMessage(
        id: "catch-up-return",
        kind: .move,
        title: "刚回来，补个小提醒",
        detail: "起身走一小圈，下一次仍按准点提醒"
    )

    public static func next(after currentID: String?) -> ReminderMessage {
        guard
            let currentID,
            let index = all.firstIndex(where: { $0.id == currentID })
        else {
            return all[0]
        }

        return all[(index + 1) % all.count]
    }
}
