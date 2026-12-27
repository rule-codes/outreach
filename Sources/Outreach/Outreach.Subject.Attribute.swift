extension Outreach.Subject {
    public struct Attribute: Sendable {
        public let key: String
        public let label: Outreach.Label
        public let kind: Kind

        public init(_ key: String, label: Outreach.Label, kind: Kind = .line) {
            self.key = key
            self.label = label
            self.kind = kind
        }
    }
}
