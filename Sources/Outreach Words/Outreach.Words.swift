public import ISO_639
public import Outreach

extension Outreach {
    public struct Words: Sendable, Hashable {
        public let all: String
        public let name: String
        public let status: String
        public let save: String
        public let remove: String
        public let next: String
        public let contacts: String
        public let addContact: String
        public let alone: String
        public let approaches: String
        public let empty: Empty
        public let record: String
        public let role: String
        public let organisation: String
        public let channel: String
        public let address: String
        public let source: String
        public let basis: String
        public let purpose: String
        public let informed: String
        public let review: String
        public let note: String
        public let to: String
        public let nobody: String
        public let sent: String
        public let day: String
        public let reply: String
        let email: String
        let phone: String
        let linkedin: String
        let form: String
        let post: String
        let meeting: String
        let other: String
        let missing: String
        let unnamed: String
        let taken: String
        let long: String
        let undated: String
        let unreviewed: String
        let unreadable: String
        let unavailable: String
    }
}

extension Outreach.Words {
    public init(_ language: ISO.`639`.Alpha2) {
        self = language == .nl ? .dutch : .english
    }

    public func channel(_ channel: Outreach.Channel) -> String {
        switch channel {
        case .email: email
        case .phone: phone
        case .linkedin: linkedin
        case .form: form
        case .post: post
        case .meeting: meeting
        case .other: other
        }
    }

    public func refusal(_ refusal: Outreach.Refusal) -> String {
        switch refusal {
        case .notFound: missing
        case .unnamed: unnamed
        case .taken: taken
        case .tooLong: long
        case .undated: undated
        case .unreviewed: unreviewed
        case .unreadable: unreadable
        case .unavailable: unavailable
        }
    }
}
