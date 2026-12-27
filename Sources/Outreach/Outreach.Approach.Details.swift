public import ISO_8601_1
public import Tagged

extension Outreach.Approach {
    public struct Details: Sendable, Hashable {
        public let contact: Outreach.Contact.Number?
        public let sent: Outreach.Text
        public let day: ISO.`8601`.`1`.CalendarDate
        public let channel: Outreach.Channel
        public let reply: Outreach.Text

        public init(
            contact: Outreach.Contact.Number? = nil,
            sent: Outreach.Text,
            day: ISO.`8601`.`1`.CalendarDate,
            channel: Outreach.Channel,
            reply: Outreach.Text = .empty
        ) throws(Outreach.Refusal) {
            guard !sent.description.isEmpty else { throw .unnamed }
            self.contact = contact
            self.sent = sent
            self.day = day
            self.channel = channel
            self.reply = reply
        }
    }
}

extension Outreach.Approach.Details {
    public init(values: [String: String]) throws(Outreach.Refusal) {
        let value = { (key: String) in values[key] ?? "" }
        guard let day = ISO.`8601`.`1`.CalendarDate(extended: value("day")) else { throw .undated }
        try self.init(
            contact: Int(value("contact")).map { Outreach.Contact.Number($0) },
            sent: try .init(value("sent")),
            day: day,
            channel: Outreach.Channel(rawValue: value("channel")) ?? .other,
            reply: try .init(value("reply"))
        )
    }

    public var fields: [String: String] {
        var fields = ["sent": sent.description, "day": day.extended, "channel": channel.rawValue, "reply": reply.description]
        if let contact { fields["contact"] = "\(contact)" }
        return fields
    }
}
