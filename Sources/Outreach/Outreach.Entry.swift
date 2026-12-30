import Product_Macro
public import Tagged
public import Time

extension Outreach {
    @Memberwise
    public struct Entry: Sendable, Hashable {
        public let number: Number
        public let details: Details
        public let contacts: [Outreach.Contact]
        public let approaches: [Outreach.Approach]
        public let changed: Time.Instant
    }
}

extension Outreach.Entry {
    public typealias Number = Tagged<Outreach.Entry, Int>
}
