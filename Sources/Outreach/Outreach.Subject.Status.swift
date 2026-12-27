extension Outreach.Subject {
    public struct Status: Sendable {
        public let key: String
        public let label: Outreach.Label

        public init(_ key: String, label: Outreach.Label) {
            self.key = key
            self.label = label
        }
    }
}
