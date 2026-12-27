public import Tagged

extension Outreach {
    public struct Contact: Sendable, Hashable {
        public let number: Number
        public let entry: Outreach.Entry.Number?
        public let details: Details

        public init(number: Number, entry: Outreach.Entry.Number?, details: Details) {
            self.number = number
            self.entry = entry
            self.details = details
        }
    }
}

extension Outreach.Contact {
    public typealias Number = Tagged<Outreach.Contact, Int>
}
