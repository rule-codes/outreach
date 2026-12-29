public import Tagged
public import Time

extension Outreach {
    public struct Entry: Sendable, Hashable {
        public let number: Number
        public let details: Details
        public let contacts: [Outreach.Contact]
        public let approaches: [Outreach.Approach]
        public let changed: Time.Instant

        public init(number: Number, details: Details, contacts: [Outreach.Contact], approaches: [Outreach.Approach], changed: Time.Instant) {
            self.number = number
            self.details = details
            self.contacts = contacts
            self.approaches = approaches
            self.changed = changed
        }
    }
}

extension Outreach.Entry {
    public typealias Number = Tagged<Outreach.Entry, Int>
}
