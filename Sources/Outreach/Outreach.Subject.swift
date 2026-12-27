extension Outreach {
    public struct Subject: Sendable {
        public let noun: String
        public let words: Words
        public let statuses: [Status]
        public let attributes: [Attribute]
        public let facts: [String]

        public init(noun: String, words: Words, statuses: [Status], attributes: [Attribute], facts: [String] = []) {
            self.noun = noun
            self.words = words
            self.statuses = statuses
            self.attributes = attributes
            self.facts = facts
        }
    }
}

extension Outreach.Subject {
    public var initial: String { statuses.first?.key ?? "" }

    public func status(_ key: String) -> Status? {
        statuses.first { $0.key == key }
    }
}
