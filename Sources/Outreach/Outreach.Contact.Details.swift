public import ISO_8601_1

extension Outreach.Contact {
    public struct Details: Sendable, Hashable {
        public let name: Outreach.Text
        public let role: Outreach.Text
        public let organisation: Outreach.Text
        public let channel: Outreach.Channel
        public let address: Outreach.Text
        public let note: Outreach.Text
        public let source: Outreach.Text
        public let basis: String
        public let purpose: Outreach.Text
        public let informed: ISO.`8601`.`1`.CalendarDate?
        public let review: ISO.`8601`.`1`.CalendarDate

        public init(
            name: Outreach.Text,
            role: Outreach.Text = .empty,
            organisation: Outreach.Text = .empty,
            channel: Outreach.Channel,
            address: Outreach.Text = .empty,
            note: Outreach.Text = .empty,
            source: Outreach.Text = .empty,
            basis: String,
            purpose: Outreach.Text = .empty,
            informed: ISO.`8601`.`1`.CalendarDate? = nil,
            review: ISO.`8601`.`1`.CalendarDate
        ) throws(Outreach.Refusal) {
            guard !name.description.isEmpty else { throw .unnamed }
            self.name = name
            self.role = role
            self.organisation = organisation
            self.channel = channel
            self.address = address
            self.note = note
            self.source = source
            self.basis = basis
            self.purpose = purpose
            self.informed = informed
            self.review = review
        }
    }
}

extension Outreach.Contact.Details {
    public init(values: [String: String], basis: Outreach.Basis) throws(Outreach.Refusal) {
        let value = { (key: String) in values[key] ?? "" }
        let name = try Outreach.Text(value("name"))
        guard !name.description.isEmpty else { throw .unnamed }
        guard let review = ISO.`8601`.`1`.CalendarDate(extended: value("review")) else { throw .unreviewed }
        let key = value("basis").isEmpty ? basis.standard : value("basis")
        let informed = value("informed").isEmpty ? nil : ISO.`8601`.`1`.CalendarDate(extended: value("informed"))
        guard basis.option(key) != nil, value("informed").isEmpty || informed != nil else { throw .unreadable }
        try self.init(
            name: name,
            role: try .init(value("role")),
            organisation: try .init(value("organisation")),
            channel: Outreach.Channel(rawValue: value("channel")) ?? .other,
            address: try .init(value("address")),
            note: try .init(value("note")),
            source: try .init(value("source")),
            basis: key,
            purpose: try .init(value("purpose")),
            informed: informed,
            review: review
        )
    }

    public var fields: [String: String] {
        [
            "name": name.description, "role": role.description, "organisation": organisation.description,
            "channel": channel.rawValue, "address": address.description, "note": note.description,
            "source": source.description, "basis": basis, "purpose": purpose.description,
            "informed": informed?.extended ?? "", "review": review.extended,
        ]
    }
}
