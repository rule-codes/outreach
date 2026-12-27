extension Outreach.Subject {
    public struct Words: Sendable {
        public let title: Outreach.Label
        public let lead: Outreach.Label
        public let filters: Outreach.Label
        public let new: Outreach.Label
        public let add: Outreach.Label
        public let empty: Outreach.Label
        public let unreadable: Outreach.Label

        public init(
            title: Outreach.Label,
            lead: Outreach.Label,
            filters: Outreach.Label,
            new: Outreach.Label,
            add: Outreach.Label,
            empty: Outreach.Label,
            unreadable: Outreach.Label
        ) {
            self.title = title
            self.lead = lead
            self.filters = filters
            self.new = new
            self.add = add
            self.empty = empty
            self.unreadable = unreadable
        }
    }
}
