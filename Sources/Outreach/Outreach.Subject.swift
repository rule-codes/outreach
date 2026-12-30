import Product_Macro

extension Outreach {
    @Memberwise
    public struct Subject: Sendable {
        public let noun: String
        public let words: Words
        public let statuses: [Status]
        public let attributes: [Attribute]
        @Default([]) public let facts: [String]
    }
}

extension Outreach.Subject {
    public var initial: String { statuses.first?.key ?? "" }

    public func status(_ key: String) -> Status? {
        statuses.first { $0.key == key }
    }
}
