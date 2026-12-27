public import Tagged

extension Outreach {
    public struct Approach: Sendable, Hashable {
        public let number: Number
        public let entry: Outreach.Entry.Number
        public let details: Details

        public init(number: Number, entry: Outreach.Entry.Number, details: Details) {
            self.number = number
            self.entry = entry
            self.details = details
        }
    }
}

extension Outreach.Approach {
    public typealias Number = Tagged<Outreach.Approach, Int>
}
