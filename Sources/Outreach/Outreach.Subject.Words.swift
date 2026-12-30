import Product_Macro

extension Outreach.Subject {
    @Memberwise
    public struct Words: Sendable {
        public let title: Outreach.Label
        public let lead: Outreach.Label
        public let filters: Outreach.Label
        public let new: Outreach.Label
        public let add: Outreach.Label
        public let empty: Outreach.Label
        public let unreadable: Outreach.Label
    }
}
