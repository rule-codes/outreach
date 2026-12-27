extension Outreach {
    public struct Overview: Sendable, Hashable {
        public let entries: [Outreach.Entry]
        public let counts: [String: Int]
        public let people: [Outreach.Contact]
        public let next: String?
        public let morePeople: Bool

        public init(entries: [Outreach.Entry], counts: [String: Int], people: [Outreach.Contact] = [], next: String? = nil, morePeople: Bool = false) {
            self.entries = entries
            self.counts = counts
            self.people = people
            self.next = next
            self.morePeople = morePeople
        }
    }
}
